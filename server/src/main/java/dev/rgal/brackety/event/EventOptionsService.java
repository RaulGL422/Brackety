package dev.rgal.brackety.event;

import dev.rgal.brackety.event.EventCategory.Format;
import dev.rgal.brackety.event.dto.EventSettingsRequest;
import java.util.Collection;
import java.util.HashSet;
import java.util.List;
import java.util.Map;
import java.util.Objects;
import java.util.UUID;
import java.util.stream.Collectors;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

/**
 * An event's advanced options (docs/producto/montar-evento.md). Until set, an event has on what it already uses: its
 * tests, its team categories. Turning one off must leave nothing hidden behind: no team category, and no category
 * with groups made for its tests; the rest lose their tests. Wildcards were always there: an event without a row
 * keeps them on, a new one is born with them off.
 */
@Service
public class EventOptionsService {

    private final EventOptionsRepository rows;
    private final EventCategoryRepository categories;

    EventOptionsService(EventOptionsRepository rows, EventCategoryRepository categories) {
        this.rows = rows;
        this.categories = categories;
    }

    public EventOptions of(Event event) {
        return rows.findById(event.getId())
                .map(EventOptionsRow::options)
                .orElseGet(() -> unset(event, categories.findByEventIdOrderByMinAge(event.getId())));
    }

    /** With the event's categories already read. */
    public EventOptions of(Event event, List<EventCategory> eventCategories) {
        return rows.findById(event.getId())
                .map(EventOptionsRow::options)
                .orElseGet(() -> unset(event, eventCategories));
    }

    private static EventOptions unset(Event event, List<EventCategory> eventCategories) {
        var teams = eventCategories.stream().anyMatch(c -> c.getFormat() == Format.TEAM);
        // Team groups always went to the free mats: such an event keeps choosing per category.
        return new EventOptions(!event.tests().isEmpty(), teams, true, teams, null);
    }

    // Its own transaction when the caller has none (scenarios, tests): otherwise the change to a found row is lost.
    @Transactional
    public void set(UUID eventId, EventOptions options) {
        rows.findById(eventId)
                .orElseGet(() -> rows.save(new EventOptionsRow(eventId)))
                .set(options);
    }

    /**
     * Each null keeps what it was. Wildcards already in a group stay when they are turned off: only new ones are
     * refused. Turning {@code sharedMats} off sends every new group to a mat; groups already waiting for the free mats
     * keep doing so.
     */
    void update(Event event, EventSettingsRequest request) {
        var current = of(event);
        var podium = request.podium();
        if (podium != null && podium.problem() != null) {
            throw EventException.invalid("PODIUM_INVALID", podium.problem());
        }
        var wanted = new EventOptions(
                Objects.requireNonNullElse(request.multipleTests(), current.multipleTests()),
                Objects.requireNonNullElse(request.teamCategories(), current.teamCategories()),
                Objects.requireNonNullElse(request.wildcards(), current.wildcards()),
                Objects.requireNonNullElse(request.sharedMats(), current.sharedMats()),
                Objects.requireNonNullElse(podium, current.podium()),
                Objects.requireNonNullElse(request.severalSports(), current.severalSports()));
        var all = categories.findByEventIdOrderByMinAge(event.getId());
        if (current.teamCategories()
                && !wanted.teamCategories()
                && all.stream().anyMatch(c -> c.getFormat() == Format.TEAM)) {
            throw EventException.conflict(
                    "TEAM_CATEGORIES_EXIST", "Team categories stay on while a category is a team one.");
        }
        if (current.severalSports() != wanted.severalSports()) {
            if (!categories.findInUse(event.getId()).isEmpty()) {
                throw EventException.conflict(
                        "SPORTS_MODE_LOCKED", "The sports of the event cannot change once there are groups.");
            }
            if (!wanted.severalSports()) {
                event.tests().forEach(t -> t.setSportCode(null));
            }
        }
        if (current.multipleTests() && !wanted.multipleTests()) {
            var inUse = new HashSet<>(categories.findInUse(event.getId()));
            if (all.stream()
                    .anyMatch(c -> inUse.contains(c.getId()) && !c.getTestIds().isEmpty())) {
                throw EventException.conflict("TESTS_IN_USE", "A category with groups keeps its tests.");
            }
            all.forEach(c -> c.setTestIds(List.of()));
        }
        set(event.getId(), wanted);
    }

    /** The saved options of these events, one read for all; an event without a row has the defaults. */
    Map<UUID, EventOptions> saved(Collection<UUID> eventIds) {
        return rows.findAllById(eventIds).stream()
                .collect(Collectors.toMap(EventOptionsRow::eventId, EventOptionsRow::options));
    }

    /** Whether a new group of this category goes without a mat, its matches to the first free one. */
    public boolean sharesMats(Event event, EventCategory category) {
        return category.getMatMode() == EventCategory.MatMode.SHARED
                && of(event).sharedMats();
    }

    /**
     * The medals and ties of this category's groups: its own, else the event's medals with the ties of the test the group
     * plays ({@code modalityId}, may be null) when it has its own.
     */
    public PodiumRules podium(Event event, EventCategory category, UUID modalityId) {
        var events = of(event).podium();
        // Whether there are prizes is the event's choice until a category can set its own.
        if (category.getPodium() != null) {
            return category.getPodium().withPrizes(events.prizes());
        }
        return event.modalities().stream()
                .filter(m -> m.getId().equals(modalityId) && m.getTieRules() != null)
                .findFirst()
                .map(m -> events.withTieOf(m.getTieRules()))
                .orElse(events);
    }

    public void requireWildcards(Event event) {
        if (!of(event).wildcards()) {
            throw EventException.conflict("WILDCARDS_OFF", "This event does not use wildcards.");
        }
    }
}
