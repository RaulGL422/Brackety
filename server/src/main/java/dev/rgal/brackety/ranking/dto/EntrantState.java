package dev.rgal.brackety.ranking.dto;

/**
 * Where a grouped participant stands, for their club's page. {@code position}: in their group, so far or final, 0
 * while it waits. {@code disqualified}: in one of their matches at least.
 */
public record EntrantState(State state, int position, boolean disqualified) {

    public enum State {
        WAITING,
        PLAYING,
        FINISHED
    }
}
