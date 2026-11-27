import AppKit

enum CLIError: LocalizedError {
    case missingOption(String)
    case missingValue(String)
    case invalidNumber(option: String, value: String)
    case invalidColor(String)
    case invalidMaterial(String)
    case invalidBoolean(option: String, value: String)
    case unknownOption(String)

    var errorDescription: String? {
        switch self {
        case .missingOption(let option):
            return "Verplichte optie ontbreekt: \(option)"

        case .missingValue(let option):
            return "Geen waarde opgegeven voor \(option)"

        case .invalidNumber(let option, let value):
            return "Ongeldige numerieke waarde voor \(option): \(value)"

        case .invalidColor(let value):
            return "Ongeldige RGB-kleur: \(value). Gebruik bijvoorbeeld 000000."

        case .invalidMaterial(let value):
            return "Onbekend gradientmateriaal: \(value)"

        case .invalidBoolean(let option, let value):
            return "Ongeldige aan/uit-waarde voor \(option): \(value)"

        case .unknownOption(let option):
            return "Onbekende optie: \(option)"
        }
    }
}

struct CLIArguments {

    static func parse(_ arguments: [String]) throws -> Config {
        var values: [String: String] = [:]

        var index = 1

        while index < arguments.count {
            let option = arguments[index]

            guard option.hasPrefix("--") else {
                throw CLIError.unknownOption(option)
            }

            guard index + 1 < arguments.count else {
                throw CLIError.missingValue(option)
            }

            values[option] = arguments[index + 1]
            index += 2
        }

        let externalHeight = try number(
            "--external-height",
            from: values
        )

        let notchHeight = try number(
            "--notch-height",
            from: values
        )

        let multiplier = try number(
            "--multiplier",
            from: values
        )

        let color = try parseColor(
            required("--color", from: values)
        )

        let material = try parseMaterial(
            required("--material", from: values)
        )

        let materialIsEmphasized = try boolean(
            "--material-emphasized",
            from: values
        )

        let materialTopAlpha = try number(
            "--material-top-alpha",
            from: values
        )

        let materialMiddleAlpha = try number(
            "--material-middle-alpha",
            from: values
        )

        let materialBottomAlpha = try number(
            "--material-bottom-alpha",
            from: values
        )

        let materialTopLocation = try number(
            "--material-top-location",
            from: values
        )

        let materialMiddleLocation = try number(
            "--material-middle-location",
            from: values
        )

        let materialBottomLocation = try number(
            "--material-bottom-location",
            from: values
        )

        let saturation = try number(
            "--saturation",
            from: values
        )

        let contrast = try number(
            "--contrast",
            from: values
        )

        let brightness = try number(
            "--brightness",
            from: values
        )

        let highlightCompression = try number(
            "--highlight-compression",
            from: values
        )

        let topAlpha = try number(
            "--top-alpha",
            from: values
        )

        let middleAlpha = try number(
            "--middle-alpha",
            from: values
        )

        let bottomAlpha = try number(
            "--bottom-alpha",
            from: values
        )

        let topLocation = try number(
            "--top-location",
            from: values
        )

        let middleLocation = try number(
            "--middle-location",
            from: values
        )

        let bottomLocation = try number(
            "--bottom-location",
            from: values
        )

        let windowLevelOffset = try integer(
            "--window-level-offset",
            from: values
        )

        let animationMilliseconds = try number(
            "--animation-ms",
            from: values
        )

        let triggerZone = try number(
            "--trigger-zone",
            from: values
        )

        let menuBarHeight = try number(
            "--menu-bar-height",
            from: values
        )

        let debounceMilliseconds = try number(
            "--debounce-ms",
            from: values
        )

        let barShowOffset = try number(
            "--bar-show-offset",
            from: values
        )

        return Config(
            externalBarHeight: externalHeight,
            notchBarHeight: notchHeight,
            heightMultiplier: multiplier,
            gradient: GradientStyle(
                material: material,
                materialIsEmphasized: materialIsEmphasized,
                materialTopAlpha: materialTopAlpha,
                materialMiddleAlpha: materialMiddleAlpha,
                materialBottomAlpha: materialBottomAlpha,
                materialTopLocation: materialTopLocation,
                materialMiddleLocation: materialMiddleLocation,
                materialBottomLocation: materialBottomLocation,
                saturation: saturation,
                contrast: contrast,
                brightness: brightness,
                highlightCompression: highlightCompression,
                color: color,
                topAlpha: topAlpha,
                middleAlpha: middleAlpha,
                bottomAlpha: bottomAlpha,
                topLocation: topLocation,
                middleLocation: middleLocation,
                bottomLocation: bottomLocation
            ),
            windowLevelOffset: windowLevelOffset,
            animationDuration: TimeInterval(
                animationMilliseconds / 1_000
            ),
            triggerZone: triggerZone,
            menuBarHeight: menuBarHeight,
            debounceInterval: TimeInterval(
                debounceMilliseconds / 1_000
            ),
            barShowOffset: barShowOffset
        )
    }

    private static func required(
        _ option: String,
        from values: [String: String]
    ) throws -> String {
        guard let value = values[option] else {
            throw CLIError.missingOption(option)
        }

        return value
    }

    private static func number(
        _ option: String,
        from values: [String: String]
    ) throws -> CGFloat {
        let string = try required(option, from: values)

        guard let value = Double(string) else {
            throw CLIError.invalidNumber(
                option: option,
                value: string
            )
        }

        return CGFloat(value)
    }

    private static func integer(
        _ option: String,
        from values: [String: String]
    ) throws -> Int {
        let string = try required(option, from: values)

        guard let value = Int(string) else {
            throw CLIError.invalidNumber(
                option: option,
                value: string
            )
        }

        return value
    }

    private static func boolean(
        _ option: String,
        from values: [String: String]
    ) throws -> Bool {
        let string = try required(option, from: values)

        switch string.lowercased() {
        case "on", "true", "yes", "1":
            return true
        case "off", "false", "no", "0":
            return false
        default:
            throw CLIError.invalidBoolean(
                option: option,
                value: string
            )
        }
    }

    private static func parseMaterial(
        _ input: String
    ) throws -> NSVisualEffectView.Material {
        switch input.lowercased() {
        case "menu":
            return .menu
        case "header", "headerview":
            return .headerView
        case "hud", "hudwindow":
            return .hudWindow
        case "popover":
            return .popover
        case "sidebar":
            return .sidebar
        case "under-window", "underwindowbackground":
            return .underWindowBackground
        case "window", "windowbackground":
            return .windowBackground
        case "fullscreen", "fullscreenui":
            return .fullScreenUI
        default:
            throw CLIError.invalidMaterial(input)
        }
    }

    private static func parseColor(
        _ input: String
    ) throws -> GradientColor {
        let cleaned = input
            .trimmingCharacters(in: .whitespacesAndNewlines)
            .replacingOccurrences(of: "#", with: "")

        guard cleaned.count == 6,
              let value = UInt32(cleaned, radix: 16) else {
            throw CLIError.invalidColor(input)
        }

        let red = CGFloat((value >> 16) & 0xFF) / 255
        let green = CGFloat((value >> 8) & 0xFF) / 255
        let blue = CGFloat(value & 0xFF) / 255

        return GradientColor(
            red: red,
            green: green,
            blue: blue
        )
    }
}
