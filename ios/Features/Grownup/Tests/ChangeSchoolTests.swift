import ComposableArchitecture
import Domain
import Foundation
import Grownup
import ScheduleStore
import SchoolDirectory
import XCTest

/// G7 · Change school with made-up schools: search, pick, "Starts on", Save, pending, cancel.
@MainActor
final class ChangeSchoolTests: XCTestCase {
    private typealias F = Fixture
    private let tuesday = Day(year: 2026, month: 11, day: 10)
    private let riverside = SchoolEntry(id: "riverside-primary", name: "Riverside Primary", kind: .moe(.primary),
                                        area: "Example Town", hasPrimary: true, followsMoeTerms: true,
                                        hours: SchoolHours(start: 465, end: 810, checked: Day(year: 2026, month: 1, day: 5)),
                                        breakCount: 0, searchKeys: [])

    private func store(kids: [Kid] = SeedData.kids, savedKids: LockIsolated<[Kid]>,
                       savedRoutines: LockIsolated<[Routine]>,
                       opensAt: ChangeSchoolFeature.Place? = nil) -> TestStoreOf<ChangeSchoolFeature> {
        let directory = [riverside]
        let store = TestStore(initialState: ChangeSchoolFeature.State(kid: SeedData.kidA.id, today: tuesday,
                                                                      calendar: F.calendar, opensAt: opensAt)) {
            ChangeSchoolFeature()
        } withDependencies: {
            $0.calendar = F.calendar
            $0.scheduleStore.load = { ScheduleSnapshot(kids: kids, routines: SeedData.routines, items: []) }
            $0.scheduleStore.saveKid = { kid in savedKids.withValue { $0.append(kid) } }
            $0.scheduleStore.saveRoutine = { routine in savedRoutines.withValue { $0.append(routine) } }
            $0.schoolDirectory.schools = { directory }
            $0.schoolDirectory.preschools = { [] }
            $0.schoolDirectory.calendar = { _, _ in .none }
        }
        store.exhaustivity = .off
        return store
    }

    func testPickAndStartOnADateMakesAPendingChange() async {
        let kids = LockIsolated<[Kid]>([]), routines = LockIsolated<[Routine]>([])
        let store = store(savedKids: kids, savedRoutines: routines)
        await store.send(.task)
        await store.receive(\.loaded)
        XCTAssertEqual(store.state.form.startsOn, .date, "no term dates: pick a date")
        await store.send(.textChanged("river"))
        XCTAssertEqual(store.state.form.matches.map(\.id), ["riverside-primary"])
        await store.send(.picked(riverside))
        let january = Day(year: 2027, month: 1, day: 4)
        await store.send(.datePicked(january.date(calendar: F.calendar)))
        await store.send(.saveTapped)
        await store.receive(\.saved)
        await store.receive(\.delegate.openBuses)
        XCTAssertEqual(kids.value.last?.school?.name, SeedData.kidA.school?.name, "the old school until the day")
        XCTAssertEqual(kids.value.last?.pendingSchool?.school?.name, "Riverside Primary")
        XCTAssertEqual(kids.value.last?.pendingSchool?.from, january)
        // Issue 024: the new school keeps the old one's lists (the Morning routine) and Bring.
        XCTAssertEqual(kids.value.last?.pendingSchool?.school?.lists, SeedData.kidA.school?.lists)
        XCTAssertEqual(kids.value.last?.pendingSchool?.school?.bring, SeedData.kidA.school?.bring)
        // From that day the weekday template uses the new hours (Arrive by 7:45, ends 1:30).
        let school = routines.value.last?.blocks.first { $0.kind == .school }
        XCTAssertEqual(routines.value.last?.from, january)
        XCTAssertEqual(school?.start, 465)
        XCTAssertEqual(school?.end, 810)
    }

    /// A waiting hours change of the old school: a move after its day keeps it (it comes first); a move
    /// on or before its day cuts it off. It wrote no template, so the move writes only its own.
    func testAMoveBeforeAWaitingHoursChangeDropsIt() async {
        let waitingDay = Day(year: 2026, month: 11, day: 18)
        var later = SeedData.kidA.school!
        later.end = 840
        let kidA = SeedData.kidA.savingSchool(later, from: waitingDay, today: tuesday)
        func move(on day: Day) async -> (kid: Kid?, routines: [Routine]) {
            let kids = LockIsolated<[Kid]>([]), routines = LockIsolated<[Routine]>([])
            let store = store(kids: [kidA, SeedData.kidB], savedKids: kids, savedRoutines: routines)
            await store.send(.task)
            await store.receive(\.loaded)
            await store.send(.picked(riverside))
            await store.send(.datePicked(day.date(calendar: F.calendar)))
            await store.send(.saveTapped)
            await store.receive(\.saved)
            return (kids.value.last, routines.value)
        }
        let after = await move(on: Day(year: 2027, month: 1, day: 4))
        XCTAssertEqual(after.kid?.pendingHours?.from, waitingDay)
        let before = await move(on: Day(year: 2026, month: 11, day: 16))
        XCTAssertNil(before.kid?.pendingHours)
        XCTAssertEqual(before.routines.map(\.from), [Day(year: 2026, month: 11, day: 16)], "only the move's version")
        let sameDay = await move(on: waitingDay)
        XCTAssertNil(sameDay.kid?.pendingHours, "on its day the move wins")
    }

