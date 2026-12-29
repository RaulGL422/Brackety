package dev.rgal.brackety.admin;

import static org.assertj.core.api.Assertions.assertThat;
import static org.hamcrest.Matchers.hasSize;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.get;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.post;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.put;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.jsonPath;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.status;

import dev.rgal.brackety.event.AllowedWhenBlocked;
import dev.rgal.brackety.event.Event;
import dev.rgal.brackety.notifications.CapturingEmailSender;
import java.time.Duration;
import java.util.List;
import java.util.Set;
import java.util.UUID;
import org.junit.jupiter.api.BeforeEach;
import org.junit.jupiter.api.Test;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.beans.factory.annotation.Qualifier;
import org.springframework.context.ApplicationContext;
import org.springframework.test.util.ReflectionTestUtils;
import org.springframework.test.web.servlet.ResultActions;
import org.springframework.web.bind.annotation.RequestMethod;
import org.springframework.web.servlet.mvc.method.annotation.RequestMappingHandlerMapping;

/** The superadmin blocks, deletes, restores and corrects an event (docs/modulos/superadmin-reportes.md). */
class AdminEventLifecycleTest extends AdminApiTestBase {

    private static final String REASON = """
            {"reason":"Prueba"}""";

    @Autowired
    CapturingEmailSender emails;

    @Autowired
    ApplicationContext context;

    @Autowired
    @Qualifier("requestMappingHandlerMapping")
    RequestMappingHandlerMapping mappings;

    @BeforeEach
    void noEmails() {
        emails.reset();
    }

    @Test
    void aBlockedEventIsOnlyLookedAtUntilItIsUnblocked() throws Exception {
        var match = match(young, 0, 1);
        matManager(match, "START", null, 0);
        var known = knownEvents(match);

        operation("block").andExpect(status().isNoContent());

        call(get("/api/v1/events/" + eventId + "/phase"), "ayudante1")
                .andExpect(status().isOk())
                .andExpect(jsonPath("$.blocked").value(true));
        call(get("/api/v1/events"), "club1").andExpect(jsonPath("$[0].blocked").value(true));
        call(get("/api/v1/matches/" + match), "arbitro1").andExpect(status().isOk());
        // By the match's path, by the event's, and the club too.
        call(post("/api/v1/matches/" + match + "/events").content("""
                {"type":"POINT","side":"RED","reason":null,"knownEvents":%d}""".formatted(known)), "arbitro1")
                .andExpect(status().isConflict())
                .andExpect(jsonPath("$.code").value("EVENT_BLOCKED"));
        call(post("/api/v1/events/" + eventId + "/phase/finish"), "club1")
                .andExpect(status().isConflict())
                .andExpect(jsonPath("$.code").value("EVENT_BLOCKED"));
        assertThat(knownEvents(match)).isEqualTo(known);
        // Exporting changes nothing; and nobody learns from the refusal that the event exists.
        call(post("/api/v1/events/" + eventId + "/exports/preview").content("""
                {"sheet":"participants","columns":["firstName"]}"""), "club1")
                .andExpect(status().isOk());
        // The columns each person picked are theirs, not the event's.
        call(put("/api/v1/events/" + eventId + "/exports/presets/standings").content("""
                {"sheet":"standings","columns":["lastName"]}"""), "club1")
                .andExpect(status().isOk());
        call(post("/api/v1/events/" + eventId + "/phase/finish"), outsider(), PASSWORD)
                .andExpect(status().isNotFound());
        assertThat(emails.sentTo("club1")).hasSize(1);
        assertThat(emails.sentTo("club1").getFirst().subject()).contains("está bloqueado");
        assertThat(emails.sentTo("club1").getFirst().text()).doesNotContain("Prueba\"");

        // Again: nothing new, no second email.
        operation("block").andExpect(status().isNoContent());
        assertThat(emails.sentTo("club1")).hasSize(1);
        assertThat(audit()).containsExactly("EVENT_BLOCKED Prueba");

        // The superadmin still works on it.
        admin(post("/api/v1/admin/matches/" + match + "/reset").content(REASON)).andExpect(status().isNoContent());
        operation("unblock").andExpect(status().isNoContent());
        matManager(match, "START", null, 0);
        assertThat(audit()).containsExactly("EVENT_BLOCKED Prueba", "EVENT_UNBLOCKED Prueba");
    }

