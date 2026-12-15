import '../../events/data/sex.dart';
import 'import_models.dart';

/// The template's columns, in order (docs/producto/panel-club-rediseno.md, 7).
const importColumns = [
  'nombre',
  'apellidos',
  'fecha_nacimiento',
  'sexo',
  'estatura_cm',
  'peso_kg',
  'categoria',
];

enum CsvProblem { empty, header, extraCells, sex, height, weight }

/// Something that stops reading the file, with its line, before anything is sent.
class CsvError {
  const CsvError(this.line, this.problem, [this.value]);

  final int line;
  final CsvProblem problem;

  /// What was written, when it helps to fix it.
  final String? value;
}

typedef CsvRead = ({List<ImportRow> rows, List<CsvError> errors});

/// Reads the template filled in: `;` or `,`, with or without BOM, quotes as in RFC 4180. A date that is not
/// one stays as written for the server to point out; what cannot be read at all is an error with its line.
CsvRead readImportCsv(String text) {
  final body = text.startsWith('﻿') ? text.substring(1) : text;
  final records = _records(body, _separator(body));
  if (records.isEmpty) {
    return (rows: <ImportRow>[], errors: [const CsvError(1, CsvProblem.empty)]);
  }
  final header = [for (final c in records.first.cells) c.trim().toLowerCase()];
  while (header.isNotEmpty && header.last.isEmpty) {
    header.removeLast();
  }
  if (header.join(';') != importColumns.join(';')) {
    return (
      rows: <ImportRow>[],
      errors: [CsvError(records.first.line, CsvProblem.header)],
    );
  }
  final rows = <ImportRow>[];
  final errors = <CsvError>[];
  for (final r in records.skip(1)) {
    final cells = [for (final c in r.cells) c.trim()];
    if (cells.every((c) => c.isEmpty)) continue;
    final before = errors.length;
    final row = _row(r.line, cells, errors);
    if (row != null && errors.length == before) rows.add(row);
  }
  return (rows: rows, errors: errors);
}

/// One student; its mistakes go to [errors].
ImportRow? _row(int line, List<String> cells, List<CsvError> errors) {
  if (cells.skip(importColumns.length).any((c) => c.isNotEmpty)) {
    errors.add(CsvError(line, CsvProblem.extraCells));
    return null;
  }
  String? cell(int i) =>
      i < cells.length && cells[i].isNotEmpty ? cells[i] : null;
  final sex = cell(3);
  final height = cell(4);
  final weight = cell(5);
  final parsedSex = sex == null ? null : _sex(sex);
  final parsedHeight = height == null ? null : int.tryParse(height);
  final parsedWeight = weight == null
      ? null
      : double.tryParse(weight.replaceAll(',', '.'));
  if (sex != null && parsedSex == null) {
    errors.add(CsvError(line, CsvProblem.sex, sex));
  }
  if (height != null && parsedHeight == null) {
    errors.add(CsvError(line, CsvProblem.height, height));
  }
  if (weight != null && parsedWeight == null) {
    errors.add(CsvError(line, CsvProblem.weight, weight));
  }
  final birth = cell(2);
  final date = birth == null ? null : _date(birth);
  return ImportRow(
    firstName: cell(0),
    lastName: cell(1),
    birthDate: date,
    birthDateText: date == null ? birth : null,
    sex: parsedSex,
    heightCm: parsedHeight,
    weightKg: parsedWeight,
    categoryText: cell(6),
  );
}

Sex? _sex(String text) => switch (text.toLowerCase()) {
  'mujer' || 'm' || 'f' => Sex.female,
  'hombre' || 'h' => Sex.male,
  _ => null,
};

final _dayFirst = RegExp(r'^(\d{1,2})[/.-](\d{1,2})[/.-](\d{4})$');
final _yearFirst = RegExp(r'^(\d{4})-(\d{1,2})-(\d{1,2})$');

/// dd/mm/aaaa or aaaa-mm-dd, only when it is a real day.
DateTime? _date(String text) {
  final List<int> ymd;
  if (_dayFirst.firstMatch(text) case final m?) {
    ymd = [int.parse(m[3]!), int.parse(m[2]!), int.parse(m[1]!)];
  } else if (_yearFirst.firstMatch(text) case final m?) {
    ymd = [int.parse(m[1]!), int.parse(m[2]!), int.parse(m[3]!)];
  } else {
    return null;
  }
  final date = DateTime(ymd[0], ymd[1], ymd[2]);
  return date.year == ymd[0] && date.month == ymd[1] && date.day == ymd[2]
      ? date
      : null;
}

/// `;` unless the first line only has commas (a CSV saved in English).
String _separator(String text) {
  final end = text.indexOf('\n');
  final first = end < 0 ? text : text.substring(0, end);
  return !first.contains(';') && first.contains(',') ? ',' : ';';
}

typedef _Record = ({int line, List<String> cells});

List<_Record> _records(String text, String separator) {
  final records = <_Record>[];
  var cells = <String>[];
  final cell = StringBuffer();
  var line = 1;
  var start = 1;
  var quoted = false;
  void endRecord() {
    cells.add(cell.toString());
    cell.clear();
    if (cells.length > 1 || cells.first.isNotEmpty) {
      records.add((line: start, cells: cells));
    }
    cells = <String>[];
  }

  for (var i = 0; i < text.length; i++) {
    final c = text[i];
    if (quoted) {
      if (c == '"' && i + 1 < text.length && text[i + 1] == '"') {
        cell.write('"');
        i++;
      } else if (c == '"') {
        quoted = false;
      } else {
        if (c == '\n') line++;
        cell.write(c);
      }
    } else if (c == '"' && cell.isEmpty) {
      quoted = true;
    } else if (c == separator) {
      cells.add(cell.toString());
      cell.clear();
    } else if (c == '\n') {
      endRecord();
      line++;
      start = line;
    } else if (c != '\r') {
      cell.write(c);
    }
  }
  if (cell.isNotEmpty || cells.isNotEmpty) endRecord();
  return records;
}