    /// Board G7: picking a school opens the "Starts on" card; its Cancel goes back to the search.
    func testPickingOpensTheCardAndCancelClosesIt() async {
        let store = store(savedKids: .init([]), savedRoutines: .init([]))
        await store.send(.task)
        await store.receive(\.loaded)
        XCTAssertFalse(store.state.form.isShowingStartsOn)
        await store.send(.picked(riverside))
        XCTAssertTrue(store.state.form.isShowingStartsOn)
        XCTAssertEqual(store.state.form.startsOnTabs.map(\.1), ["Next term", "Date"])
        await store.send(.cardCancelled)
        XCTAssertFalse(store.state.form.isShowingStartsOn)
        XCTAssertEqual(store.state.form.text, "")
    }

    func testCancelTheChangeKeepsTheOldSchool() async {
        var kidA = SeedData.kidA
        kidA.pendingSchool = PendingSchool(school: School(entry: riverside), from: Day(year: 2027, month: 1, day: 4))
        let kids = LockIsolated<[Kid]>([]), routines = LockIsolated<[Routine]>([])
        let store = store(kids: [kidA, SeedData.kidB], savedKids: kids, savedRoutines: routines)
        await store.send(.task)
        await store.receive(\.loaded)
        XCTAssertEqual(store.state.form.pendingLine, "From 4 Jan: Riverside Primary")
        await store.send(.cancelChangeTapped)
        XCTAssertTrue(store.state.form.isConfirmingCancel)
        await store.send(.cancelConfirmed)
        await store.finish()
        XCTAssertNil(kids.value.last?.pendingSchool)
        XCTAssertEqual(kids.value.last?.school, SeedData.kidA.school)
    }

    /// Views hold no values: before the store answers there is no form (no "At home" beside a
    /// picked School tab); `.loaded` builds the whole form, on the kid's place.
    func testLoadingShowsNoFormAndLoadedBuildsTheWholeForm() async {
        let store = store(savedKids: .init([]), savedRoutines: .init([]))
        XCTAssertEqual(store.state.phase, .loading)
        XCTAssertFalse(store.state.hidesKeyboard)
        await store.send(.task)
        await store.receive(\.loaded)
        let form = store.state.form
        XCTAssertEqual(form.stored, SeedData.kidA)
        XCTAssertEqual(form.routines, SeedData.routines)
        XCTAssertEqual(form.directory.map(\.id), ["riverside-primary"])
        XCTAssertEqual(form.place, .school, "Kid A goes to school")
        XCTAssertEqual(form.currentName, SeedData.kidA.school?.name)
        XCTAssertEqual(form.startsOn, .date, "no term dates: Date")
        XCTAssertEqual(form.date, tuesday)
        XCTAssertNil(form.picked)
        XCTAssertFalse(form.isShowingStartsOn)
    }

    /// A kid the store no longer has: the screen says it could not load, with no form.
    func testAMissingKidFailsToLoad() async {
        let store = store(kids: [SeedData.kidB], savedKids: .init([]), savedRoutines: .init([]))
        await store.send(.task)
        await store.receive(\.loaded)
        XCTAssertEqual(store.state.phase, .failed)
        XCTAssertEqual(store.state.loadFailedText, "Could not load. Go back and try again.")
        await store.send(.saveTapped)
        XCTAssertEqual(store.state.phase, .failed, "form actions do nothing without a form")
    }

    /// Save with no edits: Kid A stays at the same school, so nothing is saved.
    func testSaveWithNoEditsSavesNothing() async {
        let kids = LockIsolated<[Kid]>([]), routines = LockIsolated<[Routine]>([])
        let store = store(savedKids: kids, savedRoutines: routines)
        await store.send(.task)
        await store.receive(\.loaded)
        XCTAssertFalse(store.state.form.canSave)
        await store.send(.saveTapped)
        await store.finish()
        XCTAssertTrue(kids.value.isEmpty)
        XCTAssertTrue(routines.value.isEmpty)
    }

