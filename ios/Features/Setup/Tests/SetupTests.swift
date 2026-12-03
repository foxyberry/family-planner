import AppSettings
import BusClient
import ComposableArchitecture
import Domain
import Grownup
import KitArt
import Localization
import ParentAuthClient
import SchoolDirectory
import ScheduleStore
import Setup
import XCTest

/// First-run setup S1–S4 (spec "S1–S4") with made-up kids, schools and stops (privacy rule).
@MainActor
final class SetupTests: XCTestCase {
    /// The first card's id; `.incrementing` ids for added kids and missions start at 0.
    private let first = UUID(uuidString: "00000000-0000-4000-8000-0000000000A0")!
    private let calendar: Calendar = {
        var calendar = Calendar(identifier: .gregorian)
        calendar.timeZone = TimeZone(identifier: "Asia/Singapore")!
        return calendar
    }()
    /// Tuesday 10 Nov 2026, 10:00 in Singapore (not a holiday).
    private var now: Date { Day(year: 2026, month: 11, day: 10).date(minute: 600, calendar: calendar) }

    private let school = SchoolEntry(
        id: "example-primary", name: "Example Primary School", kind: .moe(.primary), area: "Example Town",
        hasPrimary: true, followsMoeTerms: true,
        hours: SchoolHours(start: 450, end: 810, checked: Day(year: 2026, month: 11, day: 9)),
        searchKeys: ["example primary", "eps"])
    private let international = SchoolEntry(
        id: "example-international", name: "Example International School", kind: .other(curriculum: "IB PYP"),
        area: nil, hasPrimary: true, followsMoeTerms: false, hours: nil, breakCount: 3, searchKeys: ["eis"])
    /// The Preschool search's list (issue 034): made-up centres.
    private let care = SchoolEntry(
        id: "example-care", name: "Example Care @ Maple Street", kind: .preschool(.childCare), area: nil,
        hasPrimary: false, followsMoeTerms: false,
        hours: SchoolHours(start: 420, end: 1110, checked: Day(year: 2026, month: 7, day: 17)),
        address: "12 Maple Street", searchKeys: ["example care"])
    private let careNoHours = SchoolEntry(
        id: "example-care-2", name: "Example Care @ Oak Road", kind: .preschool(.childCare), area: nil,
        hasPrimary: false, followsMoeTerms: false, hours: nil, address: "3 Oak Road", searchKeys: ["example care"])
    private let kindergarten = SchoolEntry(
        id: "example-kindergarten", name: "Example Kindergarten", kind: .preschool(.kindergarten), area: nil,
        hasPrimary: false, followsMoeTerms: true, hours: nil, address: "4 Pine Lane", searchKeys: ["example kindergarten"])

    private func store(saved: LockIsolated<[ScheduleSnapshot]> = LockIsolated([]))
        -> TestStoreOf<SetupFeature> {
        let store = TestStore(initialState: SetupFeature.State(firstKid: first, calendar: calendar)) {
            SetupFeature()
        } withDependencies: { [school, international, care, careNoHours, kindergarten, now, calendar] in
            $0.calendar = calendar
            $0.date.now = now
            $0.continuousClock = ImmediateClock()
            $0.uuid = .incrementing
            $0.schoolDirectory.schools = { [school, international] }
            $0.schoolDirectory.preschools = { [care, careNoHours, kindergarten] }
            $0.scheduleStore.replaceFamily = { family in saved.withValue { $0.append(family) } }
            $0.bus.stop = { code in code == "00000" ? BusStop(code: code, name: "Example Stop", road: "Example Rd") : nil }
            $0.bus.arrivals = { _ in
                [BusArrival(service: "1", minutes: 5, type: .double), BusArrival(service: "2", minutes: 7, type: .single)]
            }
            $0.bus.searchStops = { _ in [] }
            $0.bus.isService = { _ in true }
            $0.parentAuth.biometry = { .faceID }
        }
        store.exhaustivity = .off
        return store
    }

    /// Kid A (8, with a school) and Kid B (4, no school yet) on S1.
    private func family(_ store: TestStoreOf<SetupFeature>) async {
        await store.send(.task)
        await store.receive(\.directoryLoaded)
        await store.send(.nameChanged(first, "Kid A"))
        await store.send(.ageChanged(first, "8"))
        await store.send(.faceTapped(first, "kidGirl"))
        await store.send(.addKidTapped)
        await store.send(.nameChanged(store.state.kids[1].id, "Kid B"))
        await store.send(.ageChanged(store.state.kids[1].id, "4"))
        await store.send(.faceTapped(store.state.kids[1].id, "kidGirl"))
    }

    /// On S2: Kid B (4) stays at home; back on Kid A's tab.
    private func kidBAtHome(_ store: TestStoreOf<SetupFeature>) async {
        await store.send(.schoolTabTapped(store.state.kids[1].id))
        await store.send(.goesToTapped(.home))
        await store.send(.schoolTabTapped(first))
    }

