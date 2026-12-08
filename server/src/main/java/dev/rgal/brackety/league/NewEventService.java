package dev.rgal.brackety.league;

import dev.rgal.brackety.event.Event;
import dev.rgal.brackety.event.EventCategory;
import dev.rgal.brackety.event.EventCategoryRepository;
import dev.rgal.brackety.event.EventKind;
import dev.rgal.brackety.event.EventOptions;
import dev.rgal.brackety.event.EventOptionsService;
import dev.rgal.brackety.event.EventRepository;
import dev.rgal.brackety.event.EventRole;
import dev.rgal.brackety.event.EventStaff;
import dev.rgal.brackety.event.EventStaffRepository;
import dev.rgal.brackety.event.Mat;
import dev.rgal.brackety.event.MatRepository;
import dev.rgal.brackety.event.sport.SportCatalog;
import dev.rgal.brackety.league.dto.LeagueDtos.NewEventRequest;
import dev.rgal.brackety.league.dto.LeagueDtos.PhaseResponse;
import java.time.Clock;
import java.util.Objects;
import java.util.UUID;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

/**
 * A new event (docs/producto/grappling.md, G4): a competition is a league of one phase, so the club panel, standings and
 * downloads work as for any phase; a league starts at its first. Its creator is its club; it starts from its sport's
 * rules, with one category for all ages.
 */
@Service
public class NewEventService {

    /** What a league's phase gives for coming, unless the club says otherwise. */
    static final int LEAGUE_ATTENDANCE_POINTS = 10;

    /** The category everyone fights in until the club makes its own (docs/producto/montar-evento.md). */
    static final String ALL_AGES = "Todas las edades";

    private final LeagueRepository leagues;
    private final EventRepository events;
    private final EventStaffRepository staff;
    private final MatRepository mats;
    private final EventCategoryRepository categories;
    private final EventOptionsService options;
    private final SportCatalog sports;
    private final Clock clock;

    NewEventService(
            LeagueRepository leagues,
            EventRepository events,
            EventStaffRepository staff,
            MatRepository mats,
            EventCategoryRepository categories,
            EventOptionsService options,
            SportCatalog sports,
            Clock clock) {
        this.leagues = leagues;
        this.events = events;
        this.staff = staff;
        this.mats = mats;
        this.categories = categories;
        this.options = options;
        this.sports = sports;
        this.clock = clock;
    }

    @Transactional
    public PhaseResponse create(UUID accountId, NewEventRequest request) {
        var sport = sports.playable(request.discipline());
        var name = request.name().strip();
        var now = clock.instant();
        var kind = Objects.requireNonNullElse(request.kind(), EventKind.COMPETITION);
        var league = new League(accountId, name, now);
        if (kind == EventKind.LEAGUE && Boolean.TRUE.equals(request.globalStandings())) {
            league.update(name, league.getPodium(), true);
        }
        league = leagues.save(league);
        // Attendance points only make sense across the phases of a league.
        var attendance = kind == EventKind.LEAGUE
                ? Objects.requireNonNullElse(request.attendancePoints(), LEAGUE_ATTENDANCE_POINTS)
                : 0;
        var event = new Event(
                accountId,
                league.getId(),
                kind,
                1,
                sport,
                name,
                request.date(),
                attendance,
                sport.rules().modality(),
                now);
        event = events.save(event);
        options.set(
                event.getId(),
                new EventOptions(
                        Boolean.TRUE.equals(request.multipleTests()),
                        Boolean.TRUE.equals(request.teamCategories()),
                        Boolean.TRUE.equals(request.wildcards()),
                        false,
                        null));
        staff.save(new EventStaff(event.getId(), accountId, EventRole.CLUB));
        for (int number = 1; number <= request.mats(); number++) {
            mats.save(new Mat(event.getId(), number, null));
        }
        categories.save(EventCategory.forAllAges(event.getId(), ALL_AGES));
        return new PhaseResponse(event.getId(), 1, name, event.getEventDate(), sport.code(), 0);
    }
}
