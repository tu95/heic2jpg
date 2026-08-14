// Test helper: wrap an image into a HEIC carrying EXIF orientation 6 (rotate 90° CW),
// mimicking iPhone HEIC files, so we can verify the converter preserves orientation.
import Foundation
import ImageIO
import UniformTypeIdentifiers

guard CommandLine.arguments.count == 3 else { exit(1) }
let src = URL(fileURLWithPath: CommandLine.arguments[1])
let dst = URL(fileURLWithPath: CommandLine.arguments[2])

guard let imgSrc = CGImageSourceCreateWithURL(src as CFURL, nil),
      let img = CGImageSourceCreateImageAtIndex(imgSrc, 0, nil),
      let dest = CGImageDestinationCreateWithURL(dst as CFURL,
                                                 UTType.heic.identifier as CFString,
                                                 1, nil) else { exit(2) }

let props: [CFString: Any] = [kCGImagePropertyOrientation: 6]
CGImageDestinationAddImage(dest, img, props as CFDictionary)
guard CGImageDestinationFinalize(dest) else { exit(3) }
print("written")
