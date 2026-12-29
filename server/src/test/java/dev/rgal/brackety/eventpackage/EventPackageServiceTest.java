package dev.rgal.brackety.eventpackage;

import static org.assertj.core.api.Assertions.assertThat;
import static org.assertj.core.api.Assertions.assertThatThrownBy;
import static org.assertj.core.api.Assertions.tuple;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.put;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.status;

import dev.rgal.brackety.auth.account.ProfileType;
import dev.rgal.brackety.event.EventAccess;
import dev.rgal.brackety.event.EventApiTest;
import dev.rgal.brackety.event.EventCategory;
import dev.rgal.brackety.event.EventPermission;
import dev.rgal.brackety.event.EventRole;
import dev.rgal.brackety.event.RulebookService;
import dev.rgal.brackety.event.TestSports;
import dev.rgal.brackety.event.sport.SportCatalog;
import dev.rgal.brackety.participant.Participant;
import dev.rgal.brackety.participant.ParticipantRepository;
import dev.rgal.brackety.setup.EventSetupApiTest;
import java.nio.charset.StandardCharsets;
import java.nio.file.Files;
import java.nio.file.Path;
import java.util.EnumSet;
import java.util.List;
import java.util.Random;
import java.util.UUID;
import java.util.function.Consumer;
import org.junit.jupiter.api.BeforeEach;
import org.junit.jupiter.api.Test;
import org.junit.jupiter.api.io.TempDir;
import org.springframework.beans.factory.annotation.Autowired;
import tools.jackson.databind.JsonNode;
import tools.jackson.databind.json.JsonMapper;
import tools.jackson.databind.node.ObjectNode;

// The demo event (5 mats with mat managers, 9 categories, the 4 oldest by teams) with yoseikan-f1 style participants.
class EventPackageServiceTest extends EventApiTest {

    private static final List<String> NAMES = List.of("Lucía", "Hugo", "Martina", "Mateo", "Sofía", "Álvaro");
    private static final int[] AGES = {4, 6, 7, 9, 10, 12, 13, 15, 15, 17, 22, 30};
    private static final int PARTICIPANTS = 24;
    private static final int STAFF = 8;

    @Autowired
    SportCatalog sports;

    @Autowired
    EventPackageService packages;

    @Autowired
    ParticipantRepository participants;

    @Autowired
    JsonMapper json;

    @Autowired
    RulebookService rulebooks;

    @Autowired
    EventAccess access;

    @BeforeEach
    void yoseikanParticipantsAndOwnSettings() {
        var random = new Random(2027);
        var teamCategory = categoryId("15-16");
        var today = clock.instant().atZone(clock.getZone()).toLocalDate();
        for (int i = 0; i < PARTICIPANTS; i++) {
            var age = AGES[i % AGES.length];
            var participant = new Participant(eventId, clock.instant());
            participant.update(
                    NAMES.get(random.nextInt(NAMES.size())),
                    "García Muñoz " + i,
                    today.minusYears(age).minusDays(random.nextInt(360)),
                    i % 5 == 0 ? null : Math.min(195, 95 + age * 6),
                    age < 18,
                    // A 13-year-old moved up to the team category.
                    age == 13 ? teamCategory : null);
            participants.save(participant);
        }
        jdbc.sql("update event set attendance_points = 5").update();
        jdbc.sql("update modality set changeover_seconds = 20").update();
        jdbc.sql("update modality_rules set match_seconds = 90, points_limit = 12 where format = 'INDIVIDUAL'")
                .update();
        jdbc.sql("update mat set mat_manager_account_id = null where number = 5")
                .update();
    }

