package dev.rgal.brackety.event;

import static org.assertj.core.api.Assertions.assertThat;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.post;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.put;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.jsonPath;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.status;

import org.junit.jupiter.api.Test;
import org.springframework.test.web.servlet.ResultActions;

// The demo event is today (AuthTestConfig.START, 2027-03-10), so birth dates set the age.
class CategoryDivisionsApiTest extends EventApiTest {

    private static final String WOMEN = "{\"measure\":\"SEX\",\"sex\":\"FEMALE\"}";
    private static final String MEN = "{\"measure\":\"SEX\",\"sex\":\"MALE\"}";
    private static final String UP_TO_50 = "{\"measure\":\"WEIGHT\",\"upTo\":50}";
    private static final String OVER_50 = "{\"measure\":\"WEIGHT\",\"over\":50}";

    @Test
    void divisionsNestSexAndWeightAndOnlyAFullyApartPairMayShareAges() throws Exception {
        categories(category("F -50", WOMEN, UP_TO_50) + "," + category("F +50", WOMEN, OVER_50) + ","
                        + category("M -50", MEN, UP_TO_50))
                .andExpect(status().isOk())
                .andExpect(jsonPath("$[0].divisions[0].sex").value("FEMALE"))
                .andExpect(jsonPath("$[0].divisions[1].upTo").value(50))
                .andExpect(jsonPath("$[1].divisions[1].over").value(50));
        categories(category("F -50", WOMEN, UP_TO_50) + ","
                        + category("F -60", WOMEN, "{\"measure\":\"WEIGHT\",\"upTo\":60}"))
                .andExpect(status().isBadRequest())
                .andExpect(jsonPath("$.code").value("CATEGORY_AGES_OVERLAP"));
        categories(category("Mal", "{\"measure\":\"SEX\"}"))
                .andExpect(status().isBadRequest())
                .andExpect(jsonPath("$.code").value("CATEGORY_DIVISION_EMPTY"));
    }

    @Test
    void dividingByWeightAsksForItAndWhoLacksItCompetesInNoCategoryUntilItIsWrittenDown() throws Exception {
        jdbc.sql("update event set weight_requirement = 'OFF' where id = ?")
                .param(eventId)
                .update();
        categories(category("F -50", WOMEN, UP_TO_50) + "," + category("F +50", WOMEN, OVER_50))
                .andExpect(status().isOk());
        assertThat(jdbc.sql("select weight_requirement from event where id = ?")
                        .param(eventId)
                        .query(String.class)
                        .single())
                .isEqualTo("REQUIRED");

        participant("Ana", "")
                .andExpect(jsonPath("$.categoryName").doesNotExist())
                .andExpect(jsonPath("$.missingMeasure").value("WEIGHT"));
        participant("Eva", ",\"weightKg\":48.5")
                .andExpect(jsonPath("$.categoryName").value("F -50"))
                .andExpect(jsonPath("$.missingMeasure").doesNotExist());
        participant("Mia", ",\"weightKg\":51")
                .andExpect(jsonPath("$.categoryName").value("F +50"));
    }

    private ResultActions participant(String name, String measures) throws Exception {
        return call(post("/api/v1/events/" + eventId + "/participants").content("""
                        {"firstName":"%s","lastName":"Gil","birthDate":"1995-05-20","sex":"FEMALE",
                         "heightCm":165,"guardianConsent":false%s}""".formatted(name, measures)), "club1")
                .andExpect(status().isCreated());
    }

    private ResultActions categories(String list) throws Exception {
        return call(
                put("/api/v1/events/" + eventId + "/categories").content("{\"categories\":[" + list + "]}"), "club1");
    }

    private static String category(String name, String... divisions) {
        return """
                {"name":"%s","minAge":18,"maxAge":40,"format":"INDIVIDUAL","divisions":[%s]}""".formatted(name, String.join(",", divisions));
    }
}