    /// S3: one screen with a tab per going kid; Next waits for every tab.
    func testGettingThereHasATabPerKid() async {
        let store = store()
        await family(store)
        await store.send(.nextTapped)
        await store.send(.schoolPicked(school))
        let kidB = store.state.kids[1].id
        await store.send(.schoolTabTapped(kidB))
        await store.send(.goesToTapped(.school))
        await store.send(.schoolPicked(school))
        XCTAssertEqual(store.state.markedKidTabs, [], "S2's tabs have no hurry dots")
        await store.send(.nextTapped)
        XCTAssertEqual(store.state.step, .gettingThere)
        XCTAssertEqual(store.state.stepText, "Step 3 of 4")
        XCTAssertEqual(store.state.unfinishedGoingTabs, [first, kidB])
        XCTAssertEqual(store.state.markedKidTabs, [first, kidB])
        await store.send(.wayPicked(.car))
        XCTAssertEqual(store.state.unfinishedGoingTabs, [kidB], "the car route is finished")
        XCTAssertEqual(store.state.markedKidTabs, [kidB])
        XCTAssertFalse(store.state.canGoNext)
        await store.send(.stopSearch(.textChanged("exam")))
        await store.send(.kidTabTapped(kidB))
        await store.receive(\.goingTabTapped)
        await store.receive(\.stopSearch.listClosed)
        XCTAssertEqual(store.state.goingKid?.id, kidB)
        XCTAssertEqual(store.state.selectedKidTab, kidB)
        XCTAssertEqual(store.state.kids[id: first]?.going.search.matches, [], "Kid A's search was stopped")
        XCTAssertEqual(store.state.kids[id: kidB]?.going.search.text, "", "nothing leaked into Kid B")
        await store.send(.stopSearch(.textChanged("00000")))
        XCTAssertTrue(store.state.canGoNext, "a bus route needs a stop; bus numbers are optional")
        await store.send(.nextTapped)
        XCTAssertEqual(store.state.step, .almostDone)
    }

    func testNextNeedsEveryKidsNameAgeAndFace() async {
        let store = store()
        XCTAssertFalse(store.state.canGoNext)
        await store.send(.nameChanged(first, "Kid A"))
        XCTAssertFalse(store.state.canGoNext, "no age yet")
        await store.send(.ageChanged(first, "8 years"))
        XCTAssertEqual(store.state.kids[0].ageText, "8")
        XCTAssertFalse(store.state.canGoNext, "no face yet")
        await store.send(.faceTapped(first, "kidGirl"))
        XCTAssertTrue(store.state.canGoNext)
        await store.send(.addKidTapped)
        XCTAssertFalse(store.state.canGoNext, "the new card is empty")
        await store.send(.nextTapped)
        XCTAssertEqual(store.state.step, .family, "Next does nothing while it is off")
    }

    func testNewKidGetsTheNextFreeColourAndPickingATakenOneSwaps() async {
        let store = store()
        await store.send(.addKidTapped)
        let second = store.state.kids[1].id
        XCTAssertEqual(store.state.kids.map(\.colorIndex), [0, 1], "first blue, second orange")
        await store.send(.colourTapped(first, 1))
        XCTAssertEqual(store.state.kids[id: first]?.colorIndex, 1)
        XCTAssertEqual(store.state.kids[id: second]?.colorIndex, 0, "two kids never share a colour")
        await store.send(.colourTapped(second, 3))
        XCTAssertEqual(store.state.kids.map(\.colorIndex), [1, 3])
    }

    func testAtMostFourKids() async {
        let store = store()
        for _ in 0..<5 { await store.send(.addKidTapped) }
        XCTAssertEqual(store.state.kids.count, 4)
        XCTAssertEqual(Set(store.state.kids.map(\.colorIndex)), [0, 1, 2, 3])
    }

    /// Layout v13: any card has a × while there are two; an empty one goes at once, a typed one asks.
    func testRemoveAKid() async {
        let store = store()
        XCTAssertFalse(store.state.canRemoveKids, "the only card has no ×")
        await store.send(.removeKidTapped(first))
        XCTAssertEqual(store.state.kids.count, 1)
        await store.send(.addKidTapped)
        XCTAssertTrue(store.state.canRemoveKids)
        await store.send(.nameChanged(first, "Kid A"))
        XCTAssertNil(store.state.removeConfirmTitle)
        await store.send(.removeKidTapped(first))
        XCTAssertEqual(store.state.removeConfirm, first, "a card with a name asks first")
        XCTAssertEqual(store.state.removeConfirmTitle, "Remove Kid A?")
        XCTAssertEqual(store.state.kids.map { store.state.cardLayer($0.id) }, [1, 0], "the asking card is on top")
        await store.send(.removeCancelled)
        XCTAssertNil(store.state.removeConfirmTitle)
        XCTAssertEqual(store.state.kids.map { store.state.cardLayer($0.id) }, [0, 0])
        XCTAssertEqual(store.state.kids.count, 2)
        await store.send(.removeKidTapped(first))
        await store.send(.removeConfirmed)
        XCTAssertEqual(store.state.kids.map(\.id), [store.state.kids[0].id])
        XCTAssertNotEqual(store.state.kids.first?.id, first, "the first card can go too")
        await store.send(.addKidTapped)
        let empty = store.state.kids[1].id
        await store.send(.removeKidTapped(empty))
        XCTAssertNil(store.state.removeConfirm, "an empty card goes at once")
        XCTAssertEqual(store.state.kids.count, 1)
    }

