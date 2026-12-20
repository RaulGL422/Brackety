package dev.rgal.brackety.eventpackage;

import dev.rgal.brackety.auth.account.Account;
import dev.rgal.brackety.auth.account.AccountRepository;
import dev.rgal.brackety.auth.account.Cif;
import dev.rgal.brackety.auth.account.Profile;
import dev.rgal.brackety.auth.account.ProfileRepository;
import dev.rgal.brackety.auth.account.ProfileType;
import dev.rgal.brackety.auth.account.VerifiedAccounts;
import dev.rgal.brackety.common.crypto.Sha256;
import dev.rgal.brackety.event.Event;
import dev.rgal.brackety.event.EventAccess;
import dev.rgal.brackety.event.EventCategory;
import dev.rgal.brackety.event.EventCategoryRepository;
import dev.rgal.brackety.event.EventException;
import dev.rgal.brackety.event.EventKind;
import dev.rgal.brackety.event.EventOptions;
import dev.rgal.brackety.event.EventOptionsService;
import dev.rgal.brackety.event.EventOrganization;
import dev.rgal.brackety.event.EventOrganizationRepository;
import dev.rgal.brackety.event.EventRepository;
import dev.rgal.brackety.event.EventRole;
import dev.rgal.brackety.event.EventService;
import dev.rgal.brackety.event.EventStaff;
import dev.rgal.brackety.event.EventStaffRepository;
import dev.rgal.brackety.event.Mat;
import dev.rgal.brackety.event.MatRepository;
import dev.rgal.brackety.event.Modality;
import dev.rgal.brackety.event.Modality.FormatRules;
import dev.rgal.brackety.event.OrganizationRepository;
import dev.rgal.brackety.event.PodiumRules;
import dev.rgal.brackety.event.RulebookService;
import dev.rgal.brackety.event.StaffNames;
import dev.rgal.brackety.event.TestRulebook;
import dev.rgal.brackety.event.sport.SportCatalog;
import dev.rgal.brackety.event.sport.SportVersion;
import dev.rgal.brackety.eventpackage.EventPackage.Category;
import dev.rgal.brackety.eventpackage.EventPackage.CategoryPodiumEntry;
import dev.rgal.brackety.eventpackage.EventPackage.LeagueEntry;
import dev.rgal.brackety.eventpackage.EventPackage.MatEntry;
import dev.rgal.brackety.eventpackage.EventPackage.OrganizationEntry;
import dev.rgal.brackety.eventpackage.EventPackage.Owner;
import dev.rgal.brackety.eventpackage.EventPackage.ParticipantEntry;
import dev.rgal.brackety.eventpackage.EventPackage.Settings;
import dev.rgal.brackety.eventpackage.EventPackage.SportEntry;
import dev.rgal.brackety.eventpackage.EventPackage.StaffMember;
import dev.rgal.brackety.eventpackage.EventPackage.TestEntry;
import dev.rgal.brackety.eventpackage.LoadedPackage.NewAccount;
import dev.rgal.brackety.league.CategoryPodium;
import dev.rgal.brackety.league.CategoryPodiumRepository;
import dev.rgal.brackety.league.League;
import dev.rgal.brackety.league.LeagueRepository;
import dev.rgal.brackety.participant.Participant;
import dev.rgal.brackety.participant.ParticipantRepository;
import dev.rgal.brackety.participant.Person;
import dev.rgal.brackety.participant.PersonRepository;
import jakarta.validation.Validator;
import java.io.ByteArrayInputStream;
import java.io.IOException;
import java.nio.charset.StandardCharsets;
import java.text.Normalizer;
import java.time.Clock;
import java.time.LocalDate;
import java.util.Base64;
import java.util.Comparator;
import java.util.HashMap;
import java.util.List;
import java.util.Locale;
import java.util.Map;
import java.util.Objects;
import java.util.Optional;
import java.util.TreeSet;
import java.util.UUID;
import java.util.stream.Collectors;
import java.util.stream.Stream;
import java.util.zip.ZipInputStream;
import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;
import org.springframework.transaction.interceptor.TransactionAspectSupport;
import tools.jackson.core.JacksonException;
import tools.jackson.databind.json.JsonMapper;

/**
 * Exports an event ready to run elsewhere, loads one into an empty database and imports the results of one back
 * (docs/modulos/servidor-local.md).
 */
@Service
public class EventPackageService {

    /** The package's name inside the full export (.zip). */
    public static final String ZIP_ENTRY = "evento.brackety";

    private static final int MAX_PACKAGE_BYTES = 50 * 1024 * 1024;

    private static final Logger log = LoggerFactory.getLogger(EventPackageService.class);

    private final EventService eventService;
    private final EventAccess access;
    private final EventRepository events;
    private final EventStaffRepository staff;
    private final EventCategoryRepository categories;
    private final EventOrganizationRepository organizations;
    private final OrganizationRepository clubs;
    private final MatRepository mats;
    private final ParticipantRepository participants;
    private final PersonRepository people;
    private final LeagueRepository leagues;
    private final CategoryPodiumRepository podiums;
    private final AccountRepository accounts;
    private final ProfileRepository profiles;
    private final VerifiedAccounts verifiedAccounts;
    private final EventResultsTransfer results;
    private final JsonMapper json;
    private final Validator validator;
    private final SportCatalog sports;
    private final Clock clock;
    private final StaffNames staffNames;
    private final RulebookService rulebooks;
    private final EventOptionsService options;