    @Test
    void everyWriteOfAnEventSaysWhichOneInItsPath() {
        // Those of no event yet, or that say it another way: a report is allowed, accepting an invitation asks itself.
        var others = Set.of(
                "/api/v1/events/setup",
                "/api/v1/events/disciplines",
                "/api/v1/reports",
                "/api/v1/drafts",
                "/api/v1/drafts/{id}",
                "/api/v1/invitations/view",
                "/api/v1/invitations/accept");
        var writes = Set.of(RequestMethod.POST, RequestMethod.PUT, RequestMethod.PATCH, RequestMethod.DELETE);
        var unknown = mappings.getHandlerMethods().entrySet().stream()
                .filter(e ->
                        e.getKey().getMethodsCondition().getMethods().stream().anyMatch(writes::contains))
                .filter(e -> !e.getValue().hasMethodAnnotation(AllowedWhenBlocked.class))
                .flatMap(e -> e.getKey().getPatternValues().stream())
                .filter(p -> p.startsWith("/api/v1/"))
                .filter(p -> !p.matches("/api/v1/(admin|auth|me|debug)(/.*)?"))
                .filter(p -> !p.contains("{eventId}") && !p.contains("{matchId}"))
                .filter(p -> !others.contains(p))
                .toList();
        assertThat(unknown).isEmpty();
    }

    @Test
    void aDeletedEventIsGoneForItsStaffAndComesBackWhenRestored() throws Exception {
        var groups = rows("select count(*) from fight_group where event_id = ?", eventId);

        operation("delete")
                .andExpect(status().isOk())
                .andExpect(jsonPath("$.deletesOn").exists());

        for (var who : List.of("club1", "ayudante1", "arbitro1")) {
            call(get("/api/v1/events"), who).andExpect(jsonPath("$", hasSize(0)));
            call(get("/api/v1/events/" + eventId + "/phase"), who).andExpect(status().isNotFound());
        }
        call(get("/api/v1/matches/" + match(young, 0, 1)), "arbitro1").andExpect(status().isNotFound());
        call(post("/api/v1/events/" + eventId + "/phase/finish"), "club1").andExpect(status().isNotFound());
        admin(get("/api/v1/admin/events"))
                .andExpect(jsonPath("$.items[0].phaseState").exists())
                .andExpect(jsonPath("$.items[0].deletesOn").exists());
        admin(get("/api/v1/admin/events/" + eventId))
                .andExpect(jsonPath("$.hold.deletesOn").exists());
        admin(get("/api/v1/admin/metrics")).andExpect(jsonPath("$.events.total").value(0));
        operation("delete").andExpect(status().isNotFound());
        operation("block").andExpect(status().isNotFound());
        assertThat(emails.sentTo("club1").getLast().subject()).contains("se va a borrar");
        assertThat(emails.sentTo("club1").getLast().text()).doesNotContain("/events/");

        operation("restore").andExpect(status().isNoContent());

        call(get("/api/v1/events"), "club1").andExpect(jsonPath("$", hasSize(1)));
        assertThat(rows("select count(*) from fight_group where event_id = ?", eventId))
                .isEqualTo(groups);
        operation("restore").andExpect(status().isNotFound());
        assertThat(audit()).containsExactly("EVENT_DELETED Prueba", "EVENT_RESTORED Prueba");
    }

    @Test
    void itGoesForGoodAfterThirtyDaysWithThePeopleOnlyItHad() throws Exception {
        var other = newEvent("club1", "Otro", "TAMBO", 1);
        var person = jdbc.sql("select person_id from participant where id = ?")
                .param(young.getFirst())
                .query(UUID.class)
                .single();
        jdbc.sql("""
                        insert into participant (id, event_id, person_id, created_at) values (gen_random_uuid(), ?, ?, now())""").params(other, person).update();
        var people = jdbc.sql("select distinct person_id from participant where event_id = ?")
                .param(eventId)
                .query(UUID.class)
                .list();
        operation("delete").andExpect(status().isOk());

        clock.advance(Event.DELETION_GRACE.minusSeconds(1));
        purge();
        assertThat(rows("select count(*) from event")).isEqualTo(2);

        clock.advance(Duration.ofSeconds(1));
        purge();
        assertThat(jdbc.sql("select id from event").query(UUID.class).list()).containsExactly(other);
        assertThat(people).hasSize(8);
        assertThat(jdbc.sql("select id from person where id in (:ids)")
                        .param("ids", people)
                        .query(UUID.class)
                        .list())
                .containsExactly(person);
        for (var table : List.of("fight_match", "fight_group", "match_event", "team")) {
            assertThat(rows("select count(*) from " + table)).as(table).isZero();
        }
        assertThat(rows("select count(*) from league")).isOne();
    }

    @Test
    void aDeletedPhaseLeavesItsNumberAndTheRestOfTheLeague() throws Exception {
        var second = phase(2);
        admin(post("/api/v1/admin/events/" + second + "/delete").content(REASON))
                .andExpect(status().isOk());

        call(get("/api/v1/events/" + eventId + "/league"), "club1").andExpect(status().isOk());
        phase(2);
        // Its number is taken now.
        admin(post("/api/v1/admin/events/" + second + "/restore").content(REASON))
                .andExpect(status().isConflict())
                .andExpect(jsonPath("$.code").value("PHASE_TAKEN"));

        clock.advance(Event.DELETION_GRACE);
        purge();
        assertThat(rows("select count(*) from event where id = ?", second)).isZero();
        assertThat(rows("select count(*) from league")).isOne();
    }

