package dev.rgal.brackety.setup;

import static org.assertj.core.api.Assertions.assertThat;
import static org.hamcrest.Matchers.hasItem;
import static org.hamcrest.Matchers.hasSize;
import static org.hamcrest.Matchers.nullValue;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.delete;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.get;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.post;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.put;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.jsonPath;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.status;

import com.jayway.jsonpath.JsonPath;
import dev.rgal.brackety.event.EventApiTest;
import java.util.List;
import java.util.Map;
import java.util.UUID;
import org.junit.jupiter.api.Test;

/**
 * The creation assistant (docs/producto/asistente-eventos.md): a whole event at once, tests that say who plays them
 * and how, variants per category, drafts, the league's plan and the next phase with what the club brings.
 */
public class EventSetupApiTest extends EventApiTest {

    public static final String SCORING = """
            {"actions":[{"value":1,"label":"Punto"}],"warningPoints":[0],"warningsToDisqualify":0,"superiorityGap":0,
             "pointsAfterTime":true,"disqualificationScores":false,"oneHandWarnings":false,"finishes":[],
             "tiebreaks":["MAT_MANAGER"],"classification":[]}""";
    public static final String FORMAT = """
            {"teamSize":null,"minGroupSize":3,"maxGroupSize":5,"returnLeg":false,"matMode":"OWN"}""";

    static String league(String plays) {
        return """
                {"kind":"LEAGUE","name":"Liga de prueba","date":"2027-01-24","place":"Pabellón Norte",
                 "discipline":"TAMBO","mats":2,"plannedPhases":4,
                 "phases":[{"number":2,"name":"Fase 2","date":"2027-02-21","discipline":"GROUND"},
                           {"number":3,"name":"Fase 3"}],
                 "categories":[{"name":"4-6","minAge":4,"maxAge":6},{"name":"7-9","minAge":7,"maxAge":9}],
                 "tests":[{"name":"Tambo","matchSeconds":60,"pointsLimit":15,"scoring":%s,"format":%s,
                           "plays":%s}],
                 "staff":[{"email":"nuevo@example.test","permissions":["GROUPS"],"thisPhaseOnly":true},
                          {"name":"Mesa","qr":true,"permissions":["PODIUMS"]}]}""".formatted(SCORING, FORMAT, plays);
    }

    static final String PLAYS = """
            [{"category":"4-6","matchSeconds":45,"pointsLimit":10},{"category":"7-9","teamSize":3}]""";

    @Test
    void theAssistantCreatesTheWholeLeagueAtOnce() throws Exception {
        var created = call(post("/api/v1/events/setup").content(league(PLAYS)), "club1")
                .andExpect(status().isCreated())
                .andExpect(jsonPath("$.accesses", hasSize(1)))
                .andExpect(jsonPath("$.accesses[0].name").value("Mesa"));
        var id = JsonPath.read(created.andReturn().getResponse().getContentAsString(), "$.eventId");

        var settings = call(get("/api/v1/events/" + id + "/settings"), "club1")
                .andExpect(jsonPath("$.place").value("Pabellón Norte"))
                .andExpect(jsonPath("$.mats", hasSize(2)))
                .andExpect(jsonPath("$.categories", hasSize(2)))
                .andExpect(jsonPath("$.categories[0].format").value("INDIVIDUAL"))
                .andExpect(jsonPath("$.categories[0].minGroupSize").value(3))
                .andExpect(jsonPath("$.categories[1].format").value("TEAM"))
                .andExpect(jsonPath("$.categories[1].teamSize").value(3))
                // The test and the 4-6 variant, with its own length and limit; the 7-9 plays the test itself.
                .andExpect(jsonPath("$.tests", hasSize(2)))
                .andExpect(jsonPath("$.tests[1].matchSeconds").value(45))
                .andExpect(jsonPath("$.tests[1].pointsLimit").value(10))
                .andExpect(jsonPath("$.tests[1].name").value("Tambo"))
                .andReturn()
                .getResponse()
                .getContentAsString();
        String base = JsonPath.read(settings, "$.tests[0].id");
        String variant = JsonPath.read(settings, "$.tests[1].id");
        assertThat((String) JsonPath.read(settings, "$.tests[1].variantOf")).isEqualTo(base);
        assertThat((String) JsonPath.read(settings, "$.tests[1].categoryId"))
                .isEqualTo(JsonPath.read(settings, "$.categories[0].id"));
        assertThat((List<String>) JsonPath.read(settings, "$.categories[0].testIds"))
                .containsExactly(variant);
        assertThat((List<String>) JsonPath.read(settings, "$.categories[1].testIds"))
                .containsExactly(base);

        call(get("/api/v1/events/" + id + "/league"), "club1")
                .andExpect(jsonPath("$.plannedPhases").value(4))
                .andExpect(jsonPath("$.closed").value(false))
                .andExpect(jsonPath("$.plan", hasSize(2)))
                .andExpect(jsonPath("$.plan[0].discipline").value("GROUND"))
                .andExpect(jsonPath("$.phases[0].place").value("Pabellón Norte"));
        assertThat(jdbc.sql("select permissions || ':' || this_phase_only from staff_invitation where event_id = ?")
                        .param(UUID.fromString(id.toString()))
                        .query(String.class)
                        .single())
                .isEqualTo("GROUPS:true");
        // Mis eventos places the league by its plan.
        call(get("/api/v1/events"), "club1")
                .andExpect(jsonPath("$[?(@.id == '%s')].plannedPhases".formatted(id))
                        .value(4))
                .andExpect(jsonPath("$[?(@.id == '%s')].phasesAhead[0].number".formatted(id))
                        .value(2));
    }