    func testAPendingSchoolBecomesTheSchoolOnItsDay() {
        var kidA = SeedData.kidA
        let day = Day(year: 2027, month: 1, day: 4)
        kidA.pendingSchool = PendingSchool(school: School(entry: riverside), from: day)
        XCTAssertEqual(kidA.applyingWaitingChanges(on: Day(year: 2027, month: 1, day: 3)), kidA)
        let after = kidA.applyingWaitingChanges(on: day)
        XCTAssertEqual(after.school?.name, "Riverside Primary")
        XCTAssertNil(after.pendingSchool)
    }

    /// Design session 2026-11-15: G7 opens on the kid's place ("Goes to"); At home goes straight to
    /// the "Starts on" card, and from that day the School slice is free time and the kid has no school.
    func testAtHomeFromTodayEndsSchool() async {
        let kids = LockIsolated<[Kid]>([]), routines = LockIsolated<[Routine]>([])
        let store = store(savedKids: kids, savedRoutines: routines)
        await store.send(.task)
        await store.receive(\.loaded)
        XCTAssertEqual(store.state.form.place, .school)
        XCTAssertEqual(store.state.form.placeTabs.map(\.1), ["School", "Preschool", "At home"])
        await store.send(.placeTapped(.home))
        XCTAssertTrue(store.state.form.isShowingStartsOn)
        XCTAssertEqual(store.state.form.cardTitle, "At home")
        await store.send(.datePicked(tuesday.date(calendar: F.calendar)))
        await store.send(.saveTapped)
        await store.receive(\.saved)
        await store.receive(\.delegate.finished)
        XCTAssertNil(kids.value.last?.school)
        XCTAssertNil(kids.value.last?.pendingSchool)
        XCTAssertFalse(routines.value.last?.blocks.contains { $0.kind == .school } ?? true)
    }

    /// G1's School "Remove" opens G7 on At home, with "Starts on" open, as a tap on At home does.
    func testOpensOnAtHome() async {
        let kids = LockIsolated<[Kid]>([]), routines = LockIsolated<[Routine]>([])
        let opened = store(savedKids: kids, savedRoutines: routines, opensAt: .home)
        await opened.send(.task)
        await opened.receive(\.loaded)
        XCTAssertEqual(opened.state.form.place, .home)
        XCTAssertTrue(opened.state.form.isShowingStartsOn)
        XCTAssertEqual(opened.state.form.cardTitle, "At home")
    }

    /// A kid at home starting preschool: typed name, drop-off and pick-up, Save opens the card; a
    /// Preschool slice goes into the template on those hours.
    func testAKidAtHomeStartsPreschool() async {
        let kids = LockIsolated<[Kid]>([]), routines = LockIsolated<[Routine]>([])
        let store = TestStore(initialState: ChangeSchoolFeature.State(kid: SeedData.kidB.id, today: tuesday,
                                                                      calendar: F.calendar)) {
            ChangeSchoolFeature()
        } withDependencies: {
            $0.calendar = F.calendar
            $0.scheduleStore.load = { ScheduleSnapshot(kids: SeedData.kids, routines: SeedData.routines, items: []) }
            $0.scheduleStore.saveKid = { kid in kids.withValue { $0.append(kid) } }
            $0.scheduleStore.saveRoutine = { routine in routines.withValue { $0.append(routine) } }
            $0.schoolDirectory.schools = { [] }
            $0.schoolDirectory.preschools = { [] }
            $0.schoolDirectory.calendar = { _, _ in .none }
        }
        store.exhaustivity = .off
        await store.send(.task)
        await store.receive(\.loaded)
        XCTAssertEqual(store.state.form.place, .home)
        XCTAssertFalse(store.state.form.canSave, "already at home")
        await store.send(.placeTapped(.preschool))
        XCTAssertFalse(store.state.form.canContinuePreschool, "no name yet")
        await store.send(.preschoolNameChanged("Example Preschool"))
        XCTAssertFalse(store.state.form.canContinuePreschool, "a search word is not a place yet")
        XCTAssertTrue(store.state.form.isPreschoolListOpen, "the list shows its \"Not in the list?\" row")
        await store.send(.preschoolNotListedTapped)
        XCTAssertTrue(store.state.form.canContinuePreschool, "the default drop-off and pick-up count")
        XCTAssertEqual(store.state.form.preschoolCaption, "Not from the preschool list")
        XCTAssertEqual([store.state.form.dropOff, store.state.form.pickUp], [450, 900])
        await store.send(.dropOffPicked(Day(year: 2026, month: 1, day: 1).date(minute: 510, calendar: F.calendar)))
        await store.send(.pickUpPicked(Day(year: 2026, month: 1, day: 1).date(minute: 750, calendar: F.calendar)))
        await store.send(.preschoolSaveTapped)
        XCTAssertTrue(store.state.form.isShowingStartsOn)
        XCTAssertEqual(store.state.form.cardTitle, "Example Preschool")
        let start = Day(year: 2026, month: 12, day: 1)
        await store.send(.datePicked(start.date(calendar: F.calendar)))
        await store.send(.saveTapped)
        await store.receive(\.saved)
        await store.receive(\.delegate.openBuses)
        let pending = kids.value.last?.pendingSchool
        // Issue 024: a kid who was at home gets their Morning routine on the new place's before list.
        XCTAssertEqual(pending?.school?.lists?.before, [MissionBundle.morningID(for: SeedData.kidB.id)])
        XCTAssertEqual(pending?.from, start)
        XCTAssertEqual(pending?.school?.kind, .preschool)
        XCTAssertEqual(pending?.school?.start, 510)
        let slice = routines.value.last?.blocks.first { $0.kind == .school }
        XCTAssertEqual(slice?.title, "Preschool")
        XCTAssertEqual(slice?.start, 510)
        XCTAssertEqual(slice?.end, 750)
    }

