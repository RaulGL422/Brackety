package dev.rgal.brackety.event.sport;

import static org.assertj.core.api.Assertions.assertThat;
import static org.assertj.core.api.Assertions.assertThatThrownBy;
import static org.hamcrest.Matchers.hasSize;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.get;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.post;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.jsonPath;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.status;

import dev.rgal.brackety.event.EventApiTest;
import dev.rgal.brackety.event.EventCategoryRepository;
import dev.rgal.brackety.event.EventException;
import dev.rgal.brackety.event.EventOptionsService;
import dev.rgal.brackety.event.EventRepository;
import dev.rgal.brackety.event.EventTestService;
import dev.rgal.brackety.event.MeasureRequirement;
import dev.rgal.brackety.event.Modality.FormatRules;
import dev.rgal.brackety.event.PodiumRules;
import dev.rgal.brackety.event.TestSports;
import dev.rgal.brackety.event.dto.TestsRequest;
import java.util.List;
import org.junit.jupiter.api.Test;
import org.springframework.beans.factory.annotation.Autowired;

/**
 * Sports are data (docs/producto/plantillas-deporte.md, step 1): the seeded templates give exactly the rules the code
 * had, and the list to choose from comes from them.
 */
class SportTemplatesTest extends EventApiTest {

    private static final String PASSWORD = "correct-horse-battery";

    @Autowired
    SportCatalog sports;

    @Autowired
    EventRepository events;

    @Autowired
    EventTestService eventTests;

    @Autowired
    EventCategoryRepository categoryRepository;

    @Autowired
    EventOptionsService options;

    @Test
    void tamboStartsWithTheRulesItAlwaysHad() {
        var tambo = sports.latest("TAMBO").rules();

        assertThat(tambo.scoring()).isEqualTo(TestSports.TAMBO);
        assertThat(tambo.warningReasons()).isEqualTo(TestSports.TAMBO_WARNINGS);
        assertThat(tambo.weight()).isEqualTo(MeasureRequirement.OPTIONAL);
        assertThat(tambo.height()).isEqualTo(MeasureRequirement.OPTIONAL);
        var modality = tambo.modality();
        assertThat(modality.individual()).isEqualTo(new FormatRules(60, 15));
        assertThat(modality.team()).isEqualTo(new FormatRules(180, 0));
        assertThat(modality.getMinRestSeconds()).isEqualTo(30);
        assertThat(modality.getChangeoverSeconds()).isEqualTo(30);
    }

    @Test
    void grapplingStartsWithTheRulesItAlwaysHadAndOneActionPerThingSeen() {
        var grappling = sports.latest("GRAPPLING").rules();

        assertThat(grappling.scoring())
                .usingRecursiveComparison()
                .ignoringFields("actions")
                .isEqualTo(TestSports.GRAPPLING);
        assertThat(grappling.scoring().actions().stream()
                        .map(a -> a.value() + " " + a.label())
                        .toList())
                .containsExactly(
                        "1 Salida",
                        "1 Ataque",
                        "2 Derribo",
                        "2 Inversión",
                        "2 Derribo rápido",
                        "3 Montada lateral",
                        "3 Derribo de amplitud",
                        "4 Montada",
                        "4 Espalda");
        assertThat(grappling.warningReasons()).isEqualTo(TestSports.GRAPPLING_WARNINGS);
        assertThat(grappling.weight()).isEqualTo(MeasureRequirement.OPTIONAL);
        assertThat(grappling.height()).isEqualTo(MeasureRequirement.OFF);
        var modality = grappling.modality();
        assertThat(modality.individual()).isEqualTo(new FormatRules(300, 0));
        assertThat(modality.team()).isEqualTo(new FormatRules(300, 0));
        assertThat(modality.getMinRestSeconds()).isEqualTo(30);
        assertThat(modality.getChangeoverSeconds()).isEqualTo(30);
    }

