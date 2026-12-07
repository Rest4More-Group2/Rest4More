import DeviceActivity
import Foundation

/// Wordt door iOS gewekt bij het begin en einde van elk vast tijdvenster en
/// als een pauze om is, ook als de app dicht is. Alle beslissingen staan in
/// `FixedWindowShared`; hier wordt alleen opnieuw gekeken.
///
/// iOS wekt de extensie soms een paar seconden te vroeg. Daarom wordt er
/// gekeken alsof het een minuut later is.
@available(iOS 16, *)
class WindowMonitorExtension: DeviceActivityMonitor {
    private func refresh() {
        FixedWindowShared.refresh(at: Date().addingTimeInterval(60))
    }

    override func intervalDidStart(for activity: DeviceActivityName) {
        super.intervalDidStart(for: activity)
        // Het begin van een pauze heeft de app al geregeld.
        if activity != FixedWindowShared.pauseActivity { refresh() }
    }

    override func intervalDidEnd(for activity: DeviceActivityName) {
        super.intervalDidEnd(for: activity)
        refresh()
    }

    override func intervalWillEndWarning(for activity: DeviceActivityName) {
        super.intervalWillEndWarning(for: activity)
        // Een pauze korter dan een kwartier eindigt hier.
        if activity == FixedWindowShared.pauseActivity { refresh() }
    }
}
