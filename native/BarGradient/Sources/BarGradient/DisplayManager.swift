import AppKit

@MainActor
final class DisplayManager {

    private let config: Config
    private var windows: [GradientWindow] = []
    private var windowKeys: [String] = []
    private var screenObserver: NSObjectProtocol?
    private var mousePollTimer: Timer?
    private var gradientIsHidden = false
    private var sketchyBarIsHidden = false
    private var pendingShowTime: TimeInterval?
    private var pendingHideTime: TimeInterval?
    private var sessionObservers: [NSObjectProtocol] = []
    private var distributedObservers: [NSObjectProtocol] = []
    private var sessionInactive = false
    private var resumeGeneration = 0
    private var awaitingPointerExit = false
    private let workspaceDrag = WorkspaceDrag()

    init(config: Config) {
        self.config = config
    }

    func start() {
        restoreVisibility()
        rebuildWindows()

        for name in [NSWorkspace.sessionDidBecomeActiveNotification,
                     NSWorkspace.screensDidWakeNotification] {
            sessionObservers.append(NSWorkspace.shared.notificationCenter.addObserver(
                forName: name, object: nil, queue: .main
            ) { [weak self] _ in
                Task { @MainActor in self?.resumeSession() }
            })
        }

        let distributed = DistributedNotificationCenter.default()
        for name in ["com.apple.screenIsUnlocked", "com.apple.screensaver.didstop"] {
            distributedObservers.append(distributed.addObserver(
                forName: Notification.Name(name), object: nil, queue: .main
            ) { [weak self] _ in
                Task { @MainActor in self?.resumeSession() }
            })
        }
        for name in ["com.apple.screenIsLocked", "com.apple.screensaver.didstart"] {
            distributedObservers.append(distributed.addObserver(
                forName: Notification.Name(name), object: nil, queue: .main
            ) { [weak self] _ in
                Task { @MainActor in
                    self?.sessionInactive = true
                    self?.resumeGeneration += 1
                    self?.pendingHideTime = nil
                    self?.pendingShowTime = nil
                }
            })
        }

        screenObserver = NotificationCenter.default.addObserver(
            forName: NSApplication.didChangeScreenParametersNotification,
            object: nil,
            queue: .main
        ) { [weak self] _ in
            Task { @MainActor in
                self?.rebuildWindows()
            }
        }

        mousePollTimer = Timer.scheduledTimer(
            withTimeInterval: 1.0 / 30.0,
            repeats: true
        ) { [weak self] _ in
            Task { @MainActor in
                self?.updateVisibilityForMousePosition()
            }
        }
    }

    func stop() {
        resumeGeneration += 1
        distributedObservers.forEach { DistributedNotificationCenter.default().removeObserver($0) }
        distributedObservers.removeAll()
        sessionObservers.forEach { NSWorkspace.shared.notificationCenter.removeObserver($0) }
        sessionObservers.removeAll()
        mousePollTimer?.invalidate()
        mousePollTimer = nil

        setSketchyBarHidden(false)

        if let screenObserver {
            NotificationCenter.default.removeObserver(screenObserver)
            self.screenObserver = nil
        }

        windows.forEach {
            $0.orderOut(nil)
            $0.close()
        }

        windows.removeAll()
        windowKeys.removeAll()
    }

    private func updateVisibilityForMousePosition() {
        guard !sessionInactive else { return }
        workspaceDrag.update()
        if workspaceDrag.isDragging {
            pendingHideTime = nil
            pendingShowTime = nil
            setSketchyBarHidden(false)
            setGradientHidden(false)
            return
        }
        let mouse = NSEvent.mouseLocation
        guard let screen = NSScreen.screens.first(where: {
            NSMouseInRect(mouse, $0.frame, false)
        }) else {
            return
        }

        let distanceFromTop = screen.frame.maxY - mouse.y
        let now = ProcessInfo.processInfo.systemUptime

        // A pointer parked at the top before lock is not a new menu request.
        if awaitingPointerExit {
            guard distanceFromTop > config.menuBarHeight else { return }
            awaitingPointerExit = false
        }

        if distanceFromTop <= config.triggerZone {
            pendingShowTime = nil
            if pendingHideTime == nil { pendingHideTime = now + config.debounceInterval }
            guard let pendingHideTime, now >= pendingHideTime else { return }
            setGradientHidden(true)
            setSketchyBarHidden(true)
            return
        }

        pendingHideTime = nil

        guard distanceFromTop > config.menuBarHeight else {
            pendingShowTime = nil
            return
        }

        guard gradientIsHidden else {
            pendingShowTime = nil
            return
        }

        if pendingShowTime == nil {
            pendingShowTime = now + config.debounceInterval
        }

        if let pendingShowTime, now >= pendingShowTime {
            self.pendingShowTime = nil
            setSketchyBarHidden(false)
            setGradientHidden(false)
        }
    }