    EventPackageService(
            EventService eventService,
            EventAccess access,
            EventRepository events,
            EventStaffRepository staff,
            EventCategoryRepository categories,
            EventOrganizationRepository organizations,
            OrganizationRepository clubs,
            MatRepository mats,
            ParticipantRepository participants,
            PersonRepository people,
            LeagueRepository leagues,
            CategoryPodiumRepository podiums,
            AccountRepository accounts,
            ProfileRepository profiles,
            VerifiedAccounts verifiedAccounts,
            EventResultsTransfer results,
            JsonMapper json,
            Validator validator,
            SportCatalog sports,
            Clock clock,
            StaffNames staffNames,
            RulebookService rulebooks,
            EventOptionsService options) {
        this.eventService = eventService;
        this.access = access;
        this.events = events;
        this.staff = staff;
        this.categories = categories;
        this.organizations = organizations;
        this.clubs = clubs;
        this.mats = mats;
        this.participants = participants;
        this.people = people;
        this.leagues = leagues;
        this.podiums = podiums;
        this.accounts = accounts;
        this.profiles = profiles;
        this.verifiedAccounts = verifiedAccounts;
        this.results = results;
        this.json = json;
        this.validator = validator;
        this.sports = sports;
        this.clock = clock;
        this.staffNames = staffNames;
        this.rulebooks = rulebooks;
        this.options = options;
    }

    /** "liga-yoseikan-fase-1-2027-03-10": a file name for the event's exports. */
    /** "Liga Yoseikan · Fase 1" → "liga-yoseikan-fase-1". */
    public static String slug(String name) {
        var slug = Normalizer.normalize(name, Normalizer.Form.NFD)
                .replaceAll("\\p{M}", "")
                .toLowerCase(Locale.ROOT)
                .replaceAll("[^a-z0-9]+", "-")
                .replaceAll("^-|-$", "");
        return slug.isEmpty() ? "evento" : slug;
    }

    @Transactional(readOnly = true)
    public EventPackage export(UUID eventId, UUID accountId) {
        access.require(eventId, accountId, EventRole.CLUB);
        var event = eventService.get(eventId);
        // QR accounts stay on this server: on the laptop nobody could sign in with them.
        var eventStaff = staff.findLastingByEventId(eventId);
        var usernames =
                accounts
                        .findAllById(eventStaff.stream()
                                .map(EventStaff::getAccountId)
                                .collect(Collectors.toSet()))
                        .stream()
                        .collect(Collectors.toMap(Account::getId, Account::getEmail));
        var eventCategories = categories.findByEventIdOrderByMinAge(eventId);
        var categoryNames =
                eventCategories.stream().collect(Collectors.toMap(EventCategory::getId, EventCategory::getName));
        var eventOrganizations = organizations.findByEventIdOrderByName(eventId);
        var organizationNames = eventOrganizations.stream()
                .collect(Collectors.toMap(EventOrganization::getId, EventOrganization::getName));
        var testBooks =
                rulebooks.findTests(eventId).stream().collect(Collectors.toMap(TestRulebook::getModalityId, r -> r));
        var settings = settings(event, options.of(event, eventCategories), testBooks, categoryNames, ownSports(event));
        var testNames = Modality.names(event);
        var result = new EventPackage(
                EventPackage.versionFor(settings),
                clock.instant(),
                settings,
                league(event),
                owner(event.getOwnerAccountId()),
                eventStaff.stream()
                        .map(s -> new StaffMember(usernames.get(s.getAccountId()), s.getRole()))
                        .sorted(Comparator.comparing(StaffMember::role).thenComparing(StaffMember::username))
                        .toList(),
                eventCategories.stream()
                        .map(c -> new Category(
                                c.getName(),
                                c.getMinAge(),
                                c.getMaxAge(),
                                c.getFormat(),
                                c.getTeamSize(),
                                c.getMatchSeconds(),
                                c.getMinGroupSize(),
                                c.getMaxGroupSize(),
                                c.isReturnLeg(),
                                c.getTestIds().stream().map(testNames::get).toList(),
                                c.getMatMode() == EventCategory.MatMode.OWN ? null : c.getMatMode(),
                                c.getPodium()))
                        .toList(),
                eventOrganizations.stream()
                        .map(o -> new OrganizationEntry(o.getName(), o.getShortName()))
                        .toList(),
                mats.findByEventIdOrderByNumber(eventId).stream()
                        .map(m -> new MatEntry(m.getNumber(), usernames.get(m.getMatManagerAccountId())))
                        .toList(),
                participants.findByEventIdOrderByFirstNameAscLastNameAsc(eventId).stream()
                        .map(p -> new ParticipantEntry(
                                p.getFirstName(),
                                p.getLastName(),
                                p.getBirthDate(),
                                p.getHeightCm(),
                                p.hasGuardianConsent(),
                                categoryNames.get(p.getCategoryId()),
                                p.getPersonId(),
                                organizationNames.get(p.getOrganizationId()),
                                p.getSex(),
                                p.getWeightKg()))
                        .toList(),
                results.export(eventId),
                staffNames.names(eventId).entrySet().stream()
                        .filter(e -> usernames.containsKey(e.getKey()))
                        .map(e -> new EventPackage.StaffName(usernames.get(e.getKey()), e.getValue()))
                        .sorted(Comparator.comparing(EventPackage.StaffName::username))
                        .toList(),
                rulebooks
                        .find(eventId)
                        .map(r -> new EventPackage.RulebookEntry(
                                r.getFileName(), Base64.getEncoder().encodeToString(r.getContent())))
                        .orElse(null),
                access.savedPermissions(eventId).entrySet().stream()
                        .filter(e -> usernames.containsKey(e.getKey()))
                        .map(e -> new EventPackage.StaffPermissions(
                                usernames.get(e.getKey()), new TreeSet<>(e.getValue())))
                        .sorted(Comparator.comparing(EventPackage.StaffPermissions::username))
                        .toList());
        log.info(
                "Event package exported: {} staff, {} categories, {} mats, {} participants, {}",
                result.staff().size(),
                result.categories().size(),
                result.mats().size(),
                result.participants().size(),
                EventResultsTransfer.summary(result.results()));
        return result;
    }

