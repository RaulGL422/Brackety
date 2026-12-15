package dev.rgal.brackety.scoreboard;

import dev.rgal.brackety.event.ScoringRules.Action;
import java.time.Duration;
import java.time.Instant;
import java.util.EnumMap;
import java.util.HashSet;
import java.util.List;
import java.util.Map;
import java.util.Optional;
import java.util.Set;
import java.util.UUID;

/**
 * State of a match rebuilt from its events in order: clock, points, warnings and how it ended, by the rules of its
 * sport ({@link MatchRules}). Undone events are skipped, so an undo never loses the trail.
 */
final class MatchState {

    /** What a disqualification gives the rival when there is no points limit, at least. */
    static final int DISQUALIFICATION_POINTS = 15;

    /**
     * Points include those given for the rival's warnings. When the sport says so, a disqualification is scored as 0
     * for the disqualified fighter and the points limit for the rival, or, with no limit, the rival's points but at
     * least {@value #DISQUALIFICATION_POINTS}.
     */
    record Corner(int points, int warnings, int oneHandWarnings) {}

    private final MatchRules rules;
    private final Map<Side, CornerTally> tallies = new EnumMap<>(Side.class);
    private final Set<UUID> autoPointWarnings = new HashSet<>();
    private final MatchClock clock;
    private Side disqualified;
    private boolean disqualifiedByWarnings;
    private Side submittedBy;
    private Side extraTimeWinner;
    private Side matManagerWinner;
    private boolean started;
    private boolean finished;
    private MatchEntry lastUndoable;
    // How many points have been scored, to know who scored last.
    private int scored;
    // How many had been scored at the last position reset: the actions locked until one are free from there.
    private int resetOrder;

    private MatchState(MatchRules rules) {
        this.rules = rules;
        this.clock = new MatchClock(rules.length());
        for (var side : Side.values()) {
            tallies.put(side, new CornerTally());
        }
    }

    static MatchState replay(MatchRules rules, List<MatchEntry> entries) {
        var match = new MatchState(rules);
        var undone = new HashSet<UUID>();
        entries.stream().filter(e -> e.type() == MatchEventType.UNDO).forEach(e -> undone.add(e.target()));
        entries.stream()
                .filter(e -> e.type() != MatchEventType.UNDO && !undone.contains(e.id()))
                .forEach(match::apply);
        return match;
    }

    private void apply(MatchEntry e) {
        switch (e.type()) {
            case START -> {
                started = true;
                clock.start(e.at());
            }
            case STOP -> clock.stop(e.at());
            case CLOCK_ADJUST -> clock.adjust(e.at(), e.deltaMs());
            case POINT -> tallies.get(e.side()).score(e.value(), ++scored, label(e));
            case POINT_REMOVED -> tallies.get(e.side()).takeBack(e.value(), e.reason());
            case POSITION_RESET -> resetOrder = scored;
            case WARNING -> warn(e);
            case ONE_HAND_WARNING -> {
                if (++tallies.get(e.side()).oneHandWarnings % 2 == 0) {
                    givePointsToRival(e, 1);
                }
            }
            case DISQUALIFICATION -> {
                disqualified = e.side();
                disqualifiedByWarnings = false;
            }
            case SUBMISSION -> submittedBy = e.side();
            case EXTRA_TIME -> extraTimeWinner = e.side();
            case MAT_MANAGER_DECISION -> matManagerWinner = e.side();
            case FINISH -> finished = true;
            case CANCEL -> cancel();
            case REOPEN -> finished = false;
            case UNDO -> throw new IllegalArgumentException("UNDO entries are never applied");
        }
        if (e.type().undoable()) {
            lastUndoable = e;
        }
    }

    private String label(MatchEntry e) {
        return rules.scoring().action(e.value(), e.reason()).map(Action::label).orElse(null);
    }

    // Tambo: every second warning gives the rival a point (Raul, 2026-11-13); grappling: every one, and the 4th
    // disqualifies.
    private void warn(MatchEntry e) {
        var warnings = ++tallies.get(e.side()).warnings;
        var points = rules.scoring().warningPoints(warnings);
        if (points > 0) {
            givePointsToRival(e, points);
        }
        if (warnings == rules.scoring().warningsToDisqualify()) {
            disqualified = e.side();
            disqualifiedByWarnings = true;
        }
    }

    private void givePointsToRival(MatchEntry warning, int points) {
        tallies.get(warning.side().opponent()).points += points;
        autoPointWarnings.add(warning.id());
    }

    // As if it had never started: nothing before it can be undone either.
    private void cancel() {
        tallies.values().forEach(CornerTally::clear);
        autoPointWarnings.clear();
        clock.reset();
        disqualified = null;
        disqualifiedByWarnings = false;
        submittedBy = null;
        extraTimeWinner = null;
        matManagerWinner = null;
        started = false;
        scored = 0;
        resetOrder = 0;
        lastUndoable = null;
    }

    boolean cannotAdjust(Instant now, long deltaMs) {
        return clock.cannotAdjust(now, deltaMs);
    }

    Duration elapsedAt(Instant now) {
        return clock.elapsedAt(now);
    }

