package dev.rgal.brackety.ranking;

import dev.rgal.brackety.event.EventAccess;
import dev.rgal.brackety.event.EventException;
import dev.rgal.brackety.event.EventPermission;
import dev.rgal.brackety.ranking.dto.ExportPresetView;
import dev.rgal.brackety.ranking.dto.ExportRequest;
import java.time.Clock;
import java.util.List;
import java.util.Map;
import java.util.UUID;
import java.util.function.Function;
import java.util.stream.Collectors;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;
import tools.jackson.databind.json.JsonMapper;

/**
 * Each download of the app opens the custom export with its settings (docs/producto/exportaciones-descargas.md): the
 * built-in ones, as the fixed downloads were, or what this person adjusted last time in this event.
 */
@Service
class ExportPresets {

    /** The league ones only in a league. */
    static final List<String> PRESETS =
            List.of("standings", "participants", "matches", "timeline", "league", "league-by-category", "league-pdf");

    private final Exports exports;
    private final Map<String, Sheet<?>> sheets;
    private final LeagueSheet league;
    private final SheetSource source;
    private final EventAccess access;
    private final ExportPresetRepository presets;
    private final JsonMapper json;
    private final Clock clock;

    ExportPresets(
            Exports exports,
            List<Sheet<?>> sheets,
            LeagueSheet league,
            SheetSource source,
            EventAccess access,
            ExportPresetRepository presets,
            JsonMapper json,
            Clock clock) {
        this.exports = exports;
        this.sheets = sheets.stream().collect(Collectors.toMap(Sheet::key, Function.identity()));
        this.league = league;
        this.source = source;
        this.access = access;
        this.presets = presets;
        this.json = json;
        this.clock = clock;
    }

    @Transactional(readOnly = true)
    ExportPresetView get(UUID eventId, UUID accountId, String preset) {
        var builtIn = builtIn(eventId, accountId, preset);
        return presets.findByEventIdAndAccountIdAndPreset(eventId, accountId, preset)
                .map(saved ->
                        new ExportPresetView(preset, true, json.readValue(saved.getConfig(), ExportRequest.class)))
                .orElse(new ExportPresetView(preset, false, builtIn));
    }

    /** Checked as a preview would be, so what is kept can always be downloaded. */
    @Transactional
    ExportPresetView save(UUID eventId, UUID accountId, String preset, ExportRequest request) {
        var builtIn = builtIn(eventId, accountId, preset);
        if (!builtIn.sheet().equals(request.sheet())) {
            throw EventException.invalid(
                    "EXPORT_PRESET_SHEET", "This download is of the sheet " + builtIn.sheet() + ".");
        }
        exports.preview(eventId, accountId, request);
        var saved = presets.findByEventIdAndAccountIdAndPreset(eventId, accountId, preset)
                .orElseGet(() -> new ExportPreset(eventId, accountId, preset));
        saved.update(json.writeValueAsString(request), clock.instant());
        presets.save(saved);
        return new ExportPresetView(preset, true, request);
    }

    @Transactional
    ExportPresetView reset(UUID eventId, UUID accountId, String preset) {
        var builtIn = builtIn(eventId, accountId, preset);
        presets.deleteByEventIdAndAccountIdAndPreset(eventId, accountId, preset);
        return new ExportPresetView(preset, false, builtIn);
    }

    /** As the fixed downloads were: the sheet's built-in columns in its own order; the league's by category. */
    private ExportRequest builtIn(UUID eventId, UUID accountId, String preset) {
        access.require(eventId, accountId, EventPermission.PARTICIPANTS);
        var data = source.load(eventId);
        var sheet = preset.startsWith("league") ? "league" : preset;
        if (!PRESETS.contains(preset) || !Exports.fullExport(data.event()).contains(sheet)) {
            throw EventException.invalid("EXPORT_UNKNOWN_PRESET", "This event has no download " + preset + ".");
        }
        return switch (preset) {
            case "league-by-category", "league-pdf" ->
                new ExportRequest(
                        "league",
                        league.byCategoryColumns(data),
                        LeagueSheet.BY_CATEGORY_TITLES,
                        null,
                        null,
                        "category",
                        null,
                        preset.equals("league-pdf") ? "pdf" : "csv",
                        null,
                        null,
                        null);
            default ->
                new ExportRequest(
                        sheet, columns(sheets.get(sheet), data), null, null, null, null, null, "csv", null, null, null);
        };
    }

    private static <R> List<String> columns(Sheet<R> sheet, SheetData data) {
        return sheet.builtInColumns(data, sheet.rows(data));
    }
}
