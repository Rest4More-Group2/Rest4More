export '../database/enums.dart' show CustomMomentIcon;

/// Grenzen van een eigen moment. Puur Dart, zodat de regels zonder scherm te
/// testen zijn.
abstract final class CustomMomentLimits {
  static const int nameMax = 30;
  static const int descriptionMax = 120;
  static const int minMinutes = 1;
  static const int maxMinutes = 120;
  static const int defaultMinutes = 30;

  /// De vaste keuzes onder "How long"; daarnaast is er "Custom".
  static const List<int> presets = [15, 30, 45, 60];

  /// De naam zoals hij bewaard wordt, of null als er geen naam is.
  static String? cleanName(String raw) {
    final name = raw.trim();
    if (name.isEmpty) return null;
    return name.length > nameMax ? name.substring(0, nameMax) : name;
  }

  /// De omschrijving zoals hij bewaard wordt; leeg wordt null.
  static String? cleanDescription(String? raw) {
    final text = raw?.trim() ?? '';
    if (text.isEmpty) return null;
    return text.length > descriptionMax
        ? text.substring(0, descriptionMax)
        : text;
  }

  static int clampMinutes(int minutes) => minutes.clamp(minMinutes, maxMinutes);
}

/// Keuzes voor de urenrol van de duurkiezer, van 0 tot en met de grens.
List<int> durationHourOptions({required int maxMinutes}) =>
    [for (var h = 0; h <= maxMinutes ~/ 60; h++) h];

/// Keuzes voor de minutenrol bij [hours] uur, per minuut. Zo valt er nooit
/// iets buiten [minMinutes] tot en met [maxMinutes] te kiezen: op het hoogste
/// uur staan de minuten vast op wat nog past (bij een hele grens alleen 00).
List<int> durationMinuteOptions(
  int hours, {
  required int minMinutes,
  required int maxMinutes,
}) {
  final base = hours * 60;
  return [
    for (var m = 0; m < 60; m++)
      if (base + m >= minMinutes && base + m <= maxMinutes) m,
  ];
}

/// Zet een keuze op de rollen om naar een geldige duur. Een minuut die op dit
/// uur niet bestaat, schuift naar de dichtstbijzijnde die wel bestaat.
int durationFromWheels(
  int hours,
  int minutes, {
  required int minMinutes,
  required int maxMinutes,
}) =>
    (hours * 60 + minutes).clamp(minMinutes, maxMinutes);
