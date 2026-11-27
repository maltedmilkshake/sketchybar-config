import AppKit

@MainActor
final class AppDelegate: NSObject, NSApplicationDelegate {

    private let config: Config
    private var displayManager: DisplayManager?

    init(config: Config) {
        self.config = config
        super.init()
    }

    func applicationDidFinishLaunching(
        _ notification: Notification
    ) {
        let manager = DisplayManager(config: config)

        manager.start()
        displayManager = manager
    }

    func applicationWillTerminate(
        _ notification: Notification
    ) {
        displayManager?.stop()
    }
}