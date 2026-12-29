package dev.rgal.brackety.grouping;

import dev.rgal.brackety.event.StartedRules;
import jakarta.persistence.Entity;
import jakarta.persistence.EnumType;
import jakarta.persistence.Enumerated;
import jakarta.persistence.GeneratedValue;
import jakarta.persistence.GenerationType;
import jakarta.persistence.Id;
import jakarta.persistence.Table;
import java.time.Duration;
import java.time.Instant;
import java.util.UUID;
import org.hibernate.annotations.JdbcTypeCode;
import org.hibernate.type.SqlTypes;

@Entity
@Table(name = "fight_match")
public class Match {

    public enum Status {
        PENDING,
        IN_PROGRESS,
        FINISHED
    }

    @Id
    @GeneratedValue(strategy = GenerationType.UUID)
    private UUID id;

    private UUID eventId;
    private UUID groupId;
    private UUID matId;
    private int orderIndex;
    private UUID redParticipantId;
    private UUID blueParticipantId;
    private UUID redTeamId;
    private UUID blueTeamId;

    @Enumerated(EnumType.STRING)
    private Status status;

    private int redScore;
    private int blueScore;
    private Instant startedAt;
    private Instant finishedAt;
    private long elapsedMs;
    private Instant runningSince;
    private String disqualifiedSide;

    /** RED or BLUE once decided; null while it goes on, on a draw or while a tie waits for the extra time. */
    private String winnerSide;

    /** How it ended (the scoreboard's EndReason, by name); null while it goes on. */
    private String endReason;
    /** Why an offline action clashed; while set, the match takes no actions until the club reviews it. */
    private String reviewReason;
    /** Set when the club or the superadmin lets it start without the least rest. */
    private UUID restWaivedBy;

    private Instant restWaivedAt;
    /** A team match sent to a mat by hand: it no longer goes back to the pool. */
    private boolean pinned;

    /** Its test (Trofeo de Navidad); null: the event's own rules. */
    private UUID modalityId;

    /** What it was started by; null until then. */
    @JdbcTypeCode(SqlTypes.JSON)
    private StartedRules rules;

    /** Fought to break a tie in its group's standings: it counts for nothing else there. */
    private boolean tiebreak;

    protected Match() {}

    /** {@code red} and {@code blue} are participants, or teams when {@code teams}. */
    Match(UUID eventId, UUID groupId, UUID matId, int orderIndex, UUID red, UUID blue, boolean teams, UUID modalityId) {
        this.modalityId = modalityId;
        this.eventId = eventId;
        this.groupId = groupId;
        this.matId = matId;
        this.orderIndex = orderIndex;
        if (teams) {
            this.redTeamId = red;
            this.blueTeamId = blue;
        } else {
            this.redParticipantId = red;
            this.blueParticipantId = blue;
        }
        this.status = Status.PENDING;
    }

    /** A match between two tied competitors of the group, after its last one. */
    public static Match tiebreak(
            FightGroup group, int orderIndex, UUID red, UUID blue, boolean teams, UUID modalityId) {
        var match = new Match(
                group.getEventId(), group.getId(), group.getMatId(), orderIndex, red, blue, teams, modalityId);
        match.tiebreak = true;
        return match;
    }

    public boolean isTiebreak() {
        return tiebreak;
    }

    public UUID getId() {
        return id;
    }

    public UUID getEventId() {
        return eventId;
    }

    public UUID getGroupId() {
        return groupId;
    }

    public UUID getModalityId() {
        return modalityId;
    }

    /** Null for a team match waiting in the pool (MatchPool): it takes the mat whose mat manager starts it. */
    public UUID getMatId() {
        return matId;
    }

    public void takeMat(UUID matId) {
        this.matId = matId;
    }

