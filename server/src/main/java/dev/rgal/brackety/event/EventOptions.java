package dev.rgal.brackety.event;

/**
 * The advanced options of an event (docs/producto/montar-evento.md). {@code multipleTests}: each category fights its
 * own tests; off, the Tests section is hidden. {@code teamCategories}: there may be team categories; off, nothing
 * about teams shows.
 */
public record EventOptions(boolean multipleTests, boolean teamCategories) {

    public EventOptions withMultipleTests() {
        return new EventOptions(true, teamCategories);
    }

    public EventOptions withTeamCategories() {
        return new EventOptions(multipleTests, true);
    }
}