    static String tournament(String secondDivision) {
        return """
                {"kind":"COMPETITION","name":"Open sin deporte","date":"2027-01-24","mats":1,
                 "categories":[{"name":"Infantil -40 kg","minAge":7,"maxAge":9,
                                "division":{"measure":"WEIGHT","upTo":40}},
                               {"name":"Infantil +40 kg","minAge":7,"maxAge":9,"division":%s}],
                 "tests":[{"name":"Combate","matchSeconds":120,"pointsLimit":0,"scoring":%s,"format":%s,
                           "plays":[{"category":"Infantil -40 kg"},{"category":"Infantil +40 kg"}]}]}""".formatted(secondDivision, SCORING, FORMAT);
    }

    @Test
    void aSportNotListedAndWeightClassesOfTheSameAges() throws Exception {
        var created = call(
                        post("/api/v1/events/setup").content(tournament("{\"measure\":\"WEIGHT\",\"over\":40}")),
                        "club1")
                .andExpect(status().isCreated());
        var id = JsonPath.read(created.andReturn().getResponse().getContentAsString(), "$.eventId");

        call(get("/api/v1/events/" + id + "/settings"), "club1")
                .andExpect(jsonPath("$.categories", hasSize(2)))
                .andExpect(jsonPath("$.categories[0].divisions[0].measure").value("WEIGHT"))
                .andExpect(jsonPath("$.categories[0].divisions[0].upTo").value(40))
                .andExpect(jsonPath("$.categories[1].divisions[0].over").value(40))
                .andExpect(jsonPath("$.discipline").value("OTHER"));
    }

    @Test
    void weightClassesOfTheSameAgesCannotOverlap() throws Exception {
        var before = events();
        call(post("/api/v1/events/setup").content(tournament("{\"measure\":\"WEIGHT\",\"upTo\":50}")), "club1")
                .andExpect(status().isBadRequest())
                .andExpect(jsonPath("$.code").value("CATEGORY_AGES_OVERLAP"));
        assertThat(events()).isEqualTo(before);
    }

    @Test
    void anythingRefusedLeavesNothingBehind() throws Exception {
        var before = events();
        call(post("/api/v1/events/setup").content(league("[{\"category\":\"Adultos\"}]")), "club1")
                .andExpect(status().isBadRequest())
                .andExpect(jsonPath("$.code").value("UNKNOWN_CATEGORY"));
        assertThat(events()).isEqualTo(before);
        assertThat(jdbc.sql("select count(*) from staff_invitation where email = 'nuevo@example.test'")
                        .query(Integer.class)
                        .single())
                .isZero();
    }

    @Test
    void aVariantGoesWhenTheCategoryNoLongerDiffers() throws Exception {
        var categories = categoryIds();
        var test = """
                {"name":"Suelo","matchSeconds":60,"pointsLimit":0,"scoring":%s,"format":%s,"plays":[%s]}""";
        var withVariant = tests("["
                        + test.formatted(SCORING, FORMAT, """
                        {"categoryId":"%s","matchSeconds":30},{"categoryId":"%s"}""".formatted(categories.get("4-6"), categories.get("7-8")))
                        + "]")
                .andExpect(status().isOk())
                .andExpect(jsonPath("$", hasSize(2)));
        String base = JsonPath.read(withVariant.andReturn().getResponse().getContentAsString(), "$[0].id");

        tests("[{\"id\":\"%s\",%s]"
                        .formatted(
                                base,
                                test.formatted(
                                                SCORING,
                                                FORMAT,
                                                "{\"categoryId\":\"%s\"}".formatted(categories.get("4-6")))
                                        .strip()
                                        .substring(1)))
                .andExpect(status().isOk())
                .andExpect(jsonPath("$", hasSize(1)));
        assertThat(testIds(categories.get("4-6"))).containsExactly(UUID.fromString(base));
        // 7-8 no longer plays it.
        assertThat(testIds(categories.get("7-8"))).isEmpty();
    }

