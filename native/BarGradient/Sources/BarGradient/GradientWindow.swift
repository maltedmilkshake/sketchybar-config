import AppKit
import CoreGraphics

@MainActor
final class GradientWindow: NSWindow {

    private let visibleFrame: NSRect
    private let hiddenFrame: NSRect
    private let animationDuration: TimeInterval
    private var shouldBeVisible = true

    init(
        screen: NSScreen,
        config: Config
    ) {
        let isBuiltIn = Self.isBuiltIn(screen)

        let barHeight = isBuiltIn
            ? config.notchBarHeight
            : config.externalBarHeight

        let gradientHeight = ceil(
            barHeight * config.heightMultiplier
        )

        let frame = NSRect(
            x: screen.frame.minX,
            y: screen.frame.maxY - gradientHeight,
            width: screen.frame.width,
            height: gradientHeight
        )

        visibleFrame = frame
        hiddenFrame = frame.offsetBy(
            dx: 0,
            dy: min(barHeight, gradientHeight * 0.45)
        )
        animationDuration = config.animationDuration

        super.init(
            contentRect: frame,
            styleMask: .borderless,
            backing: .buffered,
            defer: false
        )

        // Swift owns these windows through DisplayManager. AppKit must not
        // release them a second time when a virtual display is rebuilt.
        isReleasedWhenClosed = false
        isOpaque = false
        backgroundColor = .clear
        hasShadow = false

        ignoresMouseEvents = true
        acceptsMouseMovedEvents = false

        // Direct onder Finder-desktopiconen: boven de wallpaper, maar achter
        // desktopbestanden, appvensters en SketchyBar.
        let desktopIconLevel = Int(
            CGWindowLevelForKey(.desktopIconWindow)
        )

        level = NSWindow.Level(
            rawValue: desktopIconLevel
                + config.windowLevelOffset
        )

        collectionBehavior = [
            .canJoinAllSpaces,
            .stationary,
            .fullScreenAuxiliary,
            .ignoresCycle
        ]

        contentView = GradientView(
            frame: NSRect(
                origin: .zero,
                size: frame.size
            ),
            style: config.gradient
        )

        orderFrontRegardless()
    }

    func setGradientVisible(
        _ visible: Bool,
        animated: Bool = true
    ) {
        shouldBeVisible = visible

        if !animated || animationDuration <= 0 {
            alphaValue = visible ? 1 : 0
            setFrame(visible ? visibleFrame : hiddenFrame, display: true)

            if visible {
                orderFrontRegardless()
            } else {
                orderOut(nil)
            }

            return
        }

        if visible {
            if !isVisible {
                alphaValue = 0
                setFrame(hiddenFrame, display: true)
            }

            orderFrontRegardless()
        }

        NSAnimationContext.runAnimationGroup { context in
            context.duration = animationDuration
            context.timingFunction = CAMediaTimingFunction(
                name: .easeInEaseOut
            )
            context.allowsImplicitAnimation = true

            animator().alphaValue = visible ? 1 : 0
            animator().setFrame(
                visible ? visibleFrame : hiddenFrame,
                display: true
            )
        } completionHandler: { [weak self] in
            Task { @MainActor in
                guard let self, !self.shouldBeVisible else {
                    return
                }

                self.orderOut(nil)
            }
        }
    }

    private static func isBuiltIn(
        _ screen: NSScreen
    ) -> Bool {
        let key = NSDeviceDescriptionKey("NSScreenNumber")

        guard let number = screen.deviceDescription[key] as? NSNumber else {
            return false
        }

        let displayID = CGDirectDisplayID(
            number.uint32Value
        )

        return CGDisplayIsBuiltin(displayID) != 0
    }
}