    @Test
    void roundTripIntoAnEmptyDatabaseKeepsEverythingButIds() {
        jdbc.sql("insert into event_staff_name (event_id, account_id, name) values (?, ?, 'Juan Pérez')")
                .params(eventId, accountId("arbitro1"))
                .update();
        rulebooks.put(eventId, "Reglamento F1.pdf", "%PDF-1.7 tambo".getBytes(StandardCharsets.US_ASCII));
        jdbc.sql("update event_category set min_group_size = 3, max_group_size = 5, return_leg = true"
                        + " where name = '7-8'")
                .update();
        var exported = packages.export(eventId, accountId("club1"));
        var file = json.writeValueAsBytes(exported);
        emptyDatabase();

        var loaded = packages.export(packages.load(file).eventId(), accountId("club1"));

        assertThat(loaded.event()).isEqualTo(exported.event());
        assertThat(loaded.owner()).isEqualTo(exported.owner());
        assertThat(loaded.staff()).isEqualTo(exported.staff()).hasSize(STAFF);
        assertThat(loaded.staffNames()).containsExactly(new EventPackage.StaffName("arbitro1", "Juan Pérez"));
        assertThat(loaded.categories()).isEqualTo(exported.categories()).hasSize(9);
        assertThat(loaded.categories()).filteredOn(c -> c.teamSize() != null).hasSize(4);
        assertThat(loaded.categories())
                .filteredOn(c -> c.name().equals("7-8"))
                .singleElement()
                .satisfies(c ->
                        assertThat(List.of(c.minGroupSize(), c.maxGroupSize())).containsExactly(3, 5))
                .satisfies(c -> assertThat(c.returnLeg()).isTrue());
        assertThat(loaded.mats()).isEqualTo(exported.mats()).hasSize(5);
        assertThat(loaded.mats().get(4).matManagerUsername()).isNull();
        assertThat(loaded.participants()).isEqualTo(exported.participants()).hasSize(PARTICIPANTS);
        assertThat(loaded.participants())
                .filteredOn(p -> "15-16".equals(p.categoryName()))
                .hasSize(2);
        assertThat(count("event")).isOne();
        // The mat managers on the laptop read the same rulebook.
        assertThat(loaded.rulebook()).isEqualTo(exported.rulebook());
        assertThat(loaded.rulebook().fileName()).isEqualTo("Reglamento F1.pdf");
    }

    @Test
    void aClubsOwnSportAndATestsSportAndTiesTravel() {
        var created = sports.create(accountId("club1"), "Curling");
        jdbc.sql("update event set sport_version_id = ?")
                .params(created.getId())
                .update();
        jdbc.sql("update modality set sport_code = ?, tie_rules = ?::jsonb")
                .params(created.code(), "{\"firsts\":1,\"seconds\":1,\"thirds\":2,\"tie\":\"SHARE\",\"criteria\":[]}")
                .update();
        var exported = packages.export(eventId, accountId("club1"));
        var file = json.writeValueAsBytes(exported);
        emptyDatabase();
        jdbc.sql("delete from sport_template_version where template_id in"
                        + " (select id from sport_template where owner_account_id is not null)")
                .update();
        jdbc.sql("delete from sport_template where owner_account_id is not null")
                .update();

        var loaded = packages.export(packages.load(file).eventId(), accountId("club1"));

        assertThat(loaded.event()).isEqualTo(exported.event());
        assertThat(loaded.event().ownSports()).hasSize(1);
        assertThat(loaded.league().discipline()).isEqualTo(created.code());
    }

    @Test
    void theClubsChoicesInStaffTravelAndAHelperCanMatManagerOnTheLaptop() {
        access.setPermissions(
                eventId, accountId("ayudante1"), EnumSet.of(EventPermission.VIEW, EventPermission.OWN_MAT));
        access.setPermissions(eventId, accountId("arbitro5"), EnumSet.noneOf(EventPermission.class));
        jdbc.sql("update mat set mat_manager_account_id = ? where number = 5")
                .param(accountId("ayudante1"))
                .update();
        var exported = packages.export(eventId, accountId("club1"));
        assertThat(exported.staffPermissions())
                .containsExactly(
                        new EventPackage.StaffPermissions("arbitro5", EnumSet.noneOf(EventPermission.class)),
                        new EventPackage.StaffPermissions(
                                "ayudante1", EnumSet.of(EventPermission.VIEW, EventPermission.OWN_MAT)));
        var file = json.writeValueAsBytes(exported);
        emptyDatabase();

        var loaded = packages.load(file).eventId();

        assertThat(access.permissions(loaded, accountId("ayudante1"), access.roles(loaded, accountId("ayudante1"))))
                .containsExactlyInAnyOrder(EventPermission.VIEW, EventPermission.OWN_MAT);
        assertThat(access.has(loaded, accountId("arbitro5"), EventPermission.OWN_MAT))
                .isFalse();
        // Nobody else was chosen for: they keep their role's defaults.
        assertThat(access.has(loaded, accountId("arbitro1"), EventPermission.OWN_MAT))
                .isTrue();
        assertThat(packages.export(loaded, accountId("club1")).mats().get(4).matManagerUsername())
                .isEqualTo("ayudante1");
    }

