import ComposableArchitecture
import Domain

/// The school lists first-run setup searches (S2) and where their data comes from (Data sources).
/// Features use this interface; the app injects the bundled lists (`SchoolDirectoryLive`).
@DependencyClient
public struct SchoolDirectory: Sendable {
    /// Every school, MOE and (in a private build) international, in no particular order.
    public var schools: @Sendable () async -> [SchoolEntry] = { [] }
    /// What S2's Preschool search looks through (spec "Where the kid goes in the day"): every ECDA
    /// centre (private build) and the international schools with early years.
    public var preschools: @Sendable () async -> [SchoolEntry] = { [] }
    /// The open-data notices the licences ask the app to show.
    public var sources: @Sendable () async -> [DataSource] = { [] }
    /// The terms and closed days of a kid's school (MOE calendar by level, or the school's own
    /// term dates); `.none` when the school follows neither.
    public var calendar: @Sendable (_ school: School, _ age: Int) async -> SchoolCalendar = { _, _ in .none }
    /// The day the bundled school lists were made (Settings foot "School lists · {d Mon}").
    public var updated: @Sendable () async -> Day? = { nil }
}

/// One data set and the notice its licence asks for (data.gov.sg, OneMap).
public struct DataSource: Equatable, Identifiable, Sendable {
    public var name: String
    public var attribution: String
    public var licenceURL: String
    public var id: String { name }

    public init(name: String, attribution: String, licenceURL: String) {
        self.name = name
        self.attribution = attribution
        self.licenceURL = licenceURL
    }
}

extension SchoolDirectory {
    /// The family's year: each kid's school calendar (none for a kid without a school) and the
    /// public holidays, with their names when the caller has them (`holidayNames`).
    public func family(kids: [Kid], publicHolidays: [Day], holidayNames: [Day: String] = [:]) async -> FamilyCalendar {
        var schools: [Kid.ID: SchoolCalendar] = [:]
        for kid in kids {
            schools[kid.id] = if let school = kid.school { await calendar(school, kid.age) } else { SchoolCalendar.none }
        }
        return FamilyCalendar(schools: schools, publicHolidays: Set(publicHolidays), holidayNames: holidayNames)
    }
}

extension SchoolDirectory: TestDependencyKey {
    public static let testValue = Self()

    /// Made-up schools for previews (privacy rule: no real school is the family's).
    public static let previewValue = Self(
        schools: {
            [
                SchoolEntry(id: "example-primary", name: "Example Primary School", kind: .moe(.primary), // copy-ok: preview data
                            area: "Example Town", hasPrimary: true, followsMoeTerms: true, // copy-ok: preview data
                            hours: SchoolHours(start: 450, end: 810, checked: Day(year: 2026, month: 11, day: 9)),
                            searchKeys: ["example primary"]),
                SchoolEntry(id: "example-international", name: "Example International School", // copy-ok: preview data
                            kind: .other(curriculum: "IB PYP"), area: nil, hasPrimary: true, followsMoeTerms: false,
                            hours: nil, breakCount: 3, searchKeys: ["eis"]),
            ]
        },
        preschools: {
            [
                SchoolEntry(id: "example-preschool-1", name: "Example Preschool @ Example Road", // copy-ok: preview data
                            kind: .preschool(.childCare), area: nil, hasPrimary: false, followsMoeTerms: false,
                            hours: SchoolHours(start: 420, end: 1140, checked: Day(year: 2026, month: 11, day: 9)),
                            address: "1 Example Road", searchKeys: ["example preschool"]), // copy-ok: preview data
                SchoolEntry(id: "example-kindergarten", name: "Example Kindergarten", // copy-ok: preview data
                            kind: .preschool(.kindergarten), area: nil, hasPrimary: false, followsMoeTerms: true,
                            hours: nil, address: "2 Example Street", searchKeys: ["example kindergarten"]), // copy-ok: preview data
            ]
        },
        sources: {
            [DataSource(name: "Example data", attribution: "Contains example information.", // copy-ok: preview data
                        licenceURL: "https://example.com/licence")]
        },
        calendar: { _, _ in
            // A made-up term ending on Friday 20 Nov 2026, then the year-end break.
            SchoolCalendar(terms: [SchoolCalendar.Term(name: "Term 4", start: Day(year: 2026, month: 9, day: 14), // copy-ok: preview data
                                                       end: Day(year: 2026, month: 11, day: 20))])
        },
        updated: { Day(year: 2026, month: 11, day: 9) }
    )
}

extension DependencyValues {
    public var schoolDirectory: SchoolDirectory {
        get { self[SchoolDirectory.self] }
        set { self[SchoolDirectory.self] = newValue }
    }
}
