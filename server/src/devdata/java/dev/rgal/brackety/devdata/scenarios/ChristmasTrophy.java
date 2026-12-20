package dev.rgal.brackety.devdata.scenarios;

import dev.rgal.brackety.auth.account.VerifiedAccounts;
import dev.rgal.brackety.devdata.ScenarioContext;
import dev.rgal.brackety.event.EventAccess;
import dev.rgal.brackety.event.EventCategory;
import dev.rgal.brackety.event.EventCategoryRepository;
import dev.rgal.brackety.event.EventOptions;
import dev.rgal.brackety.event.EventOptionsService;
import dev.rgal.brackety.event.EventOrganization;
import dev.rgal.brackety.event.EventOrganizationRepository;
import dev.rgal.brackety.event.EventPermission;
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
import dev.rgal.brackety.event.ScoringRules;
import dev.rgal.brackety.event.ScoringRules.Action;
import dev.rgal.brackety.event.ScoringRules.Repeat;
import dev.rgal.brackety.event.ScoringRules.Tiebreak;
import dev.rgal.brackety.event.Sex;
import dev.rgal.brackety.league.NewEventService;
import dev.rgal.brackety.league.dto.LeagueDtos.NewEventRequest;
import dev.rgal.brackety.participant.Participant;
import dev.rgal.brackety.participant.ParticipantRepository;
import java.io.IOException;
import java.io.UncheckedIOException;
import java.util.ArrayList;
import java.util.HashMap;
import java.util.List;
import java.util.Map;
import java.util.Random;
import java.util.Set;
import java.util.UUID;

/**
 * The XIV Trofeo de Navidad of 2026-12-20 (docs/producto/competicion-2026-12-20.md) set up and not started: a
 * standalone event whose three age bands each fight their own tests in order, with the same groups of 4, a band per
 * mat. Warnings give nothing and the mat manager disqualifies by hand; a tie nothing settles is the mat manager's to decide.
 * The scenarios start it and play from here.
 */
final class ChristmasTrophy {

    /**
     * A test of the rulebook: {@code seconds} 0 has no clock; {@code limit}, the points that win it; {@code forbidden},
     * its own forbidden acts (point 4's, {@link #ALWAYS_FORBIDDEN}, go after them).
     */
    record Test(String name, int seconds, int limit, ScoringRules scoring, List<String> forbidden) {}

    /** Point 4 of the rulebook: forbidden in every test. */
    static final List<String> ALWAYS_FORBIDDEN =
            List.of("Golpear", "Pellizcar", "Agarrar el pelo", "Empujar con la cabeza", "Actitud violenta");

    /** An age band, its children and its tests in order (by name). */
    record Band(String name, int minAge, int maxAge, int size, int mat, List<String> tests) {}

    /** A scoring button of a test, by their names. */
    static Action action(String test, String label) {
        return TESTS.stream()
                .filter(t -> t.name().equals(test))
                .flatMap(t -> t.scoring().actions().stream())
                .filter(a -> a.label().equals(label))
                .findFirst()
                .orElseThrow();
    }

    static final List<Test> TESTS = List.of(
            new Test(
                    "Suelo (pañuelo)",
                    45,
                    1,
                    rules(false, List.of(new Action(1, "Quitar el pañuelo"))),
                    List.of("Levantarse y empujar hacia atrás", "Tumbarse boca arriba para impedirlo")),
            new Test(
                    "El duelo (kombo)",
                    0,
                    1,
                    rules(false, List.of(new Action(1, "Atrapar el kombo"))),
                    List.of("Agacharse por completo", "Pasar la línea del kombo con el tronco o la cabeza")),
            new Test(
                    "Lucha pie",
                    45,
                    3,
                    rules(
                            false,
                            List.of(
                                    new Action(1, "Sacar del cuadrado"),
                                    new Action(1, "Llegar a la espalda"),
                                    new Action(1, "Derribar"))),
                    List.of("Proyección de gran amplitud")),
            new Test(
                    "Defensa y contraataque de pie",
                    90,
                    5,
                    rules(
                            false,
                            List.of(
                                    new Action(1, "Agarre de espalda"),
                                    new Action(1, "Proyectar"),
                                    new Action(2, "Proyección completa"))),
                    List.of("Súplex", "Agarre de cabeza")),
            new Test(
                    "Defensa y contraataque en suelo",
                    90,
                    16,
                    rules(
                            true,
                            List.of(
                                    new Action(2, "Inversión"),
                                    new Action(3, "Inmovilización lateral"),
                                    new Action(4, "Montada"),
                                    new Action(4, "Montada trasera"),
                                    new Action(
                                            5,
                                            "Juji gatame",
                                            Repeat.FREE,
                                            List.of(),
                                            List.of("Inmovilización lateral", "Montada", "Montada trasera")))),
                    List.of("Estrangulación", "Luxación no puntuable")),
            new Test(
                    "Proyección y suelo",
                    120,
                    8,
                    rules(
                            true,
                            List.of(
                                    new Action(2, "Proyección completa"),
                                    new Action(1, "Proyección incompleta"),
                                    new Action(2, "Inmovilización 5 s"))),
                    List.of("Súplex", "Agarre de cabeza")));