    @Test
    void createsTheStaffAccountsVerifiedWithRandomPasswords() {
        var file = exportFile();
        emptyDatabase();

        var created = packages.load(file).newAccounts();

        assertThat(count("account")).isEqualTo(STAFF);
        assertThat(created).hasSize(STAFF);
        var matManager = created.stream()
                .filter(a -> a.username().equals("arbitro1"))
                .findFirst()
                .orElseThrow();
        assertThat(matManager.roles()).isEqualTo("MAT_MANAGER");
        assertThat(matManager.mats()).isEqualTo("1");
        assertThat(matManager.password())
                .hasSize(StaffPasswords.LENGTH)
                .matches("[" + StaffPasswords.ALPHABET + "]+")
                .doesNotContain("l", "1", "o", "0");
        assertThat(auth.login("arbitro1", matManager.password(), "127.0.0.1").emailVerified())
                .isTrue();
        assertThatThrownBy(() -> auth.login("arbitro1", "arbitro1", "127.0.0.1"));
        assertThat(created).extracting(LoadedPackage.NewAccount::password).doesNotHaveDuplicates();
        assertThat(jdbc.sql("select organization_name from profile p join account a on a.id = p.account_id"
                                + " where a.email = 'club1' and p.type = 'CLUB'")
                        .query(String.class)
                        .single())
                .isEqualTo("Club Demo Yoseikan");
    }

    @Test
    void theStaffCanGetTheirUsernameAsPassword() {
        var file = exportFile();
        emptyDatabase();

        var created = packages.load(file, true).newAccounts();

        assertThat(created)
                .hasSize(STAFF)
                .allSatisfy(a -> assertThat(a.password()).isEqualTo(a.username()));
        assertThat(auth.login("arbitro1", "arbitro1", "127.0.0.1").accessToken())
                .isNotBlank();
    }

    @Test
    void aResetWipesTheEventAndLoadsThePackageAgainKeepingTheAccounts(@TempDir Path dir) throws Exception {
        var file = Files.write(dir.resolve("f1.brackety"), exportFile());
        var reset = new EventPackageReset(packages, jdbc, file.toString());
        var extra = new Participant(eventId, clock.instant());
        extra.update("Nuevo", "Prueba", java.time.LocalDate.of(2020, 1, 1), 120, true);
        participants.save(extra);
        jdbc.sql("update event set name = 'Cambiado'").update();
        report("ERROR", null);
        report("EVENT", eventId);
        jdbc.sql("""
                        insert into event_draft (id, account_id, title, content, updated_at)
                        select gen_random_uuid(), id, 'Sin acabar', '{}', now() from account limit 1""").update();
        var accountsBefore = count("account");

        assertThat(reset.packageName()).contains("f1.brackety");
        var newEvent = reset.reset();

        assertThat(newEvent).isNotEqualTo(eventId);
        assertThat(count("event")).isOne();
        assertThat(count("league")).isOne();
        assertThat(count("participant")).isEqualTo(PARTICIPANTS);
        assertThat(jdbc.sql("select name from event").query(String.class).single())
                .isNotEqualTo("Cambiado");
        // Same accounts, same passwords.
        assertThat(count("account")).isEqualTo(accountsBefore);
        assertThat(auth.login("arbitro1", "arbitro1", "127.0.0.1").accessToken())
                .isNotBlank();
        assertThat(count("event_draft")).isZero();
        // The users' reports stay, without the event that went.
        assertThat(count("report where event_id is null")).isEqualTo(2);
    }