    @Test
    void aCategoryPlaysAllItsTestsInOneFormat() throws Exception {
        var category = categoryIds().get("4-6");
        var test = """
                {"name":"%s","matchSeconds":60,"pointsLimit":0,"scoring":%s,"format":%s,
                 "plays":[{"categoryId":"%s"%s}]}""";
        tests("[" + test.formatted("Uno", SCORING, FORMAT, category, "") + ","
                        + test.formatted("Dos", SCORING, FORMAT, category, ",\"teamSize\":2") + "]")
                .andExpect(status().isConflict())
                .andExpect(jsonPath("$.code").value("FORMAT_DIFFERS"));
    }

    @Test
    void draftsAreTheirAuthorsAlone() throws Exception {
        var created = call(
                        post("/api/v1/drafts").content("{\"title\":\"Liga 2028\",\"content\":{\"step\":3}}"), "club1")
                .andExpect(status().isCreated())
                .andReturn()
                .getResponse()
                .getContentAsString();
        String id = JsonPath.read(created, "$.id");
        call(put("/api/v1/drafts/" + id).content("{\"title\":\"Liga 2028\",\"content\":{\"step\":4}}"), "club1")
                .andExpect(status().isOk());
        call(get("/api/v1/drafts/" + id), "club1")
                .andExpect(jsonPath("$.content.step").value(4));
        call(get("/api/v1/drafts"), "club1").andExpect(jsonPath("$", hasSize(1)));
        call(get("/api/v1/drafts/" + id), "ayudante1").andExpect(status().isNotFound());
        call(delete("/api/v1/drafts/" + id), "ayudante1").andExpect(status().isNotFound());
        // Preparing a phase is only for the league's club.
        call(
                        post("/api/v1/drafts")
                                .content("{\"eventId\":\"%s\",\"title\":\"F2\",\"content\":{}}".formatted(eventId)),
                        "ayudante1")
                .andExpect(status().isForbidden());
        call(delete("/api/v1/drafts/" + id), "club1").andExpect(status().isNoContent());
    }

    @Test
    void theDraftOfAPhaseIsNotListedWhileItsEventIsDeleted() throws Exception {
        call(
                        post("/api/v1/drafts")
                                .content("{\"eventId\":\"%s\",\"title\":\"F2\",\"content\":{}}".formatted(eventId)),
                        "club1")
                .andExpect(status().isCreated());
        call(get("/api/v1/drafts"), "club1").andExpect(jsonPath("$", hasSize(1)));

        jdbc.sql("update event set deleted_at = now() where id = ?")
                .param(eventId)
                .update();
        call(get("/api/v1/drafts"), "club1").andExpect(jsonPath("$", hasSize(0)));
    }

    @Test
    void theNextPhaseBringsWhatTheClubSays() throws Exception {
        var categories = categoryIds();
        tests("[" + """
                {"name":"Tambo","matchSeconds":60,"pointsLimit":15,"scoring":%s,"plays":[{"categoryId":"%s",
                 "pointsLimit":10}]}""".formatted(SCORING, categories.get("4-6")) + "]").andExpect(status().isOk());
        var helper = accountId("ayudante1");
        call(
                        put("/api/v1/events/%s/staff/%s/permissions".formatted(eventId, helper))
                                .content("{\"permissions\":[\"GROUPS\"],\"thisPhaseOnly\":true}"),
                        "club1")
                .andExpect(status().isOk());
        call(put("/api/v1/events/" + eventId + "/league").content("""
                                        {"name":"Liga Yoseikan 2027","podium":{"firsts":2,"seconds":2,"thirds":3},
                                         "categoryPodiums":[],"plannedPhases":4,
                                         "plan":[{"number":2,"name":"Fase 2 · Suelo"},{"number":3,"name":"Fase 3"}]}"""), "club1").andExpect(status().isOk());

        var phase = call(post("/api/v1/events/" + eventId + "/league/phases").content("""
                                        {"name":"Fase 2","date":"2027-01-24","place":"Dos Hermanas","discipline":"TAMBO",
                                         "mats":3,"matManagers":[null,null,null],"carry":{"staff":true,"categories":true,
                                         "organizations":true,"measures":true,"tests":true}}"""), "club1")
                .andExpect(status().isCreated())
                .andExpect(jsonPath("$.number").value(2))
                .andExpect(jsonPath("$.place").value("Dos Hermanas"))
                .andReturn()
                .getResponse()
                .getContentAsString();
        UUID next = UUID.fromString(JsonPath.read(phase, "$.eventId"));

        assertThat(staffOf(next)).doesNotContain(helper).contains(accountId("ayudante2"));
        assertThat(jdbc.sql("select count(*) from mat where event_id = ? and mat_manager_account_id is null")
                        .param(next)
                        .query(Integer.class)
                        .single())
                .isEqualTo(3);
        // The test and its 4-6 variant came along, and the 4-6 still plays the variant.
        var settings = call(get("/api/v1/events/" + next + "/settings"), "club1")
                .andExpect(jsonPath("$.tests", hasSize(2)))
                .andExpect(jsonPath("$.tests[1].pointsLimit").value(10))
                .andReturn()
                .getResponse()
                .getContentAsString();
        assertThat((List<String>) JsonPath.read(settings, "$.categories[0].testIds"))
                .containsExactly((String) JsonPath.read(settings, "$.tests[1].id"));
        // Phase 2 is no longer planned: it exists.
        call(get("/api/v1/events/" + next + "/league"), "club1")
                .andExpect(jsonPath("$.plan", hasSize(1)))
                .andExpect(jsonPath("$.plan[0].number").value(3));
    }

