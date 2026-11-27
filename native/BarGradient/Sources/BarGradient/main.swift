import AppKit

do {
    let config = try CLIArguments.parse(
        CommandLine.arguments
    )

    let app = NSApplication.shared
    let delegate = AppDelegate(config: config)

    app.delegate = delegate
    app.setActivationPolicy(.prohibited)
    app.run()

} catch {
    fputs(
        "BarGradient kon niet starten: \(error.localizedDescription)\n",
        stderr
    )

    exit(EXIT_FAILURE)
}