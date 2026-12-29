package dev.rgal.brackety.grouping;

import static org.assertj.core.api.Assertions.assertThat;
import static org.hamcrest.Matchers.contains;
import static org.hamcrest.Matchers.hasSize;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.delete;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.get;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.post;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.jsonPath;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.status;

import dev.rgal.brackety.event.EventApiTest;
import dev.rgal.brackety.eventpackage.EventPackageService;
import dev.rgal.brackety.participant.Participant;
import dev.rgal.brackety.participant.ParticipantRepository;
import java.time.LocalDate;
import java.util.ArrayList;
import java.util.Arrays;
import java.util.List;
import java.util.UUID;
import java.util.stream.Collectors;
import org.junit.jupiter.api.BeforeEach;
import org.junit.jupiter.api.Test;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.test.web.servlet.ResultActions;
import tools.jackson.databind.json.JsonMapper;

/** The groups made wait in a list until they are sent to a mat (TR-2, Trofeo de Navidad 2026-12-20). */
class WaitingGroupsTest extends EventApiTest {

    @Autowired
    ParticipantRepository participants;

    @Autowired
    EventPackageService packages;

    @Autowired
    JsonMapper mapper;

    List<UUID> people;

    @BeforeEach
    void registerParticipants() {
        people = new ArrayList<>();
        for (int i = 0; i < 12; i++) {
            var participant = new Participant(eventId, clock.instant());
            participant.update("Alumno" + (char) ('A' + i), "Prueba", LocalDate.of(2020, 3, 1), 120, true);
            people.add(participants.save(participant).getId());
        }
    }

    @Test
    void aGroupHeldHasNoMatNorMatchesAndItsPeopleAreTaken() throws Exception {
        hold(0, 1, 2, 3)
                .andExpect(status().isCreated())
                .andExpect(jsonPath("$.groupNumbers", contains(1)))
                .andExpect(jsonPath("$.matNumber").doesNotExist());

        assertThat(count("fight_match")).isZero();
        for (var mat : List.of(1, 2)) {
            call(get("/api/v1/mats/" + matId(mat) + "/board"), "arbitro" + mat)
                    .andExpect(jsonPath("$.matches", hasSize(0)))
                    .andExpect(jsonPath("$.groups", hasSize(0)));
        }
        call(get(event() + "/mat-groups"), "club1").andExpect(jsonPath("$[0].groups", hasSize(0)));
        call(get(event() + "/categories/" + category() + "/participants"), "ayudante1")
                .andExpect(jsonPath("$[0].groupNumber").value(1))
                .andExpect(jsonPath("$[0].groupWaiting").value(true))
                .andExpect(jsonPath("$[0].matNumber").doesNotExist())
                .andExpect(jsonPath("$[4].groupWaiting").value(false));
        hold(3, 4, 5, 6).andExpect(status().isConflict());

        waiting()
                .andExpect(jsonPath("$", hasSize(1)))
                .andExpect(jsonPath("$[0].number").value(1))
                .andExpect(jsonPath("$[0].categoryName").value("7-8"))
                .andExpect(jsonPath("$[0].sharesMats").value(false))
                .andExpect(jsonPath("$[0].members[*].name", hasSize(4)))
                .andExpect(jsonPath("$[0].members[0].name").value("AlumnoA Prueba"))
                .andExpect(jsonPath("$[0].members[3].ghost").value(false));
        call(get(event() + "/phase"), "club1")
                .andExpect(jsonPath("$.waitingGroups").value(1));
    }

    @Test
    void oneGroupIsSentToTheMatChosenWithTheMatchesItWouldHaveHadAtOnce() throws Exception {
        hold(0, 1, 2, 3);
        hold(4, 5, 6, 7);

        send(matId(3), 1)
                .andExpect(status().isOk())
                .andExpect(jsonPath("$", hasSize(1)))
                .andExpect(jsonPath("$[0].number").value(1))
                .andExpect(jsonPath("$[0].matNumber").value(3));

        call(get("/api/v1/mats/" + matId(3) + "/board"), "arbitro3")
                .andExpect(jsonPath("$.matches[*].red.participantId", contains(ids(0, 2, 0, 1, 0, 1))))
                .andExpect(jsonPath("$.matches[*].blue.participantId", contains(ids(1, 3, 2, 3, 3, 2))));
        waiting().andExpect(jsonPath("$[*].number", contains(2)));
        call(get(event() + "/categories/" + category() + "/participants"), "ayudante1")
                .andExpect(jsonPath("$[0].groupWaiting").value(false))
                .andExpect(jsonPath("$[0].matNumber").value(3));
    }

