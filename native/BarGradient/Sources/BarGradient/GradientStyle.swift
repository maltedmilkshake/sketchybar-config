import AppKit

struct GradientStyle {

    let material: NSVisualEffectView.Material
    let materialIsEmphasized: Bool

    let materialTopAlpha: CGFloat
    let materialMiddleAlpha: CGFloat
    let materialBottomAlpha: CGFloat

    let materialTopLocation: CGFloat
    let materialMiddleLocation: CGFloat
    let materialBottomLocation: CGFloat

    let saturation: CGFloat
    let contrast: CGFloat
    let brightness: CGFloat
    let highlightCompression: CGFloat

    let color: GradientColor

    let topAlpha: CGFloat
    let middleAlpha: CGFloat
    let bottomAlpha: CGFloat

    let topLocation: CGFloat
    let middleLocation: CGFloat
    let bottomLocation: CGFloat

}
