package dev.rgal.brackety.ranking;

import dev.rgal.brackety.event.Event;
import dev.rgal.brackety.event.EventAccess;
import dev.rgal.brackety.event.EventException;
import dev.rgal.brackety.event.EventKind;
import dev.rgal.brackety.event.EventPermission;
import dev.rgal.brackety.event.EventRole;
import dev.rgal.brackety.event.EventService;
import dev.rgal.brackety.ranking.dto.ExportAuditEntry;
import dev.rgal.brackety.ranking.dto.ExportPreview;
import dev.rgal.brackety.ranking.dto.ExportRequest;
import dev.rgal.brackety.ranking.dto.ExportSheet;
import java.time.Clock;
import java.time.LocalDateTime;
import java.time.format.DateTimeFormatter;
import java.util.LinkedHashMap;
import java.util.List;
import java.util.Locale;
import java.util.Map;
import java.util.UUID;
import java.util.function.Function;
import java.util.stream.Collectors;
import java.util.stream.Stream;
import org.springframework.beans.factory.annotation.Value;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

/**
 * The event's sheets, as the full export writes them or as the club asks (docs/producto/exportaciones.md): the
 * columns it picks, in its order and with its titles, the rows it filters, sorted by what it says, in one file or one
 * per value of a column. The club and whoever has the Participants permission; the personal columns, only with
 * Personal data.
 */
@Service
class Exports {

    static final int PREVIEW_ROWS = 20;
    /** The sheets of the full export, in its order. */
    static final List<String> FULL_EXPORT =
            List.of("participants", "categories", "mats", "groups", "matches", "timeline", "standings", "league");

    static final String CSV = "text/csv;charset=UTF-8";
    static final String ZIP = "application/zip";
    private static final DateTimeFormatter TIME = DateTimeFormatter.ofPattern("HH:mm");

    /**
     * A file to hand over: one CSV, a .zip with one CSV per value of the «Separar por» column, or a workbook with one
     * worksheet per value.
     */
    record Download(String fileName, byte[] body, String contentType) {}

    private final Map<String, Sheet<?>> sheets;
    private final LeagueSheet league;
    private final SheetSource source;
    private final EventAccess access;
    private final DownloadNames names;
    private final ExportTable tables;
    private final EventService events;
    private final ExportAuditRepository audits;
    private final Clock clock;
    private final String version;

    Exports(
            List<Sheet<?>> sheets,
            LeagueSheet league,
            SheetSource source,
            EventAccess access,
            DownloadNames names,
            EventService events,
            ExportAuditRepository audits,
            Clock clock,
            @Value("${brackety.version}") String version) {
        this.sheets = sheets.stream().collect(Collectors.toMap(Sheet::key, Function.identity()));
        this.league = league;
        this.source = source;
        this.access = access;
        this.names = names;
        this.tables = new ExportTable(clock.getZone());
        this.events = events;
        this.audits = audits;
        this.clock = clock;
        this.version = version;
    }

    /** The sheets of [event]'s full export, in order: a competition has no league (TN-1). */
    static List<String> fullExport(Event event) {
        return event.getKind() == EventKind.COMPETITION
                ? FULL_EXPORT.stream().filter(key -> !key.equals("league")).toList()
                : FULL_EXPORT;
    }

    List<String> fullExport(UUID eventId) {
        return fullExport(events.get(eventId));
    }

    /** In the order of the full export. */
    @Transactional(readOnly = true)
    List<ExportSheet> sheets(UUID eventId, UUID accountId, Locale locale) {
        access.require(eventId, accountId, EventPermission.PARTICIPANTS);
        var personal = access.has(eventId, accountId, EventPermission.PERSONAL_DATA);
        var data = source.load(eventId);
        return fullExport(data.event()).stream()
                .map(sheets::get)
                .map(sheet -> new ExportSheet(
                        sheet.key(),
                        sheet.title(locale, data.event()),
                        sheet.fields(data).stream()
                                .filter(f -> personal || f.sensitivity() == ExportField.Sensitivity.NORMAL)
                                .map(f -> new ExportSheet.Field(
                                        f.key(),
                                        f.title(locale),
                                        f.kind().name(),
                                        f.sensitivity().name()))
                                .toList()))
                .toList();
    }

    /** A file with personal or minors' columns leaves a line in the club's audit ({@link #audit}). */
    @Transactional
    Download export(UUID eventId, UUID accountId, ExportRequest request) {
        var tables = custom(eventId, accountId, request, true);
        var file = fileName(eventId, request, tables);
        if ("pdf".equals(request.format())) {
            var pdf = TablePdf.of(tables, title(eventId, request), heading(eventId), footer(), request.landscape());
            return new Download(file, pdf, TablePdf.CONTENT_TYPE);
        }
        if ("xlsx".equals(request.format())) {
            return new Download(file, Xlsx.of(tables), Xlsx.CONTENT_TYPE);
        }
        if (request.splitBy() == null) {
            return new Download(file, Zip.text(tables.getFirst().csv()), CSV);
        }
        var files = new LinkedHashMap<String, byte[]>();
        tables.forEach(table -> files.put(names.of(eventId, table.fileName()), Zip.text(table.csv())));
        return new Download(file, Zip.of(files), ZIP);
    }

    private String fileName(UUID eventId, ExportRequest request, List<ExportTable.Table> tables) {
        var base = sheets.get(request.sheet()).fileName(events.get(eventId));
        return switch (request.format() == null ? "csv" : request.format()) {
            case "pdf" -> names.of(eventId, base + ".pdf");
            case "xlsx" -> names.of(eventId, base + ".xlsx");
            default ->
                request.splitBy() == null
                        ? names.of(eventId, tables.getFirst().fileName())
                        : names.of(eventId, base + ".zip");
        };
    }