    Duration remainingAt(Instant now) {
        return clock.remainingAt(now);
    }

    boolean isRunning(Instant now) {
        return clock.isRunning(now);
    }

    Optional<EndReason> endReason(Instant now) {
        if (disqualified != null) {
            return Optional.of(disqualifiedByWarnings ? EndReason.WARNINGS : EndReason.DISQUALIFICATION);
        }
        if (submittedBy != null) {
            return Optional.of(EndReason.SUBMISSION);
        }
        if (extraTimeWinner != null) {
            return Optional.of(EndReason.EXTRA_TIME);
        }
        if (matManagerWinner != null) {
            return Optional.of(EndReason.MAT_MANAGER);
        }
        if (rules.hasLimit() && tallies.values().stream().anyMatch(t -> t.points >= rules.pointsLimit())) {
            return Optional.of(EndReason.POINTS);
        }
        var gap = rules.scoring().superiorityGap();
        if (gap > 0 && Math.abs(tallied(Side.RED) - tallied(Side.BLUE)) >= gap) {
            return Optional.of(EndReason.SUPERIORITY);
        }
        return clock.ranOut(now) ? Optional.of(EndReason.TIME) : Optional.empty();
    }

    /**
     * Who won, once the match is over; empty while it goes on, on a draw (tambo) or while a tie waits for the extra
     * time (grappling, art. 31).
     */
    Optional<Side> winner(Instant now) {
        return endReason(now).flatMap(end -> switch (end) {
            case DISQUALIFICATION, WARNINGS -> Optional.of(disqualified.opponent());
            case SUBMISSION -> Optional.of(submittedBy);
            case EXTRA_TIME -> Optional.of(extraTimeWinner);
            case MAT_MANAGER -> Optional.of(matManagerWinner);
            case POINTS, SUPERIORITY, TIME -> onPoints();
        });
    }

    // More points; on a tie, the sport's tiebreakers (CornerTally).
    private Optional<Side> onPoints() {
        var lead = CornerTally.compare(
                tallies.get(Side.RED), tallies.get(Side.BLUE), rules.scoring().tiebreaks());
        return lead == 0 ? Optional.empty() : Optional.of(lead > 0 ? Side.RED : Side.BLUE);
    }

    /** The time ended on a tie that no tiebreaker settles: only the extra time decides (grappling, art. 32). */
    boolean needsExtraTime(Instant now) {
        return rules.scoring().hasExtraTime() && tiedAtTime(now);
    }

    /** The time ended on a tie that no tiebreaker settles: the mat manager names the winner (Trofeo de Navidad). */
    boolean needsMatManagerDecision(Instant now) {
        return rules.scoring().hasMatManagerDecision() && tiedAtTime(now);
    }

    private boolean tiedAtTime(Instant now) {
        return endReason(now).filter(r -> r == EndReason.TIME).isPresent()
                && winner(now).isEmpty();
    }

    /** Why {@code side} cannot score {@code action} now, by its repeat and what it requires; empty if it can. */
    Optional<CornerTally.Lock> lockOf(Side side, Action action) {
        return tallies.get(side).lockOf(action, resetOrder);
    }

    Corner corner(Side side) {
        var t = tallies.get(side);
        return new Corner(points(side), t.warnings, t.oneHandWarnings);
    }

    // The points the fighter had stay in the tally, so undoing the disqualification gives them back.
    private int points(Side side) {
        if (disqualified != null && rules.scoring().disqualificationScores()) {
            if (disqualified == side) {
                return 0;
            }
            return rules.hasLimit() ? rules.pointsLimit() : Math.max(tallied(side), DISQUALIFICATION_POINTS);
        }
        return tallied(side);
    }

    /** The points a fighter scored and got for the rival's warnings, whatever a disqualification shows. */
    int tallied(Side side) {
        return tallies.get(side).points;
    }

    /** A disqualification, a submission, the extra time or the mat manager decided it: no points move it any more. */
    boolean isDecided() {
        return disqualified != null || submittedBy != null || extraTimeWinner != null || matManagerWinner != null;
    }

    MatchRules rules() {
        return rules;
    }

    Side disqualified() {
        return disqualified;
    }

    boolean isStarted() {
        return started;
    }

    boolean isFinished() {
        return finished;
    }

    Optional<MatchEntry> lastUndoable() {
        return Optional.ofNullable(lastUndoable);
    }

    /** True for a warning (of either kind) that gave the rival a point. */
    boolean gaveAutoPoint(UUID warningId) {
        return autoPointWarnings.contains(warningId);
    }

    /** Why {@code type} cannot happen now, or empty if it can ({@link MatchRefusals}). */
    Optional<String> refuse(MatchEventType type, Instant now) {
        return refuse(type, null, 0, 1, null, now);
    }

    Optional<String> refuse(MatchEventType type, Side side, long deltaMs, Instant now) {
        return refuse(type, side, deltaMs, 1, null, now);
    }

    /** {@code reason}: for points, which action (its label). */
    Optional<String> refuse(MatchEventType type, Side side, long deltaMs, int value, String reason, Instant now) {
        return MatchRefusals.of(this, type, side, deltaMs, value, reason, now);
    }
}
