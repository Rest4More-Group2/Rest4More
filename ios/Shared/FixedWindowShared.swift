import DeviceActivity
import FamilyControls
import Foundation
import ManagedSettings

/// Het vaste tijdvenster, gedeeld door de app en de DeviceActivity-extensie
/// (WindowMonitor). De app bewaart het schema in de App Group; iOS wekt de
/// extensie bij het begin en einde van elk venster en na een pauze, ook als de
/// app dicht is. Beide roepen dan `refresh` aan.
///
/// Rekent hetzelfde als `fixed_window.dart` (Dart) en `FixedWindow.kt`
/// (Android). Houd die gelijk.
@available(iOS 16, *)
enum FixedWindowShared {
    static let appGroup = "group.nl.rest4more.app"

    /// Een eigen store, los van de momenten: een venster dat afloopt ruimt zo
    /// nooit de blokkade van een lopend moment op, en andersom.
    static let store = ManagedSettingsStore(named: ManagedSettingsStore.Name("fixedWindow"))

    static let pauseActivity = DeviceActivityName("window.pause")

    private static let scheduleKey = "windowSchedule"
    private static let selectionKey = "windowSelection"
    private static let pausedKey = "windowPausedUntil"
    private static let stoppedKey = "windowStoppedUntil"
    private static let logKey = "windowPauseLog"
    private static let breakRequestKey = "windowBreakRequestedAt"

    /// Zo lang blijft een tik op de tag geldig als verzoek om een pauze.
    private static let requestSeconds: TimeInterval = 120

    /// Pauzes ouder dan dit worden vergeten.
    private static let logSeconds: TimeInterval = 8 * 86_400

    static var defaults: UserDefaults {
        UserDefaults(suiteName: appGroup) ?? .standard
    }

    struct Day {
        let weekday: Int  // maandag 1, zondag 7, zoals Dart
        let start: Int    // minuten sinds middernacht
        let end: Int
        var endsNextDay: Bool { end <= start }
    }

    struct Schedule {
        let blockApps: Bool
        let useTag: Bool
        let days: [Day]
    }

    static func windowActivity(_ weekday: Int) -> DeviceActivityName {
        DeviceActivityName("window.\(weekday)")
    }

    static func schedule() -> Schedule? {
        guard let text = defaults.string(forKey: scheduleKey),
              let data = text.data(using: .utf8),
              let json = try? JSONSerialization.jsonObject(with: data) as? [String: Any] else {
            return nil
        }
        let days = (json["days"] as? [[String: Any]] ?? []).compactMap { d -> Day? in
            guard let w = d["weekday"] as? Int, let s = d["start"] as? Int, let e = d["end"] as? Int else {
                return nil
            }
            return Day(weekday: w, start: s, end: e)
        }
        return Schedule(
            blockApps: json["blockApps"] as? Bool ?? true,
            useTag: json["useTag"] as? Bool ?? true,
            days: days
        )
    }

    /// Het venster dat loopt op `now`, of nil. Een venster van gisteren dat na
    /// middernacht doorloopt telt mee; bij overlap wint het laatste einde.
    static func active(at now: Date) -> (start: Date, end: Date)? {
        guard let schedule = schedule() else { return nil }
        let cal = Calendar.current
        let today = cal.startOfDay(for: now)
        var best: (start: Date, end: Date)?
        for offset in -1...0 {
            guard let date = cal.date(byAdding: .day, value: offset, to: today) else { continue }
            // Calendar: zondag 1 ... zaterdag 7. Dart: maandag 1 ... zondag 7.
            let weekday = (cal.component(.weekday, from: date) + 5) % 7 + 1
            for day in schedule.days where day.weekday == weekday {
                guard let start = cal.date(bySettingHour: day.start / 60, minute: day.start % 60, second: 0, of: date),
                      let endDate = cal.date(byAdding: .day, value: day.endsNextDay ? 1 : 0, to: date),
                      let end = cal.date(bySettingHour: day.end / 60, minute: day.end % 60, second: 0, of: endDate)
                else { continue }
                if now >= start && now < end && (best == nil || end > best!.end) {
                    best = (start, end)
                }
            }
        }
        return best
    }

    // MARK: - Schema en bewaking

    /// Bewaart het schema en de appkeuze en laat iOS elk venster bewaken.
    static func save(scheduleJSON: String?, selection: Data?) {
        let d = defaults
        if let json = scheduleJSON {
            d.set(json, forKey: scheduleKey)
        } else {
            d.removeObject(forKey: scheduleKey)
        }
        if let selection = selection {
            d.set(selection, forKey: selectionKey)
        } else {
            d.removeObject(forKey: selectionKey)
        }
        restartMonitoring()
        refresh(at: Date())
    }

    /// iOS kent geen weekschema met een einde op een andere dag dan het begin,
    /// behalve via `weekday` in begin en einde. Eén bewaking per dag.
    static func restartMonitoring() {
        let center = DeviceActivityCenter()
        center.stopMonitoring((1...7).map(windowActivity))
        guard let schedule = schedule() else { return }
        for day in schedule.days {
            let endWeekday = day.endsNextDay ? day.weekday % 7 + 1 : day.weekday
            let activitySchedule = DeviceActivitySchedule(
                intervalStart: DateComponents(hour: day.start / 60, minute: day.start % 60, weekday: appleWeekday(day.weekday)),
                intervalEnd: DateComponents(hour: day.end / 60, minute: day.end % 60, weekday: appleWeekday(endWeekday)),
                repeats: true
            )
            do {
                try center.startMonitoring(windowActivity(day.weekday), during: activitySchedule)
            } catch {
                print("FixedWindow: could not monitor day \(day.weekday): \(error)")
            }
        }
    }