    private void report(String type, UUID event) {
        jdbc.sql("""
                        insert into report (id, type, reason, description, event_id, status, created_at, updated_at)
                        values (gen_random_uuid(), ?, 'No carga', 'En blanco', ?, 'OPEN', now(), now())""").param(1, type).param(2, event, java.sql.Types.OTHER).update();
    }

    @Test
    void withoutAPackageThereIsNothingToResetTo() {
        var reset = new EventPackageReset(packages, jdbc, "");

        assertThat(reset.packageName()).isEmpty();
        assertThatThrownBy(reset::reset).isInstanceOf(IllegalStateException.class);
        assertThat(count("event")).isOne();
    }

    @Test
    void reusesAnAccountThatAlreadyExists() {
        var file = exportFile();
        emptyDatabase();
        auth.register(registration("ayudante1", ProfileType.HELPER, "es"));

        var created = packages.load(file).newAccounts();

        assertThat(count("account")).isEqualTo(STAFF);
        assertThat(auth.login("ayudante1", PASSWORD, "127.0.0.1").accessToken()).isNotBlank();
        assertThat(created)
                .extracting(LoadedPackage.NewAccount::username)
                .hasSize(STAFF - 1)
                .doesNotContain("ayudante1");
    }

    @Test
    void refusedWhenTheDatabaseHasAnEvent() {
        var file = exportFile();

        assertThatThrownBy(() -> packages.load(file))
                .isInstanceOf(InvalidEventPackageException.class)
                .hasMessageContaining("already has an event");
        assertThat(count("event")).isOne();
        assertThat(count("participant")).isEqualTo(PARTICIPANTS);
    }

    @Test
    void aVersion2FileWithMultigroupStillLoads() {
        var file = edit(root -> {
            root.put("schemaVersion", 2);
            root.withObject("event").put("maxGroupsPerMat", 2);
        });
        emptyDatabase();

        assertThat(packages.load(file).eventId()).isNotNull();
    }

    // The laptop scores grappling as grappling: the rules and each category's length travel (schema 4).
    @Test
    void aGrapplingEventTravelsWithItsRulesAndLengths() {
        jdbc.sql("update modality set scoring = ?::jsonb where event_id = ?")
                .params(json.writeValueAsString(TestSports.GRAPPLING), eventId)
                .update();
        jdbc.sql("update event_category set match_seconds = 240 where event_id = ? and name = '7-8'")
                .param(eventId)
                .update();
        var exported = packages.export(eventId, accountId("club1"));
        emptyDatabase();

        var loaded =
                packages.export(packages.load(json.writeValueAsBytes(exported)).eventId(), accountId("club1"));

        assertThat(loaded.event().scoring()).isEqualTo(TestSports.GRAPPLING);
        assertThat(loaded.categories())
                .filteredOn(c -> c.name().equals("7-8"))
                .singleElement()
                .extracting(EventPackage.Category::matchSeconds)
                .isEqualTo(240);
    }

    // docs/producto/asistente-eventos.md: a category's own variant of a test goes with its category.
    @Test
    void aCategorysVariantTravelsWithItsCategory() throws Exception {
        call(
                        put("/api/v1/events/" + eventId + "/tests").content("""
                        {"tests":[{"name":"Suelo","matchSeconds":60,"pointsLimit":0,"scoring":%s,"format":%s,
                          "plays":[{"categoryId":"%s","matchSeconds":30},{"categoryId":"%s"}]}]}""".formatted(
                                        EventSetupApiTest.SCORING,
                                        EventSetupApiTest.FORMAT,
                                        categoryId("7-8"),
                                        categoryId("9-10"))),
                        "club1")
                .andExpect(status().isOk());
        var exported = packages.export(eventId, accountId("club1"));
        emptyDatabase();

        var loaded =
                packages.export(packages.load(json.writeValueAsBytes(exported)).eventId(), accountId("club1"));

        assertThat(loaded.event().tests()).isEqualTo(exported.event().tests());
        assertThat(loaded.event().tests())
                .extracting(EventPackage.TestEntry::category, EventPackage.TestEntry::matchSeconds)
                .containsExactly(tuple(null, 60), tuple("7-8", 30));
        assertThat(loaded.categories())
                .filteredOn(c -> List.of("7-8", "9-10").contains(c.name()))
                .extracting(EventPackage.Category::tests)
                .containsExactly(List.of("Suelo"), List.of("Suelo"));
    }