    /// G7 follows S2 (design session 2026-12-03): a school typed by hand counts only after "Not in
    /// the list?", and then opens "Starts on" with S2's default hours.
    func testASchoolTypedByHandNeedsNotInTheList() async {
        let kids = LockIsolated<[Kid]>([]), routines = LockIsolated<[Routine]>([])
        let store = store(savedKids: kids, savedRoutines: routines)
        await store.send(.task)
        await store.receive(\.loaded)
        await store.send(.textChanged("Example Hill School"))
        XCTAssertTrue(store.state.form.isSchoolListOpen)
        XCTAssertTrue(store.state.form.matches.isEmpty)
        XCTAssertFalse(store.state.form.canSave, "a search word is not a school")
        await store.send(.schoolNotListedTapped)
        XCTAssertFalse(store.state.form.isSchoolListOpen)
        XCTAssertTrue(store.state.form.isShowingStartsOn)
        XCTAssertEqual(store.state.form.cardTitle, "Example Hill School")
        await store.send(.datePicked(Day(year: 2027, month: 1, day: 4).date(calendar: F.calendar)))
        await store.send(.saveTapped)
        await store.receive(\.saved)
        let school = kids.value.last?.pendingSchool?.school
        XCTAssertEqual(school?.name, "Example Hill School")
        XCTAssertNil(school?.directoryID)
        XCTAssertEqual([school?.start, school?.end, school?.arriveBy, school?.latest], [450, 900, 450, 460])
    }

    // MARK: Preschool search (spec S2 "Where the kid goes in the day", issue 034; G7 uses S2's parts)

    private let care = SchoolEntry(id: "example-care", name: "Example Care @ Maple Street", kind: .preschool(.childCare),
                                   area: nil, hasPrimary: false, followsMoeTerms: false,
                                   hours: SchoolHours(start: 420, end: 1110, checked: Day(year: 2026, month: 7, day: 17)),
                                   address: "12 Maple Street", searchKeys: ["example care"])
    private let kindergarten = SchoolEntry(id: "example-kindergarten", name: "Example Kindergarten",
                                           kind: .preschool(.kindergarten), area: nil, hasPrimary: false,
                                           followsMoeTerms: true, hours: nil, address: "4 Pine Lane",
                                           searchKeys: ["example kindergarten"])

    private func preschoolStore(kids: LockIsolated<[Kid]>, years: LockIsolated<[School]> = LockIsolated([]))
        -> TestStoreOf<ChangeSchoolFeature> {
        let store = TestStore(initialState: ChangeSchoolFeature.State(kid: SeedData.kidB.id, today: tuesday,
                                                                      calendar: F.calendar)) {
            ChangeSchoolFeature()
        } withDependencies: { [care, kindergarten] in
            $0.calendar = F.calendar
            $0.scheduleStore.load = { ScheduleSnapshot(kids: SeedData.kids, routines: SeedData.routines, items: []) }
            $0.scheduleStore.saveKid = { kid in kids.withValue { $0.append(kid) } }
            $0.scheduleStore.saveRoutine = { _ in }
            $0.schoolDirectory.schools = { [] }
            $0.schoolDirectory.preschools = { [care, kindergarten] }
            $0.schoolDirectory.calendar = { school, _ in
                years.withValue { $0.append(school) }
                return .none
            }
        }
        store.exhaustivity = .off
        return store
    }

