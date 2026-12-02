import AppKit

let musicBundleID = "com.apple.Music"
let spotifyBundleID = "com.spotify.client"

final class SpotOn: NSObject {
    override init() {
        super.init()
        NSWorkspace.shared.notificationCenter.addObserver(
            self,
            selector: #selector(appWillLaunch(_:)),
            name: NSWorkspace.willLaunchApplicationNotification,
            object: nil
        )
    }

    @objc private func appWillLaunch(_ note: Notification) {
        guard let app = note.userInfo?[NSWorkspace.applicationUserInfoKey] as? NSRunningApplication,
              app.bundleIdentifier == musicBundleID else { return }
        app.forceTerminate()
        openSpotifyIfNotRunning()
    }

    private func openSpotifyIfNotRunning() {
        guard NSRunningApplication.runningApplications(withBundleIdentifier: spotifyBundleID).isEmpty,
              let url = NSWorkspace.shared.urlForApplication(withBundleIdentifier: spotifyBundleID)
        else { return }
        NSWorkspace.shared.openApplication(at: url, configuration: NSWorkspace.OpenConfiguration())
    }
}

let watcher = SpotOn()
RunLoop.main.run()