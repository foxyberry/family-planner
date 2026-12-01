import CoreGraphics
import SwiftUI

/// Spec A1 "Holiday scene" (boards E3s, E3x, layout v81 `clock.clockArt.1`): the crayon scene behind
/// the home clock, 900 × 1032 × s at the clock region's top left. It fades out over its right 20 %
/// (opaque to x 720, clear at 900) so the right panel stays plain, and a paper disc (r 376 at
/// (448, 528), no edge) sits on it under the pie, so the scene never shows through the slots. Day
/// look only: the caller hides it at night (design session, 2026-12-01).
public struct HolidayBackdrop: View {
    /// Board units.
    public static let size = CGSize(width: 900, height: 1032)
    static let discCentre = CGPoint(x: 448, y: 528)
    static let discRadius: CGFloat = 376
    /// Where the fade starts, as a share of the width.
    static let fadeFrom: CGFloat = 0.8

    private let image: CGImage
    private let s: CGFloat

    /// `image` is the scene at @2x (1800 × 2064); `s` is the screen's scale (spec "Sizing").
    public init(image: CGImage, s: CGFloat) {
        self.image = image
        self.s = s
    }

    public var body: some View {
        let size = CGSize(width: Self.size.width * s, height: Self.size.height * s)
        ZStack(alignment: .topLeading) {
            Image(decorative: image, scale: 2)
                .resizable()
                .frame(width: size.width, height: size.height)
                .mask {
                    LinearGradient(stops: [.init(color: .black, location: Self.fadeFrom),
                                           .init(color: .clear, location: 1)],
                                   startPoint: .leading, endPoint: .trailing)
                }
            Circle()
                .fill(KidLook.day.page)
                .frame(width: Self.discRadius * 2 * s, height: Self.discRadius * 2 * s)
                .position(x: Self.discCentre.x * s, y: Self.discCentre.y * s)
        }
        .frame(width: size.width, height: size.height, alignment: .topLeading)
        .allowsHitTesting(false)
    }

    /// A plain stand-in scene (sky, sun, meadow) at @2x, for the gallery, snapshots and tests: the
    /// real scenes come from `make art-scenes` and are not in the repository.
    public static func sampleImage() -> CGImage? {
        let width = Int(size.width * 2), height = Int(size.height * 2)
        guard let context = CGContext(data: nil, width: width, height: height, bitsPerComponent: 8, bytesPerRow: 0,
                                      space: CGColorSpace(name: CGColorSpace.sRGB)!,
                                      bitmapInfo: CGImageAlphaInfo.noneSkipLast.rawValue) else { return nil }
        func fill(_ rgb: RGB, _ path: CGPath) {
            context.setFillColor(red: rgb.red, green: rgb.green, blue: rgb.blue, alpha: 1)
            context.addPath(path)
            context.fillPath()
        }
        // CoreGraphics counts y up: the meadow is the bottom quarter, the sun top right.
        fill(CrayonPalette.nowSky, CGPath(rect: CGRect(x: 0, y: 0, width: width, height: height), transform: nil))
        fill(CrayonPalette.meadow, CGPath(rect: CGRect(x: 0, y: 0, width: width, height: height / 4), transform: nil))
        fill(CrayonPalette.goYellow, CGPath(ellipseIn: CGRect(x: 1500, y: height - 300, width: 216, height: 216),
                                            transform: nil))
        return context.makeImage()
    }
}
