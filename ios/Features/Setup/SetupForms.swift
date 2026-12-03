import Domain
import Foundation
import Grownup
import Strings

/// Where a kid goes in the day (S2 "Goes to"; user, 2026-11-09: preschool from about 2, so age
/// only sets the default).
public enum GoesTo: Hashable, Sendable, CaseIterable {
    case school, preschool, home
}

/// One kid card in S1 and the kid's answers in S2 and S3.
public struct KidEntry: Equatable, Identifiable {
    /// From this age "School" is picked in S2; younger kids start with nothing picked.
    public static let schoolAge = 7
    public static let colours = 4

    public var id: UUID
    public var name = ""
    public var ageText = ""
    /// 0 blue, 1 orange, 2 green, 3 purple (`CrayonColor.kidPalette`).
    public var colorIndex: Int
    /// `kidGirl` or `kidBoy`; nil until tapped (the name field shows the colour dot until then).
    public var face: String?
    public var school = SchoolForm()
    public var going = GoingForm()
    /// The grown-up's pick in S2's "Goes to" row; nil until tapped.
    public var goesToChoice: GoesTo?

    public init(id: UUID, colorIndex: Int) {
        self.id = id
        self.colorIndex = colorIndex
    }

    public var trimmedName: String { name.trimmingCharacters(in: .whitespacesAndNewlines) }

    /// The age typed, when it is a whole number from 1 to 18.
    public var age: Int? { Int(ageText.trimmingCharacters(in: .whitespaces)).flatMap { (1...18).contains($0) ? $0 : nil } }

    /// The pick, or "School" from age 7 (spec S2: nothing picked for younger kids).
    public var goesTo: GoesTo? { goesToChoice ?? ((age ?? 0) >= Self.schoolAge ? .school : nil) }

    /// A kid who goes out in the day (school or preschool): S3 asks how they get there.
    public var goesOut: Bool { goesTo == .school || goesTo == .preschool }

    /// S2 is done for this kid: a pick, and for school or preschool a complete form.
    public var placeIsComplete: Bool {
        switch goesTo {
        case .home: true
        case .school, .preschool: school.isComplete
        case nil: false
        }
    }

    /// The name, or "Child 2" while it is empty (tabs, captions).
    public func shownName(index: Int) -> String {
        trimmedName.isEmpty ? L10n.tr("s1.child", index + 1) : trimmedName
    }
}

/// S2 for one kid: the school from the list (or typed by hand), its days and times, and its terms.
public struct SchoolForm: Equatable, Sendable {
    /// Letters typed before the list opens.
    public static let searchFrom = 2

    /// School: the school list; preschool: the preschool list, days and drop-off / pick-up (spec S2).
    public var kind: SchoolKind = .school
    public var text = ""
    public var picked: SchoolEntry?
    /// "Not in the list?" was tapped: `text` is the school's name.
    public var typedByHand = false
    public var matches: [SchoolEntry] = []
    public var days: Set<Weekday> = Weekday.schoolDays
    /// The times start on the defaults (shown in ink and counted as answers; user, 2026-11-18), so
    /// Next works without touching a wheel. A school's website hours replace them when picked.
    public var start: Int? = School.defaultStart
    public var end: Int? = School.defaultEnd
    public var arriveBy: Int? = School.defaultStart
    public var latest: Int? = School.defaultStart + School.defaultGrace
    /// "From the school website, checked 9 Nov" while Hours, Arrive by and Latest are as the school
    /// website states them; editing a value removes it.
    public var hoursSource: String?
    /// The website's hours for weekdays that differ, kept while the hours are as the site states them.
    public var websiteDays: [Weekday: SchoolDayHours] = [:]
    /// The MOE terms check, or the answer to "Does your school follow the MOE term dates?".
    public var usesMoeTerms = false
    /// The pill tapped for that question (nil: none yet).
    public var moeAnswer: Bool?
    /// Child care: "Closed on Teachers' Day and Children's Day" (on until the grown-up turns it off).
    public var closesOnSchoolHolidays = true

    public init() {}

    /// Puts the four times back on the defaults (a school without website hours, or typed by hand).
    public mutating func resetTimes() {
        let fresh = SchoolForm()
        start = fresh.start
        end = fresh.end
        arriveBy = fresh.arriveBy
        latest = fresh.latest
    }

