import AppKit
import Foundation

// ---------------------------------------------------------------------------
// CLI mode: `HEIC2JPG --cli <file> [<file> …]` — also used by the test suite.
// ---------------------------------------------------------------------------
if let idx = CommandLine.arguments.firstIndex(of: "--cli") {
    let paths = Array(CommandLine.arguments.dropFirst(idx + 1))
    var failures = 0
    for p in paths {
        let url = URL(fileURLWithPath: p)
        do {
            let out = try Converter.convertToJPEG(url)
            print("OK: \(out.path)")
        } catch {
            failures += 1
            print("FAIL: \(p) — \(error.localizedDescription)")
        }
    }
    exit(failures == 0 ? 0 : 1)
}

// ---------------------------------------------------------------------------
// Service mode: a tool that answers right-click service requests and exits
// when the work is done. The system launches it on demand, so nothing stays
// resident in the background.
// ---------------------------------------------------------------------------
let app = NSApplication.shared
let delegate = AppDelegate()
app.delegate = delegate
app.run()