    private static func appleWeekday(_ dartWeekday: Int) -> Int { dartWeekday % 7 + 1 }

    /// Zet de blokkade zoals hij op `at` hoort te staan. De extensie geeft een
    /// tijdstip iets in de toekomst mee, omdat iOS haar soms net te vroeg wekt.
    static func refresh(at: Date) {
        let d = defaults
        let t = at.timeIntervalSince1970
        if d.double(forKey: pausedKey) > 0 && d.double(forKey: pausedKey) <= t {
            d.removeObject(forKey: pausedKey)
        }
        if d.double(forKey: stoppedKey) > 0 && d.double(forKey: stoppedKey) <= t {
            d.removeObject(forKey: stoppedKey)
        }
        let paused = d.double(forKey: pausedKey) > t
        let stopped = d.double(forKey: stoppedKey) > t
        let block = (schedule()?.blockApps ?? false) && active(at: at) != nil && !paused && !stopped

        if block,
           let data = d.data(forKey: selectionKey),
           let selection = try? PropertyListDecoder().decode(FamilyActivitySelection.self, from: data) {
            store.shield.applications = selection.applicationTokens
            store.shield.applicationCategories = .specific(selection.categoryTokens)
            store.shield.webDomains = selection.webDomainTokens
        } else {
            store.clearAllSettings()
        }
    }

    // MARK: - Pauze

    /// Pauzeert het lopende venster. Geeft false buiten een venster.
    @discardableResult
    static func pause(minutes: Int) -> Bool {
        let now = Date()
        guard active(at: now) != nil else { return false }
        let d = defaults
        let until = now.addingTimeInterval(TimeInterval(minutes * 60))
        d.set(until.timeIntervalSince1970, forKey: pausedKey)
        let cutoff = now.timeIntervalSince1970 - logSeconds
        let log = (d.array(forKey: logKey) as? [Double] ?? []).filter { $0 > cutoff } + [now.timeIntervalSince1970]
        d.set(log, forKey: logKey)
        store.clearAllSettings()
        schedulePauseEnd(from: now, minutes: minutes)
        return true
    }

    /// Laat iOS de extensie wekken als de pauze om is. Een bewaking duurt
    /// minstens een kwartier; een kortere pauze eindigt via de waarschuwing
    /// voor het einde (`intervalWillEndWarning`).
    private static func schedulePauseEnd(from now: Date, minutes: Int) {
        let center = DeviceActivityCenter()
        center.stopMonitoring([pauseActivity])
        let cal = Calendar.current
        let parts: Set<Calendar.Component> = [.year, .month, .day, .hour, .minute, .second]
        let length = max(15, minutes)
        let schedule = DeviceActivitySchedule(
            intervalStart: cal.dateComponents(parts, from: now),
            intervalEnd: cal.dateComponents(parts, from: now.addingTimeInterval(TimeInterval(length * 60))),
            repeats: false,
            warningTime: minutes < 15 ? DateComponents(minute: 15 - minutes) : nil
        )
        do {
            try center.startMonitoring(pauseActivity, during: schedule)
        } catch {
            print("FixedWindow: could not monitor pause: \(error)")
        }
    }

    static func resume() {
        defaults.removeObject(forKey: pausedKey)
        defaults.removeObject(forKey: stoppedKey)
        DeviceActivityCenter().stopMonitoring([pauseActivity])
        refresh(at: Date())
    }

    /// Stopt het lopende venster tot het einde ervan.
    static func stop() {
        guard let active = active(at: Date()) else { return }
        defaults.set(active.end.timeIntervalSince1970, forKey: stoppedKey)
        defaults.removeObject(forKey: pausedKey)
        DeviceActivityCenter().stopMonitoring([pauseActivity])
        refresh(at: Date())
    }

    enum TagResult { case breakRequested, resumed, notActive }

    /// Een tag tijdens het venster, als de gebruiker de tag als pauzeknop
    /// gebruikt. Een lopende pauze eindigt meteen. Anders wordt een pauze
    /// aangevraagd: de app vraagt hoe lang. Buiten het venster, of met de tag
    /// uit, doet dit niets.
    static func toggleFromTag() -> TagResult {
        let now = Date()
        guard schedule()?.useTag == true, active(at: now) != nil else { return .notActive }
        let t = now.timeIntervalSince1970
        if defaults.double(forKey: pausedKey) > t || defaults.double(forKey: stoppedKey) > t {
            resume()
            return .resumed
        }
        defaults.set(t, forKey: breakRequestKey)
        return .breakRequested
    }

    /// Of er net een pauze is aangevraagd met de tag. Wordt één keer gegeven.
    static func takeBreakRequest() -> Bool {
        let at = defaults.double(forKey: breakRequestKey)
        guard at > 0 else { return false }
        defaults.removeObject(forKey: breakRequestKey)
        let age = Date().timeIntervalSince1970 - at
        return age >= 0 && age < requestSeconds && active(at: Date()) != nil
    }

    /// De stand voor Flutter, met tijden in milliseconden.
    static func state() -> [String: Any] {
        let now = Date()
        let t = now.timeIntervalSince1970
        let d = defaults
        var result: [String: Any] = [
            "pauses": (d.array(forKey: logKey) as? [Double] ?? []).map { Int($0 * 1000) },
        ]
        if let active = active(at: now) {
            result["activeStart"] = Int(active.start.timeIntervalSince1970 * 1000)
            result["activeEnd"] = Int(active.end.timeIntervalSince1970 * 1000)
        }
        let paused = d.double(forKey: pausedKey)
        if paused > t { result["pausedUntil"] = Int(paused * 1000) }
        let stopped = d.double(forKey: stoppedKey)
        if stopped > t { result["stoppedUntil"] = Int(stopped * 1000) }
        return result
    }
}
