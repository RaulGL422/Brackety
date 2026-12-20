package dev.rgal.brackety.event;

import dev.rgal.brackety.event.dto.EventSettingsRequest;
import dev.rgal.brackety.event.dto.EventSettingsResponse;
import dev.rgal.brackety.event.dto.MeasureRules;
import dev.rgal.brackety.event.dto.MeasureRulesRequest;
import dev.rgal.brackety.event.dto.MyEventResponse;
import dev.rgal.brackety.event.dto.WarningReasons;
import dev.rgal.brackety.event.dto.WarningReasonsRequest;
import java.util.Comparator;
import java.util.EnumSet;
import java.util.HashMap;
import java.util.HashSet;
import java.util.List;
import java.util.Objects;
import java.util.Optional;
import java.util.UUID;
import java.util.stream.Collectors;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

@Service
public class EventService {

    private final EventRepository events;
    private final EventStaffRepository staff;
    private final MatRepository mats;
    private final EventCategoryRepository categories;
    private final EventSettingsView settingsView;
    private final EventAccess access;
    private final MatSync matSync;
    private final EventOptionsService options;
    private final LeagueOutline leagueOutline;

    EventService(
            EventRepository events,
            EventStaffRepository staff,
            MatRepository mats,
            EventCategoryRepository categories,
            EventSettingsView settingsView,
            EventAccess access,
            MatSync matSync,
            EventOptionsService options,
            LeagueOutline leagueOutline) {
        this.leagueOutline = leagueOutline;
        this.matSync = matSync;
        this.options = options;
        this.settingsView = settingsView;
        this.events = events;
        this.staff = staff;
        this.mats = mats;
        this.categories = categories;
        this.access = access;
    }

    public Event get(UUID eventId) {
        return events.findById(eventId).orElseThrow(EventException::notFound);
    }

    /** Locks the event row until the transaction ends; see {@link EventRepository#lockById}. */
    public Event lock(UUID eventId) {
        return events.lockById(eventId).orElseThrow(EventException::notFound);
    }

    @Transactional(readOnly = true)
    public List<MyEventResponse> myEvents(UUID accountId) {
        var rolesByEvent = staff.findByAccountId(accountId).stream()
                .collect(Collectors.groupingBy(
                        EventStaff::getEventId,
                        Collectors.mapping(
                                EventStaff::getRole, Collectors.toCollection(() -> EnumSet.noneOf(EventRole.class)))));
        var saved = access.savedPermissionsOf(accountId);
        // Their first mat in each event, by number.
        var matByEvent = new HashMap<UUID, Mat>();
        mats.findByMatManagerAccountIdOrderByNumber(accountId).forEach(m -> matByEvent.putIfAbsent(m.getEventId(), m));
        var savedOptions = options.saved(rolesByEvent.keySet());
        var mine = events.findAllById(rolesByEvent.keySet());
        var outlines = leagueOutline.of(
                mine.stream().map(Event::getLeagueId).distinct().toList());
        return mine.stream()
                .sorted(Comparator.comparing(Event::getEventDate).reversed())
                .map(event -> {
                    var mat = Optional.ofNullable(matByEvent.get(event.getId()));
                    var outline = outlines.get(event.getLeagueId());
                    var club = rolesByEvent.get(event.getId()).contains(EventRole.CLUB);
                    return new MyEventResponse(
                            event.getId(),
                            event.getName(),
                            event.getEventDate(),
                            rolesByEvent.get(event.getId()),
                            EventAccess.permissions(rolesByEvent.get(event.getId()), saved.get(event.getId())),
                            mat.map(Mat::getId).orElse(null),
                            mat.map(Mat::getNumber).orElse(null),
                            event.getLeagueId(),
                            outline.name(),
                            event.getKind(),
                            event.getPhaseNumber(),
                            event.weightRequirement(),
                            event.heightRequirement(),
                            event.phaseState(),
                            !savedOptions.containsKey(event.getId())
                                    || savedOptions.get(event.getId()).wildcards(),
                            event.setup().getPlace(),
                            outline.plannedPhases(),
                            outline.closed(),
                            club
                                    ? outline.ahead().stream()
                                            .map(p -> new MyEventResponse.PlannedPhase(
                                                    p.number(), p.name(), p.date(), p.place(), p.discipline()))
                                            .toList()
                                    : List.of(),
                            !savedOptions.containsKey(event.getId())
                                    || savedOptions.get(event.getId()).podium().givesMedals(),
                            savedOptions.containsKey(event.getId())
                                    && savedOptions.get(event.getId()).podium().order()
                                            == PodiumRules.Order.BY_CATEGORY);
                })
                .toList();
    }

    @Transactional(readOnly = true)
    public EventSettingsResponse settings(UUID eventId, UUID accountId) {
        // Whoever adds participants needs the categories; the staff and their emails are the club's alone.
        access.require(eventId, accountId, EventPermission.PARTICIPANTS);
        if (!access.roles(eventId, accountId).contains(EventRole.CLUB)) {
            return settingsView.of(get(eventId)).withoutStaff();
        }
        return settingsView.of(get(eventId));
    }

    /** Whether the event asks for weight and height; null follows its sport. */
    @Transactional
    public MeasureRules updateMeasures(UUID eventId, UUID accountId, MeasureRulesRequest request) {
        access.require(eventId, accountId, EventRole.CLUB);
        var event = get(eventId);
        event.setMeasureRequirements(request.weight(), request.height());
        return MeasureRules.of(event);
    }

