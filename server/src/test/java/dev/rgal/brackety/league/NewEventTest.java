package dev.rgal.brackety.league;

import static org.assertj.core.api.Assertions.assertThat;
import static org.hamcrest.Matchers.hasItem;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.get;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.post;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.put;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.jsonPath;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.status;

import dev.rgal.brackety.event.EventApiTest;
import dev.rgal.brackety.league.dto.LeagueDtos.NewEventRequest;
import dev.rgal.brackety.setup.EventSetupApiTest;
import java.time.LocalDate;
import org.junit.jupiter.api.Test;

/** A standalone event (docs/producto/grappling.md, G4): a league of one phase with its sport's rules and its mats. */
class NewEventTest extends EventApiTest {

    @Test
    void anAccountCreatesAGrapplingEventAndRunsIt() throws Exception {
        var created = newEvents.create(
                accountId("arbitro1"),
                new NewEventRequest(" Open de grappling ", LocalDate.of(2027, 5, 8), "GRAPPLING", 3));
        assertThat(created.name()).isEqualTo("Open de grappling");
        assertThat(created.number()).isEqualTo(1);
        var event = created.eventId();

        // Its creator is its club, whatever they are in other events.
        call(get("/api/v1/events"), "arbitro1")
                .andExpect(
                        jsonPath("$[?(@.id == '%s')].roles[0]".formatted(event)).value(hasItem("CLUB")))
                .andExpect(jsonPath("$[?(@.id == '%s')].phaseNumber".formatted(event))
                        .value(hasItem(1)))
                .andExpect(jsonPath("$[?(@.id == '%s')].kind".formatted(event)).value(hasItem("COMPETITION")));
        call(get("/api/v1/events"), "club1")
                .andExpect(
                        jsonPath("$[?(@.id == '%s')].kind".formatted(eventId)).value(hasItem("LEAGUE")));
        // A competition is a single event: it has no next phase.
        call(post("/api/v1/events/" + event + "/league/phases").content("""
                        {"name":"Fase 2","date":"2027-06-10","discipline":"GRAPPLING","attendancePoints":0}"""), "arbitro1")
                .andExpect(status().isConflict())
                .andExpect(jsonPath("$.code").value("COMPETITION_HAS_NO_PHASES"));
        call(get("/api/v1/events/" + event + "/settings"), "arbitro1")
                .andExpect(status().isOk())
                .andExpect(jsonPath("$.discipline").value("GRAPPLING"))
                .andExpect(jsonPath("$.attendancePoints").value(0))
                .andExpect(jsonPath("$.scoring.finishes[0]").value("Sumisión"));
        // Nor attendance points, even if sent: they only add up across a league's phases.
        call(put("/api/v1/events/" + event + "/settings").content("""
                        {"name":"Open de grappling","date":"2027-05-08","managersByMat":[null,null,null],
                         "attendancePoints":10}"""), "arbitro1")
                .andExpect(status().isOk())
                .andExpect(jsonPath("$.attendancePoints").value(0));
        assertThat(jdbc.sql("select attendance_points from event where id = ?")
                        .param(event)
                        .query(Integer.class)
                        .single())
                .isZero();
        assertThat(jdbc.sql("select count(*) from mat where event_id = ? and mat_manager_account_id is null")
                        .param(event)
                        .query(Integer.class)
                        .single())
                .isEqualTo(3);
        // Nobody else sees it, nor that it exists.
        call(get("/api/v1/events/" + event + "/settings"), "club1").andExpect(status().isNotFound());
    }

    @Test
    void aSportWithoutAScoreboardIsRefused() throws Exception {
        call(post("/api/v1/events/setup").content("""
                        {"kind":"COMPETITION","name":"Suelo","date":"2027-05-08","discipline":"GROUND","mats":1,
                         "categories":[{"name":"4-6","minAge":4,"maxAge":6}],
                         "tests":[{"name":"Suelo","matchSeconds":60,"pointsLimit":0,"scoring":%s,"plays":[{"category":"4-6"}]}]}""".formatted(EventSetupApiTest.SCORING)), "club1")
                .andExpect(status().isBadRequest());
    }

    @Test
    void theSportsToPickFromSayWhichHaveAScoreboard() throws Exception {
        call(get("/api/v1/events/disciplines"), "club1")
                .andExpect(
                        jsonPath("$[?(@.discipline == 'GRAPPLING')].available").value(hasItem(true)))
                .andExpect(jsonPath("$[?(@.discipline == 'GROUND')].available").value(hasItem(false)));
    }
}
