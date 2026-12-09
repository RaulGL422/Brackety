package dev.rgal.brackety.scoreboard;

import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.get;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.post;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.jsonPath;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.status;

import dev.rgal.brackety.common.OfflineOpsKeys;
import java.nio.charset.StandardCharsets;
import java.util.List;
import java.util.UUID;
import org.junit.jupiter.api.BeforeEach;
import org.junit.jupiter.api.Test;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.http.HttpHeaders;
import org.springframework.http.MediaType;
import org.springframework.test.web.servlet.ResultActions;

/**
 * The club imports the CSV of a mat manager's device that could not send its queue (docs/modulos/offline.md), signed by
 * that device (docs/producto/panel-club-rediseno.md, 5).
 */
class OfflineImportControllerTest extends ScoreboardApiTest {

    @Autowired
    OfflineOpsKeys keys;

    UUID match;
    UUID matManager;

    @BeforeEach
    void pickMatch() {
        match = match(young, 0, 1);
        matManager = accountId("arbitro1");
    }

    @Test
    void importsInOrderAsTheMatManagerAndASecondImportChangesNothing() throws Exception {
        var csv = signed(row(UUID.randomUUID(), "START", "", "", "09:00:00", 0)
                + row(UUID.randomUUID(), "POINT", "RED", "", "09:00:10", 1)
                + row(UUID.randomUUID(), "WARNING", "BLUE", "\"Agarre; sin soltar\"", "09:00:20", 2));

        importAs("club1", csv)
                .andExpect(status().isOk())
                .andExpect(jsonPath("$.applied").value(3))
                .andExpect(jsonPath("$.duplicates").value(0))
                .andExpect(jsonPath("$.inReview").value(0))
                .andExpect(jsonPath("$.skipped").value(0));
        importAs("club1", csv)
                .andExpect(status().isOk())
                .andExpect(jsonPath("$.applied").value(0))
                .andExpect(jsonPath("$.duplicates").value(3));

        call(get(path(match)), "club1")
                .andExpect(jsonPath("$.red.points").value(1))
                .andExpect(jsonPath("$.timeline.length()").value(3))
                .andExpect(jsonPath("$.timeline[0].actor").value("arbitro1"))
                .andExpect(jsonPath("$.timeline[2].reason").value("Agarre; sin soltar"));
    }

    // After a network cut a device re-sends part of its queue overlapping the last import: the overlap is deduped by
    // opId and the match still ends with the whole set applied once, never double-counted (docs/modulos/offline.md).
    @Test
    void twoImportsThatOverlapCountTheOverlapOnceAndNeverTwice() throws Exception {
        var ids = new UUID[8];
        for (int i = 0; i < ids.length; i++) {
            ids[i] = UUID.randomUUID();
        }
        var ops = new String[8];
        ops[0] = row(ids[0], "START", "", "", "09:00:00", 0);
        for (int i = 1; i < ops.length; i++) {
            ops[i] = row(ids[i], "POINT", i % 2 == 1 ? "RED" : "BLUE", "", "09:00:0" + i, i);
        }

        importAs("club1", signed(ops[0] + ops[1] + ops[2] + ops[3] + ops[4]))
                .andExpect(status().isOk())
                .andExpect(jsonPath("$.applied").value(5))
                .andExpect(jsonPath("$.duplicates").value(0));
        // The second file repeats ops 2-4 (already imported) and adds 5-7.
        importAs("club1", signed(ops[2] + ops[3] + ops[4] + ops[5] + ops[6] + ops[7]))
                .andExpect(status().isOk())
                .andExpect(jsonPath("$.applied").value(3))
                .andExpect(jsonPath("$.duplicates").value(3))
                .andExpect(jsonPath("$.inReview").value(0));

        call(get(path(match)), "club1")
                .andExpect(jsonPath("$.review").doesNotExist())
                .andExpect(jsonPath("$.timeline.length()").value(8))
                .andExpect(jsonPath("$.red.points").value(4))
                .andExpect(jsonPath("$.blue.points").value(3));
    }

    // Rows out of order (knownEvents that no longer match the history) must not be applied silently: the first clash
    // puts the match in review and the rest wait for the club. No wrong score slips through (docs/modulos/offline.md).
    @Test
    void anOutOfOrderFileSendsTheMatchToReviewInsteadOfScoringWrong() throws Exception {
        var start = row(UUID.randomUUID(), "START", "", "", "09:00:00", 0);
        var first = row(UUID.randomUUID(), "POINT", "RED", "", "09:00:10", 1);
        var second = row(UUID.randomUUID(), "POINT", "RED", "", "09:00:20", 2);

        // The point that expected one earlier event arrives before the start that was that event.
        importAs("club1", signed(first + start + second))
                .andExpect(status().isOk())
                .andExpect(jsonPath("$.applied").value(0))
                .andExpect(jsonPath("$.inReview").value(3));

        call(get(path(match)), "club1")
                .andExpect(jsonPath("$.review").exists())
                .andExpect(jsonPath("$.red.points").value(0))
                .andExpect(jsonPath("$.timeline.length()").value(0));
    }