    /** The warning reasons the mat manager picks from; null follows the sport. */
    @Transactional
    public WarningReasons updateWarningReasons(UUID eventId, UUID accountId, WarningReasonsRequest request) {
        access.require(eventId, accountId, EventRole.CLUB);
        var event = get(eventId);
        event.setWarningReasons(request.reasons());
        return WarningReasons.of(event);
    }

    @Transactional
    public EventSettingsResponse updateSettings(UUID eventId, UUID accountId, EventSettingsRequest request) {
        access.require(eventId, accountId, EventRole.CLUB);
        // Locked like a match's first start: no match starts while the rules change.
        var event = lock(eventId);
        var matManagers = request.managersByMat();
        requireEventMatManagers(eventId, matManagers);
        // The date sets every participant's age, and so the category their group was made for.
        if (!request.date().equals(event.getEventDate()) && events.hasGroupsOrTeams(eventId)) {
            throw EventException.conflict("DATE_LOCKED", "The date cannot change once there are groups or teams.");
        }
        var rules = NewRules.of(event.modality(), request);
        requireRulesCanChange(eventId, event.modality(), rules);
        var current = mats.findByEventIdOrderByNumber(eventId);
        requireMatsCanChange(current, matManagers);
        event.update(
                request.name().strip(),
                request.date(),
                // Attendance points only add up across a league's phases: a competition has none.
                event.getKind() == EventKind.COMPETITION
                        ? 0
                        : Objects.requireNonNullElse(request.attendancePoints(), event.getAttendancePoints()),
                rules.individual(),
                rules.team(),
                rules.minRestSeconds(),
                rules.superiorityGap());
        updateMats(eventId, current, matManagers);
        options.update(event, request);
        event.setup().setPlace(request.place());
        return settingsView.of(event);
    }

    /** Each mat's manager, if any, is one of the event's and on no other mat. */
    public void requireEventMatManagers(UUID eventId, List<UUID> managersByMat) {
        var assigned = managersByMat.stream().filter(Objects::nonNull).toList();
        if (!matManagerIds(eventId).containsAll(assigned)) {
            throw EventException.invalid("Only the event's mat managers can be assigned to a mat.");
        }
        if (new HashSet<>(assigned).size() != assigned.size()) {
            throw EventException.invalid("A mat manager can only be on one mat.");
        }
    }

    private void requireRulesCanChange(UUID eventId, Modality modality, NewRules rules) {
        if (rules.changeLength(modality) && events.hasMatchIn(eventId, "IN_PROGRESS")) {
            throw EventException.conflict(
                    "LENGTH_LOCKED", "The match length cannot change while a match is in progress.");
        }
        // A disqualification scores the limit for the rival: started matches keep the one they had.
        if (rules.changeHowAMatchEnds(modality) && events.hasStartedMatches(eventId)) {
            throw EventException.conflict(
                    "POINTS_LIMIT_LOCKED", "The points limit cannot change once a match has started.");
        }
    }

    private void requireMatsCanChange(List<Mat> current, List<UUID> managersByMat) {
        var removed = removed(current, managersByMat);
        if (!removed.isEmpty()
                && events.hasGroupsOnMats(removed.stream().map(Mat::getId).toList())) {
            // Its groups say where they were played: a mat that is done goes out of use instead (Raul, 2026-11-18).
            throw EventException.conflict(
                    "MAT_HAS_GROUPS", "A mat with groups cannot be removed: disable it in the control panel.");
        }
        // Nobody would ever play the matches of a mat left without its mat manager (Raul, 2026-11-13).
        for (int i = 0; i < Math.min(current.size(), managersByMat.size()); i++) {
            var mat = current.get(i);
            if (managersByMat.get(i) == null
                    && mat.getMatManagerAccountId() != null
                    && events.hasMatchesToPlayOn(mat.getId())) {
                throw EventException.conflict(
                        "MAT_HAS_MATCHES", "Mat " + mat.getNumber() + " has matches to play: it needs its manager.");
            }
        }
    }

    // Mat i + 1 gets mat manager i: new mats at the end, the last ones go when the list is shorter.
    private void updateMats(UUID eventId, List<Mat> current, List<UUID> managersByMat) {
        if (!current.stream().map(Mat::getMatManagerAccountId).toList().equals(managersByMat)) {
            matSync.changed(eventId);
        }
        for (int i = 0; i < managersByMat.size(); i++) {
            if (i < current.size()) {
                current.get(i).assignMatManager(managersByMat.get(i));
            } else {
                mats.save(new Mat(eventId, i + 1, managersByMat.get(i)));
            }
        }
        mats.deleteAll(removed(current, managersByMat));
    }

    private static List<Mat> removed(List<Mat> current, List<UUID> managers) {
        return current.size() > managers.size() ? current.subList(managers.size(), current.size()) : List.of();
    }

    /** Puts someone who may run their mat on mat {@code number}, as the settings do (staff QR access). */
    @Transactional
    public void assignMatManager(UUID eventId, int number, UUID matManagerAccountId) {
        var mat = mats.findByEventIdOrderByNumber(eventId).stream()
                .filter(m -> m.getNumber() == number)
                .findFirst()
                .orElseThrow(EventException::notFound);
        mat.assignMatManager(matManagerAccountId);
        matSync.changed(eventId);
    }

    private List<UUID> matManagerIds(UUID eventId) {
        // Whoever may run their mat, not only those invited as mat managers; never the club itself.
        return staff.findByEventId(eventId).stream()
                .map(EventStaff::getAccountId)
                .distinct()
                .filter(id -> !access.roles(eventId, id).contains(EventRole.CLUB))
                .filter(id -> access.has(eventId, id, EventPermission.OWN_MAT))
                .toList();
    }
}