    /** All or nothing; refused if the database already has an event. Results in the package load too. */
    @Transactional
    public LoadedPackage load(byte[] content) {
        return load(content, false);
    }

    /**
     * {@code usernamePasswords}: the staff accounts it creates get their username as password, like the demo ones
     * (a risk Raul accepted for the F1 laptop); otherwise a random one. Existing accounts keep theirs.
     */
    @Transactional
    public LoadedPackage load(byte[] content, boolean usernamePasswords) {
        var p = parse(content);
        if (events.count() > 0) {
            throw new InvalidEventPackageException(
                    "the database already has an event: a package only loads into an empty one");
        }
        EventPackageRules.check(p, validator);
        return insert(p, usernamePasswords);
    }

    /**
     * The superadmin gives a club account a new event set up as the package's (settings, tests, categories, mats and
     * rulebooks) but with nobody in it: no participants, staff, clubs or results. With {@code dryRun} nothing is
     * created and the account, name and date may be null: it only says what the file brings.
     */
    @Transactional
    public TemplateImport importTemplate(
            byte[] content, UUID ownerAccountId, String name, LocalDate date, boolean dryRun) {
        var owner = ownerAccountId == null ? null : clubUsername(ownerAccountId);
        EventPackage p;
        try {
            p = parse(content);
        } catch (InvalidEventPackageException e) {
            throw EventException.invalid("Not a valid event file: " + e.getMessage());
        }
        if (!dryRun && (owner == null || name == null || name.isBlank() || date == null)) {
            throw EventException.invalid("The account, name and date are needed.");
        }
        var template = withNobody(
                p,
                owner != null ? owner : p.owner().username(),
                name != null && !name.isBlank() ? name.strip() : p.event().name(),
                date != null ? date : p.event().date());
        try {
            EventPackageRules.check(template, validator);
        } catch (InvalidEventPackageException e) {
            throw EventException.invalid("Not a valid event file: " + e.getMessage());
        }
        var eventId = dryRun ? null : insert(template, false).eventId();
        return TemplateImport.of(eventId, p);
    }

    /** What an event import brings and what it leaves out. {@code eventId}: null in a dry run. */
    public record TemplateImport(
            UUID eventId,
            String name,
            List<String> categories,
            int tests,
            int testRulebooks,
            int mats,
            boolean rulebook,
            int participants,
            int staff,
            int organizations,
            boolean results) {

        static TemplateImport of(UUID eventId, EventPackage p) {
            var tests = p.event().testsOrEmpty().stream()
                    .filter(t -> t.category() == null)
                    .toList();
            var owner = p.owner().username();
            return new TemplateImport(
                    eventId,
                    p.event().name(),
                    p.categories().stream().map(Category::name).toList(),
                    tests.size(),
                    (int) tests.stream().filter(t -> t.rulebook() != null).count(),
                    p.mats().size(),
                    p.rulebook() != null,
                    p.participants().size(),
                    (int) p.staff().stream()
                            .filter(m -> !m.username().equals(owner))
                            .count(),
                    p.organizationsOrEmpty().size(),
                    p.results() != null && !p.results().isEmpty());
        }
    }

    private String clubUsername(UUID accountId) {
        var account = accounts.findById(accountId).orElseThrow(EventException::notFound);
        if (profiles.findByAccountId(accountId).stream().noneMatch(p -> p.getType() == ProfileType.CLUB)) {
            throw EventException.invalid("The account has no Club profile.");
        }
        return account.getEmail();
    }