    // «Tapices y encargados»: each mat's manager from the team that comes, never one on two mats (Raul, 2026-12-13).
    @Test
    void theNextPhaseGivesEachMatTheManagerTheClubPicks() throws Exception {
        var first = accountId("arbitro1");
        var second = accountId("arbitro2");
        var before = events();
        call(
                        post("/api/v1/events/" + eventId + "/league/phases")
                                .content(phase("[\"%s\",\"%s\"]".formatted(first, first))),
                        "club1")
                .andExpect(status().isBadRequest());
        call(
                        post("/api/v1/events/" + eventId + "/league/phases")
                                .content(phase("[\"%s\"]".formatted(accountId("ayudante1")))),
                        "club1")
                .andExpect(status().isBadRequest());
        assertThat(events()).isEqualTo(before);

        var created = call(
                        post("/api/v1/events/" + eventId + "/league/phases")
                                .content(phase("[\"%s\",null,\"%s\"]".formatted(second, first))),
                        "club1")
                .andExpect(status().isCreated())
                .andReturn()
                .getResponse()
                .getContentAsString();
        UUID next = UUID.fromString(JsonPath.read(created, "$.eventId"));
        var managers = new java.util.ArrayList<UUID>();
        jdbc.sql("select mat_manager_account_id from mat where event_id = ? order by number")
                .param(next)
                .query(rs -> {
                    managers.add(rs.getObject(1, UUID.class));
                });
        assertThat(managers).containsExactly(second, null, first, null);
        call(get("/api/v1/events/" + next + "/settings"), "club1")
                .andExpect(jsonPath("$.mats[?(@.number == 1)].matManagerId").value(hasItem(second.toString())))
                .andExpect(jsonPath("$.mats[?(@.number == 2)].matManagerId").value(hasItem(nullValue())));
    }

    private static String phase(String matManagers) {
        return """
                {"name":"Fase 2","date":"2027-01-24","discipline":"TAMBO","mats":4,"matManagers":%s}""".formatted(matManagers);
    }

    @Test
    void closingTheLeagueOnlyMovesItToFinished() throws Exception {
        call(post("/api/v1/events/" + eventId + "/league/close").content("{\"closed\":true}"), "club1")
                .andExpect(status().isOk())
                .andExpect(jsonPath("$.closed").value(true));
        call(get("/api/v1/events"), "club1")
                .andExpect(jsonPath("$[?(@.id == '%s')].leagueClosed".formatted(eventId))
                        .value(true));
        call(post("/api/v1/events/" + eventId + "/league/close").content("{\"closed\":true}"), "ayudante1")
                .andExpect(status().isForbidden());
        call(post("/api/v1/events/" + eventId + "/league/close").content("{\"closed\":false}"), "club1")
                .andExpect(jsonPath("$.closed").value(false));
    }

    private int events() {
        return jdbc.sql("select count(*) from event").query(Integer.class).single();
    }

    private org.springframework.test.web.servlet.ResultActions tests(String list) throws Exception {
        return call(put("/api/v1/events/" + eventId + "/tests").content("{\"tests\":" + list + "}"), "club1");
    }

    private Map<String, UUID> categoryIds() {
        var ids = new java.util.HashMap<String, UUID>();
        jdbc.sql("select name, id from event_category where event_id = ?")
                .param(eventId)
                .query(rs -> {
                    ids.put(rs.getString(1), rs.getObject(2, UUID.class));
                });
        return ids;
    }

    private List<UUID> testIds(UUID categoryId) {
        return jdbc.sql("select modality_id from event_category_modality where category_id = ? order by position")
                .param(categoryId)
                .query(UUID.class)
                .list();
    }

    private List<UUID> staffOf(UUID event) {
        return jdbc.sql("select account_id from event_staff where event_id = ?")
                .param(event)
                .query(UUID.class)
                .list();
    }
}