    /** Each test's rulebook PDF (Raul, 2026-12-14), so an exported package carries them. */
    static final Map<String, String> RULEBOOKS = Map.of(
            "Suelo (pañuelo)", "1.1 Suelo - Quitar el pañuelo (5-7 anos).pdf",
            "El duelo (kombo)", "1.2 El duelo - Atrapar el kombo (5-7 anos).pdf",
            "Lucha pie", "1.3 Lucha de pie (5-7 anos).pdf",
            "Defensa y contraataque de pie", "2.1 Defensa y contraataque de pie (8-10 anos).pdf",
            "Defensa y contraataque en suelo", "2.2 Defensa y contraataque en suelo (8-10 anos).pdf",
            "Proyección y suelo", "3.2 Defensa y contraataque en proyeccion y suelo (11-13 anos).pdf");

    static final List<Band> BANDS = List.of(
            new Band("4-7 años", 4, 7, 12, 1, List.of("Suelo (pañuelo)", "El duelo (kombo)", "Lucha pie")),
            new Band(
                    "8-10 años",
                    8,
                    10,
                    8,
                    2,
                    List.of("Defensa y contraataque de pie", "Defensa y contraataque en suelo")),
            new Band("11-13 años", 11, 13, 4, 3, List.of("Proyección y suelo")));

    static final int MATS = 3;
    static final List<String> CLUBS = List.of("C.D. Ejemplo Navidad", "Escuela Marcial Norte", "Club Budo Sur");

    private static final List<String> NAMES = List.of(
            "Lucía", "Hugo", "Martina", "Mateo", "Sofía", "Leo", "Julia", "Pablo", "Alba", "Daniel", "Noa", "Mario");
    private static final List<String> LAST_NAMES =
            List.of("García", "Martín", "López", "Sánchez", "Pérez", "Gómez", "Ruiz", "Díaz", "Moreno", "Romero");

    private final VerifiedAccounts accounts;
    private final NewEventService newEvents;
    private final EventService events;
    private final EventRepository eventRepository;
    private final EventStaffRepository staff;
    private final MatRepository mats;
    private final EventCategoryRepository categories;
    private final OrganizationRepository clubs;
    private final EventOrganizationRepository eventClubs;
    private final ParticipantRepository participants;
    private final EventAccess access;
    private final EventOptionsService options;
    private final RulebookService rulebooks;

    ChristmasTrophy(
            VerifiedAccounts accounts,
            NewEventService newEvents,
            EventService events,
            EventRepository eventRepository,
            EventStaffRepository staff,
            MatRepository mats,
            EventCategoryRepository categories,
            OrganizationRepository clubs,
            EventOrganizationRepository eventClubs,
            ParticipantRepository participants,
            EventAccess access,
            EventOptionsService options,
            RulebookService rulebooks) {
        this.accounts = accounts;
        this.newEvents = newEvents;
        this.events = events;
        this.eventRepository = eventRepository;
        this.staff = staff;
        this.mats = mats;
        this.categories = categories;
        this.clubs = clubs;
        this.eventClubs = eventClubs;
        this.participants = participants;
        this.access = access;
        this.options = options;
        this.rulebooks = rulebooks;
    }

    /**
     * What the scenarios play with. {@code people}: each band's children by name, in the order they were entered;
     * {@code mats} and {@code mat managers} by mat number.
     */
    record Trophy(
            UUID eventId,
            UUID helper,
            Map<Integer, UUID> mats,
            Map<Integer, UUID> matManagers,
            Map<String, UUID> categories,
            Map<String, UUID> tests,
            Map<String, List<UUID>> people) {}

    static String accounts() {
        return "club1, ayudante1, ayudante2 (solo podios), arbitro1-" + MATS + " (password = username)";
    }

