import Foundation

let executableURL = URL(fileURLWithPath: CommandLine.arguments[0])
let root = executableURL
    .deletingLastPathComponent()
    .deletingLastPathComponent()
    .deletingLastPathComponent()
    .deletingLastPathComponent()
    .deletingLastPathComponent()
    .path
let app = "\(root)/dist/Unshifty.app"

@discardableResult
func run(_ executable: String, _ arguments: [String], environment: [String: String]? = nil) -> Int32 {
    let process = Process()
    process.executableURL = URL(fileURLWithPath: executable)
    process.arguments = arguments

    if let environment {
        process.environment = ProcessInfo.processInfo.environment.merging(environment) { _, new in new }
    }

    do {
        try process.run()
        process.waitUntilExit()
        return process.terminationStatus
    } catch {
        return 1
    }
}

func notify(_ message: String) {
    _ = run(
        "/usr/bin/osascript",
        ["-e", "display notification \"\(message)\" with title \"Unshifty Launcher\""]
    )
}

notify("Restarting Unshifty...")
_ = run("/usr/bin/pkill", ["-x", "Unshifty"])
Thread.sleep(forTimeInterval: 0.4)

let buildStatus = run(
    "\(root)/scripts/build-app.sh",
    [],
    environment: ["UNSHIFTY_SKIP_LAUNCHER": "1"]
)

guard buildStatus == 0 else {
    notify("Build failed. Run scripts/build-app.sh for details.")
    exit(buildStatus)
}

let openStatus = run("/usr/bin/open", ["-n", app])

if openStatus == 0 {
    notify("Unshifty is running.")
} else {
    notify("Could not open Unshifty.")
}

exit(openStatus)
