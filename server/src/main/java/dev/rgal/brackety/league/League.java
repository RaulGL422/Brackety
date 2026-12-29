package dev.rgal.brackety.league;

import jakarta.persistence.Entity;
import jakarta.persistence.GeneratedValue;
import jakarta.persistence.GenerationType;
import jakarta.persistence.Id;
import java.time.Instant;
import java.util.UUID;

/**
 * A league by phases: each phase is an event of the league ({@code event.league_id}). The podium says how many
 * firsts, seconds and thirds each category has on the final standings, unless a category has its own.
 */
@Entity
public class League {

    public static final Podium DEFAULT_PODIUM = new Podium(2, 2, 3);

    @Id
    @GeneratedValue(strategy = GenerationType.UUID)
    private UUID id;

    private UUID ownerAccountId;
    private String name;
    private int podiumFirsts;
    private int podiumSeconds;
    private int podiumThirds;

    /** Also every category together (F2-4); off, the standings are only per category. */
    private boolean globalStandings;

    private Instant createdAt;

    /** How many phases it will have; null: the club has not said (older leagues), so the app asks. */
    private Integer plannedPhases;

    /** Points for attending each phase; a phase may have other (docs/producto/premios.md, A). */
    private int attendancePoints;

    /** The club closed it: it goes to «Finalizados». Results can still be corrected. */
    private Instant closedAt;

    protected League() {}

    public League(UUID ownerAccountId, String name, Instant now) {
        this.ownerAccountId = ownerAccountId;
        this.name = name;
        this.createdAt = now;
        setPodium(DEFAULT_PODIUM);
    }

    public UUID getId() {
        return id;
    }

    public UUID getOwnerAccountId() {
        return ownerAccountId;
    }

    /** Its phases change with it (EventLifecycle). */
    public void rename(String newName) {
        name = newName;
    }

    public void changeOwner(UUID newOwner) {
        ownerAccountId = newOwner;
    }

    public String getName() {
        return name;
    }

    public Podium getPodium() {
        return new Podium(podiumFirsts, podiumSeconds, podiumThirds);
    }

    public boolean hasGlobalStandings() {
        return globalStandings;
    }

    public void update(String name, Podium podium, boolean globalStandings) {
        this.name = name;
        this.globalStandings = globalStandings;
        setPodium(podium);
    }

    private void setPodium(Podium podium) {
        this.podiumFirsts = podium.firsts();
        this.podiumSeconds = podium.seconds();
        this.podiumThirds = podium.thirds();
    }

    public Integer getPlannedPhases() {
        return plannedPhases;
    }

    public void setPlannedPhases(Integer plannedPhases) {
        this.plannedPhases = plannedPhases;
    }

    public int getAttendancePoints() {
        return attendancePoints;
    }

    public void setAttendancePoints(int attendancePoints) {
        this.attendancePoints = attendancePoints;
    }

    public Instant getClosedAt() {
        return closedAt;
    }

    public void setClosedAt(Instant closedAt) {
        this.closedAt = closedAt;
    }
}
