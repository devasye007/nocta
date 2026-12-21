import AppKit

/// Pulls the two most prominent, vivid colours out of an album cover.
enum ArtworkPalette {
    static func colors(from url: URL) async -> [String] {
        guard let (data, _) = try? await URLSession.shared.data(from: url),
              let image = NSImage(data: data),
              let cgImage = image.cgImage(forProposedRect: nil, context: nil, hints: nil) else { return [] }

        let size = 32
        var pixels = [UInt8](repeating: 0, count: size * size * 4)
        let drew: Bool = pixels.withUnsafeMutableBytes { buffer in
            guard let context = CGContext(data: buffer.baseAddress, width: size, height: size, bitsPerComponent: 8,
                                          bytesPerRow: size * 4, space: CGColorSpaceCreateDeviceRGB(),
                                          bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue) else { return false }
            context.interpolationQuality = .medium
            context.draw(cgImage, in: CGRect(x: 0, y: 0, width: size, height: size))
            return true
        }
        guard drew else { return [] }

        // 12 hue buckets, each weighted by how saturated and bright its pixels are.
        var weight = [Double](repeating: 0, count: 12)
        var hue = [Double](repeating: 0, count: 12)
        var sat = [Double](repeating: 0, count: 12)
        var val = [Double](repeating: 0, count: 12)
        for i in 0..<(size * size) {
            let color = NSColor(srgbRed: CGFloat(pixels[i * 4]) / 255, green: CGFloat(pixels[i * 4 + 1]) / 255,
                                blue: CGFloat(pixels[i * 4 + 2]) / 255, alpha: 1)
            var h: CGFloat = 0, s: CGFloat = 0, v: CGFloat = 0, a: CGFloat = 0
            color.getHue(&h, saturation: &s, brightness: &v, alpha: &a)
            guard s > 0.25, v > 0.25 else { continue }
            let w = Double(s * v)
            let bucket = min(11, Int(h * 12))
            weight[bucket] += w
            hue[bucket] += Double(h) * w
            sat[bucket] += Double(s) * w
            val[bucket] += Double(v) * w
        }

        let ranked = (0..<12).filter { weight[$0] > 0 }.sorted { weight[$0] > weight[$1] }
        guard let first = ranked.first else { return ["#F2F0FA", "#9A9AB0"] }
        func far(_ a: Int, _ b: Int) -> Bool { let d = abs(a - b); return min(d, 12 - d) >= 2 }
        let second = ranked.dropFirst().first(where: { far($0, first) }) ?? ranked.dropFirst().first

        func hex(_ bucket: Int) -> String {
            let w = weight[bucket]
            let color = NSColor(hue: CGFloat(hue[bucket] / w), saturation: CGFloat(max(0.5, sat[bucket] / w)),
                                brightness: CGFloat(max(0.82, val[bucket] / w)), alpha: 1)
            let rgb = color.usingColorSpace(.sRGB) ?? color
            return String(format: "#%02X%02X%02X", Int(rgb.redComponent * 255), Int(rgb.greenComponent * 255), Int(rgb.blueComponent * 255))
        }
        return [hex(first)] + (second.map { [hex($0)] } ?? [])
    }
}
