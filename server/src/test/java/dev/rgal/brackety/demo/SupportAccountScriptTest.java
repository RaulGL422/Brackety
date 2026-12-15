package dev.rgal.brackety.demo;

import static org.assertj.core.api.Assertions.assertThat;
import static org.assertj.core.api.Assertions.assertThatThrownBy;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.get;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.status;

import dev.rgal.brackety.auth.SecurityConfig;
import dev.rgal.brackety.event.EventApiTest;
import java.io.IOException;
import java.nio.file.Files;
import java.nio.file.Path;
import org.junit.jupiter.api.Test;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.jdbc.core.JdbcTemplate;

/** deploy/support-account.sql (docs/09-despliegue.md), as support-account.sh runs it. */
class SupportAccountScriptTest extends EventApiTest {

    static final String NEW_PASSWORD = "a-new-long-password";

    @Autowired
    JdbcTemplate template;

    @Test
    void aNewAccountSignsInAsAValidatedClubWithSupport() throws Exception {
        run("  Soporte@Example.test ", SecurityConfig.argon2().encode(NEW_PASSWORD), "Brackety");

        call(get("/api/v1/events"), "soporte@example.test", NEW_PASSWORD).andExpect(status().isOk());
        var account = accounts.findByEmail("soporte@example.test").orElseThrow();
        assertThat(account.isSupport()).isTrue();
        assertThat(account.isEmailVerified()).isTrue();
        assertThat(jdbc.sql(
                                "select type || ' ' || validated || ' ' || organization_name from profile where account_id = ?")
                        .param(account.getId())
                        .query(String.class)
                        .single())
                .isEqualTo("CLUB true Brackety");
    }

    @Test
    void anExistingAccountKeepsItsPasswordWhenNoneIsGiven() throws Exception {
        var outsider = outsider();

        run(outsider, "", "");

        assertThat(auth.login(outsider, PASSWORD, "127.0.0.1").accessToken()).isNotBlank();
        assertThat(accounts.findByEmail(outsider).orElseThrow().isSupport()).isTrue();
        assertThat(jdbc.sql("select count(*) from profile where account_id = ? and type = 'CLUB' and validated")
                        .param(accountId(outsider))
                        .query(Integer.class)
                        .single())
                .isOne();
    }

    @Test
    void nothingChangesWithABadEmailOrHash() {
        assertThatThrownBy(() -> run("not-an-email", SecurityConfig.argon2().encode(NEW_PASSWORD), ""))
                .hasMessageContaining("Not an email");
        assertThatThrownBy(() -> run("nuevo@example.test", NEW_PASSWORD, "")).hasMessageContaining("--superadmin-hash");
        assertThatThrownBy(() -> run("nuevo@example.test", "", "")).hasMessageContaining("needs a password");
        assertThat(accounts.findByEmail("nuevo@example.test")).isEmpty();
    }

    /** psql fills :'name' with the quoted value; here, the same by hand. */
    private void run(String email, String hash, String organization) throws IOException {
        var sql = Files.readString(Path.of("../deploy/support-account.sql"))
                .replace(":'email'", quote(email))
                .replace(":'hash'", quote(hash))
                .replace(":'org'", quote(organization));
        template.execute(sql);
    }

    private static String quote(String value) {
        return "'" + value.replace("'", "''") + "'";
    }
}