    private String title(UUID eventId, ExportRequest request) {
        return request.title() != null
                ? request.title()
                : sheets.get(request.sheet()).title(request.headersLocale(), events.get(eventId));
    }

    private String heading(UUID eventId) {
        var event = events.get(eventId);
        return event.getName() + " · " + SheetText.date(event.getEventDate());
    }

    private String footer() {
        var now = LocalDateTime.now(clock);
        return "Generado el " + SheetText.date(now.toLocalDate()) + " a las " + TIME.format(now) + " · Brackety "
                + version;
    }

    /** The file as it will come out: its name, its PDF frame and the first rows of each of its tables. */
    @Transactional(readOnly = true)
    ExportPreview preview(UUID eventId, UUID accountId, ExportRequest request) {
        var tables = custom(eventId, accountId, request, false);
        var parts = tables.stream()
                .map(table -> new ExportPreview.Part(
                        table.name(),
                        table.headers(),
                        table.rows().stream()
                                .limit(PREVIEW_ROWS)
                                .map(row -> row.stream()
                                        .map(cell -> cell == null ? null : cell.toString())
                                        .toList())
                                .toList(),
                        table.rows().size()))
                .toList();
        return new ExportPreview(
                fileName(eventId, request, tables),
                title(eventId, request),
                heading(eventId),
                footer(),
                TablePdf.wide(tables, request.landscape()),
                parts);
    }

    /** {@code download}: the file itself, which the audit records; else its preview. */
    private List<ExportTable.Table> custom(UUID eventId, UUID accountId, ExportRequest request, boolean download) {
        access.require(eventId, accountId, EventPermission.PARTICIPANTS);
        var sheet = sheets.get(request.sheet());
        if (sheet == null) {
            throw EventException.invalid("EXPORT_UNKNOWN_SHEET", "There is no sheet " + request.sheet() + ".");
        }
        var data = source.load(eventId);
        if (!fullExport(data.event()).contains(request.sheet())) {
            throw EventException.invalid("EXPORT_UNKNOWN_SHEET", "This event has no sheet " + request.sheet() + ".");
        }
        var spec = new ExportTable.Spec(
                sheet.fileName(data.event()),
                request.columns(),
                request.titlesOrEmpty(),
                request.filtersOrEmpty(),
                request.sortOrEmpty(),
                request.splitBy(),
                request.headersLocale(),
                access.has(eventId, accountId, EventPermission.PERSONAL_DATA),
                request.publish());
        var tables = tables(sheet, data, spec);
        if (download) {
            record(eventId, accountId, sheet, data, request);
        }
        return tables;
    }

    private void record(UUID eventId, UUID accountId, Sheet<?> sheet, SheetData data, ExportRequest request) {
        var personal = sheet.fields(data).stream()
                .filter(f -> f.sensitivity() != ExportField.Sensitivity.NORMAL
                        && request.columns().contains(f.key()))
                .map(f -> f.title(ExportTable.SPANISH))
                .toList();
        if (personal.isEmpty()) {
            return;
        }
        var name = source.usernames(Stream.of(accountId)).getOrDefault(accountId, "");
        audits.save(new ExportAudit(
                eventId,
                accountId,
                name,
                clock.instant(),
                sheet.title(ExportTable.SPANISH, data.event()),
                String.join(", ", personal)));
    }

    /** The downloads with personal data, newest first: only the club, which gives the permission. */
    @Transactional(readOnly = true)
    List<ExportAuditEntry> audit(UUID eventId, UUID accountId) {
        access.require(eventId, accountId, EventRole.CLUB);
        return audits.findTop100ByEventIdOrderByAtDesc(eventId).stream()
                .map(a -> new ExportAuditEntry(a.getAccountName(), a.getAt(), a.getSheet(), a.getColumns()))
                .toList();
    }

    private <R> List<ExportTable.Table> tables(Sheet<R> sheet, SheetData data, ExportTable.Spec spec) {
        return tables.of(sheet, data, sheet.rows(data), spec);
    }

    /** A sheet of the full export: its built-in columns in their order, Spanish titles, its own row order. */
    @Transactional(readOnly = true)
    ExportTable.Table builtIn(UUID eventId, UUID accountId, String key) {
        access.require(eventId, accountId, EventRole.CLUB);
        return builtIn(sheets.get(key), source.load(eventId));
    }

    private <R> ExportTable.Table builtIn(Sheet<R> sheet, SheetData data) {
        var rows = sheet.rows(data);
        return tables.of(
                        sheet,
                        data,
                        rows,
                        ExportTable.Spec.builtIn(sheet.fileName(data.event()), sheet.builtInColumns(data, rows)))
                .getFirst();
    }

    /** The league standings split by category (its .zip and the full export's folder): each file's name and CSV. */
    @Transactional(readOnly = true)
    Map<String, String> leagueByCategory(UUID eventId, UUID accountId) {
        access.require(eventId, accountId, EventRole.CLUB);
        var data = source.load(eventId);
        var spec = new ExportTable.Spec(
                "clasificacion",
                league.byCategoryColumns(data),
                LeagueSheet.BY_CATEGORY_TITLES,
                List.of(),
                List.of(),
                "category",
                ExportTable.SPANISH,
                true,
                false);
        var files = new LinkedHashMap<String, String>();
        tables(league, data, spec).forEach(table -> files.put(table.fileName(), table.csv()));
        return files;
    }
}
