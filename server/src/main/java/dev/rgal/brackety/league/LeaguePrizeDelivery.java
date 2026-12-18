package dev.rgal.brackety.league;

import jakarta.persistence.Entity;
import jakarta.persistence.Id;
import jakarta.persistence.IdClass;
import java.io.Serializable;
import java.time.Instant;
import java.util.UUID;

/**
 * A category's league prizes handed out (docs/producto/premios.md, A). {@code podium}: who had a medal then, to warn
 * when it changes afterwards; the delivery stays.
 */
@Entity
@IdClass(LeaguePrizeDelivery.Key.class)
public class LeaguePrizeDelivery {

    public record Key(UUID leagueId, String categoryName) implements Serializable {

        public Key() {
            this(null, null);
        }
    }

    @Id
    private UUID leagueId;

    @Id
    private String categoryName;

    private Instant deliveredAt;
    private UUID deliveredBy;
    private String podium;

    protected LeaguePrizeDelivery() {}

    public LeaguePrizeDelivery(UUID leagueId, String categoryName, UUID deliveredBy, Instant at, String podium) {
        this.leagueId = leagueId;
        this.categoryName = categoryName;
        this.deliveredBy = deliveredBy;
        this.deliveredAt = at;
        this.podium = podium;
    }

    public String getCategoryName() {
        return categoryName;
    }

    public Instant getDeliveredAt() {
        return deliveredAt;
    }

    public UUID getDeliveredBy() {
        return deliveredBy;
    }

    public String getPodium() {
        return podium;
    }
}
