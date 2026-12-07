import 'package:drift/drift.dart';
import 'package:uuid/uuid.dart';

import '../converters.dart';
import '../enums.dart';
import 'block_profiles.dart';

/// Alleen lokaal: de eigen momenten van de gebruiker. Naam, omschrijving en
/// icoon verlaten het toestel niet, daarom geen synckolommen en geen plek in
/// de sync. De gekozen apps staan in een eigen blokkeerprofiel.
class CustomMoments extends Table {
  TextColumn get id => text().clientDefault(() => const Uuid().v4())();
  TextColumn get name => text()();
  TextColumn get description => text().nullable()();
  TextColumn get icon => text().map(
        const DbEnumConverter(CustomMomentIcon.values, CustomMomentIcon.sprout),
      )();
  IntColumn get minutes => integer()();
  TextColumn get blockProfileId => text().references(BlockProfiles, #id)();
  DateTimeColumn get createdAt => dateTime()();
  DateTimeColumn get updatedAt => dateTime()();

  /// Zachte verwijdering: eerdere sessies blijven in Progress staan.
  DateTimeColumn get deletedAt => dateTime().nullable()();

  @override
  Set<Column> get primaryKey => {id};
}
