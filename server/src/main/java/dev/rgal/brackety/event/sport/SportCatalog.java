package dev.rgal.brackety.event.sport;

import dev.rgal.brackety.event.EventException;
import java.util.List;
import java.util.Locale;
import java.util.Map;
import java.util.Optional;
import java.util.UUID;
import java.util.stream.Stream;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

/** The sports to choose from (docs/producto/plantillas-deporte.md), each at its latest version. */
@Service
public class SportCatalog {

    /** The sport of an event whose own is not listed: each test brings its rules. */
    public static final String OTHER = "OTHER";

    static final int MAX_OWN_SPORTS = 30;

    private final SportVersionRepository versions;
    private final SportTemplateRepository templates;

    SportCatalog(SportVersionRepository versions, SportTemplateRepository templates) {
        this.versions = versions;
        this.templates = templates;
    }

    public static String orOther(String code) {
        return code == null || code.isBlank() ? OTHER : code;
    }

    /** The official sports. */
    @Transactional(readOnly = true)
    public List<SportVersion> latest() {
        return versions.findLatest().stream()
                .filter(v -> v.getTemplate().getOwnerAccountId() == null)
                .toList();
    }

    /**
     * What an account picks from: the official sports, its own and those of its events, whose name contains {@code search} (case aside; null
     * or blank: all). «Otro deporte» is not offered, though events that have it keep it.
     */
    @Transactional(readOnly = true)
    public List<SportVersion> visibleTo(UUID accountId, String search) {
        var needle = search == null ? "" : search.strip().toLowerCase(Locale.ROOT);
        return visibleTo(accountId)
                .filter(v -> !v.code().equals(OTHER))
                .filter(v -> v.rules().names().values().stream()
                        .anyMatch(n -> n.toLowerCase(Locale.ROOT).contains(needle)))
                .toList();
    }

    /** A sport of the club's own, made from the starting rules of «Otro deporte»; the club edits its tests after. */
    @Transactional
    public SportVersion create(UUID accountId, String name) {
        var clean = name.strip();
        if (templates.countByOwnerAccountId(accountId) >= MAX_OWN_SPORTS) {
            throw EventException.conflict("SPORT_LIMIT", "Too many sports of your own.");
        }
        var taken = visibleTo(accountId)
                .anyMatch(v -> v.rules().names().values().stream().anyMatch(n -> n.equalsIgnoreCase(clean)));
        if (taken) {
            throw EventException.conflict("SPORT_NAME_TAKEN", "A sport with that name already exists.");
        }
        var base = latest(OTHER).rules();
        var id = UUID.randomUUID();
        var template = templates.save(new SportTemplate(
                id, "CUSTOM_" + id.toString().substring(0, 8).toUpperCase(Locale.ROOT), 100, accountId));
        var rules = new SportRules(
                Map.of("es", clean, "en", clean),
                true,
                base.weight(),
                base.height(),
                base.warningReasons(),
                base.individual(),
                base.team(),
                base.minRestSeconds(),
                base.changeoverSeconds(),
                base.scoring());
        return versions.save(new SportVersion(UUID.randomUUID(), template, 1, rules));
    }

    /** The rules of {@code code} when it is a club's own sport, to travel with its event. */
    @Transactional(readOnly = true)
    public Optional<SportRules> ownRules(String code) {
        return versions.findLatest().stream()
                .filter(v -> v.code().equals(code) && v.getTemplate().getOwnerAccountId() != null)
                .map(SportVersion::rules)
                .findFirst();
    }

    /** A club's own sport arriving with its event: made again unless that code is already here. */
    @Transactional
    public void restore(UUID ownerId, String code, SportRules rules) {
        if (versions.findLatest().stream().anyMatch(v -> v.code().equals(code))) {
            return;
        }
        var template = templates.save(new SportTemplate(UUID.randomUUID(), code, 100, ownerId));
        versions.save(new SportVersion(UUID.randomUUID(), template, 1, rules));
    }

    private Stream<SportVersion> visibleTo(UUID accountId) {
        var inUse = versions.findCodesInUseBy(accountId);
        return versions.findLatest().stream().filter(v -> {
            var owner = v.getTemplate().getOwnerAccountId();
            return owner == null || owner.equals(accountId) || inUse.contains(v.code());
        });
    }

    /** The latest version of the sport named {@code code}; refused when there is none. */
    @Transactional(readOnly = true)
    public SportVersion latest(String code) {
        return versions.findLatest().stream()
                .filter(v -> v.code().equals(code))
                .findFirst()
                .orElseThrow(() -> EventException.invalid("Unknown sport: " + code));
    }

    /** As {@link #latest(String)}, and it must be one the account sees, with a scoreboard. */
    @Transactional(readOnly = true)
    public SportVersion playable(String code, UUID accountId) {
        var sport = visibleTo(accountId)
                .filter(v -> v.code().equals(code))
                .findFirst()
                .orElseThrow(() -> EventException.invalid("Unknown sport: " + code));
        if (!sport.rules().scoreboard()) {
            throw EventException.invalid("That discipline has no scoreboard yet.");
        }
        return sport;
    }
}