    // The package's setup, owned by {@code username} alone, with a new name and date and nobody else in it.
    private static EventPackage withNobody(EventPackage p, String username, String name, LocalDate date) {
        var s = p.event();
        var settings = new Settings(
                name,
                date,
                s.matchSeconds(),
                s.pointsLimit(),
                s.changeoverSeconds(),
                s.attendancePoints(),
                null,
                s.teamMatchSeconds(),
                s.teamPointsLimit(),
                s.minRestSeconds(),
                s.weightRequirement(),
                s.heightRequirement(),
                s.warningReasons(),
                s.scoring(),
                s.tests(),
                s.sharedMats(),
                s.podium(),
                s.severalSports(),
                s.ownSports());
        var l = p.league();
        var league = l == null || l.kind() != EventKind.COMPETITION
                ? l
                : new LeagueEntry(
                        name,
                        l.phaseNumber(),
                        l.discipline(),
                        l.podium(),
                        l.categoryPodiums(),
                        l.globalStandings(),
                        l.kind());
        return new EventPackage(
                p.schemaVersion(),
                p.exportedAt(),
                settings,
                league,
                new EventPackage.Owner(username, null, null),
                List.of(new EventPackage.StaffMember(username, EventRole.CLUB)),
                p.categories(),
                List.of(),
                p.mats().stream()
                        .map(m -> new EventPackage.MatEntry(m.number(), null))
                        .toList(),
                List.of(),
                null,
                List.of(),
                p.rulebook(),
                List.of());
    }

    private LoadedPackage insert(EventPackage p, boolean usernamePasswords) {
        var passwords = new HashMap<String, String>();
        var accountIds = createAccounts(p, passwords, usernamePasswords);
        var settings = p.event();
        var ownerId = accountIds.get(EventPackageRules.username(p.owner().username()));
        var leagueEntry = p.league();
        settings.ownSportsOrEmpty().forEach(s -> sports.restore(ownerId, s.code(), s.rules()));
        // Packages from before the leagues are all tambo.
        var sport = sports.playable(leagueEntry != null ? leagueEntry.discipline() : "TAMBO", ownerId);
        var league = new League(
                ownerId,
                leagueEntry != null
                        ? leagueEntry.name().strip()
                        : settings.name().strip(),
                clock.instant());
        if (leagueEntry != null) {
            // A package from before F2-4 has none: off, as every league until then.
            league.update(league.getName(), leagueEntry.podium(), Boolean.TRUE.equals(leagueEntry.globalStandings()));
        }
        league.setAttendancePoints(settings.attendancePoints());
        league = leagues.save(league);
        if (leagueEntry != null) {
            for (var c : leagueEntry.categoryPodiums()) {
                podiums.save(new CategoryPodium(league.getId(), c.categoryName().strip(), c.podium()));
            }
        }
        var event = new Event(
                ownerId,
                league.getId(),
                // A package from before TN-1 has none: every event until then was taken as a league's phase.
                leagueEntry == null || leagueEntry.kind() == null ? EventKind.LEAGUE : leagueEntry.kind(),
                leagueEntry != null ? leagueEntry.phaseNumber() : 1,
                sport,
                settings.name().strip(),
                settings.date(),
                settings.attendancePoints(),
                modality(settings, sport),
                clock.instant());
        event.setOriginEventId(settings.originId());
        event.setMeasureRequirements(settings.weightRequirement(), settings.heightRequirement());
        event.setWarningReasons(settings.warningReasons());
        for (var t : settings.testsOrEmpty()) {
            if (t.category() != null) {
                continue;
            }
            var test = Modality.addTest(
                    event,
                    t.name().strip(),
                    new FormatRules(t.matchSeconds(), t.pointsLimit()),
                    t.scoring(),
                    t.minRestSeconds());
            test.setWarningReasons(t.warningReasons(), Boolean.TRUE.equals(t.includeGeneralReasons()));
            test.setSportCode(t.sportCode());
            test.setTieRules(t.tieRules());
        }
        event = events.saveAndFlush(event);
        for (var t : settings.testsOrEmpty()) {
            if (t.rulebook() != null) {
                var name = t.name().strip();
                var testId = event.tests().stream()
                        .filter(m -> m.getName().equals(name))
                        .findFirst()
                        .orElseThrow()
                        .getId();
                rulebooks.putTest(event.getId(), testId, t.rulebook().fileName(), pdf(t.rulebook()));
            }
        }
        for (var member : p.staff()) {
            staff.save(new EventStaff(event.getId(), accountIds.get(member.username()), member.role()));
        }
        // The names go in by SQL: the event and its staff must be written first.
        staff.flush();
        for (var chosen : p.staffPermissionsOrEmpty()) {
            access.setPermissions(event.getId(), accountIds.get(chosen.username()), chosen.permissions());
        }
        for (var name : p.staffNamesOrEmpty()) {
            if (accountIds.containsKey(name.username())) {
                staffNames.put(event.getId(), accountIds.get(name.username()), name.name());
            }
        }
        for (var mat : p.mats()) {
            mats.save(new Mat(event.getId(), mat.number(), accountIds.get(mat.matManagerUsername())));
        }
        var categoryIds = new HashMap<String, UUID>();
        for (var c : p.categories()) {
            var category = c.toCategory(event.getId());
            category.setTestIds(testIds(event, c));
            category = categories.save(category);
            categoryIds.put(category.getName(), category.getId());
        }
        addVariants(event, settings.testsOrEmpty(), categoryIds);
        if (settings.sharedMats() != null || settings.podium() != null || settings.severalSports() != null) {
            var unset = options.of(event);
            options.set(
                    event.getId(),
                    new EventOptions(
                            unset.multipleTests(),
                            unset.teamCategories(),
                            unset.wildcards(),
                            Boolean.TRUE.equals(settings.sharedMats()),
                            settings.podium(),
                            Boolean.TRUE.equals(settings.severalSports())));
        }
        var organizationIds = new HashMap<String, UUID>();
        for (var o : p.organizationsOrEmpty()) {
            var club = clubs.named(
                    event.getOwnerAccountId(), o.name().strip(), blankToNull(o.shortName()), clock.instant());
            var organization = organizations.save(new EventOrganization(event.getId(), club));
            organizationIds.put(o.name().strip(), organization.getId());
        }
        for (var entry : p.participants()) {
            participants.save(newParticipant(event.getId(), entry, categoryIds, organizationIds));
        }
        if (p.rulebook() != null) {
            rulebooks.put(event.getId(), p.rulebook().fileName(), pdf(p.rulebook()));
        }
        if (p.results() != null && !p.results().isEmpty()) {
            participants.flush();
            mats.flush();
            results.write(event.getId(), p.results(), Map.of());
            event.setResultsImportHash(hash(p.results()));
            event.startedElsewhere(events.firstGroupAt(event.getId()));
        }
        log.info(
                "Event package loaded: {} staff, {} categories, {} mats, {} participants, {} new accounts",
                p.staff().size(),
                p.categories().size(),
                p.mats().size(),
                p.participants().size(),
                passwords.size());
        return new LoadedPackage(event.getId(), newAccounts(p, passwords));
    }

