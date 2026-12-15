package dev.rgal.brackety.event;

import java.time.LocalDate;
import java.util.ArrayList;
import java.util.Collection;
import java.util.HashMap;
import java.util.List;
import java.util.Map;
import java.util.UUID;
import org.springframework.jdbc.core.simple.JdbcClient;
import org.springframework.stereotype.Component;

/**
 * What «Mis eventos» needs of a league to place it (docs/producto/asistente-eventos.md): its name, how many phases it
 * will have, whether the club closed it and the phases still to prepare. One read for every league; by SQL so this
 * package does not depend on league, which depends on it.
 */
@Component
class LeagueOutline {

    /** {@code plannedPhases} null: the club never said (older leagues), so the app asks whether it goes on. */
    record Outline(String name, Integer plannedPhases, boolean closed, List<Planned> ahead) {}

    record Planned(int number, String name, LocalDate date, String place, String discipline) {}

    private final JdbcClient jdbc;

    LeagueOutline(JdbcClient jdbc) {
        this.jdbc = jdbc;
    }

    Map<UUID, Outline> of(Collection<UUID> leagueIds) {
        var outlines = new HashMap<UUID, Outline>();
        if (leagueIds.isEmpty()) {
            return outlines;
        }
        jdbc.sql("""
                        select l.id, l.name, l.planned_phases, l.closed_at is not null,
                               p.number, p.name, p.event_date, p.place, p.discipline
                        from league l left join league_phase_plan p on p.league_id = l.id
                        where l.id in (:ids) order by l.id, p.number""").param("ids", leagueIds).query(rs -> {
            var id = rs.getObject(1, UUID.class);
            var outline = outlines.get(id);
            if (outline == null) {
                outline = new Outline(
                        rs.getString(2), rs.getObject(3, Integer.class), rs.getBoolean(4), new ArrayList<>());
                outlines.put(id, outline);
            }
            var number = rs.getObject(5, Integer.class);
            if (number != null) {
                outline.ahead()
                        .add(new Planned(
                                number,
                                rs.getString(6),
                                rs.getObject(7, LocalDate.class),
                                rs.getString(8),
                                rs.getString(9)));
            }
        });
        return outlines;
    }
}