    func testSchoolSearchPicksAndPrefillsHoursFromTheWebsite() async {
        let store = store()
        await family(store)
        await store.send(.nextTapped)
        XCTAssertEqual(store.state.step, .school)
        XCTAssertFalse(store.state.canGoNext)
        await store.send(.schoolTextChanged("e"))
        XCTAssertEqual(store.state.schoolCaption, "Type your school's name", "the list opens from 2 letters")
        await store.send(.schoolTextChanged("exam"))
        XCTAssertEqual(store.state.tabKid?.school.matches.map(\.id), ["example-international", "example-primary"])
        XCTAssertEqual(store.state.schoolCaption, "Tap your school")
        XCTAssertTrue(store.state.isResultListOpen)
        // Layout v14: a tap on the veil closes the list; typing opens it again.
        await store.send(.resultVeilTapped)
        XCTAssertFalse(store.state.isResultListOpen)
        await store.send(.schoolTextChanged("examp"))
        XCTAssertTrue(store.state.isResultListOpen)
        await store.send(.schoolPicked(school))
        // The field resends its text when a pick closes the keyboard: the pick stays.
        await store.send(.schoolTextChanged(store.state.tabKid?.school.text ?? ""))
        XCTAssertNotNil(store.state.tabKid?.school.picked)
        XCTAssertFalse(store.state.isResultListOpen)
        let picked = store.state.tabKid?.school
        XCTAssertEqual([picked?.start, picked?.end, picked?.arriveBy, picked?.latest], [450, 810, 450, 460])
        XCTAssertEqual(picked?.hoursSource, "From the school website, checked 9 Nov")
        XCTAssertEqual(picked?.termsRow, .moe, "a known MOE school shows text, no check")
        XCTAssertEqual(store.state.termsValue, "MOE terms")
        XCTAssertEqual(picked?.usesMoeTerms, true)
        XCTAssertEqual(store.state.schoolCaption, "MOE primary · Example Town")
        XCTAssertFalse(store.state.canGoNext, "Kid B (4) has no pick yet")
        await kidBAtHome(store)
        XCTAssertTrue(store.state.canGoNext)
        await store.send(.timeChanged(.latest, 465))
        XCTAssertNil(store.state.tabKid?.school.hoursSource, "editing a value removes the source caption")
    }

    func testSchoolNotInTheListAsksAboutTermsAndOwnDatesShowTheBreaks() async {
        let store = store()
        await family(store)
        await store.send(.nextTapped)
        await store.send(.schoolTextChanged("zz"))
        XCTAssertEqual(store.state.schoolCaption, "No school with that name")
        await store.send(.notInListTapped)
        XCTAssertEqual(store.state.tabKid?.school.name, "zz")
        XCTAssertEqual(store.state.tabKid?.school.termsRow, .ask(answer: nil))
        await store.send(.moeAnswered(false))
        XCTAssertEqual(store.state.tabKid?.school.termsRow, .ask(answer: false), "Not sure keeps asking")
        await store.send(.moeAnswered(true))
        XCTAssertEqual(store.state.tabKid?.school.usesMoeTerms, true)
        XCTAssertEqual(store.state.tabKid?.school.termsRow, .check(isOn: true), "Yes turns into the MOE check")
        await store.send(.moeTermsToggled)
        XCTAssertEqual(store.state.tabKid?.school.termsRow, .check(isOn: false), "the grown-up can turn it off")
        XCTAssertEqual(store.state.tabKid?.school.usesMoeTerms, false)
        await store.send(.schoolPicked(international))
        XCTAssertEqual(store.state.tabKid?.school.termsRow, .own(breaks: 3))
        XCTAssertEqual(store.state.termsValue, "Own terms · 3 breaks")
        XCTAssertNil(store.state.termsCaption)
        XCTAssertEqual(store.state.tabKid?.school.usesMoeTerms, false)
        let times = store.state.tabKid?.school
        XCTAssertEqual([times?.start, times?.end, times?.arriveBy, times?.latest], [450, 900, 450, 460],
                       "nothing known: the fields keep the defaults")
    }

    /// A shown default time is a real value (user, 2026-11-18): a fresh form with a name and the
    /// school days is complete, and the fields print the defaults in ink.
    func testDefaultTimesCountWithoutTouchingAWheel() async {
        let store = store()
        await family(store)
        await kidBAtHome(store)
        await store.send(.nextTapped)
        XCTAssertFalse(store.state.canGoNext, "no school yet")
        XCTAssertEqual(store.state.timeLabel(.start).text, "7:30 am")
        XCTAssertFalse(store.state.timeLabel(.start).isPlaceholder)
        XCTAssertFalse(store.state.timeLabel(.latest).isPlaceholder)
        // Typed by hand.
        await store.send(.schoolTextChanged("Example Town School"))
        await store.send(.notInListTapped)
        XCTAssertTrue(store.state.tabKid?.school.isComplete ?? false)
        XCTAssertTrue(store.state.canGoNext)
        // Picked from the list without website hours.
        await store.send(.schoolTextChanged("eis"))
        await store.send(.schoolPicked(international))
        XCTAssertEqual(store.state.tabKid?.school.end, 900)
        XCTAssertTrue(store.state.canGoNext)
        // Preschool typed by hand: the name only.
        await store.send(.goesToTapped(.preschool))
        XCTAssertFalse(store.state.canGoNext)
        await store.send(.schoolTextChanged("Example Preschool"))
        await store.send(.notInListTapped)
        XCTAssertTrue(store.state.tabKid?.school.isComplete ?? false)
        XCTAssertTrue(store.state.canGoNext)
        XCTAssertEqual(store.state.timeLabel(.end).text, "3:00 pm")
    }

