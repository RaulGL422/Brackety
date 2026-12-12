package dev.rgal.brackety.event;

import java.time.LocalDate;
import java.util.List;
import java.util.UUID;
import org.springframework.jdbc.core.simple.JdbcClient;
import org.springframework.stereotype.Component;

/**
 * What «Mis eventos» needs of a league to place it (docs/producto/asistente-eventos.md): how many phases it will have,
 * whether the club closed it and the phases still to prepare. By SQL so this package does not depend on league, which
 * depends on it.
 */
@Component
class LeagueOutline {

    /** {@code plannedPhases} null: the club never said (older leagues), so the app asks whether it goes on. */
    record Outline(Integer plannedPhases, boolean closed, List<Planned> ahead) {}

    record Planned(int number, String name, LocalDate date, String place, String discipline) {}

    private final JdbcClient jdbc;

    LeagueOutline(JdbcClient jdbc) {
        this.jdbc = jdbc;
    }

    Outline of(UUID leagueId) {
        var ahead = jdbc.sql("""
                        select number, name, event_date, place, discipline from league_phase_plan
                        where league_id = ? order by number""")
                .param(leagueId)
                .query((rs, row) -> new Planned(
                        rs.getInt(1),
                        rs.getString(2),
                        rs.getObject(3, LocalDate.class),
                        rs.getString(4),
                        rs.getString(5)))
                .list();
        return jdbc.sql("select planned_phases, closed_at is not null from league where id = ?")
                .param(leagueId)
                .query((rs, row) -> new Outline(rs.getObject(1, Integer.class), rs.getBoolean(2), ahead))
                .single();
    }
}
