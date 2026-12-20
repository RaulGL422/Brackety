package dev.rgal.brackety.event;

import static org.assertj.core.api.Assertions.assertThat;

import io.zonky.test.db.postgres.embedded.EmbeddedPostgres;
import java.util.UUID;
import javax.sql.DataSource;
import org.flywaydb.core.Flyway;
import org.junit.jupiter.api.Test;
import org.springframework.jdbc.core.simple.JdbcClient;

/** Documents shared with the old roles reach the kinds of helper those roles were. */
class DocumentKindsMigrationTest {

    @Test
    void eachRoleBecomesItsKinds() throws Exception {
        try (var postgres = EmbeddedPostgres.builder().start()) {
            var dataSource = postgres.getPostgresDatabase();
            var jdbc = JdbcClient.create(dataSource);
            flyway(dataSource, "20261220.1300").migrate();
            var account = UUID.randomUUID();
            jdbc.sql("insert into account (id, email, email_verified, locale, status, created_at, updated_at)"
                            + " values (?, 'club@example.test', true, 'es', 'ACTIVE', now(), now())")
                    .param(account)
                    .update();
            var league = UUID.randomUUID();
            jdbc.sql("insert into league (id, owner_account_id, name, podium_firsts, podium_seconds, podium_thirds,"
                            + " created_at) values (?, ?, 'Liga', 1, 1, 1, now())")
                    .params(league, account)
                    .update();
            var event = UUID.randomUUID();
            jdbc.sql("insert into event (id, owner_account_id, league_id, phase_number, sport_version_id, name,"
                            + " event_date, attendance_points, kind, created_at) values (?, ?, ?, 1,"
                            + " (select id from sport_template_version limit 1), 'Evento', current_date, 0,"
                            + " 'COMPETITION', now())")
                    .params(event, account, league)
                    .update();
            var everyone = document(jdbc, event, "ALL");
            var helpers = document(jdbc, event, "GROUPER");
            var mats = document(jdbc, event, "MAT_MANAGER");
            var both = document(jdbc, event, "GROUPER,MAT_MANAGER");

            flyway(dataSource, "latest").migrate();

            var helperKinds = "ADMIN,CONTROL_DESK,GROUP_MAKER,ENTRIES,PODIUM_HELPER,VIEWER";
            assertThat(audience(jdbc, everyone)).isEqualTo("ALL");
            assertThat(audience(jdbc, helpers)).isEqualTo(helperKinds);
            assertThat(audience(jdbc, mats)).isEqualTo("MAT");
            assertThat(audience(jdbc, both)).isEqualTo(helperKinds + ",MAT");
            assertThat(EventDocument.audience(audience(jdbc, both))).containsExactlyInAnyOrder(StaffKind.values());
        }
    }

    private static UUID document(JdbcClient jdbc, UUID event, String audience) {
        var id = UUID.randomUUID();
        jdbc.sql("insert into event_document (id, event_id, name, audience, file_name, content, uploaded_at)"
                        + " values (?, ?, 'Doc', ?, 'doc.pdf', decode('00', 'hex'), now())")
                .params(id, event, audience)
                .update();
        return id;
    }

    private static String audience(JdbcClient jdbc, UUID document) {
        return jdbc.sql("select audience from event_document where id = ?")
                .param(document)
                .query(String.class)
                .single();
    }

    private static Flyway flyway(DataSource dataSource, String target) {
        return Flyway.configure()
                .dataSource(dataSource)
                .locations("classpath:db/migration")
                .target(target)
                .load();
    }
}
