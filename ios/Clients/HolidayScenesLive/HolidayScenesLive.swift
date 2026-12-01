import ComposableArchitecture
import Foundation
import HolidayScenes
import ImageIO

extension HolidayScenes {
    /// Spec A1 "Holiday scene", "Dev and tests": the scenes Debug builds carry from
    /// `build/scenes/holiday/` (`make art-scenes`); Release carries none until the Apple-hosted pack
    /// is read (issue 023). Each scene is decoded once and kept.
    public static let live: HolidayScenes = {
        let decoded = LockIsolated<[String: ScenePicture]>([:])
        return HolidayScenes(picture: { fileName in
            if let kept = decoded.value[fileName] { return kept }
            guard let url = bundle()?.url(forResource: fileName + "@2x", withExtension: "heic"), // copy-ok: file name
                  let source = CGImageSourceCreateWithURL(url as CFURL, nil),
                  let image = CGImageSourceCreateImageAtIndex(
                      source, 0, [kCGImageSourceShouldCacheImmediately: true] as CFDictionary)
            else { return nil }
            let picture = ScenePicture(fileName: fileName, image: image)
            decoded.withValue { $0[fileName] = picture }
            return picture
        })
    }()

    /// The resource bundle sits next to this module's code: in the app, or in a test bundle.
    private static func bundle() -> Bundle? {
        [Bundle(for: Token.self), .main].lazy
            .compactMap { $0.url(forResource: "HolidayScenesResources", withExtension: "bundle") } // copy-ok: bundle name
            .compactMap(Bundle.init(url:))
            .first
    }

    private final class Token {}
}
