package dev.rgal.brackety.event;

/**
 * The advanced options of an event (docs/producto/montar-evento.md). {@code multipleTests}: each category fights its
 * own tests; off, the Tests section is hidden. {@code teamCategories}: there may be team categories; off, nothing
 * about teams shows. {@code wildcards}: a group or a team may be filled in with someone who already has one; off, the
 * helper never sees the option. {@code sharedMats}: each category chooses whether its matches go to the free mats
 * instead of a mat per group; off, every group gets a mat. {@code podium}: the event's medals and ties, never null. {@code severalSports}: each test may be of its own sport
 * (docs/producto/ajustes-rediseno.md); off, every test is of the event's sport.
 */
public record EventOptions(
        boolean multipleTests,
        boolean teamCategories,
        boolean wildcards,
        boolean sharedMats,
        PodiumRules podium,
        boolean severalSports) {

    public EventOptions {
        podium = podium == null ? PodiumRules.DEFAULT : podium;
    }

    public EventOptions(
            boolean multipleTests, boolean teamCategories, boolean wildcards, boolean sharedMats, PodiumRules podium) {
        this(multipleTests, teamCategories, wildcards, sharedMats, podium, false);
    }

    public EventOptions withMultipleTests() {
        return new EventOptions(true, teamCategories, wildcards, sharedMats, podium, severalSports);
    }

    public EventOptions withTeamCategories() {
        return new EventOptions(multipleTests, true, wildcards, sharedMats, podium, severalSports);
    }

    public EventOptions withWildcards(boolean on) {
        return new EventOptions(multipleTests, teamCategories, on, sharedMats, podium, severalSports);
    }

    public EventOptions withSharedMats() {
        return new EventOptions(multipleTests, teamCategories, wildcards, true, podium, severalSports);
    }

    public EventOptions withSeveralSports() {
        return new EventOptions(multipleTests, teamCategories, wildcards, sharedMats, podium, true);
    }
}
