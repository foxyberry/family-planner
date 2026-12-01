import ComposableArchitecture
import CoreGraphics

/// A holiday scene ready to draw (spec A1 "Holiday scene"): its file name and the decoded picture.
/// Two scenes are equal when their file names are, so State compares without the pixels.
public struct ScenePicture: Equatable, @unchecked Sendable {
    public let fileName: String
    public let image: CGImage

    public init(fileName: String, image: CGImage) {
        self.fileName = fileName
        self.image = image
    }

    public static func == (lhs: Self, rhs: Self) -> Bool { lhs.fileName == rhs.fileName }
}

/// The holiday scenes (`make art-scenes`). Features use this interface; the app injects the files
/// the build carries. A scene that is not there yet is nil: home never waits for one.
@DependencyClient
public struct HolidayScenes: Sendable {
    /// The scene `<fileName>@2x.heic`, or nil when this build or device has none.
    public var picture: @Sendable (_ fileName: String) async -> ScenePicture? = { _ in nil }
}

extension HolidayScenes: TestDependencyKey {
    /// No scene; a test that wants one pins it.
    public static let testValue = Self(picture: { _ in nil })
    public static let previewValue = Self(picture: { _ in nil })
}

extension DependencyValues {
    public var holidayScenes: HolidayScenes {
        get { self[HolidayScenes.self] }
        set { self[HolidayScenes.self] = newValue }
    }
}
