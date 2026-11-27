import AppKit

// Observe only button state and window geometry; never intercept keystrokes
// or mouse events. Window IDs are passed explicitly, never the current focus.
@MainActor
final class WorkspaceDrag {
    private var down = false
    private var windowID: Int?
    private var startFrame = CGRect.zero
    private var moved = false
    private var target: Int?
    private var zones: [(Int, CGRect)] = []
    private var lastRead: TimeInterval = 0
    var isDragging: Bool { windowID != nil && moved }

    nonisolated static func translated(_ start: CGRect, _ current: CGRect) -> Bool {
        abs(current.width - start.width) < 2 && abs(current.height - start.height) < 2 &&
            hypot(current.minX - start.minX, current.minY - start.minY) > 5
    }

    private func run(_ binary: String, _ args: [String]) -> Data? {
        let p = Process()
        p.executableURL = URL(fileURLWithPath: "/opt/homebrew/bin/" + binary)
        p.arguments = args
        let pipe = Pipe()
        p.standardOutput = pipe
        p.standardError = FileHandle.nullDevice
        do {
            try p.run()
            let data = pipe.fileHandleForReading.readDataToEndOfFile()
            p.waitUntilExit()
            return p.terminationStatus == 0 ? data : nil
        } catch { return nil }
    }

    private func highlight(_ next: Int?) {
        guard next != target else { return }
        if let old = target {
            _ = run("sketchybar", ["--set", "workspace.\(old)", "background.border_width=0"])
        }
        target = next
        if let next {
            _ = run("sketchybar", ["--set", "workspace.\(next)",
                                  "background.border_width=2", "background.border_color=0xff64a8ff"])
        }
    }

    private func readZones() {
        zones = []
        for sid in 1...7 {
            guard let data = run("sketchybar", ["--query", "workspace.\(sid)"]),
                  let item = try? JSONSerialization.jsonObject(with: data) as? [String: Any],
                  let bounds = item["bounding_rects"] as? [String: [String: Any]] else { continue }
            for value in bounds.values {
                guard let origin = value["origin"] as? [Double], origin.count == 2,
                      let size = value["size"] as? [Double], size.count == 2,
                      size[0] > 0, size[1] > 0 else { continue }
                zones.append((sid, CGRect(x: origin[0], y: origin[1], width: size[0], height: size[1])))
            }
        }
    }

    func update() {
        let pressed = NSEvent.pressedMouseButtons & 1 != 0
        guard pressed || down else { return }
        // SketchyBar and WindowServer share top-left desktop coordinates.
        guard let top = NSScreen.screens.first?.frame.maxY else { return }
        let mouse = NSEvent.mouseLocation
        let point = CGPoint(x: mouse.x, y: top - mouse.y)
        if pressed && !down {
            windowID = nil
            moved = false
            zones = []
            if let windows = CGWindowListCopyWindowInfo([.optionOnScreenOnly, .excludeDesktopElements], kCGNullWindowID) as? [[String: Any]] {
                for info in windows {
                    guard (info[kCGWindowLayer as String] as? Int) == 0,
                          let pid = info[kCGWindowOwnerPID as String] as? Int32,
                          NSRunningApplication(processIdentifier: pid)?.activationPolicy == .regular,
                          let data = info[kCGWindowBounds as String] as? NSDictionary,
                          let frame = CGRect(dictionaryRepresentation: data), frame.contains(point) else { continue }
                    // Only the titlebar starts a candidate drag. Text selection,
                    // resize handles and app content cannot trigger a move.
                    if frame.width > 100 && frame.height > 80 && point.y < frame.minY + 40 {
                        windowID = info[kCGWindowNumber as String] as? Int
                        startFrame = frame
                    }
                    break
                }
            }
        }
        if let id = windowID {
            if let windows = CGWindowListCopyWindowInfo(.optionIncludingWindow, CGWindowID(id)) as? [[String: Any]],
               let data = windows.first?[kCGWindowBounds as String] as? NSDictionary,
               let frame = CGRect(dictionaryRepresentation: data) {
                // A real translation, not just a pointer drag or window resize.
                if Self.translated(startFrame, frame) { moved = true }
            } else { windowID = nil }
            if moved && windowID != nil {
                let now = ProcessInfo.processInfo.systemUptime
                if zones.isEmpty || now - lastRead > 0.75 {
                    readZones()
                    lastRead = now
                }
                highlight(zones.first(where: { $0.1.contains(point) })?.0)
                if !pressed, let destination = target {
                    _ = run("aerospace", ["move-node-to-workspace", "--window-id", "\(id)", "\(destination)"])
                    _ = run("sketchybar", ["--trigger", "aerospace_workspace_change"])
                }
            }
        }
        if !pressed {
            highlight(nil)
            windowID = nil
            moved = false
            zones = []
        }
        down = pressed
    }
}