    /**
     * Brings the results of this event, run on another server (the hall laptop), into it. Participants are matched by
     * person id, or by name and birth date; those not here are added, as are missing mats, categories and
     * organizations. Refused when the event already has groups or teams of its own; importing the same results again
     * changes nothing. With {@code dryRun} nothing is kept: it says what would happen.
     */
    @Transactional
    public ResultsImport importResults(UUID eventId, UUID accountId, byte[] content, boolean dryRun) {
        access.require(eventId, accountId, EventRole.CLUB);
        var event = eventService.lock(eventId);
        EventPackage p;
        try {
            p = parse(content);
            EventPackageRules.check(p, validator);
        } catch (InvalidEventPackageException e) {
            throw EventException.invalid("Not a valid event file: " + e.getMessage());
        }
        if (!isSameEvent(event, p.event())) {
            throw EventException.conflict(
                    "RESULTS_OTHER_EVENT", "The file is from another event (different id, name or date).");
        }
        if (p.results() == null || p.results().isEmpty()) {
            throw EventException.invalid("The file has no results: no groups, teams or matches.");
        }
        var hash = hash(p.results());
        if (hash.equals(event.getResultsImportHash())) {
            return ResultsImport.of(p.results(), true, new Added(0, 0, 0, 0));
        }
        if (events.hasGroupsOrTeams(eventId)) {
            throw EventException.conflict(
                    "RESULTS_CONFLICT",
                    "The event already has groups or teams of its own: results are only imported into an event"
                            + " without competition.");
        }
        var aliases = new HashMap<UUID, UUID>();
        var added = addMissing(eventId, p, aliases);
        try {
            results.write(eventId, p.results(), aliases);
        } catch (InvalidEventPackageException e) {
            throw EventException.invalid("Not a valid event file: " + e.getMessage());
        }
        event.setResultsImportHash(hash);
        event.startedElsewhere(events.firstGroupAt(eventId));
        if (dryRun) {
            TransactionAspectSupport.currentTransactionStatus().setRollbackOnly();
        } else {
            log.info("Results imported: {}", EventResultsTransfer.summary(p.results()));
        }
        return ResultsImport.of(p.results(), false, added);
    }

    /**
     * What an import brings. {@code alreadyImported}: the same results were imported before, nothing changes.
     * {@code teams} counts real teams only (a ghost team exists only for its group).
     */
    public record ResultsImport(
            boolean alreadyImported,
            int newParticipants,
            int newMats,
            int newCategories,
            int newOrganizations,
            int teams,
            int groups,
            int matches,
            int actions) {

        static ResultsImport of(EventResults r, boolean alreadyImported, Added added) {
            return new ResultsImport(
                    alreadyImported,
                    added.participants(),
                    added.mats(),
                    added.categories(),
                    added.organizations(),
                    (int) r.teams().stream().filter(t -> !t.ghost()).count(),
                    r.groups().size(),
                    r.matches().size(),
                    r.actionCount());
        }
    }

    private record Added(int participants, int mats, int categories, int organizations) {}

    // The laptop's event knows the id it has here; a package from before ids travelled must match name and date.
    private static boolean isSameEvent(Event event, Settings settings) {
        if (settings.originId() != null) {
            return settings.originId().equals(event.getId());
        }
        return settings.date().equals(event.getEventDate())
                && settings.name().strip().equals(event.getName());
    }