    @Test
    void aVersion3FileWithoutRulesLoadsAsTambo() {
        var file = edit(root -> {
            root.put("schemaVersion", 3);
            root.withObject("event").remove("scoring");
            root.get("categories").forEach(c -> ((ObjectNode) c).remove("matchSeconds"));
        });
        emptyDatabase();

        var loaded = packages.export(packages.load(file).eventId(), accountId("club1"));

        assertThat(loaded.event().scoring()).isEqualTo(TestSports.TAMBO);
    }

    @Test
    void aFileFromBeforeSharedMatsKeepsTheTeamsOnTheFreeMats() {
        var file = edit(root -> {
            root.withObject("event").remove("sharedMats");
            root.get("categories").forEach(c -> ((ObjectNode) c).remove("matMode"));
        });
        emptyDatabase();

        var loaded = packages.export(packages.load(file).eventId(), accountId("club1"));

        assertThat(loaded.event().sharedMats()).isTrue();
        assertThat(loaded.categories())
                // The file leaves out OWN, the default.
                .allSatisfy(c ->
                        assertThat(c.matMode()).isEqualTo(c.teamSize() == null ? null : EventCategory.MatMode.SHARED));
        assertThat(loaded.categories()).anyMatch(c -> c.teamSize() == null);
        assertThat(loaded.categories()).anyMatch(c -> c.teamSize() != null);
    }

    @Test
    void aFileFromBeforeMatManagersKeepsEachMatsManager() {
        var current = edit(root -> {});
        var old = new String(current, StandardCharsets.UTF_8)
                .replace("\"matManagerUsername\"", "\"refereeUsername\"")
                .replace("\"MAT_MANAGER\"", "\"REFEREE\"")
                .replace("\"MAT_MANAGER_DECISION\"", "\"REFEREE_DECISION\"");
        assertThat(old).contains("\"refereeUsername\"").contains("\"REFEREE\"");
        emptyDatabase();

        var loaded = packages.export(
                packages.load(old.getBytes(StandardCharsets.UTF_8)).eventId(), accountId("club1"));

        assertThat(loaded.mats())
                .extracting(EventPackage.MatEntry::matManagerUsername)
                .containsExactly("arbitro1", "arbitro2", "arbitro3", "arbitro4", null);
        assertThat(loaded.staff()).anyMatch(s -> s.role() == EventRole.MAT_MANAGER);
    }

    @Test
    void refusesAnUnknownSchemaVersion() {
        var unknown = EventPackage.SCHEMA_VERSION + 1;
        var file = edit(root -> root.put("schemaVersion", unknown));
        emptyDatabase();

        assertThatThrownBy(() -> packages.load(file)).hasMessageContaining("unknown schemaVersion " + unknown);
    }

