package dev.rgal.brackety.ranking;

import dev.rgal.brackety.event.EventAccess;
import dev.rgal.brackety.event.EventPermission;
import dev.rgal.brackety.event.EventService;
import dev.rgal.brackety.grouping.CompetitorDirectory;
import dev.rgal.brackety.grouping.MatchRepository;
import dev.rgal.brackety.ranking.dto.EntrantState;
import dev.rgal.brackety.ranking.dto.EntrantState.State;
import dev.rgal.brackety.scoreboard.Side;
import java.util.HashMap;
import java.util.HashSet;
import java.util.Map;
import java.util.UUID;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

/** Where each participant in a group stands, or their team does: their club's page. */
@Service
class EntrantStatesService {

    private final EventAccess access;
    private final EventService events;
    private final GroupStandingsService standings;
    private final MatchRepository matches;
    private final CompetitorDirectory directory;

    EntrantStatesService(
            EventAccess access,
            EventService events,
            GroupStandingsService standings,
            MatchRepository matches,
            CompetitorDirectory directory) {
        this.access = access;
        this.events = events;
        this.standings = standings;
        this.matches = matches;
        this.directory = directory;
    }

    @Transactional(readOnly = true)
    Map<UUID, EntrantState> entrants(UUID eventId, UUID accountId) {
        access.require(eventId, accountId, EventPermission.PARTICIPANTS);
        var competitors = directory.of(eventId);
        var disqualified = new HashSet<UUID>();
        for (var m : matches.findByEventId(eventId)) {
            if (m.getDisqualifiedSide() != null) {
                disqualified.add(Side.valueOf(m.getDisqualifiedSide()) == Side.RED ? m.getRedId() : m.getBlueId());
            }
        }
        var result = new HashMap<UUID, EntrantState>();
        for (var group : standings.all(events.get(eventId))) {
            var state = group.over() ? State.FINISHED : group.started() ? State.PLAYING : State.WAITING;
            for (var row : group.standings().rows()) {
                var entrant = new EntrantState(
                        state, state == State.WAITING ? 0 : row.position(), disqualified.contains(row.competitorId()));
                competitors.participants(row.competitorId()).forEach(id -> result.put(id, entrant));
            }
        }
        return result;
    }
}