    /**
     * Adds what the results need and the event lacks. A participant entered again on the laptop (other person id,
     * same name and birth date) goes in {@code aliases}: package person id → the one here.
     */
    private Added addMissing(UUID eventId, EventPackage p, Map<UUID, UUID> aliases) {
        var categoryIds = categories.findByEventIdOrderByMinAge(eventId).stream()
                .collect(Collectors.toMap(EventCategory::getName, EventCategory::getId));
        var newCategories = 0;
        for (var c : p.categories()) {
            if (!categoryIds.containsKey(c.name().strip())) {
                var category = c.toCategory(eventId);
                category.setTestIds(testIds(eventService.get(eventId), c));
                category = categories.save(category);
                categoryIds.put(category.getName(), category.getId());
                newCategories++;
            }
        }
        var matNumbers = mats.findByEventIdOrderByNumber(eventId).stream()
                .map(Mat::getNumber)
                .collect(Collectors.toSet());
        var newMats = 0;
        for (var m : p.mats()) {
            if (matNumbers.add(m.number())) {
                mats.save(new Mat(eventId, m.number(), null));
                newMats++;
            }
        }
        var organizationIds = organizations.findByEventIdOrderByName(eventId).stream()
                .collect(Collectors.toMap(EventOrganization::getName, EventOrganization::getId));
        var newOrganizations = 0;
        for (var o : p.organizationsOrEmpty()) {
            if (!organizationIds.containsKey(o.name().strip())) {
                var club = clubs.named(
                        eventService.get(eventId).getOwnerAccountId(),
                        o.name().strip(),
                        blankToNull(o.shortName()),
                        clock.instant());
                var organization = organizations.save(new EventOrganization(eventId, club));
                organizationIds.put(o.name().strip(), organization.getId());
                newOrganizations++;
            }
        }
        var here = participants.findByEventIdOrderByFirstNameAscLastNameAsc(eventId);
        var persons = here.stream().map(Participant::getPersonId).collect(Collectors.toSet());
        var newParticipants = 0;
        for (var entry : p.participants()) {
            if (entry.personId() != null && persons.contains(entry.personId())) {
                continue;
            }
            var same = here.stream()
                    .filter(x -> x.getFirstName()
                                    .equalsIgnoreCase(entry.firstName().strip())
                            && x.getLastName().equalsIgnoreCase(entry.lastName().strip())
                            && x.getBirthDate().equals(entry.birthDate()))
                    .findFirst();
            if (same.isPresent()) {
                if (entry.personId() != null) {
                    aliases.put(entry.personId(), same.get().getPersonId());
                }
                continue;
            }
            participants.save(newParticipant(eventId, entry, categoryIds, organizationIds));
            newParticipants++;
        }
        participants.flush();
        mats.flush();
        categories.flush();
        return new Added(newParticipants, newMats, newCategories, newOrganizations);
    }

    private Participant newParticipant(
            UUID eventId, ParticipantEntry entry, Map<String, UUID> categoryIds, Map<String, UUID> organizationIds) {
        var now = clock.instant();
        // A person already here (another phase) is the same row: the package, the latest, updates it.
        var person = entry.personId() == null
                ? new Person(UUID.randomUUID(), now)
                : people.findById(entry.personId()).orElseGet(() -> new Person(entry.personId(), now));
        var participant = new Participant(eventId, person, now);
        participant.update(
                entry.firstName().strip(),
                entry.lastName().strip(),
                entry.birthDate(),
                entry.heightCm(),
                entry.guardianConsent(),
                entry.categoryName() == null ? null : categoryIds.get(entry.categoryName()));
        participant.setSex(entry.sex());
        participant.measure(entry.heightCm(), entry.weightKg());
        participant.setOrganizationId(
                entry.organizationName() == null
                        ? null
                        : organizationIds.get(entry.organizationName().strip()));
        return participant;
    }

    private String hash(EventResults r) {
        return Sha256.hex(json.writeValueAsString(r));
    }

    private static List<NewAccount> newAccounts(EventPackage p, Map<String, String> passwords) {
        return passwords.entrySet().stream()
                .sorted(Map.Entry.comparingByKey())
                .map(e -> new NewAccount(
                        e.getKey(),
                        p.staff().stream()
                                .filter(s -> s.username().equals(e.getKey()))
                                .map(s -> s.role().name())
                                .collect(Collectors.joining(",")),
                        e.getValue(),
                        p.mats().stream()
                                .filter(m -> e.getKey().equals(m.matManagerUsername()))
                                .map(m -> String.valueOf(m.number()))
                                .collect(Collectors.joining(","))))
                .toList();
    }

