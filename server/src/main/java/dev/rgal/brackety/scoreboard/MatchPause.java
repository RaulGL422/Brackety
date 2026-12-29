package dev.rgal.brackety.scoreboard;

import dev.rgal.brackety.event.Event;
import dev.rgal.brackety.event.EventException;
import dev.rgal.brackety.event.EventRepository;
import dev.rgal.brackety.grouping.Match;
import dev.rgal.brackety.grouping.MatchRepository;
import java.time.Clock;
import java.util.ArrayList;
import java.util.List;
import java.util.UUID;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

/** Stops the clocks of an event that is put on hold: its matches go on later from the time they had left. */
@Service
public class MatchPause {

    private final MatchRepository matches;
    private final EventRepository events;
    private final MatchEventRepository matchEvents;
    private final MatchWriter writer;
    private final Clock clock;

    MatchPause(
            MatchRepository matches,
            EventRepository events,
            MatchEventRepository matchEvents,
            MatchWriter writer,
            Clock clock) {
        this.matchEvents = matchEvents;
        this.matches = matches;
        this.events = events;
        this.writer = writer;
        this.clock = clock;
    }

    /** Locks the matches: call it before locking the event, as every scoreboard write does. Returns those in progress. */
    @Transactional
    public List<UUID> pauseAll(UUID eventId) {
        var event = events.findById(eventId).orElseThrow(EventException::notFound);
        var inProgress = matches.lockInProgress(eventId);
        inProgress.forEach(match -> pause(match, event));
        return inProgress.stream().map(Match::getId).toList();
    }

    private void pause(Match match, Event event) {
        var now = clock.instant();
        var history = new ArrayList<>(matchEvents.findByMatchIdOrderByPosition(match.getId()));
        var state = writer.replay(event, match, history);
        if (state.isRunning(now)) {
            history.add(matchEvents.save(
                    MatchEvent.automaticStop(match.getId(), history.size(), null, now, state.elapsedAt(now))));
            MatchWriter.snapshot(match, writer.replay(event, match, history), now);
        }
    }
}
