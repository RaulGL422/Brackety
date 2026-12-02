package dev.rgal.brackety.event;

import static org.assertj.core.api.Assertions.assertThat;

import io.zonky.test.db.postgres.embedded.EmbeddedPostgres;
import java.util.UUID;
import javax.sql.DataSource;
import org.flywaydb.core.Flyway;
import org.junit.jupiter.api.Test;
import org.springframework.jdbc.core.simple.JdbcClient;

/** TN-1: the events made before the kind was saved get it from their league and attendance points. */
class EventKindMigrationTest {

    @Test
    void aLeaguesPhasesAreLeagueAndAStandaloneEventIsACompetition() throws Exception {
        try (var postgres = EmbeddedPostgres.builder().start()) {
            var dataSource = postgres.getPostgresDatabase();
            var jdbc = JdbcClient.create(dataSource);
            flyway(dataSource, "20261129.2300").migrate();
            var account = UUID.randomUUID();
            jdbc.sql("insert into account (id, email, email_verified, locale, status, created_at, updated_at)"
                            + " values (?, 'club@example.test', true, 'es', 'ACTIVE', now(), now())")
                    .param(account)
                    .update();
            var phase1 = event(jdbc, account, league(jdbc, account), 1, 0);
            var twoPhases = jdbc.sql("select league_id from event where id = ?")
                    .param(phase1)
                    .query(UUID.class)
                    .single();
            var phase2 = event(jdbc, account, twoPhases, 2, 0);
            var onePhaseWithPoints = event(jdbc, account, league(jdbc, account), 1, 10);
            var open = event(jdbc, account, league(jdbc, account), 1, 0);

            flyway(dataSource, "latest").migrate();

            assertThat(kind(jdbc, phase1)).isEqualTo("LEAGUE");
            assertThat(kind(jdbc, phase2)).isEqualTo("LEAGUE");
            assertThat(kind(jdbc, onePhaseWithPoints)).isEqualTo("LEAGUE");
            assertThat(kind(jdbc, open)).isEqualTo("COMPETITION");
        }
    }

    private static UUID league(JdbcClient jdbc, UUID account) {
        var id = UUID.randomUUID();
        jdbc.sql("insert into league (id, owner_account_id, name, podium_firsts, podium_seconds, podium_thirds,"
                        + " created_at) values (?, ?, 'Liga', 1, 1, 1, now())")
                .params(id, account)
                .update();
        return id;
    }

    private static UUID event(JdbcClient jdbc, UUID account, UUID league, int phase, int attendancePoints) {
        var id = UUID.randomUUID();
        jdbc.sql(
                        "insert into event (id, owner_account_id, league_id, phase_number, sport_version_id, name,"
                                + " event_date, attendance_points, created_at)"
                                + " values (?, ?, ?, ?, (select id from sport_template_version limit 1), ?, current_date, ?, now())")
                .params(id, account, league, phase, "Evento " + phase, attendancePoints)
                .update();
        return id;
    }

    private static String kind(JdbcClient jdbc, UUID event) {
        return jdbc.sql("select kind from event where id = ?")
                .param(event)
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