    func testKidsWithoutASchoolSkipGettingThereAndBackKeepsValues() async {
        let store = store()
        await family(store)
        await store.send(.nextTapped)
        XCTAssertEqual(store.state.tabKid?.goesTo, .school, "School is picked from 7")
        await store.send(.schoolTabTapped(store.state.kids[1].id))
        XCTAssertNil(store.state.tabKid?.goesTo, "nothing is picked under 7")
        await store.send(.goesToTapped(.home))
        XCTAssertEqual(store.state.atHomeLine, "Kid B is at home in the day.")
        XCTAssertEqual(store.state.placeSide?.body, "Kid B's day is on the clock: naps, meals and play.")
        await store.send(.schoolTabTapped(first))
        await store.send(.schoolPicked(school))
        await store.send(.nextTapped)
        XCTAssertEqual(store.state.step, .gettingThere)
        XCTAssertEqual(store.state.goingKid?.id, first, "only Kid A goes to school")
        XCTAssertFalse(store.state.canGoNext, "by bus, Next waits for a stop")
        XCTAssertEqual(store.state.unfinishedGoingTabs, [first])
        await store.send(.wayPicked(.walk))
        XCTAssertTrue(store.state.unfinishedGoingTabs.isEmpty)
        await store.send(.nextTapped)
        XCTAssertEqual(store.state.step, .almostDone)
        await store.send(.backTapped)
        await store.send(.backTapped)
        XCTAssertEqual(store.state.step, .school)
        XCTAssertEqual(store.state.tabKid?.school.picked, school, "going back keeps every value")
    }

    func testNoSchoolKidsGoStraightToAlmostDone() async {
        let store = store()
        await store.send(.nameChanged(first, "Kid B"))
        await store.send(.ageChanged(first, "4"))
        await store.send(.faceTapped(first, "kidGirl"))
        await store.send(.nextTapped)
        XCTAssertFalse(store.state.canGoNext, "every kid needs a pick")
        await store.send(.goesToTapped(.home))
        XCTAssertTrue(store.state.canGoNext)
        await store.send(.nextTapped)
        XCTAssertEqual(store.state.step, .almostDone)
    }

    /// Preschool: a typed name, days and drop-off / pick-up; a trip in S3; no MOE row.
    func testPreschoolIsTypedAndGetsATrip() async {
        let saved = LockIsolated<[ScheduleSnapshot]>([])
        let store = store(saved: saved)
        await store.send(.nameChanged(first, "Kid B"))
        await store.send(.ageChanged(first, "3"))
        await store.send(.faceTapped(first, "kidGirl"))
        await store.send(.nextTapped)
        await store.send(.goesToTapped(.school))
        XCTAssertEqual(store.state.schoolLabel, "School")
        await store.send(.goesToTapped(.preschool))
        XCTAssertEqual(store.state.schoolLabel, "Preschool", "the field's label follows the place")
        await store.send(.schoolTextChanged("Example Preschool"))
        XCTAssertTrue(store.state.tabKid?.school.isListOpen ?? false, "the preschool list opens")
        XCTAssertFalse(store.state.canGoNext, "a name from the list or typed by hand")
        await store.send(.notInListTapped)
        XCTAssertNil(store.state.tabKid?.school.termsRow, "typed by hand: no closures row")
        XCTAssertTrue(store.state.canGoNext, "a name is enough: the hours start on the defaults")
        await store.send(.timeChanged(.start, 480))
        await store.send(.timeChanged(.end, 720))
        XCTAssertTrue(store.state.canGoNext)
        await store.send(.nextTapped)
        XCTAssertEqual(store.state.step, .gettingThere)
        await store.send(.wayPicked(.walk))
        await store.send(.nextTapped)
        await store.send(.nextTapped)
        await store.receive(\.delegate.finished)
        let kid = saved.value.first?.kids.first
        XCTAssertEqual(kid?.school?.kind, .preschool)
        XCTAssertEqual(kid?.school?.name, "Example Preschool")
        XCTAssertEqual(saved.value.first?.routines.first?.blocks.first { $0.kind == .school }?.title, "Preschool")
    }

    /// Kid B (3) on S2 with Preschool picked.
    private func preschoolTab(_ store: TestStoreOf<SetupFeature>) async {
        await store.send(.nameChanged(first, "Kid B"))
        await store.send(.ageChanged(first, "3"))
        await store.send(.faceTapped(first, "kidGirl"))
        await store.send(.nextTapped)
        await store.send(.goesToTapped(.preschool))
    }

    /// Spec S2 "Where the kid goes in the day" (issue 034): the Preschool search lists the centres
    /// only, name over "Preschool · {address}", never the schools.
    func testThePreschoolSearchListsCentres() async {
        let store = store()
        await store.send(.task)
        await store.receive(\.directoryLoaded)
        await preschoolTab(store)
        XCTAssertEqual(store.state.schoolPlaceholder, "Preschool name")
        await store.send(.schoolTextChanged("example"))
        XCTAssertEqual(store.state.tabKid?.school.matches.map(\.id), ["example-care", "example-care-2", "example-kindergarten"])
        XCTAssertEqual(store.state.tabKid?.school.matches.first?.caption, "Preschool · 12 Maple Street")
        await store.send(.goesToTapped(.school))
        await store.send(.schoolTextChanged("example"))
        XCTAssertEqual(store.state.tabKid?.school.matches.map(\.id), ["example-international", "example-primary"],
                       "the school search keeps its list")
    }