    @Test
    void aClockAdjustmentKeepsItsDeltaThroughTheFile() throws Exception {
        var csv = signed(row(UUID.randomUUID(), "START", "", "", "09:00:00", 0)
                + row(UUID.randomUUID(), "STOP", "", "", "09:00:20", 1)
                + row(UUID.randomUUID(), "CLOCK_ADJUST", "", "", "09:00:25", 2).replace(";;\r\n", ";-10000;\r\n"));

        importAs("club1", csv)
                .andExpect(status().isOk())
                .andExpect(jsonPath("$.applied").value(3));

        call(get(path(match)), "club1")
                .andExpect(jsonPath("$.timeline[2].type").value("CLOCK_ADJUST"))
                .andExpect(jsonPath("$.timeline[2].deltaMs").value(-10000));
    }

    @Test
    void anActionTheDeviceAlreadySentIsADuplicate() throws Exception {
        var sent = UUID.randomUUID();
        call(post(path(match) + "/events").content("""
                                {"type":"START","opId":"%s","at":"2027-03-10T09:00:00Z","knownEvents":0}""".formatted(sent)), "arbitro1")
                .andExpect(status().isOk());

        importAs(
                        "club1",
                        signed(row(sent, "START", "", "", "09:00:00", 0)
                                + row(UUID.randomUUID(), "POINT", "BLUE", "", "09:00:05", 1)))
                .andExpect(jsonPath("$.duplicates").value(1))
                .andExpect(jsonPath("$.applied").value(1));
        call(get(path(match)), "club1").andExpect(jsonPath("$.blue.points").value(1));
    }

    @Test
    void aClashGoesToTheClubsReview() throws Exception {
        importAs("club1", signed(row(UUID.randomUUID(), "START", "", "", "09:00:00", 4)))
                .andExpect(jsonPath("$.inReview").value(1));

        call(get(path(match)), "club1").andExpect(jsonPath("$.review.reason").value("KNOWN_EVENTS"));
    }

    @Test
    void aWrongFileChangesNothing() throws Exception {
        var foreign = signed(row(UUID.randomUUID(), "START", "", "", "09:00:00", 0)
                + "%s;%s;POINT;RED;;2027-03-10T09:00:01Z;1;;;\r\n".formatted(UUID.randomUUID(), UUID.randomUUID()));

        importAs("club1", foreign).andExpect(status().isBadRequest());
        importAs("club1", "opId;matchId\r\n").andExpect(status().isBadRequest());
        importAs("club1", signed("x;y;z\r\n")).andExpect(status().isBadRequest());

        call(get(path(match)), "club1")
                .andExpect(jsonPath("$.timeline.length()").value(0));
    }

    @Test
    void onlyTheClubImports() throws Exception {
        var csv = signed(row(UUID.randomUUID(), "START", "", "", "09:00:00", 0));

        importAs("arbitro1", csv).andExpect(status().isForbidden());
        importAs("ayudante1", csv).andExpect(status().isForbidden());
        importAs(outsider(), PASSWORD, csv).andExpect(status().isNotFound());
        mvc.perform(post(importPath()).contentType("text/csv").content(csv)).andExpect(status().isUnauthorized());
    }

    @Test
    void aFileEditedAfterExportIsRefusedAndChangesNothing() throws Exception {
        var csv = signed(row(UUID.randomUUID(), "START", "", "", "09:00:00", 0)
                + row(UUID.randomUUID(), "POINT", "RED", "", "09:00:10", 1));

        importAs("club1", csv.replace(";POINT;RED;", ";POINT;BLUE;"))
                .andExpect(status().isBadRequest())
                .andExpect(jsonPath("$.code").value("OPS_BAD_SIGNATURE"));
        importAs("club1", csv.replace(matManager.toString() + ";", accountId("arbitro2") + ";"))
                .andExpect(status().isBadRequest());

        call(get(path(match)), "club1")
                .andExpect(jsonPath("$.timeline.length()").value(0));
    }

    @Test
    void theBoardHandsEachDeviceTheKeyOfItsAccount() throws Exception {
        call(get("/api/v1/mats/" + matOf(match) + "/board"), "arbitro1")
                .andExpect(jsonPath("$.offlineKey").value(keys.keyOf(matManager)));
        call(get("/api/v1/mats/" + matOf(match) + "/board"), "club1")
                .andExpect(jsonPath("$.offlineKey").value(keys.keyOf(accountId("club1"))));
    }

    @Test
    void aFileWithoutSignatureIsRefused() throws Exception {
        var v3 = "\uFEFFbrackety-offline-ops;3\r\n" + SignedOpsFile.COLUMNS
                + row(UUID.randomUUID(), "START", "", "", "09:00:00", 0);

        importAs("club1", v3)
                .andExpect(status().isBadRequest())
                .andExpect(jsonPath("$.code").value("OPS_UNSIGNED"));
    }