    public var name: String? {
        if let picked { return picked.name }
        let typed = text.trimmingCharacters(in: .whitespacesAndNewlines)
        return typedByHand && !typed.isEmpty ? typed : nil
    }

    /// The list is open from 2 letters until a school is picked or typed by hand.
    public var isListOpen: Bool {
        picked == nil && !typedByHand && !isListClosed
            && text.filter(\.isLetter).count >= Self.searchFrom
    }

    /// A tap on the veil closed the list; typing opens it again.
    public var isListClosed = false

    public var isComplete: Bool {
        guard name != nil, !days.isEmpty, let start, let end, start < end else { return false }
        if kind == .preschool { return true }
        guard let arriveBy, let latest else { return false }
        return arriveBy <= latest && latest < end
    }

    /// What the Terms row shows (spec S2 "Terms row", layout v63): a school our data knows shows
    /// its terms as text and never asks, so its own dates are never overridden.
    public enum TermsRow: Equatable, Sendable {
        /// An MOE school, or one that follows MOE terms: "MOE terms".
        case moe
        /// A school with its own terms: "Own terms · {n} breaks", or "Own terms".
        case own(breaks: Int)
        /// Not known or typed by hand: "Does your school follow the MOE term dates?" (Yes / Not sure).
        case ask(answer: Bool?)
        /// After "Yes": the MOE check, which the grown-up can turn off again. A kindergarten from
        /// the preschool list starts with it on.
        case check(isOn: Bool)
        /// Child care from the preschool list: "Closed on Teachers' Day and Children's Day".
        case closures(isOn: Bool)
    }

    /// The picked entry's preschool type (nil for a school, an international school or none).
    public var preschoolType: SchoolEntry.PreschoolType? {
        guard case let .preschool(type)? = picked?.kind else { return nil }
        return type
    }

    public var termsRow: TermsRow? {
        // Spec S2 "Where the kid goes in the day": closures follow the centre's type; a preschool
        // typed by hand has no row.
        switch preschoolType {
        case .childCare?: return .closures(isOn: closesOnSchoolHolidays)
        case .kindergarten?: return .check(isOn: usesMoeTerms)
        case nil: break
        }
        guard kind == .school || picked != nil else { return nil }
        if let picked {
            switch picked.followsMoeTerms {
            case true?: return .moe
            case false?: return .own(breaks: picked.breakCount)
            case nil: break
            }
        } else if !typedByHand {
            return nil
        }
        return moeAnswer == true ? .check(isOn: usesMoeTerms) : .ask(answer: moeAnswer)
    }
}

/// S3 for one kid with a school: how they go, and by bus the stop, buses, walk and ride.
public struct GoingForm: Equatable {
    public static let ways: [Way] = [.walk, .bus, .car, .taxi]
    public static let defaultLeave = 10

    public var way: Way = .bus
    public var search = StopSearchFeature.State()
    /// Spec "Several buses": the kid's buses, all equal, in pill order.
    public var services: [String] = []
    public var walk = BusPlan.defaultWalk
    /// The ride before any bus is picked, and the one a newly picked bus starts with.
    public var ride = BusPlan.defaultRide
    /// Each picked bus's own ride.
    public var rides: [String: Int] = [:]
    /// The buses that change (C2c, opened from S3), kept here until Start saves them with the plan.
    public var changes: [BusChange] = []
    /// The stop code the picked buses and the buses that change belong to: a new stop drops them.
    public var busesStop = ""
    /// Walk, car or taxi: minutes before the school starts.
    public var leaveBefore = GoingForm.defaultLeave

    public init() {}

    /// S3: a route is finished once a bus kid has a stop; walk, car and taxi need
    /// nothing more. Bus numbers stay optional, since a build without live times cannot list them.
    public var isFinished: Bool { way != .bus || search.stop.count == 5 }

    public func ride(on service: String) -> Int { rides[service] ?? ride }

    /// By bus the kid leaves the walk and the fastest trip (a direct ride, or a bus that changes)
    /// before the start, rounded up to 5 minutes.
    public var trip: Trip {
        guard way == .bus else { return Trip(way: way, leaveBefore: leaveBefore) }
        let fastest = (services.map(ride(on:)) + changes.flatMap(\.routes).map(\.trip)).min() ?? ride
        return Trip(way: .bus, leaveBefore: min((walk + fastest + 4) / 5 * 5, 90))
    }
}
