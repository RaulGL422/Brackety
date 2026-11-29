package dev.rgal.brackety.event;

import static org.assertj.core.api.Assertions.assertThat;

import dev.rgal.brackety.event.ScoringRules.Action;
import dev.rgal.brackety.event.ScoringRules.Repeat;
import jakarta.validation.Validation;
import jakarta.validation.Validator;
import java.util.List;
import org.junit.jupiter.api.Test;
import tools.jackson.databind.json.JsonMapper;

/** What a sport's actions may say about each other, and how they are stored. */
class ScoringRulesTest {

    private static final Validator VALIDATOR =
            Validation.buildDefaultValidatorFactory().getValidator();

    @Test
    void actionsMayShareAValueButNotAName() {
        assertThat(VALIDATOR.validate(rules(new Action(4, "Montada"), new Action(4, "Montada trasera"))))
                .isEmpty();
        assertThat(VALIDATOR.validate(rules(new Action(4, "Montada"), new Action(3, "Montada"))))
                .isNotEmpty();
    }

    @Test
    void anActionOnlyNamesActionsOfTheSameRules() {
        var locked = new Action(3, "Inmovilización", Repeat.UNTIL, List.of("Montada"), List.of());
        var needs = new Action(5, "Juji gatame", Repeat.FREE, List.of(), List.of("Montada"));

        assertThat(VALIDATOR.validate(rules(locked, new Action(4, "Montada")))).isEmpty();
        assertThat(VALIDATOR.validate(rules(locked))).isNotEmpty();
        assertThat(VALIDATOR.validate(rules(needs))).isNotEmpty();
    }

    // Rules stored before actions could be locked read and write the same as then.
    @Test
    void aFreeActionIsStoredAsBefore() {
        var json = JsonMapper.builder().build();
        var stored = json.writeValueAsString(new Action(2, "Derribo"));

        assertThat(stored).isEqualTo("{\"value\":2,\"label\":\"Derribo\"}");
        assertThat(json.readValue(stored, Action.class).repeat()).isEqualTo(Repeat.FREE);
    }

    @Test
    void aPointWithoutAReasonIsTheOnlyActionOfItsValue() {
        var rules = rules(new Action(2, "Inversión"), new Action(4, "Montada"), new Action(4, "Montada trasera"));

        assertThat(rules.action(2, null)).map(Action::label).contains("Inversión");
        assertThat(rules.action(4, null)).isEmpty();
        assertThat(rules.action(4, "Montada trasera")).map(Action::label).contains("Montada trasera");
        assertThat(rules.action(2, "Montada")).isEmpty();
    }

    private static ScoringRules rules(Action... actions) {
        return new ScoringRules(
                List.of(actions), List.of(0), 0, 0, true, false, false, List.of(), List.of(), List.of());
    }
}
