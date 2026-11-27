import AppKit

struct GradientColor {

    let red: CGFloat
    let green: CGFloat
    let blue: CGFloat

    func withAlpha(_ alpha: CGFloat) -> NSColor {

        NSColor(
            calibratedRed: red,
            green: green,
            blue: blue,
            alpha: alpha
        )

    }

}