package dev.rgal.brackety.ranking;

import static dev.rgal.brackety.ranking.Zip.text;

import dev.rgal.brackety.eventpackage.EventPackageService;
import java.util.LinkedHashMap;
import java.util.UUID;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;
import tools.jackson.core.util.DefaultIndenter;
import tools.jackson.core.util.DefaultPrettyPrinter;
import tools.jackson.databind.json.JsonMapper;

/**
 * Everything about an event in one .zip: sheets for Excel, the event package (to load it on the hall server or bring
 * its results back) and a LEEME.txt that explains each file.
 */
@Service
class FullExportService {

    private static final String README = """
            Exportación completa de un evento de Brackety
            ==============================================

            Los ficheros .csv se abren con Excel (doble clic) o LibreOffice: columnas separadas por punto y coma,
            UTF-8 con BOM, fechas dd/mm/aaaa y tiempos en m:ss.

            participantes.csv       Un alumno por fila: datos, club, edad el día del evento, categoría,
                                    consentimiento del tutor, equipo, grupo y tapiz.
            categorias.csv          Categorías con sus edades, formato, inscritos, grupos y podio
                                    (cuántos primeros, segundos y terceros).
            tapices.csv             Tapices con su encargado y cuántos grupos y combates tuvieron.
            grupos.csv              Una fila por miembro de cada grupo (alumno o equipo), en su orden,
                                    con el comodín marcado.
            combates.csv            Cada combate: grupo, tapiz, rojo y azul con su club, puntos, ganador,
                                    cómo acabó, horas y tiempo de combate.
            linea-de-tiempo.csv     Cada acción del encargado en cada combate, en orden, con la hora y el
                                    reloj del combate; las deshechas están marcadas.
            clasificacion-fase.csv  Puntuación de esta fase: asistencia + puntos en combates.
            clasificacion-liga.csv  Puntuación acumulada de la liga por categoría, con una columna por
                                    fase, el total y la medalla según el podio configurado.
            clasificacion-por-categoria/
                                    La misma clasificación de la liga, un fichero por categoría: posición,
                                    medalla, alumno, club, total de cada fase y total de la liga.
                                    Cada nombre lleva la liga, la fase y la categoría.
            clasificacion-por-categoria.pdf
                                    La misma clasificación para imprimir: cada categoría en su página.
            evento.brackety         El evento completo en JSON (configuración, inscritos y resultados):
                                    sirve para arrancar el servidor del pabellón
                                    (start-event.ps1 -Package <este .zip>) o para importar los
                                    resultados en el servidor del club (Panel del club > Importar resultados).

            Contiene datos personales de menores: guárdalo solo donde haga falta y bórralo cuando ya no.
            """;

    /** A competition's README: its standings, no phases nor league. */
    private static final String COMPETITION_README = README.replace("""
                    clasificacion-fase.csv  Puntuación de esta fase: asistencia + puntos en combates.
                    clasificacion-liga.csv  Puntuación acumulada de la liga por categoría, con una columna por
                                            fase, el total y la medalla según el podio configurado.
                    """, """
                    clasificacion.csv       Puntuación del evento: puntos en combates.
                    """).replace("""
                                            La misma clasificación de la liga, un fichero por categoría: posición,
                                            medalla, alumno, club, total de cada fase y total de la liga.
                                            Cada nombre lleva la liga, la fase y la categoría.
                    """, """
                                            La clasificación, un fichero por categoría: posición, medalla,
                                            alumno, club y total. Cada nombre lleva el evento y la categoría.
                    """);

    private static final String CATEGORY_FOLDER = "clasificacion-por-categoria/";

    // The same file from the hall's Windows laptop and from the Pi: lines end in \n, not in the system's separator.
    private static final DefaultPrettyPrinter PACKAGE_FORMAT =
            new DefaultPrettyPrinter().withObjectIndenter(new DefaultIndenter("  ", "\n"));

    private final Exports exports;
    private final LeagueStandingsService leagueStandings;
    private final EventPackageService packages;
    private final DownloadNames names;
    private final JsonMapper json;

    FullExportService(
            Exports exports,
            LeagueStandingsService leagueStandings,
            EventPackageService packages,
            DownloadNames names,
            JsonMapper json) {
        this.names = names;
        this.exports = exports;
        this.leagueStandings = leagueStandings;
        this.packages = packages;
        this.json = json;
    }

    record Export(String filename, byte[] zip) {}

    @Transactional(readOnly = true)
    Export export(UUID eventId, UUID accountId) {
        var eventPackage = packages.export(eventId, accountId);
        var files = new LinkedHashMap<String, byte[]>();
        var readme = exports.fullExport(eventId).contains("league") ? README : COMPETITION_README;
        files.put("LEEME.txt", text(Csv.BOM + readme.replace("\n", "\r\n")));
        for (var sheet : exports.fullExport(eventId)) {
            var table = exports.builtIn(eventId, accountId, sheet);
            files.put(table.fileName(), text(table.csv()));
        }
        exports.leagueByCategory(eventId, accountId)
                .forEach((name, csv) -> files.put(CATEGORY_FOLDER + names.of(eventId, name), text(csv)));
        files.put("clasificacion-por-categoria.pdf", leagueStandings.pdf(eventId, accountId));
        files.put(
                EventPackageService.ZIP_ENTRY,
                json.writer().with(PACKAGE_FORMAT).writeValueAsBytes(eventPackage));
        return new Export(names.of(eventId, "exportacion-completa.zip"), Zip.of(files));
    }
}
