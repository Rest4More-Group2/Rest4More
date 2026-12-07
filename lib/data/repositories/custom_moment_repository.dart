import 'package:drift/drift.dart';

import '../database/app_database.dart';
import '../database/converters.dart';
import '../database/enums.dart';
import '../moments/custom_moments.dart';
import '../moments/moment_profiles.dart';
import 'block_profile_repository.dart';
import 'repository_support.dart';

/// Wat de gebruiker in het formulier van een eigen moment heeft ingevuld.
class CustomMomentDraft {
  const CustomMomentDraft({
    required this.name,
    this.description,
    this.icon = CustomMomentIcon.sprout,
    this.minutes = CustomMomentLimits.defaultMinutes,
    this.androidPackages = const {},
    this.iosSelection,
  });

  final String name;
  final String? description;
  final CustomMomentIcon icon;
  final int minutes;

  /// Android: de gekozen pakketnamen.
  final Set<String> androidPackages;

  /// iOS: de opake selectie, of null als er niets gekozen is.
  final Uint8List? iosSelection;
}

/// Een naam is verplicht.
class CustomMomentNameError implements Exception {
  const CustomMomentNameError();

  @override
  String toString() => 'CustomMomentNameError: name is required';
}

/// Eigen momenten. Alleen lokaal: de tabel hoort niet bij de sync. Elk moment
/// heeft een eigen blokkeerprofiel, los van de andere momenten.
class CustomMomentRepository {
  CustomMomentRepository(this._db, {this._now = DateTime.now})
      : _profiles = BlockProfileRepository(_db, now: _now),
        _ios = IosSelectionStore(_db);

  final AppDatabase _db;
  final Clock _now;
  final BlockProfileRepository _profiles;
  final IosSelectionStore _ios;

  DateTime get _stamp => _now().toUtc();

  /// Alle momenten, oudste eerst: een nieuw moment komt onderaan.
  Stream<List<CustomMoment>> watchAll() => (_db.select(_db.customMoments)
        ..where((t) => t.deletedAt.isNull())
        ..orderBy([
          (t) => OrderingTerm.asc(t.createdAt),
          (t) => OrderingTerm.asc(t.id),
        ]))
      .watch();

  Future<CustomMoment?> find(String id) => (_db.select(_db.customMoments)
        ..where((t) => t.id.equals(id) & t.deletedAt.isNull()))
      .getSingleOrNull();

  Future<CustomMoment> create(CustomMomentDraft draft) async {
    final name = CustomMomentLimits.cleanName(draft.name);
    if (name == null) throw const CustomMomentNameError();
    return _db.transaction(() async {
      // Een vaste naam, zodat de naam van het moment niet met het
      // (gesynchroniseerde) profiel meegaat.
      final profile = await _profiles.create(
        name: MomentKind.custom.profileName,
        items: _items(const [], draft.androidPackages),
      );
      await _saveIos(profile.id, draft.iosSelection);
      final stamp = _stamp;
      return _db.into(_db.customMoments).insertReturning(
            CustomMomentsCompanion.insert(
              name: name,
              description:
                  Value(CustomMomentLimits.cleanDescription(draft.description)),
              icon: draft.icon,
              minutes: CustomMomentLimits.clampMinutes(draft.minutes),
              blockProfileId: profile.id,
              createdAt: stamp,
              updatedAt: stamp,
            ),
          );
    });
  }

  Future<CustomMoment> update(String id, CustomMomentDraft draft) async {
    final name = CustomMomentLimits.cleanName(draft.name);
    if (name == null) throw const CustomMomentNameError();
    return _db.transaction(() async {
      final current = await find(id);
      if (current == null) throw RowNotFoundError('custom_moments', id);
      final profile = await _profileOf(current);
      await _profiles.setItems(
        profile.id,
        _items(profile.items, draft.androidPackages),
      );
      await _saveIos(profile.id, draft.iosSelection);
      await (_db.update(_db.customMoments)..where((t) => t.id.equals(id)))
          .write(
        CustomMomentsCompanion(
          name: Value(name),
          description:
              Value(CustomMomentLimits.cleanDescription(draft.description)),
          icon: Value(draft.icon),
          minutes: Value(CustomMomentLimits.clampMinutes(draft.minutes)),
          updatedAt: Value(_stamp),
        ),
      );
      return (await find(id))!;
    });
  }

  /// Verwijdert zacht, met het blokkeerprofiel erbij. Eerdere sessies blijven
  /// staan en tellen mee in Progress.
  Future<void> softDelete(String id) => _db.transaction(() async {
        final current = await find(id);
        if (current == null) return;
        final stamp = _stamp;
        await (_db.update(_db.customMoments)..where((t) => t.id.equals(id)))
            .write(
          CustomMomentsCompanion(
            deletedAt: Value(stamp),
            updatedAt: Value(stamp),
          ),
        );
        final profile = await _profiles.findById(current.blockProfileId);
        if (profile != null) await _profiles.softDelete(profile.id);
      });

  /// Het profiel van [moment]; een gewist profiel wordt vervangen.
  Future<BlockProfile> _profileOf(CustomMoment moment) async {
    final existing = await _profiles.findById(moment.blockProfileId);
    if (existing != null) return existing;
    final fresh =
        await _profiles.create(name: MomentKind.custom.profileName);
    await (_db.update(_db.customMoments)
          ..where((t) => t.id.equals(moment.id)))
        .write(CustomMomentsCompanion(blockProfileId: Value(fresh.id)));
    return fresh;
  }

  List<BlockItemData> _items(List<BlockItemData> current, Set<String> apps) {
    final sorted = apps.toList()..sort();
    return [
      for (final i in current)
        if (i.kind != BlockItemKind.androidPackage) i,
      for (final p in sorted)
        BlockItemData(kind: BlockItemKind.androidPackage, value: p),
    ];
  }

  Future<void> _saveIos(String profileId, Uint8List? blob) =>
      blob == null ? _ios.delete(profileId) : _ios.save(profileId, blob);
}
