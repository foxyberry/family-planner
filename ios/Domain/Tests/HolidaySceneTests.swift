import Domain
import XCTest

/// Spec A1 "Holiday scene": a public holiday's own scene, else the beach when every school kid is
/// in a school break, else none (made-up dates and schools).
final class HolidaySceneTests: XCTestCase {
    private let christmas = Day(year: 2026, month: 12, day: 25)
    private let observed = Day(year: 2027, month: 1, day: 2)
    private let breakDay = Day(year: 2026, month: 12, day: 7)
    private let schoolDay = Day(year: 2026, month: 11, day: 10)
    private let school = School(name: "Example Primary School", days: [.monday, .tuesday], start: 450, end: 810)
    private var kidA: Kid { Kid(id: UUID(uuidString: "00000000-0000-0000-0000-0000000000A1")!, name: "Kid A",
                                colorIndex: 0, age: 7, schoolYear: "P1", school: school) }
    private var kidB: Kid { Kid(id: UUID(uuidString: "00000000-0000-0000-0000-0000000000B1")!, name: "Kid B",
                                colorIndex: 1, age: 4, schoolYear: nil, school: school) }
    private var homeKid: Kid { Kid(id: UUID(uuidString: "00000000-0000-0000-0000-0000000000C1")!, name: "Kid C",
                                   colorIndex: 1, age: 2, schoolYear: nil, school: nil) }

    private func family(breaks: [UUID: [Day: String]] = [:]) -> FamilyCalendar {
        var schools: [UUID: SchoolCalendar] = [homeKid.id: .none]
        for kid in [kidA, kidB] { schools[kid.id] = SchoolCalendar(breaks: breaks[kid.id] ?? [:]) }
        return FamilyCalendar(schools: schools, publicHolidays: [christmas, observed],
                              holidayNames: [christmas: "Christmas Day", observed: "New Year's Day (observed)"])
    }

    func testAPublicHolidayShowsItsOwnScene() {
        XCTAssertEqual(HolidayScene.fileName(on: christmas, kids: [kidA], family: family()), "christmas-day")
        XCTAssertEqual(HolidayScene.fileName(on: observed, kids: [kidA], family: family()), "new-years-day",
                       "an observed day uses its holiday's scene")
    }

    func testAPublicHolidayInABreakStillShowsItsOwnScene() {
        let off = family(breaks: [kidA.id: [christmas: "Holidays"], kidB.id: [christmas: "Holidays"]])
        XCTAssertEqual(HolidayScene.fileName(on: christmas, kids: [kidA, kidB], family: off), "christmas-day")
    }

    func testTheBeachNeedsEverySchoolKidOff() {
        let both = family(breaks: [kidA.id: [breakDay: "Holidays"], kidB.id: [breakDay: "Holidays"]])
        XCTAssertEqual(HolidayScene.fileName(on: breakDay, kids: [kidA, kidB], family: both), HolidayScene.schoolBreak)
        let one = family(breaks: [kidA.id: [breakDay: "Holidays"]])
        XCTAssertNil(HolidayScene.fileName(on: breakDay, kids: [kidA, kidB], family: one),
                     "Kid B's school has no break (or no calendar): no beach")
        XCTAssertNil(HolidayScene.fileName(on: schoolDay, kids: [kidA, kidB], family: both))
    }

    func testAKidAtHomeIsLeftOut() {
        let off = family(breaks: [kidA.id: [breakDay: "Holidays"]])
        XCTAssertEqual(HolidayScene.fileName(on: breakDay, kids: [kidA, homeKid], family: off), HolidayScene.schoolBreak)
        XCTAssertNil(HolidayScene.fileName(on: breakDay, kids: [homeKid], family: off), "no school kids: no beach")
    }

    func testFileNames() {
        XCTAssertEqual(HolidayScene.fileName(holiday: "Christmas Day"), "christmas-day")
        XCTAssertEqual(HolidayScene.fileName(holiday: "New Year's Day"), "new-years-day")
        XCTAssertEqual(HolidayScene.fileName(holiday: "Hari Raya Puasa"), "hari-raya-puasa")
    }
}
