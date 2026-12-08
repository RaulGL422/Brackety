package dev.rgal.brackety.event;

/**
 * The advanced options of an event (docs/producto/montar-evento.md). {@code multipleTests}: each category fights its
 * own tests; off, the Tests section is hidden. {@code teamCategories}: there may be team categories; off, nothing
 * about teams shows. {@code wildcards}: a group or a team may be filled in with someone who already has one; off, the
 * helper never sees the option.
 */
public record EventOptions(boolean multipleTests, boolean teamCategories, boolean wildcards) {

    public EventOptions withMultipleTests() {
        return new EventOptions(true, teamCategories, wildcards);
    }

    public EventOptions withTeamCategories() {
        return new EventOptions(multipleTests, true, wildcards);
    }
}
