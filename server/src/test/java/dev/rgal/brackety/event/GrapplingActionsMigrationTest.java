package dev.rgal.brackety.event;

import static dev.rgal.brackety.event.ModalityMigrationTest.flyway;
import static dev.rgal.brackety.event.ModalityMigrationTest.insertF1Event;
import static org.assertj.core.api.Assertions.assertThat;

import io.zonky.test.db.postgres.embedded.EmbeddedPostgres;
import java.util.List;
import java.util.UUID;
import org.junit.jupiter.api.Test;
import org.springframework.jdbc.core.simple.JdbcClient;

/** Grappling's actions one by one (Raul, 2026-12-08): the template's new version and the events already made. */
class GrapplingActionsMigrationTest {

    private static final List<String> SPLIT = List.of(
            "1 Salida",
            "1 Ataque",
            "2 Derribo",
            "2 Inversión",
            "2 Derribo rápido",
            "3 Montada lateral",
            "3 Derribo de amplitud",
            "4 Montada",
            "4 Espalda");

    @Test
    void eventsMadeWithTheFirstVersionGetTheActionsOneByOne() throws Exception {
        try (var postgres = EmbeddedPostgres.builder().start()) {
            var dataSource = postgres.getPostgresDatabase();
            var jdbc = JdbcClient.create(dataSource);
            flyway(dataSource, "20261116.1000").migrate();
            var asTemplate = insertF1Event(jdbc);
            var changed = insertF1Event(jdbc);
            var tambo = insertF1Event(jdbc);
            flyway(dataSource, "20261206.1700").migrate();
            jdbc.sql("update event set sport_version_id = '5e0a7001-0000-4000-8000-000000000002' where id in (?, ?)")
                    .params(asTemplate, changed)
                    .update();
            jdbc.sql("update modality m set scoring = v.rules -> 'scoring' from sport_template_version v"
                            + " where v.id = '5e0a7001-0000-4000-8000-000000000002' and m.event_id in (?, ?)")
                    .params(asTemplate, changed)
                    .update();
            jdbc.sql("update modality set scoring = jsonb_set(scoring, '{actions,0,label}', '\"Salida del tapiz\"')"
                            + " where event_id = ?")
                    .param(changed)
                    .update();

            flyway(dataSource, "latest").migrate();

            assertThat(actions(
                            jdbc,
                            "select a from sport_template_version v"
                                    + " join sport_template t on t.id = v.template_id,"
                                    + " jsonb_array_elements(v.rules -> 'scoring' -> 'actions') a"
                                    + " where t.code = 'GRAPPLING' and v.version = 2"))
                    .isEqualTo(SPLIT);
            assertThat(modalityActions(jdbc, asTemplate)).isEqualTo(SPLIT);
            assertThat(modalityActions(jdbc, changed))
                    .containsExactly(
                            "1 Salida del tapiz",
                            "2 Derribo, inversión o derribo rápido",
                            "3 Montada lateral o derribo de amplitud",
                            "4 Montada o espalda");
            assertThat(modalityActions(jdbc, tambo)).containsExactly("1 Punto");
            assertThat(jdbc.sql("select e.id, v.version from event e join sport_template_version v"
                                    + " on v.id = e.sport_version_id where e.id in (?, ?, ?)")
                            .params(asTemplate, changed, tambo)
                            .query((rs, n) -> rs.getObject(1, UUID.class) + " " + rs.getInt(2))
                            .list())
                    .containsExactlyInAnyOrder(asTemplate + " 2", changed + " 2", tambo + " 1");
        }
    }

    private static List<String> modalityActions(JdbcClient jdbc, UUID event) {
        return jdbc
                .sql("select a from modality m, jsonb_array_elements(m.scoring -> 'actions') a"
                        + " where m.event_id = ? order by m.position")
                .param(event)
                .query((rs, n) -> rs.getString(1))
                .list()
                .stream()
                .map(GrapplingActionsMigrationTest::valueAndLabel)
                .toList();
    }

    private static List<String> actions(JdbcClient jdbc, String sql) {
        return jdbc.sql(sql).query((rs, n) -> rs.getString(1)).list().stream()
                .map(GrapplingActionsMigrationTest::valueAndLabel)
                .toList();
    }

    private static String valueAndLabel(String json) {
        var action = tools.jackson.databind.json.JsonMapper.builder().build().readTree(json);
        return action.get("value").asInt() + " " + action.get("label").asString();
    }
}