    @Test
    void theActorColumnCannotNameAnotherMatManager() throws Exception {
        var club = accountId("club1");
        var csv = signed(
                row(UUID.randomUUID(), "START", "", "", "09:00:00", 0).replace(matManager.toString(), club.toString()));

        importAs("club1", csv).andExpect(jsonPath("$.applied").value(1));

        call(get(path(match)), "club1")
                .andExpect(jsonPath("$.timeline[0].actor").value("arbitro1"));
    }

    @Test
    void aMatManagerSignsOnlyTheMatchesOfTheirMat() throws Exception {
        var csv = signedBy(accountId("arbitro2"), row(UUID.randomUUID(), "START", "", "", "09:00:00", 0));

        importAs("club1", csv)
                .andExpect(status().isBadRequest())
                .andExpect(jsonPath("$.code").value("OPS_OTHER_MAT"));
    }

    @Test
    void someoneWhoCannotScoreCannotSign() throws Exception {
        var csv = signedBy(accountId("ayudante1"), row(UUID.randomUUID(), "START", "", "", "09:00:00", 0));

        importAs("club1", csv)
                .andExpect(status().isBadRequest())
                .andExpect(jsonPath("$.code").value("OPS_NOT_STAFF"));
    }

    @Test
    void anActionFarFromTheEventsTimeIsRefused() throws Exception {
        startedAtNine();

        for (var time : List.of("11:00:00", "08:45:00")) {
            importAs("club1", signed(row(UUID.randomUUID(), "START", "", "", time, 0)))
                    .andExpect(status().isBadRequest())
                    .andExpect(jsonPath("$.code").value("OPS_OUT_OF_TIME"));
        }
    }

    // A device without network keeps its clock a few minutes off: its file still goes in.
    @Test
    void aDeviceClockAFewMinutesOffIsAccepted() throws Exception {
        startedAtNine();
        var csv = signed(row(UUID.randomUUID(), "START", "", "", "08:55:00", 0)
                + row(UUID.randomUUID(), "POINT", "RED", "", "09:05:00", 1));

        importAs("club1", csv)
                .andExpect(status().isOk())
                .andExpect(jsonPath("$.applied").value(2));
    }

    // A match of a category that spreads its matches has no mat: any mat manager may have played it.
    @Test
    void aMatManagerSignsAMatchOfTheSharedMats() throws Exception {
        jdbc.sql("update fight_match set mat_id = null where id = ?")
                .param(match)
                .update();
        var csv = signedBy(accountId("arbitro2"), row(UUID.randomUUID(), "START", "", "", "09:00:00", 0));

        importAs("club1", csv)
                .andExpect(status().isOk())
                .andExpect(jsonPath("$.applied").value(1));
        call(get(path(match)), "club1")
                .andExpect(jsonPath("$.timeline[0].actor").value("arbitro2"));
    }

    private void startedAtNine() {
        jdbc.sql("update event set started_at = ?::timestamptz")
                .param("2027-03-10T09:00:00Z")
                .update();
    }

    @Test
    void aHugeBodyIsRefusedBeforeItIsRead() throws Exception {
        var huge = "brackety-offline-ops;4;%s;00\r\n".formatted(matManager)
                + SignedOpsFile.COLUMNS
                + row(UUID.randomUUID(), "START", "", "", "09:00:00", 0).repeat(120_000);

        importAs(outsider(), PASSWORD, huge)
                .andExpect(status().isContentTooLarge())
                .andExpect(jsonPath("$.status").value(413));
        importAs("club1", huge).andExpect(status().isContentTooLarge());

        call(get(path(match)), "club1")
                .andExpect(jsonPath("$.timeline.length()").value(0));
    }

    private String row(UUID opId, String type, String side, String reason, String time, int knownEvents) {
        return "%s;%s;%s;%s;%s;2027-03-10T%sZ;%d;%s;;\r\n"
                .formatted(opId, match, type, side, reason, time, knownEvents, matManager);
    }

    /** The file arbitro1's device exports: signed with its key. */
    private String signed(String rows) {
        return signedBy(matManager, rows);
    }

    private String signedBy(UUID account, String rows) {
        return SignedOpsFile.of(keys, account, rows);
    }

    private String importPath() {
        return "/api/v1/events/" + eventId + "/offline-ops/import";
    }

    private ResultActions importAs(String username, String csv) throws Exception {
        return importAs(username, username, csv);
    }

    private ResultActions importAs(String username, String password, String csv) throws Exception {
        var token = auth.login(username, password, "127.0.0.1").accessToken();
        return mvc.perform(post(importPath())
                .header(HttpHeaders.AUTHORIZATION, "Bearer " + token)
                .contentType(new MediaType("text", "csv"))
                .content(csv.getBytes(StandardCharsets.UTF_8)));
    }
}