    /**
     * A pending match of a group without mat (of teams) goes back to the pool; any other keeps its mat, as does one
     * sent to a mat by hand.
     */
    public void backToPoolIf(FightGroup group) {
        if (group.getMatId() == null && status == Status.PENDING && !pinned) {
            matId = null;
        }
    }

    public int getOrderIndex() {
        return orderIndex;
    }

    /** A pending individual match goes to another mat (the club's control panel). */
    void moveTo(UUID matId) {
        this.matId = matId;
        this.pinned = true;
    }

    /** A pending team match sent to a mat by hand goes back to the pool (its mat is out of use). */
    void backToPool() {
        this.matId = null;
        this.pinned = false;
    }

    void order(int orderIndex) {
        this.orderIndex = orderIndex;
    }

    public boolean isRestWaived() {
        return restWaivedAt != null;
    }

    void waiveRest(UUID by, Instant at) {
        this.restWaivedBy = by;
        this.restWaivedAt = at;
    }

    /** The red participant's or team's id. */
    public UUID getRedId() {
        return redTeamId != null ? redTeamId : redParticipantId;
    }

    public UUID getBlueId() {
        return blueTeamId != null ? blueTeamId : blueParticipantId;
    }

    public boolean isTeamMatch() {
        return redTeamId != null;
    }

    public Status getStatus() {
        return status;
    }

    public int getRedScore() {
        return redScore;
    }

    public int getBlueScore() {
        return blueScore;
    }

    public Instant getStartedAt() {
        return startedAt;
    }

    public Instant getFinishedAt() {
        return finishedAt;
    }

    /** Clock time run so far (without the stretch since {@code runningSince}, if running). */
    public long getElapsedMs() {
        return elapsedMs;
    }

    /** "RED", "BLUE" or null. */
    public String getWinnerSide() {
        return winnerSide;
    }

    public String getEndReason() {
        return endReason;
    }

    public String getDisqualifiedSide() {
        return disqualifiedSide;
    }

    public StartedRules getRules() {
        return rules;
    }

    /** On its first start: later changes to its test or the event no longer reach it. */
    public void startWith(StartedRules rules) {
        this.rules = rules;
    }

    /** Copies the scoreboard's state after each event, so mats and rankings need not replay them. */
    public void updateFromScoreboard(
            int redScore,
            int blueScore,
            Duration elapsed,
            Instant runningSince,
            String disqualifiedSide,
            String winnerSide,
            String endReason,
            boolean started,
            boolean finished,
            Instant now) {
        this.winnerSide = winnerSide;
        this.endReason = endReason;
        this.redScore = redScore;
        this.blueScore = blueScore;
        this.elapsedMs = elapsed.toMillis();
        this.runningSince = runningSince;
        this.disqualifiedSide = disqualifiedSide;
        // A cancelled match is pending again; a reopened one is in progress until it finishes again.
        status = finished ? Status.FINISHED : started ? Status.IN_PROGRESS : Status.PENDING;
        if (!started) {
            rules = null;
            startedAt = null;
        } else if (startedAt == null) {
            startedAt = now;
        }
        finishedAt = finished ? (finishedAt == null ? now : finishedAt) : null;
    }

    /** Back to pending, as if never started: the superadmin restarts it (its actions go with it). */
    public void reset() {
        updateFromScoreboard(0, 0, Duration.ZERO, null, null, null, null, false, false, null);
        reviewReason = null;
    }

    public String getReviewReason() {
        return reviewReason;
    }

    public boolean isInReview() {
        return reviewReason != null;
    }

    public void putInReview(String reason) {
        reviewReason = reason;
    }

    public void endReview() {
        reviewReason = null;
    }

    Duration clockLeft(Instant now, Duration length) {
        var elapsed = Duration.ofMillis(elapsedMs);
        if (runningSince != null) {
            elapsed = elapsed.plus(Duration.between(runningSince, now));
        }
        var left = length.minus(elapsed);
        return left.isNegative() ? Duration.ZERO : left;
    }
}
