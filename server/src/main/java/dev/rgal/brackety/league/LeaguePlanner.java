package dev.rgal.brackety.league;

import dev.rgal.brackety.event.EventException;
import dev.rgal.brackety.event.EventRepository;
import dev.rgal.brackety.event.sport.SportCatalog;
import dev.rgal.brackety.league.dto.LeagueDtos.PlannedPhase;
import java.util.HashSet;
import java.util.List;
import org.springframework.stereotype.Component;

/** The league's plan: how many phases it will have and those still to prepare. */
@Component
public class LeaguePlanner {

    private final LeagueRepository leagues;
    private final LeaguePhasePlanRepository plans;
    private final EventRepository events;
    private final SportCatalog sports;

    LeaguePlanner(
            LeagueRepository leagues, LeaguePhasePlanRepository plans, EventRepository events, SportCatalog sports) {
        this.leagues = leagues;
        this.plans = plans;
        this.events = events;
        this.sports = sports;
    }

    /**
     * How many phases the league will have and what is known of those still to prepare (docs/producto/asistente-eventos.md).
     * Never fewer than it already has; a planned phase it already has is dropped.
     */
    public void plan(League league, int plannedPhases, List<PlannedPhase> planned) {
        var last = events.findByLeagueIdOrderByPhaseNumber(league.getId())
                .getLast()
                .getPhaseNumber();
        if (plannedPhases < last) {
            throw EventException.invalid("PHASES_BELOW_PLAYED", "The league already has more phases.");
        }
        var numbers = new HashSet<Integer>();
        for (var p : planned) {
            if (p.number() > plannedPhases || !numbers.add(p.number())) {
                throw EventException.invalid("PLAN_INVALID", "A planned phase is repeated or beyond the league's.");
            }
        }
        league.setPlannedPhases(plannedPhases);
        // The podiums' bulk delete may have left it detached.
        leagues.save(league);
        plans.deleteByLeague(league.getId());
        planned.stream()
                .filter(p -> p.number() > last)
                .forEach(p -> plans.save(new LeaguePhasePlan(
                        league.getId(),
                        p.number(),
                        p.name().strip(),
                        p.date(),
                        p.place() == null || p.place().isBlank()
                                ? null
                                : p.place().strip(),
                        p.discipline() == null
                                ? null
                                : sports.latest(p.discipline()).code(),
                        p.mats())));
    }

    /** The phases still to prepare, by number. */
    public List<PlannedPhase> ahead(League league) {
        return plans.findByLeagueIdOrderByNumber(league.getId()).stream()
                .map(p -> new PlannedPhase(
                        p.getNumber(), p.getName(), p.getEventDate(), p.getPlace(), p.getDiscipline(), p.getMats()))
                .toList();
    }
}
