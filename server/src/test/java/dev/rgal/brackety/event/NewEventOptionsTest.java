package dev.rgal.brackety.event;

import static org.assertj.core.api.Assertions.assertThat;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.get;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.post;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.put;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.jsonPath;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.status;

import com.jayway.jsonpath.JsonPath;
import java.util.UUID;
import org.junit.jupiter.api.Test;

/** Creating an event with its kind and advanced options, and its «Todas las edades» (docs/producto/montar-evento.md). */
class NewEventOptionsTest extends EventApiTest {

    @Test
    void aLeagueIsBornWithItsOptionsAndOneCategoryForAllAges() throws Exception {
        var event = create("""
                {"name":"Liga Tambo","date":"2027-01-24","discipline":"TAMBO","mats":2,"kind":"LEAGUE",
                 "multipleTests":true,"globalStandings":true}""");

        call(get("/api/v1/events/" + event + "/settings"), "arbitro1")
                .andExpect(jsonPath("$.attendancePoints").value(10))
                .andExpect(jsonPath("$.multipleTests").value(true))
                .andExpect(jsonPath("$.teamCategories").value(false))
                .andExpect(jsonPath("$.wildcards").value(false))
                .andExpect(jsonPath("$.categories.length()").value(1))
                .andExpect(jsonPath("$.categories[0].name").value("Todas las edades"))
                .andExpect(jsonPath("$.categories[0].minAge").value(0))
                .andExpect(jsonPath("$.categories[0].maxAge").value(120))
                .andExpect(jsonPath("$.categories[0].allAges").value(true));
        call(get("/api/v1/events/" + event + "/league"), "arbitro1")
                .andExpect(jsonPath("$.globalStandings").value(true));
        assertThat(jdbc.sql("select kind from event where id = ?")
                        .param(event)
                        .query(String.class)
                        .single())
                .isEqualTo("LEAGUE");
    }

    @Test
    void theClubsFirstCategoryReplacesTheOneForAllAges() throws Exception {
        var event = create("""
                {"name":"Open","date":"2027-01-24","discipline":"TAMBO","mats":1}""");
        var allAges = UUID.fromString(JsonPath.read(
                call(get("/api/v1/events/" + event + "/settings"), "arbitro1")
                        .andReturn()
                        .getResponse()
                        .getContentAsString(),
                "$.categories[0].id"));

        // The app sends the whole list, «Todas las edades» untouched: it goes, or the ages would overlap.
        call(put("/api/v1/events/" + event + "/categories").content("""
                        {"categories":[
                          {"id":"%s","name":"Todas las edades","minAge":0,"maxAge":120,"format":"INDIVIDUAL"},
                          {"name":"Infantil","minAge":4,"maxAge":7,"format":"INDIVIDUAL"}]}""".formatted(allAges)), "arbitro1")
                .andExpect(status().isOk())
                .andExpect(jsonPath("$.length()").value(1))
                .andExpect(jsonPath("$[0].name").value("Infantil"))
                .andExpect(jsonPath("$[0].allAges").value(false));
    }

    @Test
    void renamedItIsTheClubsOwnAndStays() throws Exception {
        var event = create("""
                {"name":"Open","date":"2027-01-24","discipline":"TAMBO","mats":1}""");
        var allAges = JsonPath.read(
                call(get("/api/v1/events/" + event + "/settings"), "arbitro1")
                        .andReturn()
                        .getResponse()
                        .getContentAsString(),
                "$.categories[0].id");

        call(put("/api/v1/events/" + event + "/categories").content("""
                        {"categories":[{"id":"%s","name":"Adultos","minAge":18,"maxAge":120,"format":"INDIVIDUAL"}]}""".formatted(allAges)), "arbitro1")
                .andExpect(status().isOk());
        // A second new one no longer replaces it: it overlaps, so it is refused.
        call(put("/api/v1/events/" + event + "/categories").content("""
                        {"categories":[
                          {"id":"%s","name":"Adultos","minAge":18,"maxAge":120,"format":"INDIVIDUAL"},
                          {"name":"Veteranos","minAge":35,"maxAge":120,"format":"INDIVIDUAL"}]}""".formatted(allAges)), "arbitro1")
                .andExpect(status().isBadRequest())
                .andExpect(jsonPath("$.code").value("CATEGORY_AGES_OVERLAP"));
    }