    /// A child-care pick: its declared hours as Drop-off / Pick-up "From the ECDA listing", the
    /// playground picture, the address caption and "Closed on Teachers' Day and Children's Day" on.
    func testAChildCarePickPrefillsHoursAndClosures() async {
        let saved = LockIsolated<[ScheduleSnapshot]>([])
        let store = store(saved: saved)
        await store.send(.task)
        await store.receive(\.directoryLoaded)
        await preschoolTab(store)
        await store.send(.schoolTextChanged("example care"))
        await store.send(.schoolPicked(care))
        let form = store.state.tabKid?.school
        XCTAssertEqual(form?.name, "Example Care @ Maple Street")
        XCTAssertEqual(store.state.schoolCaption, "Preschool · 12 Maple Street")
        XCTAssertEqual(store.state.schoolFieldIcon, .playground)
        XCTAssertEqual(store.state.hoursLabel, "Drop-off")
        XCTAssertEqual(store.state.pickUpWord, "pick-up")
        XCTAssertEqual([form?.start, form?.end], [420, 1110])
        XCTAssertEqual(form?.hoursSource, "From the ECDA listing")
        XCTAssertEqual(form?.termsRow, .closures(isOn: true))
        XCTAssertEqual(store.state.termsCheckText, "Closed on Teachers' Day and Children's Day")
        await store.send(.closuresToggled)
        XCTAssertEqual(store.state.tabKid?.school.termsRow, .closures(isOn: false))
        XCTAssertTrue(store.state.canGoNext)
        await store.send(.nextTapped)
        await store.send(.wayPicked(.walk))
        await store.send(.nextTapped)
        await store.send(.nextTapped)
        await store.receive(\.delegate.finished)
        let school = saved.value.first?.kids.first?.school
        XCTAssertEqual(school?.kind, .preschool)
        XCTAssertEqual(school?.directoryID, "example-care", "the pick is kept, so its closures apply")
        XCTAssertEqual(school?.closesOnSchoolHolidays, false)
        XCTAssertEqual([school?.start, school?.end, school?.arriveBy], [420, 1110, 420])
    }

    /// Child care without declared hours takes "ECDA standard hours" (07:00–19:00); editing a time
    /// removes the caption.
    func testChildCareWithoutHoursTakesTheStandardHours() async {
        let store = store()
        await store.send(.task)
        await store.receive(\.directoryLoaded)
        await preschoolTab(store)
        await store.send(.schoolTextChanged("example care"))
        await store.send(.schoolPicked(careNoHours))
        XCTAssertEqual([store.state.tabKid?.school.start, store.state.tabKid?.school.end], [420, 1140])
        XCTAssertEqual(store.state.tabKid?.school.hoursSource, "ECDA standard hours")
        await store.send(.timeChanged(.end, 1080))
        XCTAssertNil(store.state.tabKid?.school.hoursSource)
    }

    /// A kindergarten: no standard hours, so Drop-off and Pick-up start blank, and "Use MOE school
    /// terms for holidays" is on.
    func testAKindergartenStartsBlankWithMoeTerms() async {
        let saved = LockIsolated<[ScheduleSnapshot]>([])
        let store = store(saved: saved)
        await store.send(.task)
        await store.receive(\.directoryLoaded)
        await preschoolTab(store)
        await store.send(.schoolTextChanged("example kindergarten"))
        await store.send(.schoolPicked(kindergarten))
        XCTAssertNil(store.state.tabKid?.school.start)
        XCTAssertNil(store.state.tabKid?.school.end)
        XCTAssertNil(store.state.tabKid?.school.hoursSource)
        XCTAssertTrue(store.state.timeLabel(.start).isPlaceholder)
        XCTAssertFalse(store.state.canGoNext, "a kindergarten's times are the grown-up's to set")
        XCTAssertEqual(store.state.tabKid?.school.termsRow, .check(isOn: true))
        await store.send(.timeChanged(.start, 480))
        await store.send(.timeChanged(.end, 720))
        XCTAssertTrue(store.state.canGoNext)
        await store.send(.nextTapped)
        await store.send(.wayPicked(.walk))
        await store.send(.nextTapped)
        await store.send(.nextTapped)
        await store.receive(\.delegate.finished)
        let school = saved.value.first?.kids.first?.school
        XCTAssertEqual(school?.usesMoeTerms, true)
        XCTAssertEqual(school?.directoryID, "example-kindergarten")
        XCTAssertNil(school?.closesOnSchoolHolidays)
    }

    /// A debug link over an existing family: Start asks first, and Cancel saves nothing.
    func testStartOverAFamilyAsksFirst() async {
        let saved = LockIsolated<[ScheduleSnapshot]>([])
        let store = store(saved: saved)
        await store.send(.nameChanged(first, "Kid B"))
        await store.send(.ageChanged(first, "4"))
        await store.send(.faceTapped(first, "kidGirl"))
        await store.send(.nextTapped)
        await store.send(.goesToTapped(.home))
        await store.send(.nextTapped)
        var state = store.state
        state.replacesFamily = true
        let asking = TestStore(initialState: state) { SetupFeature() } withDependencies: { [calendar, now] in
            $0.calendar = calendar
            $0.date.now = now
            $0.continuousClock = ImmediateClock()
            $0.uuid = .incrementing
            $0.scheduleStore.replaceFamily = { family in saved.withValue { $0.append(family) } }
        }
        asking.exhaustivity = .off
        await asking.send(.nextTapped)
        XCTAssertTrue(asking.state.isConfirmingReplace)
        await asking.send(.replaceCancelled)
        XCTAssertTrue(saved.value.isEmpty)
        await asking.send(.nextTapped)
        await asking.send(.replaceConfirmed)
        await asking.receive(\.delegate.finished)
        XCTAssertEqual(saved.value.count, 1)
    }

