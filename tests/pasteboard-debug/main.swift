// Debug: inspect the pasteboard round-trip used by the delivery test.
import AppKit
import Foundation

let sample = CommandLine.arguments[1]

let pb = NSPasteboard(name: NSPasteboard.Name("com.local.heic2jpg.test"))
pb.clearContents()

// fileURL type: what Finder puts on the pasteboard for file services
pb.declareTypes([.fileURL], owner: nil)
let url = URL(fileURLWithPath: sample)
let setURL = pb.setString(url.absoluteString, forType: .fileURL)
print("setString(fileURL): \(setURL), types: \(pb.types ?? [])")
if let urls = pb.readObjects(forClasses: [NSURL.self], options: nil) as? [URL] {
    print("readObjects NSURL -> \(urls)")
} else {
    print("readObjects NSURL -> nil")
}

// legacy filenames type
pb.clearContents()
let fnType = NSPasteboard.PasteboardType("NSFilenamesPboardType")
pb.declareTypes([fnType], owner: nil)
pb.setPropertyList([sample], forType: fnType)
if let paths = pb.propertyList(forType: fnType) {
    print("filenames readback -> \(paths)")
} else {
    print("filenames readback -> nil")
}