    @Test
    void invalidContentIsRefusedNamingTheRowAndNothingIsWritten() {
        var last = PARTICIPANTS - 1;
        var cases = List.<Case>of(
                new Case(
                        r -> participant(r, last).put("categoryName", "Senior"),
                        "participants[" + last + "].categoryName"),
                new Case(
                        r -> participant(r, 0).put("birthDate", "2025-01-01").put("guardianConsent", false),
                        "participants[0]: a minor"),
                new Case(r -> participant(r, 1).put("firstName", " "), "participants[1].firstName"),
                new Case(r -> participant(r, 2).put("birthDate", "2020-13-40"), "participants[2].birthDate"),
                new Case(r -> mat(r, 1).put("number", 1), "mats: numbers"),
                new Case(r -> mat(r, 0).put("matManagerUsername", "ayudante1"), "mats[0].matManagerUsername"),
                new Case(r -> chosen(r, "arbitro1"), "mats[0].matManagerUsername"),
                new Case(r -> chosen(r, "club1"), "staffPermissions[0].username"),
                new Case(r -> r.withObject("owner").put("username", "arbitro1"), "owner: must be in staff"),
                new Case(r -> r.withObject("event").put("matchSeconds", 0), "event.matchSeconds"),
                new Case(r -> ((ObjectNode) r.get("categories").get(0)).put("teamSize", 3), "categories[0]"),
                new Case(r -> ((ObjectNode) r.get("categories").get(1)).put("minGroupSize", 6), "categories[1]"));
        var files = cases.stream().map(c -> edit(c.change())).toList();
        emptyDatabase();

        for (int i = 0; i < cases.size(); i++) {
            var file = files.get(i);
            assertThatThrownBy(() -> packages.load(file))
                    .isInstanceOf(InvalidEventPackageException.class)
                    .hasMessageContaining(cases.get(i).message())
                    .hasMessageNotContainingAny(NAMES.toArray(String[]::new));
        }
        assertThat(count("account") + count("event") + count("participant")).isZero();
    }

    @Test
    void theStartupLoaderLoadsTheFileOrStopsWithTheReason(@TempDir Path dir) throws Exception {
        var file = Files.write(dir.resolve("f1.brackety"), exportFile());
        var credentials = dir.resolve("credentials.txt");
        var loader = new EventPackageLoader(packages, file.toString(), credentials.toString(), false);

        assertThatThrownBy(loader::afterSingletonsInstantiated)
                .isInstanceOf(IllegalStateException.class)
                .hasMessage("Event package f1.brackety not loaded: "
                        + "the database already has an event: a package only loads into an empty one");
        emptyDatabase();
        loader.afterSingletonsInstantiated();
        assertThat(count("participant")).isEqualTo(PARTICIPANTS);
        var lines = Files.readAllLines(credentials);
        assertThat(lines).hasSize(STAFF + 1).first().isEqualTo(EventPackageLoader.CREDENTIALS_HEADER);
        var matManager = lines.stream()
                .filter(l -> l.startsWith("arbitro2;"))
                .findFirst()
                .orElseThrow()
                .split(";");
        assertThat(matManager).hasSize(4);
        assertThat(matManager[1]).isEqualTo("MAT_MANAGER");
        assertThat(matManager[3]).isEqualTo("2");
        assertThat(auth.login("arbitro2", matManager[2], "127.0.0.1").accessToken())
                .isNotBlank();
    }

    @Test
    void theStartupLoaderNeedsTheCredentialsFile(@TempDir Path dir) throws Exception {
        var file = Files.write(dir.resolve("f1.brackety"), exportFile());
        emptyDatabase();

        assertThatThrownBy(new EventPackageLoader(packages, file.toString(), " ", false)::afterSingletonsInstantiated)
                .hasMessageContaining("BRACKETY_PACKAGE_CREDENTIALS is required");
        assertThat(count("account")).isZero();
    }

    private record Case(Consumer<ObjectNode> change, String message) {}

    private byte[] exportFile() {
        return json.writeValueAsBytes(packages.export(eventId, accountId("club1")));
    }

    private byte[] edit(Consumer<ObjectNode> change) {
        var root = (ObjectNode) json.readTree(exportFile());
        change.accept(root);
        return json.writeValueAsBytes(root);
    }

    /** The club takes every permission from this account. */
    private static void chosen(ObjectNode root, String username) {
        var entry = root.putArray("staffPermissions").addObject();
        entry.put("username", username);
        entry.putArray("permissions");
    }

    private static ObjectNode participant(JsonNode root, int index) {
        return (ObjectNode) root.get("participants").get(index);
    }

    private static ObjectNode mat(JsonNode root, int index) {
        return (ObjectNode) root.get("mats").get(index);
    }

    private void emptyDatabase() {
        jdbc.sql("truncate account cascade").update();
    }

    private UUID categoryId(String name) {
        return jdbc.sql("select id from event_category where name = ?")
                .param(name)
                .query(UUID.class)
                .single();
    }
}