    /** The package JSON, or the full export (.zip) that holds it as {@value #ZIP_ENTRY}. */
    private EventPackage parse(byte[] content) {
        var packageJson = isZip(content) ? fromZip(content) : content;
        try {
            var tree = json.readTree(fromBeforeMatManagers(packageJson));
            var version = tree.get("schemaVersion");
            if (version == null || !version.isInt()) {
                throw new InvalidEventPackageException("not an event package: schemaVersion is missing");
            }
            if (version.intValue() < 1 || version.intValue() > EventPackage.SCHEMA_VERSION) {
                throw new InvalidEventPackageException("unknown schemaVersion " + version.intValue()
                        + " (this server reads 1 to " + EventPackage.SCHEMA_VERSION + ")");
            }
            return json.treeToValue(tree, EventPackage.class);
        } catch (JacksonException e) {
            throw new InvalidEventPackageException("not valid JSON for an event package at " + path(e));
        }
    }

    /**
     * A file written before «Árbitro» became «Encargado» (2026-12-09) names the role, its tiebreak and its decision the
     * old way: read as the new names, so a package prepared before the update still starts the hall's server.
     */
    private static String fromBeforeMatManagers(byte[] packageJson) {
        return new String(packageJson, StandardCharsets.UTF_8)
                .replace("\"refereeUsername\"", "\"matManagerUsername\"")
                .replace("\"REFEREE\"", "\"MAT_MANAGER\"")
                .replace("\"REFEREE_DECISION\"", "\"MAT_MANAGER_DECISION\"");
    }

    static boolean isZip(byte[] content) {
        return content.length > 4 && content[0] == 'P' && content[1] == 'K' && content[2] == 3 && content[3] == 4;
    }

    private static byte[] fromZip(byte[] content) {
        try (var zip = new ZipInputStream(new ByteArrayInputStream(content))) {
            for (var entry = zip.getNextEntry(); entry != null; entry = zip.getNextEntry()) {
                if (entry.getName().endsWith(".brackety")) {
                    return zip.readNBytes(MAX_PACKAGE_BYTES);
                }
            }
        } catch (IOException e) {
            throw new InvalidEventPackageException("not a valid .zip file");
        }
        throw new InvalidEventPackageException("the .zip file has no " + ZIP_ENTRY);
    }

    // Field names and indexes only: Jackson's own message may quote the content.
    private static String path(JacksonException e) {
        var path = e.getPath().stream()
                .map(r -> r.getPropertyName() != null ? "." + r.getPropertyName() : "[" + r.getIndex() + "]")
                .collect(Collectors.joining());
        var location = e.getLocation();
        return path.isEmpty() && location != null
                ? "line " + location.getLineNr() + ", column " + location.getColumnNr()
                : path.replaceFirst("^\\.", "");
    }

    /**
     * Usernames → account ids; the owner gets a club profile, everyone else a helper one. Accounts that already exist
     * keep their password; the new ones get a random one, added to {@code passwords}.
     */
    private Map<String, UUID> createAccounts(EventPackage p, Map<String, String> passwords, boolean usernamePasswords) {
        var owner = EventPackageRules.username(p.owner().username());
        var ids = new HashMap<String, UUID>();
        ids.put(
                owner,
                existing(owner)
                        .orElseGet(() -> verifiedAccounts.club(
                                owner,
                                blankToNull(p.owner().organizationName()),
                                Cif.normalize(p.owner().taxId()),
                                newPassword(owner, passwords, usernamePasswords))));
        for (var member : p.staff()) {
            var username = member.username();
            ids.computeIfAbsent(
                    username,
                    u -> existing(u)
                            .orElseGet(() -> verifiedAccounts.helper(u, newPassword(u, passwords, usernamePasswords))));
        }
        return ids;
    }

    private Optional<UUID> existing(String username) {
        return accounts.findByEmail(username).map(Account::getId);
    }

    private static String newPassword(String username, Map<String, String> passwords, boolean usernamePasswords) {
        var password = usernamePasswords ? username : StaffPasswords.next();
        passwords.put(username, password);
        return password;
    }

    private static String blankToNull(String value) {
        return value == null || value.isBlank() ? null : value.strip();
    }

    // The mats' and podium choices only when not the defaults, so packages without them stay as they were.
    private static byte[] pdf(EventPackage.RulebookEntry rulebook) {
        try {
            return Base64.getDecoder().decode(rulebook.pdf());
        } catch (IllegalArgumentException e) {
            throw EventException.invalid("The rulebook in the file is damaged.");
        }
    }

    private static EventPackage.RulebookEntry rulebookEntry(TestRulebook r) {
        return r == null
                ? null
                : new EventPackage.RulebookEntry(
                        r.getFileName(), Base64.getEncoder().encodeToString(r.getContent()));
    }