    /// S4: the lock goes off at once; on asks Face ID and stays off without it.
    /// Start saves the switches with the family.
    func testSwitchesAndTheLockCheck() async {
        let outcome = LockIsolated(ParentAuthOutcome.notAvailable)
        let savedSettings = LockIsolated<[AppSettings]>([])
        var state = SetupFeature.State(firstKid: first, calendar: calendar)
        state.step = .almostDone
        let store = TestStore(initialState: state) { SetupFeature() } withDependencies: { [calendar, now] in
            $0.calendar = calendar
            $0.date.now = now
            $0.continuousClock = ImmediateClock()
            $0.uuid = .incrementing
            $0.parentAuth.authenticate = { _ in outcome.value }
            $0.parentAuth.biometry = { .faceID }
            $0.appSettings.save = { settings in savedSettings.withValue { $0.append(settings) } }
            $0.scheduleStore.replaceFamily = { _ in }
        }
        store.exhaustivity = .off
        XCTAssertEqual(store.state.settingRows.map(\.isOn), [true, true], "every switch starts on")
        await store.send(.settingTapped(.grownupLock))
        XCTAssertFalse(store.state.settings.grownupLock)
        XCTAssertEqual(store.state.settingRows[0].caption, "Off: anyone who holds the clock for 2 s can change the plan.")
        XCTAssertTrue(store.state.settingRows[0].isWarning)
        await store.send(.settingTapped(.grownupLock))
        await store.receive(\.lockChecked)
        XCTAssertFalse(store.state.settings.grownupLock, "no Face ID: the lock stays off")
        XCTAssertEqual(store.state.settingRows[0].caption, "Set up Face ID in iPad Settings first.")
        outcome.setValue(.cancelled)
        await store.send(.settingTapped(.grownupLock))
        XCTAssertTrue(store.state.isCheckingLock)
        await store.send(.settingTapped(.grownupLock))
        XCTAssertTrue(store.state.isCheckingLock, "a second tap while checking does nothing")
        await store.receive(\.lockChecked)
        XCTAssertFalse(store.state.settings.grownupLock, "cancelled: still off")
        outcome.setValue(.success)
        await store.send(.settingTapped(.grownupLock))
        await store.receive(\.lockChecked)
        XCTAssertTrue(store.state.settings.grownupLock)
        await store.send(.settingTapped(.medals))
        await store.send(.nextTapped)
        await store.receive(\.saved)
        XCTAssertEqual(savedSettings.value, [AppSettings(grownupLock: true, medals: false)])
    }

    /// Spec "Several buses": S3 picks any number of equal buses, each with its own Ride row.
    func testS3PicksSeveralBusesEachWithItsRide() async {
        let store = store(saved: LockIsolated([]))
        await family(store)
        await store.send(.faceTapped(first, "kidGirl"))
        await store.send(.nextTapped)
        await kidBAtHome(store)
        await store.send(.schoolPicked(school))
        await store.send(.nextTapped)
        await store.send(.stopSearch(.textChanged("00000")))
        await store.receive(\.stopSearch.stopLooked)
        XCTAssertEqual(store.state.rideRows.map(\.service), [nil], "one Ride row before a bus is picked")
        await store.send(.serviceTapped("2"))
        await store.send(.serviceTapped("1"))
        XCTAssertEqual(store.state.goingKid?.going.services, ["1", "2"], "pill order")
        XCTAssertEqual(store.state.rideRows.map(\.label), ["Ride", ""])
        XCTAssertEqual(store.state.rideRows.map(\.caption), ["on 1", "on 2"])
        await store.send(.rideChanged(service: "2", minutes: 4))
        XCTAssertEqual(store.state.goingKid?.going.ride(on: "2"), 4)
        XCTAssertEqual(store.state.goingKid?.going.trip.leaveBefore, 15, "walk 10 + the fastest ride 4, up to 5")
    }

    /// Spec "Several buses" (v61): S3's "+ A bus that changes…" opens C2c over S3 with the going form's
    /// stop and buses; what C2c saves comes back to S3 as a pill, an edit or a removal replaces it,
    /// and Start saves the buses that change with the plan.
    func testS3BusesThatChangeComeBackAndSaveAtStart() async {
        let saved = LockIsolated<[ScheduleSnapshot]>([])
        let store = store(saved: saved)
        await family(store)
        await store.send(.nextTapped)
        await kidBAtHome(store)
        await store.send(.schoolPicked(school))
        await store.send(.nextTapped)
        XCTAssertEqual(store.state.changeLink, "A bus that changes…", "the link shows before a stop too")
        await store.send(.stopSearch(.textChanged("00000")))
        await store.receive(\.stopSearch.stopLooked)
        await store.send(.serviceTapped("1"))
        // A new bus that changes: C2c opens on the going form's stop and buses.
        await store.send(.changeLinkTapped)
        XCTAssertEqual(store.state.changeBuses?.ourStop.servicesAtStop, ["1", "2"])
        XCTAssertEqual(store.state.changeBuses?.fromName, "Example Stop")
        XCTAssertNil(store.state.changeBuses?.original)
        await store.send(.changeBuses(.presented(.firstBusTapped("2"))))
        await store.send(.changeBuses(.presented(.firstBusTapped("1"))))
        await store.send(.changeBuses(.presented(.thenChanged("33"))))
        await store.receive(\.changeBuses.presented.thenChecked)
        await store.send(.changeBuses(.presented(.ride1Changed(service: "2", minutes: 2))))
        await store.send(.changeBuses(.presented(.saveTapped)))
        await store.receive(\.changeBuses.presented.delegate.saved)
        XCTAssertNil(store.state.changeBuses, "back on S3")
        let change = BusChange(firstBuses: ["1", "2"], thenBus: "33", rides1: ["1": 10, "2": 2])
        XCTAssertEqual(store.state.goingKid?.going.changes, [change])
        XCTAssertEqual(store.state.changePills.map(\.title), ["1 · 2"])
        XCTAssertEqual(store.state.changePills.map(\.then), ["33"])
        XCTAssertTrue(store.state.hasBusPills)
        XCTAssertEqual(store.state.goingKid?.going.trip.leaveBefore, 20, "walk 10 + the fastest trip 10 (ride on 1)")
        // A second one, then the first is opened from its pill and removed.
        await store.send(.changeLinkTapped)
        await store.send(.changeBuses(.presented(.firstBusTapped("2"))))
        await store.send(.changeBuses(.presented(.thenChanged("56"))))
        await store.receive(\.changeBuses.presented.thenChecked)
        await store.send(.changeBuses(.presented(.saveTapped)))
        await store.receive(\.changeBuses.presented.delegate.saved)
        XCTAssertEqual(store.state.goingKid?.going.changes.count, 2)
        await store.send(.changeTapped(0))
        XCTAssertEqual(store.state.changeBuses?.original, change)
        await store.send(.changeBuses(.presented(.removeTapped)))
        await store.send(.changeBuses(.presented(.confirmAccepted)))
        await store.receive(\.changeBuses.presented.delegate.saved)
        let kept = BusChange(firstBuses: ["2"], thenBus: "56", rides1: ["2": 10])
        XCTAssertEqual(store.state.goingKid?.going.changes, [kept])
        // ← with nothing changed leaves the buses as they are.
        await store.send(.changeTapped(0))
        await store.send(.changeBuses(.presented(.backTapped)))
        await store.receive(\.changeBuses.presented.delegate.cancelled)
        XCTAssertNil(store.state.changeBuses)
        XCTAssertEqual(store.state.goingKid?.going.changes, [kept])
        await store.send(.nextTapped)
        XCTAssertTrue(saved.value.isEmpty, "nothing is saved before Start")
        await store.send(.nextTapped)
        await store.receive(\.saved)
        XCTAssertEqual(saved.value.first?.busPlans.first?.changes, [kept])
        XCTAssertEqual(saved.value.first?.busPlans.first?.services, ["1"])
    }