    @Test
    void allAtOnceEachGoesToTheMatFreeFirstCountingTheOnesJustSent() throws Exception {
        hold(0, 1, 2, 3);
        hold(4, 5, 6, 7);
        hold(8, 9, 10, 11);

        send(null, 3, 1, 2)
                .andExpect(status().isOk())
                .andExpect(jsonPath("$[*].number", contains(1, 2, 3)))
                .andExpect(jsonPath("$[*].matNumber", contains(1, 2, 3)));

        waiting().andExpect(jsonPath("$", hasSize(0)));
        assertThat(count("fight_match")).isEqualTo(18);
        call(get(event() + "/phase"), "club1")
                .andExpect(jsonPath("$.waitingGroups").value(0))
                .andExpect(jsonPath("$.pendingMatches").value(18));
    }

    @Test
    void allAtOnceMayGoToOneMat() throws Exception {
        hold(0, 1, 2, 3);
        hold(4, 5, 6, 7);

        send(matId(2), 1, 2).andExpect(jsonPath("$[*].matNumber", contains(2, 2)));

        call(get("/api/v1/mats/" + matId(2) + "/board"), "arbitro2").andExpect(jsonPath("$.matches", hasSize(12)));
    }

    @Test
    void ifOneIsAlreadySentOrTheMatTakesNoGroupsNoneGoes() throws Exception {
        hold(0, 1, 2, 3);
        hold(4, 5, 6, 7);
        send(null, 1).andExpect(status().isOk());

        send(null, 1, 2)
                .andExpect(status().isConflict())
                .andExpect(jsonPath("$.code").value("GROUP_ALREADY_SENT"));
        jdbc.sql("update mat set mat_manager_account_id = null, disabled_at = now() where number = 5")
                .update();
        send(matId(5), 2)
                .andExpect(status().isConflict())
                .andExpect(jsonPath("$.code").value("MAT_DISABLED"));
        call(
                        post(event() + "/waiting-groups/send")
                                .content("{\"groupIds\":[\"%s\"]}".formatted(UUID.randomUUID())),
                        "ayudante1")
                .andExpect(status().isNotFound());

        waiting().andExpect(jsonPath("$[*].number", contains(2)));
        assertThat(count("fight_match")).isEqualTo(6);
    }

    @Test
    void aWaitingGroupCanBeUndoneAndItsPeopleAreFreeAgain() throws Exception {
        hold(0, 1, 2, 3);

        call(delete(event() + "/groups/" + groupId(1)), "ayudante1").andExpect(status().isNoContent());

        waiting().andExpect(jsonPath("$", hasSize(0)));
        hold(0, 1, 2, 3).andExpect(status().isCreated());
    }

    @Test
    void aWildcardKeepsItsPlaceUntilTheGroupIsSent() throws Exception {
        hold(0, 1, 2, 3);
        call(post(event() + "/groups").content("""
                        {"categoryId":"%s","hold":true,"groups":[{"participantIds":[%s],"ghostIds":["%s"]}]}""".formatted(category(), quoted(4, 5, 6), people.get(0))), "ayudante1")
                .andExpect(status().isCreated());

        waiting().andExpect(jsonPath("$[1].members[3].ghost").value(true));
        send(matId(1), 2).andExpect(status().isOk());

        call(get("/api/v1/mats/" + matId(1) + "/board"), "arbitro1")
                .andExpect(jsonPath("$.groups[0].members[3].ghost").value(true))
                .andExpect(jsonPath("$.matches", hasSize(6)));
    }

