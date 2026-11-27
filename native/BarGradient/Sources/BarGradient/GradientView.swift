import AppKit
import CoreImage
import QuartzCore

@MainActor
final class GradientView: NSView {

    private let blurView = NSVisualEffectView()
    private let blurMaskLayer = CAGradientLayer()
    private let gradientLayer = CAGradientLayer()

    init(
        frame frameRect: NSRect,
        style: GradientStyle
    ) {
        super.init(frame: frameRect)

        wantsLayer = true

        blurView.frame = bounds
        blurView.autoresizingMask = [.width, .height]
        blurView.blendingMode = .behindWindow
        blurView.material = style.material
        blurView.isEmphasized = style.materialIsEmphasized
        blurView.state = .active
        blurView.wantsLayer = true

        blurMaskLayer.colors = [
            NSColor.white.withAlphaComponent(style.materialTopAlpha).cgColor,
            NSColor.white.withAlphaComponent(style.materialMiddleAlpha).cgColor,
            NSColor.white.withAlphaComponent(style.materialBottomAlpha).cgColor
        ]

        blurMaskLayer.locations = [
            NSNumber(value: Double(style.materialTopLocation)),
            NSNumber(value: Double(style.materialMiddleLocation)),
            NSNumber(value: Double(style.materialBottomLocation))
        ]

        blurMaskLayer.startPoint = CGPoint(x: 0.5, y: 1.0)
        blurMaskLayer.endPoint = CGPoint(x: 0.5, y: 0.0)

        blurView.layer?.mask = blurMaskLayer
        applyToneFilters(style: style)
        addSubview(blurView)

        gradientLayer.colors = [
            style.color.withAlpha(style.topAlpha).cgColor,
            style.color.withAlpha(style.middleAlpha).cgColor,
            style.color.withAlpha(style.bottomAlpha).cgColor
        ]

        gradientLayer.locations = [
            NSNumber(value: Double(style.topLocation)),
            NSNumber(value: Double(style.middleLocation)),
            NSNumber(value: Double(style.bottomLocation))
        ]

        // Op macOS ligt de bovenkant van een niet-geflipte layer bij y = 1.
        gradientLayer.startPoint = CGPoint(x: 0.5, y: 1.0)
        gradientLayer.endPoint = CGPoint(x: 0.5, y: 0.0)

        layer?.addSublayer(gradientLayer)
    }

    required init?(coder: NSCoder) {
        nil
    }

    override func layout() {
        super.layout()
        blurMaskLayer.frame = bounds
        gradientLayer.frame = bounds
    }

    private func applyToneFilters(style: GradientStyle) {
        var filters: [CIFilter] = []

        let usesColorControls =
            abs(style.saturation - 1) > 0.0001 ||
            abs(style.contrast - 1) > 0.0001 ||
            abs(style.brightness) > 0.0001

        if usesColorControls,
           let colorControls = CIFilter(name: "CIColorControls") {
            colorControls.setValue(style.saturation, forKey: kCIInputSaturationKey)
            colorControls.setValue(style.contrast, forKey: kCIInputContrastKey)
            colorControls.setValue(style.brightness, forKey: kCIInputBrightnessKey)
            filters.append(colorControls)
        }

        let compression = min(
            max(style.highlightCompression, 0),
            1
        )

        if compression > 0,
           let toneCurve = CIFilter(name: "CIToneCurve") {
            toneCurve.setValue(
                CIVector(x: 0.00, y: 0.00),
                forKey: "inputPoint0"
            )
            toneCurve.setValue(
                CIVector(x: 0.25, y: 0.25),
                forKey: "inputPoint1"
            )
            toneCurve.setValue(
                CIVector(x: 0.50, y: 0.50 - 0.04 * compression),
                forKey: "inputPoint2"
            )
            toneCurve.setValue(
                CIVector(x: 0.75, y: 0.75 - 0.12 * compression),
                forKey: "inputPoint3"
            )
            toneCurve.setValue(
                CIVector(x: 1.00, y: 1.00 - 0.20 * compression),
                forKey: "inputPoint4"
            )
            filters.append(toneCurve)
        }

        blurView.layer?.filters = filters.isEmpty ? nil : filters
    }
}
