package dev.rgal.brackety.ranking.dto;

import java.time.Instant;
import java.util.List;
import java.util.UUID;

/**
 * A finished group and who gets a medal, for the helper at the medal table. {@code awaitsMatManager}: a tie for first or
 * second still waits for the mat manager, so the places may change.
 */
public record Podium(
        UUID groupId,
        int groupNumber,
        String categoryName,
        Integer matNumber,
        Instant finishedAt,
        boolean awaitsMatManager,
        List<Place> places) {

    /** {@code place}: 1, 2 or 3. {@code members}: a team's people, so each gets their medal; empty otherwise. */
    public record Place(int place, String name, Integer teamNumber, List<String> members, String club, boolean tied) {}
}
