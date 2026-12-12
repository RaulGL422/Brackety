package dev.rgal.brackety.event;

import static org.assertj.core.api.Assertions.assertThat;
import static org.hamcrest.Matchers.hasSize;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.get;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.put;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.jsonPath;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.status;

import com.jayway.jsonpath.JsonPath;
import java.util.List;
import java.util.UUID;
import org.junit.jupiter.api.Test;
import org.springframework.test.web.servlet.ResultActions;

/** The club sets the event's tests and each category fights them in its own order (Trofeo de Navidad). */
class EventTestsApiTest extends EventApiTest {

    static final String DUEL = """
            {"name":"El duelo","matchSeconds":0,"pointsLimit":1,"scoring":{"actions":[{"value":1,"label":"Atrapar el kombo"}],
             "warningPoints":[0],"warningsToDisqualify":0,"superiorityGap":0,"pointsAfterTime":false,
             "disqualificationScores":false,"oneHandWarnings":false,"finishes":[],"tiebreaks":["MAT_MANAGER"],
             "classification":[]}}""";
    static final String STANDING = """
            {"name":"Lucha pie","matchSeconds":45,"pointsLimit":3,"scoring":{"actions":[
             {"value":1,"label":"Sacar del cuadrado"},{"value":1,"label":"Llegar a la espalda"},
             {"value":1,"label":"Derribar"}],
             "warningPoints":[0],"warningsToDisqualify":0,"superiorityGap":0,"pointsAfterTime":true,
             "disqualificationScores":false,"oneHandWarnings":false,"finishes":[],"tiebreaks":["MAT_MANAGER"],
             "classification":[]}}""";

    @Test
    void theClubSetsTestsAndACategoryFightsThemInItsOrder() throws Exception {
        var tests = tests("[" + DUEL + "," + STANDING + "]")
                .andExpect(status().isOk())
                .andExpect(jsonPath("$", hasSize(2)))
                .andExpect(jsonPath("$[0].name").value("El duelo"))
                .andExpect(jsonPath("$[0].matchSeconds").value(0))
                .andExpect(jsonPath("$[1].scoring.actions", hasSize(3)));
        var ids = ids(tests);

        category("[\"%s\",\"%s\"]".formatted(ids.get(1), ids.get(0)))
                .andExpect(status().isOk())
                .andExpect(jsonPath("$[0].testIds[0]").value(ids.get(1).toString()))
                .andExpect(jsonPath("$[0].testIds[1]").value(ids.get(0).toString()));

        call(get("/api/v1/events/" + eventId + "/settings"), "club1")
                .andExpect(jsonPath("$.tests", hasSize(2)))
                .andExpect(jsonPath("$.tests[1].name").value("Lucha pie"))
                .andExpect(jsonPath("$.categories[0].testIds", hasSize(2)));
        // The event's own rules stay first and unnamed.
        assertThat(jdbc.sql("select count(*) from modality where event_id = ? and position = 1 and name is null")
                        .param(eventId)
                        .query(Integer.class)
                        .single())
                .isEqualTo(1);
    }

    // docs/producto/asistente-eventos.md: no separate options; what the tests use turns on by itself.
    @Test
    void savingTestsTurnsTheirOptionsOnAndSetsTheWildcards() throws Exception {
        call(
                        put("/api/v1/events/" + eventId + "/tests")
                                .content("{\"tests\":[" + DUEL + "],\"wildcards\":false}"),
                        "club1")
                .andExpect(status().isOk());
        call(get("/api/v1/events/" + eventId + "/settings"), "club1")
                .andExpect(jsonPath("$.multipleTests").value(true))
                .andExpect(jsonPath("$.wildcards").value(false));

        // Without the flag the wildcards stay as they are.
        tests("[" + DUEL + "]").andExpect(status().isOk());
        call(get("/api/v1/events/" + eventId + "/settings"), "club1")
                .andExpect(jsonPath("$.wildcards").value(false));
    }

    @Test
    void renamingKeepsTheTestAndLeavingOneOutRemovesIt() throws Exception {
        var ids = ids(tests("[" + DUEL + "," + STANDING + "]"));

        tests("[{\"id\":\"%s\",%s]"
                        .formatted(ids.get(0), DUEL.strip().substring(1).replace("El duelo", "Duelo")))
                .andExpect(status().isOk())
                .andExpect(jsonPath("$", hasSize(1)))
                .andExpect(jsonPath("$[0].id").value(ids.get(0).toString()))
                .andExpect(jsonPath("$[0].name").value("Duelo"));
        assertThat(jdbc.sql("select count(*) from modality where event_id = ?")
                        .param(eventId)
                        .query(Integer.class)
                        .single())
                .isEqualTo(2);
    }

