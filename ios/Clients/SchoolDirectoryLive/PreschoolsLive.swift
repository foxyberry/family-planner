import Domain
import Foundation
import SchoolDirectory
import Strings

// MARK: Preschools (spec S2 "Where the kid goes in the day", issue 034)

/// `preschools-sg.json` (private data repo, `make private`): the ECDA centres, their type, address
/// and declared weekday hours.
struct PreschoolFile: Decodable, Versioned {
    struct Centre: Decodable {
        struct Hours: Decodable {
            struct Span: Decodable {
                let open: String?
                let close: String?
            }

            let weekdayFullDay: Span?
            let lastUpdated: String?
        }

        let id: String
        let status: String
        let name: String
        let searchKeys: [String]
        let types: [String]
        let isMoeKindergarten: Bool?
        let address: String?
        let hours: Hours?

        /// A kindergarten (MOE Kindergartens too) follows the MOE terms; every other centre, an
        /// upcoming one without a licence class yet included, is child care.
        var type: SchoolEntry.PreschoolType {
            types.contains("kindergarten") || isMoeKindergarten == true ? .kindergarten : .childCare
        }

        /// The centre's declared weekday hours, dated by the listing's last update.
        func entry(listed: Day?) -> SchoolEntry {
            let span = hours?.weekdayFullDay
            let stated: SchoolHours? = BundledSchools.minute(span?.open).flatMap { start in
                guard let checked = BundledSchools.day(hours?.lastUpdated) ?? listed else { return nil }
                return SchoolHours(start: start, end: BundledSchools.minute(span?.close), checked: checked)
            }
            return SchoolEntry(id: id, name: name, kind: .preschool(type), area: nil, hasPrimary: false,
                               followsMoeTerms: type == .kindergarten, hours: stated, address: address,
                               isUpcoming: status == "upcoming", searchKeys: searchKeys)
        }
    }

    /// A data set the list was made from; only those with an attribution ask for a notice.
    struct Source: Decodable {
        let name: String
        let attribution: String?
    }

    let schemaVersion: Int
    let retrievedAt: String?
    let sources: [Source]
    let centres: [Centre]

    var entries: [SchoolEntry] {
        let listed = BundledSchools.day(retrievedAt)
        return centres.map { $0.entry(listed: listed) }
    }

    /// The licence notices (Data sources): the attribution names its licence's address last.
    var notices: [DataSource] {
        sources.compactMap { source in
            guard let attribution = source.attribution else { return nil }
            let link = attribution.split(separator: " ").last { $0.hasPrefix("https://") }.map(String.init) ?? ""
            return DataSource(name: source.name, attribution: attribution, licenceURL: link)
        }
    }
}

/// `preschool-calendar-rules.json`: per year, the weekdays child and infant care centres close
/// (public holidays, Teachers' Day, Children's Day). Kindergartens follow the MOE calendar instead.
struct PreschoolRulesFile: Decodable, Versioned {
    struct Year: Decodable {
        struct Holiday: Decodable {
            let date: String
        }

        struct Closures: Decodable {
            let closedWeekdays: [String]?
        }

        let publicHolidays: [Holiday]?
        let infantAndChildCare: Closures?
    }

    let schemaVersion: Int
    let years: [String: Year]

    /// The child-care year: every closed weekday is closed; the ones that are not public holidays
    /// (Teachers' Day, Children's Day) are the centre's breaks, named as the MOE calendar names that
    /// day (spec K1 "Marks": public holidays are not breaks). A year the file lacks closes nothing
    /// beyond the public holidays.
    func childCare(names: [Day: String]) -> SchoolCalendar {
        var closed: Set<Day> = []
        var breaks: [Day: String] = [:]
        for year in years.values {
            let holidays = Set((year.publicHolidays ?? []).compactMap { BundledSchools.day($0.date) })
            for day in (year.infantAndChildCare?.closedWeekdays ?? []).compactMap(BundledSchools.day) {
                closed.insert(day)
                if !holidays.contains(day) { breaks[day] = names[day] ?? L10n.tr("calendar.preschool_closed") }
            }
        }
        return SchoolCalendar(closed: closed, breaks: breaks)
    }
}
