package dev.rgal.brackety.ranking.dto;

import java.time.Instant;
import java.util.List;

/**
 * A category's prizes on the league's final standings (docs/producto/premios.md, A). {@code ready}: its matches in
 * the last phase are over. {@code deliveredBy}: a short name. {@code deliveredPodium}: who had a medal when handed
 * out, only when that changed since ("medal name" each).
 */
public record LeaguePrize(
        String categoryName,
        boolean ready,
        List<Place> places,
        Instant deliveredAt,
        String deliveredBy,
        List<String> deliveredPodium) {

    public record Place(
            int medal, int position, String firstName, String lastName, String organizationName, int total) {}
}
