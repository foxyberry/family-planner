import Foundation

/// Spec A1 "Holiday scene" (issue 023): which crayon scene sits behind the home clock today, named
/// by the file the art pipeline writes (`make art-scenes`: `<fileName>@2x.heic`).
public enum HolidayScene {
    /// The school-holiday scene (the beach).
    public static let schoolBreak = "school-break" // copy-ok: a file name, never shown

    /// Today's scene's file name, or nil:
    /// - a public holiday shows its own scene (an "(observed)" day its holiday's), never the beach;
    /// - else the beach when every kid with a school or preschool is in a school break that day. A
    ///   school without calendar data has no breaks, so its kid is never off (a wrong beach would
    ///   tell a kid "no school" on a school day); a kid without a school is left out; no school
    ///   kids, no beach (design session, 2026-12-01).
    ///
    /// The caller hides it at night and shows none when the scene has no file yet.
    public static func fileName(on day: Day, kids: [Kid], family: FamilyCalendar) -> String? {
        if family.publicHolidays.contains(day) {
            return family.holidayName(on: day).map(fileName(holiday:))
        }
        let schoolKids = kids.filter { $0.school != nil }
        guard !schoolKids.isEmpty,
              schoolKids.allSatisfy({ family.breakName($0.id, on: day) != nil }) else { return nil }
        return schoolBreak
    }

    /// A holiday's name as a file name: lower case, letters and digits, words joined by "-", an
    /// apostrophe dropped ("New Year's Day" → "new-years-day").
    public static func fileName(holiday name: String) -> String {
        let words = name.lowercased()
            .replacingOccurrences(of: "'", with: "")
            .replacingOccurrences(of: "\u{2019}", with: "")
            .components(separatedBy: CharacterSet.alphanumerics.inverted)
        return words.filter { !$0.isEmpty }.joined(separator: "-")
    }
}
