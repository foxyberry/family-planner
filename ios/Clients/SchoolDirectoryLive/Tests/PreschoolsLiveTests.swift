import Dependencies
import Domain
import Foundation
import SchoolDirectory
@testable import SchoolDirectoryLive
import XCTest

/// The preschool list and its closures (spec S2 "Where the kid goes in the day", issue 034). The
/// real files are private (`make private`, not on CI), so the shapes are checked with made-up data.
final class PreschoolsLiveTests: XCTestCase {
    private let centres = """
    {"schemaVersion": 1, "retrievedAt": "2026-11-09",
     "sources": [
       {"name": "Example centres", "licence": "Example licence",
        "attribution": "Contains information from Example centres under https://example.com/licence"},
       {"name": "Example lookup", "licence": "Example terms"}],
     "centres": [
       {"id": "cc1", "status": "active", "name": "Example Care @ Example Road", "searchKeys": ["example care"],
        "types": ["child_care", "infant_care"], "isMoeKindergarten": false, "address": "1 Example Road",
        "hours": {"weekdayFullDay": {"open": "07:00", "close": "19:00"}, "lastUpdated": "2026-07-17"}},
       {"id": "mk1", "status": "active", "name": "Example Kindergarten", "searchKeys": ["example kindergarten"],
        "types": ["kindergarten"], "isMoeKindergarten": true, "address": "2 Example Street",
        "hours": {"weekdayFullDay": {"open": "08:00", "close": null}, "lastUpdated": null}},
       {"id": "up1", "status": "upcoming", "name": "Example Care @ New Town", "searchKeys": ["example care"],
        "types": [], "address": "3 Example Lane", "hours": {"weekdayFullDay": null}}]}
    """

    private let rules = """
    {"schemaVersion": 1, "years": {"2026": {
       "publicHolidays": [{"date": "2026-08-10", "name": "National Day (observed)"}],
       "infantAndChildCare": {"closedWeekdays": ["2026-08-10", "2026-09-04", "2026-10-02"]}}}}
    """

    private func decode<T: Decodable>(_ type: T.Type, _ json: String) throws -> T {
        try JSONDecoder().decode(T.self, from: Data(json.utf8))
    }

    func testCentresDecodeWithTypeHoursAndAddress() throws {
        let entries = try decode(PreschoolFile.self, centres).entries
        XCTAssertEqual(entries.map(\.kind), [.preschool(.childCare), .preschool(.kindergarten), .preschool(.childCare)],
                       "an upcoming centre without a licence class yet is child care")
        XCTAssertEqual(entries[0].hours, SchoolHours(start: 420, end: 1140, checked: Day(year: 2026, month: 7, day: 17)))
        XCTAssertEqual(entries[1].hours?.checked, Day(year: 2026, month: 11, day: 9), "no listing date: the file's day")
        XCTAssertNil(entries[1].hours?.end)
        XCTAssertNil(entries[2].hours, "no declared hours")
        XCTAssertEqual(entries.map(\.followsMoeTerms), [false, true, false], "kindergartens follow the MOE terms")
        XCTAssertEqual(entries.map(\.isUpcoming), [false, false, true])
        XCTAssertEqual(entries[0].caption, "Preschool · 1 Example Road", "the address under the name")
    }

    func testOnlySourcesWithAnAttributionGetANotice() throws {
        let notices = try decode(PreschoolFile.self, centres).notices
        XCTAssertEqual(notices.map(\.name), ["Example centres"])
        XCTAssertEqual(notices.first?.licenceURL, "https://example.com/licence")
    }

    /// Child care closes on public holidays, Teachers' Day and Children's Day; only the last two are
    /// the centre's breaks (spec K1 "Marks": a public holiday is drawn red, not as a break).
    func testChildCareClosuresAndBreaks() throws {
        let file = try decode(PreschoolRulesFile.self, rules)
        let year = file.childCare(names: [Day(year: 2026, month: 9, day: 4): "Teachers' Day"])
        XCTAssertEqual(year.closed, [Day(year: 2026, month: 8, day: 10), Day(year: 2026, month: 9, day: 4),
                                     Day(year: 2026, month: 10, day: 2)])
        XCTAssertEqual(year.breaks, [Day(year: 2026, month: 9, day: 4): "Teachers' Day",
                                     Day(year: 2026, month: 10, day: 2): "Preschool closed"])
        XCTAssertTrue(year.terms.isEmpty, "child care has no terms")
    }

    func testAPickedPreschoolFollowsItsType() {
        let childCare = SchoolCalendar(closed: [Day(year: 2026, month: 9, day: 4)])
        let kindergarten = SchoolCalendar(terms: [.init(name: "Term 1", start: Day(year: 2026, month: 1, day: 2),
                                                        end: Day(year: 2026, month: 3, day: 13))], isMoe: true)
        let calendars = SchoolCalendars(moeLevels: [:], own: [:], moe: { $0 == .kindergarten ? kindergarten : .none },
                                        preschools: ["cc1": .childCare, "mk1": .kindergarten], childCare: childCare)
        func school(_ id: String?) -> School {
            School(name: "Example", days: Weekday.schoolDays, start: 420, end: 1140, directoryID: id, kind: .preschool)
        }
        XCTAssertEqual(calendars.calendar(for: school("cc1"), age: 4), childCare)
        XCTAssertEqual(calendars.calendar(for: school("mk1"), age: 5), kindergarten)
        var noTerms = school("mk1")
        noTerms.usesMoeTerms = false
        XCTAssertEqual(calendars.calendar(for: noTerms, age: 5), .none, "the MOE check off: public holidays only")
        XCTAssertEqual(calendars.calendar(for: school(nil), age: 4), .none, "typed by hand, no MOE terms: none")
        var open = school("cc1")
        open.closesOnSchoolHolidays = false
        let withBreaks = SchoolCalendar(closed: [Day(year: 2026, month: 8, day: 10), Day(year: 2026, month: 9, day: 4)],
                                        breaks: [Day(year: 2026, month: 9, day: 4): "Teachers' Day"])
        let off = SchoolCalendars(moeLevels: [:], own: [:], moe: { _ in .none }, preschools: ["cc1": .childCare],
                                  childCare: withBreaks)
        XCTAssertEqual(off.calendar(for: open, age: 4), SchoolCalendar(closed: [Day(year: 2026, month: 8, day: 10)]),
                       "the check off: open on Teachers' Day, still closed on the public holiday")
    }

    /// On a machine with the private files (`make private`): the whole list loads, with the
    /// international schools that have early years, and no id is shared with the school list.
    func testTheBundledPreschoolListLoads() async throws {
        let preschools = await SchoolDirectory.live.preschools()
        try XCTSkipIf(preschools.isEmpty, "public build: no private preschool list")
        let centres = preschools.filter { if case .preschool = $0.kind { true } else { false } }
        XCTAssertGreaterThan(centres.count, 1000)
        XCTAssertTrue(preschools.contains { $0.hasEarlyYears }, "international schools with early years")
        XCTAssertTrue(centres.allSatisfy { $0.address != nil })
        let schools = await SchoolDirectory.live.schools()
        XCTAssertEqual(Set(preschools.map(\.id)).count, preschools.count)
        XCTAssertTrue(Set(centres.map(\.id)).isDisjoint(with: schools.map(\.id)))
        let sources = await SchoolDirectory.live.sources()
        XCTAssertGreaterThan(sources.count, 2, "the preschool list's licence notices")
    }
}