    private static Settings settings(
            Event event,
            EventOptions eventOptions,
            Map<UUID, TestRulebook> testBooks,
            Map<UUID, String> categoryNames,
            List<SportEntry> ownSports) {
        return new Settings(
                event.getName(),
                event.getEventDate(),
                event.modality().individual().matchSeconds(),
                event.modality().individual().pointsLimit(),
                event.modality().getChangeoverSeconds(),
                event.getAttendancePoints(),
                Objects.requireNonNullElse(event.getOriginEventId(), event.getId()),
                event.modality().team().matchSeconds(),
                event.modality().team().pointsLimit(),
                event.modality().getMinRestSeconds(),
                event.getOwnWeightRequirement(),
                event.getOwnHeightRequirement(),
                event.getOwnWarningReasons(),
                event.modality().scoring(),
                Modality.names(event).keySet().stream()
                        .map(id -> Modality.find(event, id).orElseThrow())
                        .sorted(Comparator.comparingInt(Modality::getPosition))
                        .map(t -> new TestEntry(
                                t.getName(),
                                t.individual().matchSeconds(),
                                t.individual().pointsLimit(),
                                t.scoring(),
                                t.getMinRestSeconds(),
                                t.getOwnWarningReasons(),
                                t.isVariant() ? null : rulebookEntry(testBooks.get(t.getId())),
                                t.isVariant() ? categoryNames.get(t.getCategoryId()) : null,
                                t.getSportCode(),
                                t.getTieRules(),
                                t.isIncludeGeneralReasons() ? Boolean.TRUE : null))
                        .toList(),
                eventOptions.sharedMats() ? Boolean.TRUE : null,
                eventOptions.podium().equals(PodiumRules.DEFAULT) ? null : eventOptions.podium(),
                eventOptions.severalSports() ? Boolean.TRUE : null,
                ownSports);
    }

    private List<SportEntry> ownSports(Event event) {
        return Stream.concat(
                        Stream.of(event.getSport().code()),
                        event.tests().stream().map(Modality::getSportCode).filter(Objects::nonNull))
                .distinct()
                .flatMap(code -> sports.ownRules(code).stream().map(rules -> new SportEntry(code, rules)))
                .toList();
    }

    /** Each category's variant goes in its test's place in that category's order. */
    private void addVariants(Event event, List<TestEntry> tests, Map<String, UUID> categoryIds) {
        var variants = tests.stream().filter(t -> t.category() != null).toList();
        if (variants.isEmpty()) {
            return;
        }
        for (var t : variants) {
            var base = event.tests().stream()
                    .filter(m -> m.getName().equals(t.name().strip()))
                    .findFirst()
                    .orElseThrow(() -> new InvalidEventPackageException("variant of unknown test " + t.name()));
            var categoryId = categoryIds.get(t.category().strip());
            if (categoryId == null) {
                throw new InvalidEventPackageException("variant of unknown category " + t.category());
            }
            Modality.addVariant(
                    event, base, categoryId, new FormatRules(t.matchSeconds(), t.pointsLimit()), t.scoring());
        }
        var saved = events.saveAndFlush(event);
        var all = Modality.names(saved).keySet().stream()
                .map(id -> Modality.find(saved, id).orElseThrow())
                .toList();
        for (var variant : all.stream().filter(Modality::isVariant).toList()) {
            var category = categories.findById(variant.getCategoryId()).orElseThrow();
            category.setTestIds(category.getTestIds().stream()
                    .map(id -> id.equals(variant.getVariantOf()) ? variant.getId() : id)
                    .toList());
        }
    }

    // A category names its tests; they must be the event's.
    private static List<UUID> testIds(Event event, EventPackage.Category category) {
        var byName = event.tests().stream().collect(Collectors.toMap(Modality::getName, Modality::getId));
        return category.testsOrEmpty().stream()
                .map(name -> {
                    if (!byName.containsKey(name)) {
                        throw new InvalidEventPackageException(
                                "category " + category.name() + ": unknown test " + name);
                    }
                    return byName.get(name);
                })
                .toList();
    }

    /**
     * Packages from before the team rules (schema 1 of the first F1 builds) or the scoring rules (schema 3 and before)
     * take what they lack from their sport.
     */
    private static Modality modality(EventPackage.Settings settings, SportVersion sport) {
        var defaults = sport.rules().modality();
        return Modality.of(
                settings.matchSeconds(),
                settings.pointsLimit(),
                Objects.requireNonNullElse(
                        settings.teamMatchSeconds(), defaults.team().matchSeconds()),
                Objects.requireNonNullElse(
                        settings.teamPointsLimit(), defaults.team().pointsLimit()),
                Objects.requireNonNullElse(settings.minRestSeconds(), defaults.getMinRestSeconds()),
                settings.changeoverSeconds(),
                Objects.requireNonNullElse(settings.scoring(), defaults.scoring()));
    }

    private LeagueEntry league(Event event) {
        var league = leagues.findById(event.getLeagueId()).orElseThrow();
        return new LeagueEntry(
                league.getName(),
                event.getPhaseNumber(),
                event.getSport().code(),
                league.getPodium(),
                podiums.findByLeagueIdOrderByCategoryName(league.getId()).stream()
                        .map(c -> new CategoryPodiumEntry(c.getCategoryName(), c.getPodium()))
                        .toList(),
                league.hasGlobalStandings(),
                event.getKind());
    }

    private Owner owner(UUID accountId) {
        var username = accounts.findById(accountId).map(Account::getEmail).orElseThrow();
        var organization = profiles.findByAccountId(accountId).stream()
                .filter(Profile::isOrganizer)
                .findFirst();
        return new Owner(
                username,
                organization.map(Profile::getOrganizationName).orElse(null),
                organization.map(Profile::getTaxId).orElse(null));
    }
}