    @Test
    void aCategoryOnTheFreeMatsIsSentToThemWhateverMatIsChosen() throws Exception {
        jdbc.sql("update event_category set mat_mode = 'SHARED' where id = ?")
                .param(category())
                .update();
        hold(0, 1, 2, 3);
        waiting().andExpect(jsonPath("$[0].sharesMats").value(true));
        call(get("/api/v1/mats/" + matId(1) + "/board"), "arbitro1").andExpect(jsonPath("$.matches", hasSize(0)));

        send(matId(2), 1)
                .andExpect(status().isOk())
                .andExpect(jsonPath("$[0].matNumber").doesNotExist());

        call(get("/api/v1/mats/" + matId(1) + "/board"), "arbitro1")
                .andExpect(jsonPath("$.matches[0].pool").value(true));
    }

    @Test
    void aGroupNotSentIsNeverOverSoItGivesNoPodium() throws Exception {
        hold(0, 1, 2, 3);

        call(get(event() + "/groups/" + groupId(1) + "/standings"), "club1")
                .andExpect(status().isOk())
                .andExpect(jsonPath("$.complete").value(false));
        call(get(event() + "/podiums"), "club1")
                .andExpect(status().isOk())
                .andExpect(jsonPath("$..groupNumber", hasSize(0)));
    }

    @Test
    void aMatManagerNeitherSeesNorSendsThem() throws Exception {
        hold(0, 1, 2, 3);
        call(get(event() + "/waiting-groups"), "arbitro1").andExpect(status().isForbidden());
        call(
                        post(event() + "/waiting-groups/send").content("{\"groupIds\":[\"%s\"]}".formatted(groupId(1))),
                        "arbitro1")
                .andExpect(status().isForbidden());
        assertThat(count("fight_match")).isZero();
    }

    @Test
    void theHallPackageKeepsThemWaiting() throws Exception {
        hold(0, 1, 2, 3);
        hold(4, 5, 6, 7);
        send(null, 1);
        var exported = packages.export(eventId, accountId("club1"));
        jdbc.sql("truncate account cascade").update();

        packages.load(mapper.writeValueAsBytes(exported));

        assertThat(jdbc.sql("select number from fight_group where waiting")
                        .query(Integer.class)
                        .list())
                .containsExactly(2);
        assertThat(count("fight_match")).isEqualTo(6);
    }

    private ResultActions hold(int... positions) throws Exception {
        return call(post(event() + "/groups").content("""
                        {"categoryId":"%s","hold":true,"groups":[{"participantIds":[%s]}]}""".formatted(category(), quoted(positions))), "ayudante1");
    }

    private ResultActions send(UUID mat, int... numbers) throws Exception {
        var groups =
                Arrays.stream(numbers).mapToObj(n -> "\"" + groupId(n) + "\"").collect(Collectors.joining(","));
        return call(
                post(event() + "/waiting-groups/send")
                        .content("{\"groupIds\":[%s],\"matId\":%s}"
                                .formatted(groups, mat == null ? "null" : "\"" + mat + "\"")),
                "ayudante1");
    }

    private ResultActions waiting() throws Exception {
        return call(get(event() + "/waiting-groups"), "ayudante1").andExpect(status().isOk());
    }

    private String quoted(int... positions) {
        return Arrays.stream(positions)
                .mapToObj(i -> "\"" + people.get(i) + "\"")
                .collect(Collectors.joining(","));
    }

    private String[] ids(int... positions) {
        return Arrays.stream(positions).mapToObj(i -> people.get(i).toString()).toArray(String[]::new);
    }

    private String event() {
        return "/api/v1/events/" + eventId;
    }

    private UUID category() {
        return jdbc.sql("select id from event_category where name = '7-8'")
                .query(UUID.class)
                .single();
    }

    private UUID matId(int number) {
        return jdbc.sql("select id from mat where number = ?")
                .param(number)
                .query(UUID.class)
                .single();
    }

    private UUID groupId(int number) {
        return jdbc.sql("select id from fight_group where number = ?")
                .param(number)
                .query(UUID.class)
                .single();
    }
}