    private func resumeSession() {
        sessionInactive = false
        awaitingPointerExit = true
        resumeGeneration += 1
        let generation = resumeGeneration
        restoreVisibility()
        // Screen Sharing/display wake may finish after the unlock notification.
        // Bounded retries, cancelled by a newer session event or shutdown.
        for delay in [0.15, 0.5, 1.0] {
            DispatchQueue.main.asyncAfter(deadline: .now() + delay) { [weak self] in
                guard let self, self.resumeGeneration == generation,
                      !self.sessionInactive, !self.gradientIsHidden else { return }
                self.restoreVisibility()
            }
        }
    }

    private func restoreVisibility() {
        pendingShowTime = nil
        pendingHideTime = nil
        // Force the external state too: a previous helper may have exited
        // after hiding the bar, while this new instance starts with false.
        if runSketchyBar(["--bar", "hidden=off", "y_offset=0"]) {
            sketchyBarIsHidden = false
        }
        gradientIsHidden = false
        windows.forEach { $0.setGradientVisible(true, animated: false) }
    }

    private func setSketchyBarHidden(_ hidden: Bool) {
        guard hidden != sketchyBarIsHidden else {
            return
        }

        let succeeded: Bool
        if hidden {
            succeeded = runSketchyBar(["--bar", "hidden=on"])
        } else if config.barShowOffset == 0 {
            succeeded = runSketchyBar([
                "--bar", "hidden=off", "y_offset=0"
            ])
        } else {
            succeeded = runSketchyBar([
                "--bar", "hidden=off",
                "y_offset=\(Int(config.barShowOffset))"
            ]) && runSketchyBar([
                "--animate", "sin", "12", "--bar", "y_offset=0"
            ])
        }

        if succeeded {
            sketchyBarIsHidden = hidden
        }
    }

    private func runSketchyBar(_ arguments: [String]) -> Bool {
        let candidates = [
            "/opt/homebrew/bin/sketchybar",
            "/usr/local/bin/sketchybar"
        ]

        guard let binary = candidates.first(where: {
            FileManager.default.isExecutableFile(atPath: $0)
        }) else {
            return false
        }

        let process = Process()
        process.executableURL = URL(fileURLWithPath: binary)
        process.arguments = arguments
        process.standardOutput = FileHandle.nullDevice
        process.standardError = FileHandle.nullDevice

        do {
            try process.run()
            process.waitUntilExit()
            return process.terminationStatus == 0
        } catch {
            return false
        }
    }

    private func setGradientHidden(_ hidden: Bool) {
        // During a fade-out isVisible remains true. Do not restart that
        // animation on every mouse sample while it is still completing.
        guard hidden != gradientIsHidden else {
            return
        }

        gradientIsHidden = hidden
        windows.forEach { $0.setGradientVisible(!hidden) }
    }

    private func rebuildWindows() {
        // Sleep/reconnect can briefly report no usable screens. Keep the last
        // windows until the real geometry is available, and reuse unchanged ones.
        let screens = NSScreen.screens.filter { $0.frame.width > 1 && $0.frame.height > 1 }
        guard !screens.isEmpty else { return }
        let keys = screens.map { screen in
            "\(screen.deviceDescription[NSDeviceDescriptionKey("NSScreenNumber")] ?? "unknown")|\(screen.frame)|\(screen.backingScaleFactor)"
        }
        guard keys != windowKeys else { return }
        var retained: Set<Int> = []
        let replacement = screens.enumerated().map { index, screen -> GradientWindow in
            if let old = windowKeys.firstIndex(of: keys[index]) {
                retained.insert(old)
                return windows[old]
            }
            return GradientWindow(screen: screen, config: config)
        }
        for (index, window) in windows.enumerated() where !retained.contains(index) {
            window.orderOut(nil)
            window.close()
        }
        windows = replacement
        windowKeys = keys
        windows.forEach { $0.setGradientVisible(!gradientIsHidden, animated: false) }

    }
}