    /// A child-care pick in G7: the address caption, Drop-off / Pick-up "From the ECDA listing", the
    /// closures check; the saved place keeps the pick and the check.
    func testAPreschoolFromTheListInG7() async {
        let kids = LockIsolated<[Kid]>([]), years = LockIsolated<[School]>([])
        let store = preschoolStore(kids: kids, years: years)
        await store.send(.task)
        await store.receive(\.loaded)
        await store.send(.placeTapped(.preschool))
        XCTAssertEqual(store.state.form.preschoolLabel, "Centre")
        await store.send(.preschoolNameChanged("example"))
        XCTAssertEqual(store.state.form.preschoolMatches.map(\.id), ["example-care", "example-kindergarten"])
        await store.send(.preschoolPicked(care))
        let form = store.state.form
        XCTAssertEqual(form.preschoolName, "Example Care @ Maple Street")
        XCTAssertTrue(form.preschoolMatches.isEmpty)
        XCTAssertEqual(form.preschoolCaption, "Preschool · 12 Maple Street")
        XCTAssertTrue(form.preschoolIsPicked)
        XCTAssertEqual([form.dropOff, form.pickUp], [420, 1110])
        XCTAssertEqual(form.hoursSource, "From the ECDA listing")
        XCTAssertEqual(form.hoursLabel, "Drop-off")
        XCTAssertEqual(form.closuresRow, .closures(isOn: true))
        XCTAssertEqual(form.closuresText, "Off on Teachers' & Children's Day")
        await store.send(.closuresRowTapped)
        XCTAssertEqual(store.state.form.closuresRow, .closures(isOn: false))
        await store.send(.preschoolSaveTapped)
        await store.receive(\.pickedYearLoaded)
        XCTAssertEqual(years.value.last?.directoryID, "example-care", "Next term counts in the centre's own year")
        await store.send(.datePicked(Day(year: 2026, month: 12, day: 1).date(calendar: F.calendar)))
        await store.send(.saveTapped)
        await store.receive(\.saved)
        let school = kids.value.last?.pendingSchool?.school
        XCTAssertEqual(school?.kind, .preschool)
        XCTAssertEqual(school?.directoryID, "example-care")
        XCTAssertEqual(school?.closesOnSchoolHolidays, false)
        XCTAssertEqual([school?.start, school?.end], [420, 1110])
    }

    /// A kindergarten keeps the times (it has no standard hours) with "Use MOE school terms for
    /// holidays" on; typing again drops the pick, and a typed name still saves.
    func testAKindergartenAndATypedNameInG7() async {
        let kids = LockIsolated<[Kid]>([])
        let store = preschoolStore(kids: kids)
        await store.send(.task)
        await store.receive(\.loaded)
        await store.send(.placeTapped(.preschool))
        await store.send(.preschoolNameChanged("example kin"))
        await store.send(.preschoolPicked(kindergarten))
        XCTAssertEqual([store.state.form.dropOff, store.state.form.pickUp], [450, 900], "no hours: the times stay")
        XCTAssertNil(store.state.form.hoursSource)
        XCTAssertEqual(store.state.form.closuresRow, .moeTerms(isOn: true))
        XCTAssertEqual(store.state.form.closuresText, "Use MOE school terms for holidays")
        await store.send(.dropOffPicked(Day(year: 2026, month: 1, day: 1).date(minute: 480, calendar: F.calendar)))
        await store.send(.preschoolNameChanged("Example Garden"))
        XCTAssertFalse(store.state.form.preschoolIsPicked, "typing drops the pick")
        XCTAssertNil(store.state.form.closuresRow, "a typed name has no closures row")
        XCTAssertFalse(store.state.form.canContinuePreschool, "typing alone is a search")
        await store.send(.preschoolNotListedTapped)
        XCTAssertTrue(store.state.form.canContinuePreschool)
        await store.send(.preschoolSaveTapped)
        await store.send(.datePicked(Day(year: 2026, month: 12, day: 1).date(calendar: F.calendar)))
        await store.send(.saveTapped)
        await store.receive(\.saved)
        let school = kids.value.last?.pendingSchool?.school
        XCTAssertEqual(school?.name, "Example Garden")
        XCTAssertNil(school?.directoryID)
        XCTAssertNil(school?.usesMoeTerms)
        XCTAssertEqual(school?.start, 480)
    }
}

private extension ChangeSchoolFeature.State {
    /// The ready form (tests read it after `.loaded`).
    var form: ChangeSchoolFeature.Form {
        guard case let .ready(form) = phase else { preconditionFailure("the form is not loaded") }
        return form
    }
}
