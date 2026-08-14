// End-to-end-ish test: simulate how macOS delivers a right-click service —
// file URL goes on the pasteboard, then the provider method is invoked.
import AppKit
import Foundation

let sample = CommandLine.arguments[1]

let pb = NSPasteboard(name: NSPasteboard.Name("com.local.heic2jpg.test"))
pb.clearContents()
pb.declareTypes([.fileURL], owner: nil)
pb.setString(URL(fileURLWithPath: sample).absoluteString, forType: .fileURL)

let provider = ServiceProvider()
var err: NSString? = nil
provider.convertToJPG(pb, userData: "", error: &err)

let out = URL(fileURLWithPath: sample).deletingPathExtension().appendingPathExtension("jpg")
if FileManager.default.fileExists(atPath: out.path) {
    print("SERVICE DELIVERY OK -> \(out.path)")
    exit(0)
}
print("FAILED: output not created")
exit(1)