    @Test
    void teamCategoriesStayOnWhileOneIsATeamOne() throws Exception {
        var event = create("""
                {"name":"Open","date":"2027-01-24","discipline":"TAMBO","mats":1}""");

        // Making a team category turns the option on by itself.
        call(put("/api/v1/events/" + event + "/categories").content("""
                        {"categories":[{"name":"Equipos","minAge":18,"maxAge":120,"format":"TEAM","teamSize":3}]}"""), "arbitro1")
                .andExpect(status().isOk());
        call(get("/api/v1/events/" + event + "/settings"), "arbitro1")
                .andExpect(jsonPath("$.teamCategories").value(true));
        call(put("/api/v1/events/" + event + "/settings").content("""
                        {"name":"Open","date":"2027-01-24","matReferees":[null],"teamCategories":false}"""), "arbitro1")
                .andExpect(status().isConflict())
                .andExpect(jsonPath("$.code").value("TEAM_CATEGORIES_EXIST"));
    }

    @Test
    void turningTestsOffLeavesNoCategoryWithTests() throws Exception {
        var event = create("""
                {"name":"Trofeo","date":"2027-01-24","discipline":"TAMBO","mats":1,"multipleTests":true}""");
        var test = JsonPath.<String>read(
                call(
                                put("/api/v1/events/" + event + "/tests")
                                        .content("{\"tests\":[" + EventTestsApiTest.DUEL + "]}"),
                                "arbitro1")
                        .andExpect(status().isOk())
                        .andReturn()
                        .getResponse()
                        .getContentAsString(),
                "$[0].id");
        call(put("/api/v1/events/" + event + "/categories").content("""
                        {"categories":[{"name":"Infantil","minAge":4,"maxAge":7,"format":"INDIVIDUAL",
                         "testIds":["%s"]}]}""".formatted(test)), "arbitro1")
                .andExpect(status().isOk());

        call(put("/api/v1/events/" + event + "/settings").content("""
                        {"name":"Trofeo","date":"2027-01-24","matReferees":[null],"multipleTests":false}"""), "arbitro1")
                .andExpect(status().isOk())
                .andExpect(jsonPath("$.multipleTests").value(false))
                .andExpect(jsonPath("$.categories[0].testIds.length()").value(0));
        assertThat(jdbc.sql("select count(*) from event_category_modality")
                        .query(Integer.class)
                        .single())
                .isZero();
    }

    // An older event, or one loaded from a package, has no options saved: on, what it already uses.
    @Test
    void anEventWithoutItsOptionsSetHasOnWhatItUses() throws Exception {
        call(get("/api/v1/events/" + eventId + "/settings"), "club1")
                .andExpect(jsonPath("$.teamCategories").value(true))
                .andExpect(jsonPath("$.multipleTests").value(false));
    }

    @Test
    void wildcardsAreOffInANewEventAndTheClubTurnsThemOn() throws Exception {
        var event = create("""
                {"name":"Open","date":"2027-01-24","discipline":"TAMBO","mats":1}""");
        call(get("/api/v1/events"), "arbitro1")
                .andExpect(jsonPath("$[?(@.id == '%s')].wildcards".formatted(event))
                        .value(false));

        call(put("/api/v1/events/" + event + "/settings").content("""
                        {"name":"Open","date":"2027-01-24","matReferees":[null],"wildcards":true}"""), "arbitro1")
                .andExpect(status().isOk())
                .andExpect(jsonPath("$.wildcards").value(true))
                .andExpect(jsonPath("$.multipleTests").value(false));
        call(get("/api/v1/events"), "arbitro1")
                .andExpect(jsonPath("$[?(@.id == '%s')].wildcards".formatted(event))
                        .value(true));
    }

    // Older events always had wildcards: without options saved they keep them.
    @Test
    void anEventWithoutItsOptionsSetKeepsItsWildcards() throws Exception {
        call(get("/api/v1/events/" + eventId + "/settings"), "club1")
                .andExpect(jsonPath("$.wildcards").value(true));
    }

    @Test
    void thePhaseSaysWhetherTheServerHasAPrivacyContact() throws Exception {
        var event = create("""
                {"name":"Open","date":"2027-01-24","discipline":"TAMBO","mats":1}""");

        call(get("/api/v1/events/" + event + "/phase"), "arbitro1")
                .andExpect(jsonPath("$.state").value("NOT_STARTED"))
                .andExpect(jsonPath("$.privacyContact").value(true));
    }

    private UUID create(String json) throws Exception {
        var body = call(post("/api/v1/events").content(json), "arbitro1")
                .andExpect(status().isCreated())
                .andReturn()
                .getResponse()
                .getContentAsString();
        return UUID.fromString(JsonPath.read(body, "$.eventId"));
    }
}