    @Test
    void theWholeLeagueGoesToItsNewClubAndTheOldOneCanDeleteTheirAccount() throws Exception {
        var second = phase(2);
        var old = accountId("club1");
        var next = club();
        var clubs = rows("select count(*) from event_organization");

        change("Nombre nuevo", date(), next).andExpect(status().isNoContent());

        assertThat(rows("select count(*) from event where owner_account_id = ?", next))
                .isEqualTo(2);
        assertThat(rows("select count(*) from league where owner_account_id = ?", next))
                .isOne();
        assertThat(rows("select count(*) from organization where owner_account_id = ?", old))
                .isZero();
        assertThat(rows("select count(*) from event_organization")).isEqualTo(clubs);
        for (var id : List.of(eventId, second)) {
            call(get("/api/v1/events/" + id + "/phase"), "club1").andExpect(status().isNotFound());
        }
        call(get("/api/v1/events/" + eventId + "/settings"), "nuevo@example.test", PASSWORD)
                .andExpect(status().isOk())
                .andExpect(jsonPath("$.name").value("Nombre nuevo"));
        assertThat(audit()).hasSize(1);
        assertThat(audit().getFirst())
                .contains("name", "owner " + old + " to " + next)
                .doesNotContain("Nombre nuevo");
        // Nothing of the events holds the account any more.
        jdbc.sql("delete from account where id = ?").param(old).update();
    }

    @Test
    void theDateStaysOnceThereAreGroupsAndOnlyAClubOwns() throws Exception {
        var club = accountId("club1");
        change("Otro", "2027-04-04", club)
                .andExpect(status().isConflict())
                .andExpect(jsonPath("$.code").value("DATE_LOCKED"));
        outsider();
        change("Otro", date(), accountId("ayudante1")).andExpect(status().isBadRequest());
        change("Otro", date(), UUID.randomUUID()).andExpect(status().isBadRequest());
        change(" ", date(), club).andExpect(status().isBadRequest());
        assertThat(rows("select count(*) from event where name = 'Otro'")).isZero();
        assertThat(audit()).isEmpty();
    }

    @Test
    void eachOneNeedsItsReasonAndAnEventThatExists() throws Exception {
        for (var what : List.of("block", "unblock", "delete", "restore")) {
            admin(post("/api/v1/admin/events/" + eventId + "/" + what).content("{\"reason\":\" \"}"))
                    .andExpect(status().isBadRequest());
            admin(post("/api/v1/admin/events/" + UUID.randomUUID() + "/" + what).content(REASON))
                    .andExpect(status().isNotFound());
        }
        assertThat(audit()).isEmpty();
    }

    private ResultActions operation(String what) throws Exception {
        return admin(post("/api/v1/admin/events/" + eventId + "/" + what).content(REASON));
    }

    private ResultActions change(String name, String date, UUID owner) throws Exception {
        return admin(put("/api/v1/admin/events/" + eventId).content("""
                {"name":"%s","date":"%s","ownerAccountId":"%s","reason":"Prueba"}""".formatted(name, date, owner)));
    }

    private String date() {
        return jdbc.sql("select event_date::text from event where id = ?")
                .param(eventId)
                .query(String.class)
                .single();
    }

    private void purge() {
        ReflectionTestUtils.invokeMethod(context.getBean("deletedEventPurge"), "run");
    }

    /** Another phase of the event's league. */
    private UUID phase(int number) {
        var id = newEvent("club1", "Fase " + number, "TAMBO", 1);
        jdbc.sql("""
                        update event set phase_number = ?, league_id = (select league_id from event where id = ?)
                        where id = ?""").params(number, eventId, id).update();
        jdbc.sql("delete from league l where not exists (select 1 from event e where e.league_id = l.id)")
                .update();
        return id;
    }

    private UUID club() {
        auth.register(registration("nuevo@example.test"));
        jdbc.sql("update account set email_verified = true where email = 'nuevo@example.test'")
                .update();
        var id = accountId("nuevo@example.test");
        jdbc.sql("""
                        insert into profile (id, account_id, type, validated, created_at)
                        values (gen_random_uuid(), ?, 'CLUB', true, now())
                        on conflict do nothing""").param(id).update();
        return id;
    }

    private List<String> audit() {
        return jdbc.sql(
                        "select action || ' ' || reason from admin_audit where action like 'EVENT_%' order by at, action")
                .query(String.class)
                .list();
    }
}