    @Test
    void theListComesFromTheTemplatesInOrderWithTheirNames() throws Exception {
        assertThat(sports.latest().stream().map(SportVersion::code))
                .containsExactly("TAMBO", "GRAPPLING", "GROUND", "THROWS", "TECHNICAL_EXPRESSION", "OTHER");

        call(get("/api/v1/events/disciplines"), "club1")
                .andExpect(jsonPath("$", hasSize(5)))
                .andExpect(jsonPath("$[0].discipline").value("TAMBO"))
                .andExpect(jsonPath("$[0].available").value(true))
                .andExpect(jsonPath("$[2].names.es").value("Suelo"))
                .andExpect(jsonPath("$[2].names.en").value("Ground"))
                .andExpect(jsonPath("$[2].available").value(false));
    }

    @Test
    void aClubCreatesItsOwnSportAndOnlyItSeesIt() throws Exception {
        call(post("/api/v1/events/disciplines").content("{\"name\": \"Curling\"}"), "club1")
                .andExpect(status().isCreated())
                .andExpect(jsonPath("$.names.es").value("Curling"))
                .andExpect(jsonPath("$.available").value(true));

        call(get("/api/v1/events/disciplines").param("q", "curl"), "club1")
                .andExpect(jsonPath("$", hasSize(1)))
                .andExpect(jsonPath("$[0].names.es").value("Curling"));
        var other = outsider();
        call(get("/api/v1/events/disciplines").param("q", "curl"), other, PASSWORD)
                .andExpect(jsonPath("$", hasSize(0)));
        call(post("/api/v1/events/disciplines").content("{\"name\": \" curling \"}"), "club1")
                .andExpect(status().isConflict())
                .andExpect(jsonPath("$.code").value("SPORT_NAME_TAKEN"));

        var code = sports.visibleTo(accountId("club1"), "curling").getFirst().code();
        assertThat(sports.playable(code, accountId("club1")).rules().scoring().actions())
                .isNotEmpty();
        assertThatThrownBy(() -> sports.playable(code, accountId(other))).isInstanceOf(EventException.class);
    }

    @Test
    void aTestHasItsOwnSportOnlyWhenTheEventHasSeveral() {
        var club = accountId("club1");
        var scoring = sports.latest("GRAPPLING").rules().scoring();
        var request = new TestsRequest(List.of(new TestsRequest.Test(
                null, "Suelo", 300, 0, scoring, null, null, null, null, "GRAPPLING", null, null)));

        assertThatThrownBy(() -> eventTests.update(eventId, club, request)).isInstanceOf(EventException.class);

        options.set(eventId, options.of(events.findById(eventId).orElseThrow()).withSeveralSports());
        var saved = eventTests.update(eventId, club, request);
        assertThat(saved.getLast().sportCode()).isEqualTo("GRAPPLING");
    }

    @Test
    void aTestBreaksItsTiesItsOwnWayUnlessTheCategoryHasItsOwn() {
        var club = accountId("club1");
        var scoring = sports.latest("TAMBO").rules().scoring();
        var share = new PodiumRules(1, 1, 2, PodiumRules.Tie.SHARE, List.of(), null);
        var saved = eventTests.update(
                eventId,
                club,
                new TestsRequest(List.of(new TestsRequest.Test(
                        null, "Combate", 60, 15, scoring, null, null, null, null, null, share, null))));
        var event = events.findById(eventId).orElseThrow();
        var category = categoryRepository.findByEventIdOrderByMinAge(eventId).getFirst();

        assertThat(options.podium(event, category, saved.getLast().id()).tie()).isEqualTo(PodiumRules.Tie.SHARE);
        assertThat(options.podium(event, category, null).tie()).isEqualTo(PodiumRules.DEFAULT.tie());
    }

    @Test
    void anUnknownSportOrOneWithoutScoreboardIsNotPlayed() {
        assertThatThrownBy(() -> sports.playable("CURLING", accountId("club1"))).isInstanceOf(EventException.class);
        assertThatThrownBy(() -> sports.playable("GROUND", accountId("club1"))).isInstanceOf(EventException.class);
    }

    @Test
    void anEventKeepsTheVersionOfItsSport() {
        var event = events.findById(eventId).orElseThrow();

        assertThat(event.getSport().code()).isEqualTo("TAMBO");
        assertThat(event.getSport().getVersion()).isEqualTo(1);
    }
}
