import 'dart:io';

import 'package:drift/drift.dart';
import 'package:drift/native.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

part 'app_database.g.dart';

/// Contracts table — the core entity of Katib
class Contracts extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get type => text()(); // 'deferred' or 'immediate'
  RealColumn get amount => real()();
  TextColumn get currency => text().withDefault(const Constant('SAR'))();
  TextColumn get purpose => text().nullable()();
  DateTimeColumn get createdDate => dateTime().withDefault(currentDateAndTime)();
  DateTimeColumn get dueDate => dateTime().nullable()();
  TextColumn get status => text().withDefault(const Constant('draft'))();
  TextColumn get lenderName => text()();
  TextColumn get borrowerName => text()();
  TextColumn get guardianName => text().nullable()();
  TextColumn get notes => text().nullable()();
}

@DriftDatabase(tables: [Contracts])
class AppDatabase extends _$AppDatabase {
  AppDatabase() : super(_openConnection());

  @override
  int get schemaVersion => 1;
}

LazyDatabase _openConnection() {
  return LazyDatabase(() async {
    final dbFolder = await getApplicationDocumentsDirectory();
    final file = File(p.join(dbFolder.path, 'katib.sqlite'));
    return NativeDatabase.createInBackground(file);
  });
}