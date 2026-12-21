import AppKit
import SwiftUI

/// Renders the same tomato used in the popover for each Finder icon size.
@main
struct MakeIcon {
  @MainActor
  static func main() throws {
    let icon = Tomato()
      .frame(width: 640, height: 640)
      .frame(width: 824, height: 824)
      .background(
        Color(red: 1, green: 0.97, blue: 0.91).gradient,
        in: RoundedRectangle(cornerRadius: 184, style: .continuous)
      )
      .shadow(color: .black.opacity(0.18), radius: 16, y: 12)
      .frame(width: 1024, height: 1024)
    let renderer = ImageRenderer(content: icon)
    let directory = URL(fileURLWithPath: ".build/Pomodoro.iconset", isDirectory: true)
    try FileManager.default.createDirectory(at: directory, withIntermediateDirectories: true)
    for size in [16, 32, 128, 256, 512] {
      for scale in [1, 2] {
        renderer.scale = CGFloat(size * scale) / 1024
        let suffix = scale == 2 ? "@2x" : ""
        let file = directory.appendingPathComponent("icon_\(size)x\(size)\(suffix).png")
        guard let image = renderer.cgImage,
          let data = NSBitmapImageRep(cgImage: image).representation(using: .png, properties: [:])
        else {
          throw CocoaError(.fileWriteUnknown)
        }
        try data.write(to: file)
      }
    }
  }
}