    @Test
    void eachTestHasItsOwnRestAndLeavingItOutKeepsIt() throws Exception {
        var eventRest = jdbc.sql("select min_rest_seconds from event where id = ?")
                .param(eventId)
                .query(Integer.class)
                .single();
        var ids = ids(tests("[" + DUEL.replace("\"name\"", "\"minRestSeconds\":90,\"name\"") + "," + STANDING + "]")
                .andExpect(status().isOk())
                .andExpect(jsonPath("$[0].minRestSeconds").value(90))
                .andExpect(jsonPath("$[1].minRestSeconds").value(eventRest)));

        // A client that does not send it keeps the one it had; another value changes only that test.
        tests("[{\"id\":\"%s\",%s,{\"id\":\"%s\",\"minRestSeconds\":15,%s]"
                        .formatted(
                                ids.get(0),
                                DUEL.strip().substring(1),
                                ids.get(1),
                                STANDING.strip().substring(1)))
                .andExpect(status().isOk())
                .andExpect(jsonPath("$[0].minRestSeconds").value(90))
                .andExpect(jsonPath("$[1].minRestSeconds").value(15));
        call(get("/api/v1/events/" + eventId + "/settings"), "club1")
                .andExpect(jsonPath("$.minRestSeconds").value(eventRest))
                .andExpect(jsonPath("$.tests[0].minRestSeconds").value(90));
        assertThat(jdbc.sql("select min_rest_seconds from modality where id = ?")
                        .param(ids.get(1))
                        .query(Integer.class)
                        .single())
                .isEqualTo(15);

        tests("[" + DUEL.replace("\"name\"", "\"minRestSeconds\":601,\"name\"") + "]")
                .andExpect(status().isBadRequest());
    }

    @Test
    void eachTestHasItsOwnWarningReasonsAndRulebook() throws Exception {
        var ids = ids(tests("[" + DUEL.replace("\"name\"", "\"warningReasons\":[\"Morder\",\" morder\"],\"name\"") + ","
                        + STANDING + "]")
                .andExpect(status().isOk())
                .andExpect(jsonPath("$[0].warningReasons[0]").value("Morder"))
                .andExpect(jsonPath("$[0].warningReasons.length()").value(1))
                .andExpect(jsonPath("$[1].warningReasons").doesNotExist()));

        var pdf = "%PDF-1.7 duelo".getBytes(java.nio.charset.StandardCharsets.US_ASCII);
        var upload = org.springframework.test.web.servlet.request.MockMvcRequestBuilders.multipart(
                org.springframework.http.HttpMethod.PUT, "/api/v1/events/" + eventId + "/rulebook/tests/" + ids.get(0));
        upload.file(new org.springframework.mock.web.MockMultipartFile("file", "Duelo.pdf", "application/pdf", pdf));
        var token = auth.login("club1", "club1", "127.0.0.1").accessToken();
        mvc.perform(upload.header(org.springframework.http.HttpHeaders.AUTHORIZATION, "Bearer " + token))
                .andExpect(status().isNoContent());

        // Every role sees which tests have one and reads it; the other test follows the event's.
        call(get("/api/v1/events/" + eventId + "/rulebook/tests"), "arbitro1")
                .andExpect(jsonPath("$.length()").value(1))
                .andExpect(jsonPath("$[0].testId").value(ids.get(0).toString()))
                .andExpect(jsonPath("$[0].testName").value("El duelo"))
                .andExpect(jsonPath("$[0].fileName").value("Duelo.pdf"));
        call(get("/api/v1/events/" + eventId + "/rulebook/tests/" + ids.get(0)), "arbitro1")
                .andExpect(status().isOk())
                .andExpect(org.springframework.test.web.servlet.result.MockMvcResultMatchers.content()
                        .bytes(pdf));
        call(get("/api/v1/events/" + eventId + "/rulebook/tests/" + ids.get(1)), "arbitro1")
                .andExpect(status().isNotFound());
    }

    @Test
    void aTestSomeCategoryFightsCannotBeRemoved() throws Exception {
        var ids = ids(tests("[" + DUEL + "]"));
        category("[\"%s\"]".formatted(ids.getFirst())).andExpect(status().isOk());

        tests("[]")
                .andExpect(status().isConflict())
                .andExpect(jsonPath("$.code").value("TEST_IN_USE"));
    }

    @Test
    void namesAreUniqueAndACategoryOnlyFightsTheEventsTests() throws Exception {
        tests("[" + DUEL + "," + DUEL + "]")
                .andExpect(status().isBadRequest())
                .andExpect(jsonPath("$.code").value("TEST_NAME_REPEATED"));

        category("[\"%s\"]".formatted(UUID.randomUUID()))
                .andExpect(status().isBadRequest())
                .andExpect(jsonPath("$.code").value("UNKNOWN_TEST"));
    }

    @Test
    void anActionNamedTwiceIsRefused() throws Exception {
        tests("[" + STANDING.replace("Derribar", "Sacar del cuadrado") + "]").andExpect(status().isBadRequest());
    }

    @Test
    void onlyTheClubSetsTests() throws Exception {
        call(put("/api/v1/events/" + eventId + "/tests").content("{\"tests\":[]}"), "ayudante1")
                .andExpect(status().isForbidden());
    }

    private ResultActions tests(String list) throws Exception {
        return call(put("/api/v1/events/" + eventId + "/tests").content("{\"tests\":" + list + "}"), "club1");
    }

    // The event keeps only this category: the demo's others have no groups yet.
    private ResultActions category(String testIds) throws Exception {
        var id = jdbc.sql("select id from event_category where event_id = ? and name = '4-6'")
                .param(eventId)
                .query(UUID.class)
                .single();
        return call(put("/api/v1/events/" + eventId + "/categories").content("""
                        {"categories":[{"id":"%s","name":"4-6","minAge":4,"maxAge":6,"format":"INDIVIDUAL",
                         "testIds":%s}]}""".formatted(id, testIds)), "club1");
    }

    private static List<UUID> ids(ResultActions tests) throws Exception {
        List<String> ids = JsonPath.read(tests.andReturn().getResponse().getContentAsString(), "$[*].id");
        return ids.stream().map(UUID::fromString).toList();
    }
}