    /** {@code extra} more children in each band than the groups of the day test need, to make groups by hand. */
    Trophy setUp(ScenarioContext ctx, int extra) {
        var now = ctx.now().toInstant();
        var club = accounts.club("club1", CLUBS.getFirst(), "G12345674");
        var eventId = newEvents
                .create(club, new NewEventRequest("XIV Trofeo de Navidad", ctx.today(), "TAMBO", 0, null, true, false))
                .eventId();
        // Its own age bands below, in place of «Todas las edades».
        categories.deleteAll(categories.findByEventIdOrderByMinAge(eventId));
        var testIds = addTests(eventId);
        // As the real one is set up: wildcards, and from the third down every child is a bronze (Raul, 2026-12-09:
        // the fifth of a group of 5 too; groups have at most 5).
        options.set(
                eventId,
                new EventOptions(
                        true,
                        false,
                        true,
                        false,
                        new PodiumRules(
                                1,
                                1,
                                3,
                                PodiumRules.DEFAULT.tie(),
                                PodiumRules.DEFAULT.criteria(),
                                PodiumRules.DEFAULT.fallback())));
        var helper = accounts.helper("ayudante1");
        staff.save(new EventStaff(eventId, helper, EventRole.GROUPER));
        // The medal table: sees the podiums and nothing else.
        var podiums = accounts.helper("ayudante2");
        staff.save(new EventStaff(eventId, podiums, EventRole.GROUPER));
        staff.flush();
        access.setPermissions(eventId, podiums, Set.of(EventPermission.PODIUMS));
        var matIds = new HashMap<Integer, UUID>();
        var matManagers = new HashMap<Integer, UUID>();
        for (int number = 1; number <= MATS; number++) {
            var matManager = accounts.helper("arbitro" + number);
            staff.save(new EventStaff(eventId, matManager, EventRole.MAT_MANAGER));
            matIds.put(number, mats.save(new Mat(eventId, number, matManager)).getId());
            matManagers.put(number, matManager);
        }
        var clubIds = CLUBS.stream()
                .map(name -> eventClubs
                        .save(new EventOrganization(eventId, clubs.named(club, name, null, now)))
                        .getId())
                .toList();
        var random = new Random(2026);
        var categoryIds = new HashMap<String, UUID>();
        var people = new HashMap<String, List<UUID>>();
        for (var band : BANDS) {
            var category = new EventCategory(eventId, band.name(), band.minAge(), band.maxAge());
            category.setTestIds(band.tests().stream().map(testIds::get).toList());
            category.setGroups(EventCategory.NEW_MIN_GROUP_SIZE, EventCategory.NEW_MAX_GROUP_SIZE, false);
            var categoryId = categories.save(category).getId();
            categoryIds.put(band.name(), categoryId);
            var children = new ArrayList<UUID>();
            for (int i = 0; i < band.size() + extra; i++) {
                children.add(participants
                        .save(child(ctx, eventId, categoryId, band, clubIds, random))
                        .getId());
            }
            people.put(band.name(), children);
        }
        return new Trophy(eventId, helper, matIds, matManagers, categoryIds, testIds, people);
    }

    // Test name → its id in the event.
    private HashMap<String, UUID> addTests(UUID eventId) {
        var event = events.get(eventId);
        for (var test : TESTS) {
            var added = Modality.addTest(
                    event, test.name(), new FormatRules(test.seconds(), test.limit()), test.scoring(), null);
            var reasons = new ArrayList<>(test.forbidden());
            reasons.addAll(ALWAYS_FORBIDDEN);
            added.setWarningReasons(reasons, false);
        }
        var saved = eventRepository.saveAndFlush(event);
        var ids = new HashMap<String, UUID>();
        saved.tests().forEach(t -> ids.put(t.getName(), t.getId()));
        RULEBOOKS.forEach((test, file) -> rulebooks.putTest(eventId, ids.get(test), file, pdf(file)));
        return ids;
    }

    private static byte[] pdf(String file) {
        try (var in = ChristmasTrophy.class.getResourceAsStream("trofeo/" + file)) {
            if (in == null) {
                throw new IllegalStateException("Missing rulebook " + file);
            }
            return in.readAllBytes();
        } catch (IOException e) {
            throw new UncheckedIOException(e);
        }
    }

    private static Participant child(
            ScenarioContext ctx, UUID eventId, UUID categoryId, Band band, List<UUID> clubIds, Random random) {
        var age = band.minAge() + random.nextInt(band.maxAge() - band.minAge() + 1);
        var participant = new Participant(eventId, ctx.now().toInstant());
        participant.update(
                NAMES.get(random.nextInt(NAMES.size())),
                LAST_NAMES.get(random.nextInt(LAST_NAMES.size())) + " "
                        + LAST_NAMES.get(random.nextInt(LAST_NAMES.size())),
                ctx.today().minusYears(age).minusDays(random.nextInt(360)),
                null,
                true,
                categoryId);
        participant.setSex(random.nextBoolean() ? Sex.FEMALE : Sex.MALE);
        participant.setOrganizationId(clubIds.get(random.nextInt(clubIds.size())));
        return participant;
    }

    /** Warnings give nothing and nobody is disqualified by them; the last to score first where the rulebook says. */
    private static ScoringRules rules(boolean lastToScore, List<Action> actions) {
        return new ScoringRules(
                actions,
                List.of(0),
                0,
                0,
                true,
                false,
                false,
                List.of(),
                lastToScore ? List.of(Tiebreak.LAST_TO_SCORE, Tiebreak.MAT_MANAGER) : List.of(Tiebreak.MAT_MANAGER),
                List.of());
    }
}
