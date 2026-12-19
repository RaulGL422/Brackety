package dev.rgal.brackety.participant;

import static org.assertj.core.api.Assertions.assertThat;
import static org.hamcrest.Matchers.hasSize;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.delete;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.get;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.post;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.put;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.jsonPath;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.status;

import com.jayway.jsonpath.JsonPath;
import dev.rgal.brackety.event.EventApiTest;
import java.util.UUID;
import org.junit.jupiter.api.Test;

// The demo event is today (AuthTestConfig.START, 2027-03-10), so birth dates below set the age.
class ParticipantControllerTest extends EventApiTest {

    private static final String ADULT = participant("Ana", "Ruiz Gil", "1990-05-20", 165, false);

    @Test
    void clubRegistersAParticipantInTheCategoryOfTheirAge() throws Exception {
        call(post(participants()).content(participant("Leo", "Gómez", "2020-01-15", 112, true)), "club1")
                .andExpect(status().isCreated())
                .andExpect(jsonPath("$.age").value(7))
                .andExpect(jsonPath("$.categoryName").value("7-8"));
        call(post(participants()).content(ADULT), "club1")
                .andExpect(jsonPath("$.categoryName").value("26+"));

        call(get(participants()), "club1")
                .andExpect(status().isOk())
                .andExpect(jsonPath("$", hasSize(2)))
                .andExpect(jsonPath("$[0].firstName").value("Ana"));
    }

    @Test
    void sexIsRequiredAndTheMeasuresOfTheDayStayWithTheEntryAndThePerson() throws Exception {
        call(post(participants()).content(ADULT.replace("\"sex\":\"FEMALE\",", "")), "club1")
                .andExpect(status().isBadRequest());
        var body = call(
                        post(participants())
                                .content(ADULT.replace("\"heightCm\":165", "\"heightCm\":165,\"weightKg\":58.5")),
                        "club1")
                .andExpect(status().isCreated())
                .andExpect(jsonPath("$.sex").value("FEMALE"))
                .andExpect(jsonPath("$.weightKg").value(58.5))
                .andReturn()
                .getResponse()
                .getContentAsString();
        // The person keeps the latest height and weight measured.
        assertThat(jdbc.sql("select height_cm || ' ' || weight_kg from person where id = ?")
                        .param(UUID.fromString(JsonPath.read(body, "$.personId")))
                        .query(String.class)
                        .single())
                .isEqualTo("165 58.5");
        call(
                        post(participants())
                                .content(ADULT.replace("\"heightCm\":165", "\"heightCm\":165,\"weightKg\":58.55")),
                        "club1")
                .andExpect(status().isBadRequest());
    }

    @Test
    void aMinorNeedsTheGuardianConsent() throws Exception {
        call(post(participants()).content(participant("Leo", "Gómez", "2015-01-15", 140, false)), "club1")
                .andExpect(status().isBadRequest());
        call(post(participants()).content(participant("Leo", "Gómez", "2015-01-15", null, true)), "club1")
                .andExpect(status().isCreated())
                .andExpect(jsonPath("$.heightCm").doesNotExist());
    }

    @Test
    void clubEditsAndDeletes() throws Exception {
        var id = create();

        call(put(participants() + "/" + id).content(participant("Ana", "Ruiz", "1990-05-20", 170, false)), "club1")
                .andExpect(status().isOk())
                .andExpect(jsonPath("$.lastName").value("Ruiz"))
                .andExpect(jsonPath("$.heightCm").value(170));
        var people =
                jdbc.sql("select count(*) from person").query(Integer.class).single();
        call(delete(participants() + "/" + id), "club1").andExpect(status().isNoContent());
        call(get(participants()), "club1").andExpect(jsonPath("$", hasSize(0)));
        // Their only entry: the student goes too.
        assertThat(jdbc.sql("select count(*) from person").query(Integer.class).single())
                .isEqualTo(people - 1);
    }

    @Test
    void onlyTheClubReadsAndWrites() throws Exception {
        var id = create();

        // Birth dates and guardian consent: the helper's grouping screens read only their category's list.
        call(get(participants()), "ayudante1").andExpect(status().isForbidden());
        call(post(participants()).content(ADULT), "ayudante1").andExpect(status().isForbidden());
        call(delete(participants() + "/" + id), "ayudante1").andExpect(status().isForbidden());
        call(get(participants()), "arbitro1").andExpect(status().isForbidden());
        call(get(participants()), outsider(), PASSWORD).andExpect(status().isNotFound());
    }

    @Test
    void theClubMarksPaidWithWhoAndWhenAndNoOneElseCan() throws Exception {
        var id = create();
        call(get(participants()), "club1")
                .andExpect(jsonPath("$[0].paid").value(false))
                .andExpect(jsonPath("$[0].paidBy").doesNotExist());

        call(put(participants() + "/" + id + "/paid").content("{\"paid\":true}"), "club1")
                .andExpect(status().isOk())
                .andExpect(jsonPath("$.paid").value(true))
                .andExpect(jsonPath("$.paidBy").isNotEmpty())
                .andExpect(jsonPath("$.paidAt").isNotEmpty());
        assertThat(jdbc.sql("select paid and paid_changed_by is not null and paid_changed_at is not null"
                                + " from participant where id = ?")
                        .param(UUID.fromString(id))
                        .query(Boolean.class)
                        .single())
                .isTrue();
        // What the club sees in the list, and back to not paid.
        call(get(participants()), "club1").andExpect(jsonPath("$[0].paid").value(true));
        call(put(participants() + "/" + id + "/paid").content("{\"paid\":false}"), "club1")
                .andExpect(jsonPath("$.paid").value(false))
                .andExpect(jsonPath("$.paidBy").isNotEmpty());

        call(put(participants() + "/" + id + "/paid").content("{\"paid\":true}"), "ayudante1")
                .andExpect(status().isForbidden());
        call(put(participants() + "/" + id + "/paid").content("{\"paid\":true}"), outsider(), PASSWORD)
                .andExpect(status().isNotFound());
        call(get(participants()), "club1").andExpect(jsonPath("$[0].paid").value(false));
    }

    private String create() throws Exception {
        var body = call(post(participants()).content(ADULT), "club1")
                .andReturn()
                .getResponse()
                .getContentAsString();
        return JsonPath.read(body, "$.id");
    }

    private String participants() {
        return "/api/v1/events/" + eventId + "/participants";
    }

    private static String participant(String first, String last, String birthDate, Integer height, boolean consent) {
        return """
                {"firstName":"%s","lastName":"%s","birthDate":"%s","sex":"FEMALE","heightCm":%s,"guardianConsent":%s}""".formatted(first, last, birthDate, height, consent);
    }
}
