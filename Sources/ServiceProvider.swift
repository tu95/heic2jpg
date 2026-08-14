import AppKit
import Foundation

/// The NSServices provider: the selector name must match the `NSMessage`
/// declared in Info.plist (`convertToJPG` -> `convertToJPG:userData:error:`).
final class ServiceProvider: NSObject {

    /// Called after a service request has been processed (used to self-quit).
    var onHandled: (() -> Void)?

    @objc func convertToJPG(_ pboard: NSPasteboard,
                            userData: String,
                            error: AutoreleasingUnsafeMutablePointer<NSString?>) {
        // Modern delivery: URLs on the pasteboard.
        if let urls = pboard.readObjects(forClasses: [NSURL.self], options: nil) as? [URL], !urls.isEmpty {
            Converter.process(urls)
            onHandled?()
            return
        }
        // Legacy delivery: path strings.
        let filenamesType = NSPasteboard.PasteboardType("NSFilenamesPboardType")
        if let paths = pboard.propertyList(forType: filenamesType) as? [String], !paths.isEmpty {
            Converter.process(paths.map { URL(fileURLWithPath: $0) })
            onHandled?()
        }
    }
}
