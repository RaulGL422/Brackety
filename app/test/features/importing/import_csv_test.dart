import 'package:brackety/features/events/data/sex.dart';
import 'package:brackety/features/importing/data/import_csv.dart';
import 'package:flutter_test/flutter_test.dart';

const header =
    'nombre;apellidos;fecha_nacimiento;sexo;estatura_cm;peso_kg;categoria';

void main() {
  test('reads the template as Excel saves it: BOM, semicolons, CRLF', () {
    final read = readImportCsv(
      '﻿$header\r\nLucía;García López;12/03/2016;Mujer;128;27,5;8-10\r\n'
      ';;;;;;\r\n'
      'Hugo;Ruiz;2015-11-30;h;;;\r\n',
    );

    expect(read.errors, isEmpty);
    final [lucia, hugo] = read.rows;
    expect(lucia.firstName, 'Lucía');
    expect(lucia.lastName, 'García López');
    expect(lucia.birthDate, DateTime(2016, 3, 12));
    expect(lucia.sex, Sex.female);
    expect(lucia.heightCm, 128);
    expect(lucia.weightKg, 27.5);
    expect(lucia.categoryText, '8-10');
    expect(hugo.birthDate, DateTime(2015, 11, 30));
    expect(hugo.sex, Sex.male);
    expect(hugo.heightCm, isNull);
  });

  test('reads commas and quoted cells with separators and line breaks', () {
    final read = readImportCsv(
      '${header.replaceAll(';', ',')}\n'
      '"Ana, María","Pérez\n""la peque""",01.02.2017,M,,"30.5",\n',
    );

    expect(read.errors, isEmpty);
    expect(read.rows.single.firstName, 'Ana, María');
    expect(read.rows.single.lastName, 'Pérez\n"la peque"');
    expect(read.rows.single.birthDate, DateTime(2017, 2, 1));
    expect(read.rows.single.weightKg, 30.5);
  });

  test('a date that is not real stays as written for the server', () {
    final row = readImportCsv('$header\nAna;Prueba;30/02/2017;;;;\n')
        .rows
        .single;

    expect(row.birthDate, isNull);
    expect(row.birthDateText, '30/02/2017');
  });

  test('each mistake says its line, counting quoted line breaks', () {
    final read = readImportCsv(
      '$header\n'
      'Ana;"Pérez\nGil";01/01/2018;Niña;;;\n'
      'Bea;Prueba;01/01/2018;;1,30;;\n'
      'Eva;Prueba;01/01/2018;;;mucho;\n'
      'Iris;Prueba;01/01/2018;;;;;extra\n'
      'Luz;Prueba;01/01/2018;;;;\n',
    );

    expect(
      [for (final e in read.errors) (e.line, e.problem, e.value)],
      [
        (2, CsvProblem.sex, 'Niña'),
        (4, CsvProblem.height, '1,30'),
        (5, CsvProblem.weight, 'mucho'),
        (6, CsvProblem.extraCells, null),
      ],
    );
    expect(read.rows.single.firstName, 'Luz');
  });

  test('another header or an empty file reads nothing', () {
    expect(readImportCsv('').errors.single.problem, CsvProblem.empty);
    final other = readImportCsv('name;surname\nAna;Prueba\n');
    expect(other.rows, isEmpty);
    expect(
      [for (final e in other.errors) (e.line, e.problem)],
      [(1, CsvProblem.header)],
    );
    expect(readImportCsv('$header;;\n').errors, isEmpty);
  });
}