    /// A new stop drops the buses that change from the old one, as it drops the picked buses; the
    /// same text again or a name search keeps them.
    func testANewStopDropsTheBusesThatChange() async {
        let store = store()
        await family(store)
        await store.send(.nextTapped)
        await kidBAtHome(store)
        await store.send(.schoolPicked(school))
        await store.send(.nextTapped)
        await store.send(.stopSearch(.textChanged("00000")))
        await store.receive(\.stopSearch.stopLooked)
        await store.send(.changeLinkTapped)
        await store.send(.changeBuses(.presented(.firstBusTapped("2"))))
        await store.send(.changeBuses(.presented(.thenChanged("56"))))
        await store.receive(\.changeBuses.presented.thenChecked)
        await store.send(.changeBuses(.presented(.saveTapped)))
        await store.receive(\.changeBuses.presented.delegate.saved)
        XCTAssertEqual(store.state.goingKid?.going.changes.count, 1)
        await store.send(.serviceTapped("1"))
        // The field sending its text again, or typing a name to search, keeps them.
        await store.send(.stopSearch(.textChanged(store.state.goingSearch.text)))
        await store.send(.stopSearch(.textChanged("exa")))
        XCTAssertEqual(store.state.goingKid?.going.changes.count, 1)
        XCTAssertEqual(store.state.goingKid?.going.services, ["1"])
        await store.send(.stopSearch(.textChanged("11111")))
        XCTAssertEqual(store.state.goingKid?.going.services, [])
        XCTAssertEqual(store.state.goingKid?.going.changes, [])
    }

    func testStartSavesTheWholeFamilyOnce() async {
        let saved = LockIsolated<[ScheduleSnapshot]>([])
        let store = store(saved: saved)
        await family(store)
        await store.send(.faceTapped(first, "kidGirl"))
        await store.send(.nextTapped)
        await kidBAtHome(store)
        await store.send(.schoolPicked(school))
        await store.send(.nextTapped)
        await store.send(.stopSearch(.textChanged("00000")))
        await store.receive(\.stopSearch.stopLooked)
        await store.send(.serviceTapped("1"))
        await store.send(.walkChanged(0))
        XCTAssertEqual(store.state.walkEnds, StepEnds(canLower: false, canRaise: true), "− is off at 0")
        await store.send(.walkChanged(8))
        XCTAssertEqual(store.state.rideRows.map(\.ends), [StepEnds(canLower: true, canRaise: true)])
        await store.send(.nextTapped)
        XCTAssertEqual(store.state.step, .almostDone)
        XCTAssertTrue(saved.value.isEmpty, "nothing is saved before Start")
        await store.send(.nextTapped)
        XCTAssertFalse(store.state.canGoNext, "no second save while saving")
        await store.receive(\.saved)
        await store.receive(\.delegate.finished)
        await store.send(.nextTapped)
        await store.finish()
        XCTAssertEqual(saved.value.count, 1, "a second tap, while saving or after, saves nothing")
        let family = saved.value[0]
        XCTAssertEqual(family.kids.map(\.name), ["Kid A", "Kid B"])
        XCTAssertEqual(family.kids[0].face, "kidGirl")
        XCTAssertEqual(family.kids[1].face, "kidGirl", "every kid has a face (S1 needs one)")
        XCTAssertEqual(family.kids[0].school?.directoryID, "example-primary")
        XCTAssertNil(family.kids[1].school)
        XCTAssertEqual(family.kids[0].school?.latest, 460, "Latest stays on the school record")
        XCTAssertEqual(family.kids[0].school?.lateGrace, 10)
        XCTAssertEqual(family.busPlans, [BusPlan(kid: first, stop: "00000", services: ["1"], walk: 8, ride: 10,
                                                 lateGrace: 10, rides: ["1": 10])])
        XCTAssertEqual(family.routines.count, 6)
        XCTAssertEqual(Set(family.routines.map(\.from)), [Day(year: 2026, month: 1, day: 1)])
        let schoolBlock = family.routines.first { $0.kid == first && $0.dayType == .weekday }?
            .blocks.first { $0.kind == .school }
        XCTAssertEqual(schoolBlock?.trip, Trip(way: .bus, leaveBefore: 20), "walk 8 + ride 10, up to 5")
        XCTAssertEqual(family.missions.filter { $0.kid == first }.count, 6)
    }

