package dev.rgal.brackety.scoreboard;

import dev.rgal.brackety.event.Event;
import dev.rgal.brackety.grouping.Match;
import java.util.HashMap;
import java.util.List;
import java.util.Map;
import java.util.UUID;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

/**
 * The warnings each side of a match has in force, as the scoreboard counts them (undone ones and those before a
 * cancel left out): for standings that break ties by fewer warnings (Trofeo de Navidad).
 */
@Service
public class MatchWarnings {

    /** Both kinds of warning, of each side. */
    public record Count(int red, int blue) {

        public int of(Side side) {
            return side == Side.RED ? red : blue;
        }
    }

    private final MatchEventRepository events;
    private final MatchWriter writer;

    MatchWarnings(MatchEventRepository events, MatchWriter writer) {
        this.events = events;
        this.writer = writer;
    }

    @Transactional(readOnly = true)
    public Map<UUID, Count> of(Event event, List<Match> matches) {
        var counts = new HashMap<UUID, Count>();
        for (var m : matches) {
            var state = writer.replay(event, m, events.findByMatchIdOrderByPosition(m.getId()));
            counts.put(m.getId(), new Count(total(state.corner(Side.RED)), total(state.corner(Side.BLUE))));
        }
        return counts;
    }

    private static int total(MatchState.Corner corner) {
        return corner.warnings() + corner.oneHandWarnings();
    }
}
