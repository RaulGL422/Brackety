package dev.rgal.brackety.event;

/**
 * The advanced options of an event (docs/producto/montar-evento.md). {@code multipleTests}: each category fights its
 * own tests; off, the Tests section is hidden. {@code teamCategories}: there may be team categories; off, nothing
 * about teams shows. {@code wildcards}: a group or a team may be filled in with someone who already has one; off, the
 * helper never sees the option. {@code sharedMats}: each category chooses whether its matches go to the free mats
 * instead of a mat per group; off, every group gets a mat. {@code podium}: the event's medals and ties, never null.
 */
public record EventOptions(
        boolean multipleTests, boolean teamCategories, boolean wildcards, boolean sharedMats, PodiumRules podium) {

    public EventOptions {
        podium = podium == null ? PodiumRules.DEFAULT : podium;
    }

    public EventOptions withMultipleTests() {
        return new EventOptions(true, teamCategories, wildcards, sharedMats, podium);
    }

    public EventOptions withTeamCategories() {
        return new EventOptions(multipleTests, true, wildcards, sharedMats, podium);
    }

    public EventOptions withWildcards(boolean on) {
        return new EventOptions(multipleTests, teamCategories, on, sharedMats, podium);
    }

    public EventOptions withSharedMats() {
        return new EventOptions(multipleTests, teamCategories, wildcards, true, podium);
    }
}