    func testCarNeedsOnlyTheLeaveTime() async {
        let saved = LockIsolated<[ScheduleSnapshot]>([])
        let store = store(saved: saved)
        await family(store)
        await store.send(.nextTapped)
        await kidBAtHome(store)
        await store.send(.schoolPicked(school))
        await store.send(.nextTapped)
        await store.send(.wayPicked(.car))
        await store.send(.leaveChanged(95))
        XCTAssertEqual(store.state.leaveEnds, StepEnds(canLower: true, canRaise: false), "+ is off at 90")
        await store.send(.leaveChanged(15))
        XCTAssertEqual(store.state.leaveEnds, StepEnds(canLower: true, canRaise: true))
        XCTAssertEqual(store.state.leaveCaption, "before · 7:15 am")
        await store.send(.nextTapped)
        XCTAssertEqual(store.state.summaryWay?.detail, "Leave 15 min before")
        await store.send(.nextTapped)
        await store.receive(\.delegate.finished)
        XCTAssertEqual(saved.value.first?.busPlans, [])
    }

    /// Views hold no values: every step's words come from State, through the injected localizer.
    func testTheWordsComeFromState() {
        let state = SetupFeature.State(firstKid: first, calendar: calendar)
        XCTAssertEqual([state.saveErrorText, state.replaceTitle, state.replaceMessage, state.replaceCancel,
                        state.replaceAccept, state.familySideTitle, state.familySideBody, state.addKidTitle,
                        state.oneChildCaption, state.removeKeepTitle, state.removeAcceptTitle, state.goesLabel,
                        state.daysLabel, state.hoursLabel, state.arriveByLabel, state.latestWord,
                        state.dataSourcesTitle, state.notListedTitle, state.medalsTitle, state.goingLabel,
                        state.stopLabel, state.busesLabel, state.noBusesCaption, state.walkLabel, state.walkCaption,
                        state.leaveLabel, state.summaryTitle],
                       ["Couldn't save. Try again.", "Start over with this setup?", "The family on this iPad is replaced.",
                        "Cancel", "Replace", "This iPad is for the whole family.",
                        "Names, ages and colours show on every screen.", "Add a child",
                        "One child? Every screen shows just one panel.", "Keep", "Remove", "Goes to", "Days", "Hours",
                        "Arrive", "latest", "Data sources", "Not in the list? Type the name",
                        "Medals come from these times", "Going", "Stop", "Buses", "Pick the stop first", "Walk",
                        "door to the stop", "Leave", "You're set up"])
        XCTAssertEqual(state.medalRows.map(\.slot), [.medalGold, .medalSilver, .medalBronze])
        XCTAssertEqual(state.medalRows.map(\.name), ["Gold", "Silver", "Bronze"])
        XCTAssertEqual(state.medalRows.map(\.caption),
                       [state.medalCaptions.gold, state.medalCaptions.silver, state.medalCaptions.bronze])
        let keys = withDependencies { $0.localizer = .keys } operation: {
            SetupFeature.State(firstKid: first, calendar: calendar)
        }
        XCTAssertEqual([keys.saveErrorText, keys.replaceTitle, keys.replaceMessage, keys.replaceCancel,
                        keys.replaceAccept, keys.familySideTitle, keys.familySideBody, keys.addKidTitle,
                        keys.oneChildCaption, keys.removeKeepTitle, keys.removeAcceptTitle, keys.goesLabel,
                        keys.schoolLabel, keys.daysLabel, keys.hoursLabel, keys.arriveByLabel, keys.latestWord,
                        keys.dataSourcesTitle, keys.notListedTitle, keys.medalsTitle, keys.goingLabel,
                        keys.stopLabel, keys.busesLabel, keys.noBusesCaption, keys.walkLabel, keys.walkCaption,
                        keys.leaveLabel, keys.summaryTitle] + keys.medalRows.map(\.name),
                       ["editor.save_error", "setup.replace.title", "setup.replace.message", "setup.replace.cancel",
                        "setup.replace.accept", "s1.side.title", "s1.side.body", "s1.add", "s1.one_child",
                        "s1.remove.keep", "s1.remove", "s2.goes", "s2.school", "s2.days", "s2.hours", "s2.arrive_by",
                        "s2.latest", "hub.data_sources", "s2.school.not_listed", "s2.medals.title", "going.label",
                        "c2.stop", "s3.buses", "c2.buses.none", "c2.walk", "s3.walk.caption", "going.leave",
                        "s4.side.title", "s2.medal.gold", "s2.medal.silver", "s2.medal.bronze"])
    }

    /// Board S4's kids line: each face, and "Kid A ·" before the last kid's plain name.
    func testTheSummaryNamesEveryKid() async {
        let store = store()
        await family(store)
        XCTAssertEqual(store.state.summaryKids.map(\.text), ["Kid A ·", "Kid B"])
        XCTAssertEqual(store.state.summaryKids.map(\.face), ["kidGirl", "kidGirl"])
        XCTAssertEqual(store.state.summaryKids.map(\.colorIndex), [0, 1])
        await store.send(.addKidTapped)
        XCTAssertEqual(store.state.summaryKids.map(\.text), ["Kid A ·", "Kid B ·", "Child 3"])
        XCTAssertEqual(store.state.summaryKids.last?.face, "", "no face picked yet")
    }
}
