import Foundation
import ImageIO
import UniformTypeIdentifiers

/// HEIC → JPG conversion built on ImageIO (Apple's native image framework,
/// the same one macOS uses for Quick Look / Preview of HEIC files).
enum Converter {

    /// JPEG compression quality, 0.0 ... 1.0
    static var quality: Double = 0.9

    enum ConversionError: LocalizedError {
        case notHeic(URL)
        case cannotRead(URL)
        case cannotEncode(URL)

        var errorDescription: String? {
            switch self {
            case .notHeic(let u):   return "不是 HEIC 文件: \(u.lastPathComponent)"
            case .cannotRead(let u): return "无法读取: \(u.lastPathComponent)"
            case .cannotEncode(let u): return "无法写出 JPG: \(u.lastPathComponent)"
            }
        }
    }

    /// Convert one HEIC/HEICS file to a JPG sitting next to the original.
    /// Metadata (EXIF / orientation / GPS …) is carried over so the result
    /// renders upright and keeps its shooting info.
    static func convertToJPEG(_ input: URL) throws -> URL {
        let ext = input.pathExtension.lowercased()
        guard ext == "heic" || ext == "heics" else {
            throw ConversionError.notHeic(input)
        }

        guard let src = CGImageSourceCreateWithURL(input as CFURL, nil) else {
            throw ConversionError.cannotRead(input)
        }
        guard let image = CGImageSourceCreateImageAtIndex(src, 0, nil) else {
            throw ConversionError.cannotRead(input)
        }

        // Carry over the source metadata, but let the encoder compute dimensions.
        var props = (CGImageSourceCopyPropertiesAtIndex(src, 0, nil) as? [CFString: Any]) ?? [:]
        props[kCGImageDestinationLossyCompressionQuality] = quality
        props.removeValue(forKey: kCGImagePropertyPixelWidth)
        props.removeValue(forKey: kCGImagePropertyPixelHeight)

        let output = input.deletingPathExtension().appendingPathExtension("jpg")
        guard let dst = CGImageDestinationCreateWithURL(output as CFURL,
                                                        UTType.jpeg.identifier as CFString,
                                                        1, nil) else {
            throw ConversionError.cannotEncode(output)
        }
        CGImageDestinationAddImage(dst, image, props as CFDictionary)
        guard CGImageDestinationFinalize(dst) else {
            throw ConversionError.cannotEncode(output)
        }
        return output
    }

    /// Convert a batch of URLs; report the outcome.
    static func process(_ urls: [URL]) {
        var ok = 0, failed = 0
        for url in urls {
            do {
                let out = try convertToJPEG(url)
                ok += 1
                NSLog("HEIC2JPG: %@ -> %@", url.path, out.path)
            } catch {
                failed += 1
                NSLog("HEIC2JPG failed: %@", error.localizedDescription)
            }
        }
        guard ok > 0 || failed > 0 else { return }
        let body: String
        if failed == 0 { body = "已转换 \(ok) 个文件" }
        else if ok == 0 { body = "转换失败 \(failed) 个文件" }
        else { body = "成功 \(ok) 个，失败 \(failed) 个" }
        Notifier.notify(title: "HEIC → JPG", body: body)
    }
}
