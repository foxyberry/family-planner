#if DEBUG
import CrayonKit
import KitArt
import SwiftUI

/// Every design-system part on one screen, grouped like the design boards (0b controls,
/// 0c content, 0f frames). New parts are added here first. Reached from parent mode in debug builds.
public struct ComponentGallery: View {
    @Environment(\.sizing) private var sizing
    /// The kid card's words (made up, gallery only).
    static let kidWords = KidCard.Words(name: "Name", namePlaceholder: "Child's name", age: "Age", agePlaceholder: "Age",
                                        colour: "Colour", face: "Face", colourCount: 4,
                                        faces: [.kidGirl, .kidBoy])

    /// A made-up November for the K1 parts: a holiday on the 8th and 9th, a break from the 21st,
    /// today the 22nd.
    static var november: [[CalendarCell.Mark?]] {
        let cells: [CalendarCell.Mark?] = (0..<42).map { index in
            let day = index - 5
            guard (1...30).contains(day) else { return nil }
            return CalendarCell.Mark(number: "\(day)", kids: day >= 21 ? [0] : [], isHoliday: day == 8 || day == 9,
                                     isToday: day == 22)
        }
        return stride(from: 0, to: 42, by: 7).map { Array(cells[$0..<($0 + 7)]) }
    }

    @State private var tab = 0
    @State private var monday = true
    @State private var tuesday = false
    @State private var name = ""
    @State private var time = Date(timeIntervalSince1970: 7 * 3600 + 30 * 60)
    @State private var picture: KitSlot? = .actSwim
    @State private var choice = "Every week"
    private let onBack: (() -> Void)?

    /// `onBack` shows the crayon Back button in a header (parent mode); previews leave it out.
    public init(onBack: (() -> Void)? = nil) {
        self.onBack = onBack
    }

    public var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: Spacing.xl) {
                if let onBack {
                    GrownupHeader(title: "Design gallery", caption: "Grown-ups only", onBack: onBack)
                }
                section("0b · Controls") {
                    InkButton("Missions") {}
                    // Off (a Save with nothing to save yet): 40 %, no taps.
                    InkButton("Save", isEnabled: false) {}
                    HStack(spacing: Spacing.m) {
                        RoundButton(glyph: .chevronLeft) {}
                        RoundButton(glyph: .plus) {}
                        RoundButton(glyph: .close) {}.size(48)
                        // G0: the pencil way in.
                        RoundButton(picture: .pencil) {}
                        RoundButton(picture: .pencil) {}.look(.night)
                        // G1 Undo (on) and Redo (off: 40 %, no taps).
                        RoundButton(glyph: .undo) {}.size(72)
                        RoundButton(glyph: .redo) {}.size(72).enabled(false)
                        PillToggle("12", isOn: true) {}
                        PillToggle("34", isOn: false) {}
                        CrayonSwitch(isOn: true)
                        CrayonSwitch(isOn: false)
                        // G2b Medal without a trip (off: 40 %).
                        CrayonSwitch(isOn: false, isEnabled: false)
                        CheckMark(isDone: true)
                        CheckMark(isDone: false)
                    }
                    // C2 / S3 (layout v61): the bus pills wrap; a bus that changes is its words + 80.
                    PillToggleGrid(controlWidth: 616) {
                        PillToggle("12", isOn: true) {}
                        PillToggle("34", isOn: false) {}
                        PillToggle("56", isOn: true) {}
                        PillToggle("12 · 34", isOn: true, then: "33") {}
                        PillToggle("97", isOn: true, then: "56") {}
                    }
                    // C2 / S3: "+ A bus that changes…"; G2 / C2c: the side column's remove button.
                    PlusLink("A bus that changes…") {}
                    RemoveButton("Remove this bus") {}.frame(width: 472)
                    // S1 / G6f: the kid card.
                    PaperCard(padding: sizing.cardPadding) {
                        KidCard(words: Self.kidWords,
                                name: .constant("Kid A"), age: .constant("7"),
                                badge: KidFace.Badge(face: "kidGirl", colorIndex: 1),
                                colorIndex: 1, face: "kidGirl", onColour: { _ in }, onFace: { _ in })
                            .formLines(KidCard.lines(GrownupLayout(sizing: Sizing(width: 1376, height: 1032)), words: Self.kidWords))
                    }
                    .frame(width: 800)
                    // C2 / C2c / S3: a minutes stepper; at a limit its − or + takes the off look.
                    MinutesStepper(value: "10 min", caption: "to the stop", canMinus: true, canPlus: true, minus: {}, plus: {})
                    MinutesStepper(value: "0 min", caption: "to the stop", canMinus: false, canPlus: true, minus: {}, plus: {})
                    CrayonTabs(selection: $tab, items: [(0, "Kid A", KidFace.Badge(face: "kidGirl", colorIndex: 0)), (1, "Kid B", KidFace.Badge(face: "kidBoy", colorIndex: 1)), (2, "Family", nil)])
                    HStack(spacing: Spacing.s) {
                        DayChip("M", isOn: $monday)
                        DayChip("T", isOn: $tuesday)
                        DateChip(weekday: "Mon", day: 9, isOn: true) {}
                        DateChip(weekday: "Tue", day: 10, isOn: false) {}
                        DateChip(day: 11, isOn: false, isToday: true) {}
                    }
                    HStack(spacing: Spacing.m) {
                        CrayonField("Activity name", text: $name).frame(width: 480)
                        TimeField(label: "7:30 am", time: $time)
                        DateField(label: "9 Nov", date: $time)
                        FieldButton("End of term") {}
                    }
                    // S1–S4: setup progress, kid colour swatches, a time not chosen yet.
                    HStack(spacing: Spacing.m) {
                        StepDots(current: 2)
                        HStack(spacing: Spacing.xs) {
                            ForEach(0..<4, id: \.self) { index in
                                ColourSwatch(colorIndex: index, isPicked: index == 0) {}
                            }
                        }
                        TimeField(label: "7:30 am", time: $time, isPlaceholder: true)
                        KidFace(.init(face: "", colorIndex: 2))
                        LockMark(size: 56)
                    }
                    CrayonTabs(selection: .constant(0), items: [(0, "School", nil), (1, "Preschool", nil), (2, "At home", nil)],
                               itemSize: CGSize(width: 180, height: 72), spacing: Spacing.sm)
                    PictureRow(slots: [.actSwim, .actArt, .actMusic, .actPiano, .actDance], selection: .constant(.actSwim),
                               all: [.actSwim, .actArt], isShowingAll: false, moreTitle: "More") {}
                    IconPicker(selection: $picture, slots: [.actSwim, .actDance, .actArt, .actMusic, .actStory, .actCCA],
                               drawing: IconPicker.Drawing {})
                    // Spec "Event form rows", Bring: several picks, up to 4.
                    IconPicker(picked: [.backpack, .waterBottle], slots: [.backpack, .lunchBox, .waterBottle]) { _ in }
                    HStack(spacing: Spacing.xl) {
                        TimeLeft("19 min", isLate: false)
                        TimeLeft("\u{2212}2 min", isLate: true)
                    }
                    SlideToGo(state: .idle, idleTitle: "Slide to go", doneTitle: "On our way!") {}
                    SlideToGo(state: .done, idleTitle: "", doneTitle: "On our way!") {}
                    SlideToGo(state: .done, idleTitle: "", doneTitle: "Ready!", knob: .star, doneKnob: .crown) {}
                }
                section("0c · Content") {
                    ListRow(leading: "7:30") { Text("Bus to school") }
                    SettingRow(title: "Grown-up lock", caption: "Face ID before grown-up screens", isOn: true, action: {}) {
                        LockMark(size: 56)
                    }
                    .frame(width: 738)
                    ResultListCard(rows: [
                        .init(id: "1", title: "Opp Example Hotel With A Very Long Name Past The Card", caption: "Example Rd · 00000") {},
                        .init(id: "2", title: "Example Primary School", caption: "Example Rd · 00001") {},
                        .init(id: "3", glyph: .plus, title: "Not in the list? Type the name") {},
                    ], visibleRows: 6, seed: 55, width: sizing(610))
                    HStack(spacing: 0) {
                        FormLabel("Name")
                        Text("Swimming").crayonType(.body)
                    }
                    .environment(\.formLabelWidth, sizing(FormLines.labelColumn))
                    TodayRow(leading: "Today") { Text("Swimming 15:30") }
                    PreviewRow(time: "3:30 pm", isNew: false) { Text("Play").crayonType(.body) }
                    PreviewRow(time: "4:00 pm", isNew: true) { Text("Swimming").crayonType(.head) }
                    PaperCard { Text("A sheet of paper").crayonType(.body) }
                    PickerPopover(title: "Repeat", items: ["Once", "Every week"], selection: $choice, anchor: 0.3)
                        .frame(width: 360)
                    LeagueProgress(level: .busSingle, levelName: "Single-Decker league", done: 18, goal: 30,
                                   remaining: "12 more Go! days to the Double-Decker")
                    VoiceNote(duration: .seconds(12), isPlaying: false) {}
                    HStack(spacing: Spacing.m) {
                        Medal(.gold, size: 104)
                        Medal(.silver, size: 104)
                        Medal(.bronze, size: 104)
                        KidFace(.init(face: "kidGirl", colorIndex: 0))
                        KidFace(.init(face: "kidBoy", colorIndex: 1), size: KidFace.medium)
                    }
                }
                section("M2 · Home and lock") {
                    PieClock(sectors: [
                        ClockSector(start: 0, end: 420, style: .sleep, iconName: "actSleep", isCurrent: false,
                                    showsStar: false, priority: 0),
                        ClockSector(start: 480, end: 900, style: .school, iconName: "actSchool", isCurrent: false,
                                    showsStar: false, priority: 0),
                        ClockSector(start: 930, end: 990, style: .afterSchool, iconName: "actSwim", isCurrent: true,
                                    showsStar: false, priority: 1),
                        ClockSector(start: 1230, end: 1440, style: .sleep, iconName: "actSleep", isCurrent: false,
                                    showsStar: false, priority: 0),
                    ], now: 945, hub: .init(face: KidFace.Badge(face: "kidGirl", colorIndex: 0), weekday: "Tuesday",
                                           time: "3:45", period: "pm", holiday: nil))
                    .scaleEffect(0.5)
                    .frame(width: 480, height: 480)
                    // A1 "Holiday scene" (E3x, layout v81): a stand-in scene, the real ones come from make art-scenes.
                    if let scene = HolidayBackdrop.sampleImage() {
                        HolidayBackdrop(image: scene, s: 0.4)
                    }
                    // A1 (layout v81): the family's next things and the kid chips.
                    NextThingRow(time: .soon(number: "35", unit: "min", dots: 4), picture: .actSwim, title: "Swimming",
                                 faces: [KidFace.Badge(face: "kidGirl", colorIndex: 0)], hatch: .kid(0), size: .row,
                                 faded: false, look: .day)
                    NextThingRow(time: .soon(number: "12", unit: "min", dots: 2), picture: .actSchool, title: "School",
                                 faces: [KidFace.Badge(face: "kidGirl", colorIndex: 0), KidFace.Badge(face: "kidBoy", colorIndex: 1)],
                                 hatch: .shared, size: .card, faded: false, look: .day)
                    HStack(spacing: 12) {
                        KidChip(face: KidFace.Badge(face: "kidGirl", colorIndex: 0), picture: .actSchool, name: nil,
                                isPicked: true, fit: .regular, look: .day) {}
                        KidChip(face: KidFace.Badge(face: "kidBoy", colorIndex: 1), picture: .actPlay, name: nil,
                                isPicked: false, fit: .regular, look: .day) {}
                    }
                    .frame(width: 408)
                    ConfirmCard(title: "Leave without adding?", message: nil, cancel: "Keep editing", confirm: "Leave",
                                isDestructive: false, onCancel: {}, onConfirm: {})
                    FromWhenCard(title: "Change from when?", tabs: [(0, "Today"), (1, "Tomorrow"), (2, "Date")],
                                 selection: .constant(0), dateChoice: 2, dateLabel: "17 Nov", date: .constant(Date(timeIntervalSince1970: 1_800_000_000)),
                                 caption: nil, save: "Save", cancel: "Cancel", onSave: {}, onCancel: {})
                }
                section("0b · Marker glyphs") {
                    HStack(spacing: Spacing.m) {
                        ForEach(MarkerGlyph.allCases, id: \.self) { MarkerIcon($0, size: 40) }
                    }
                }
                section("0c2 · Kid parts") {
                    HStack(spacing: Spacing.m) {
                        CrayonRing(progress: 0.5, colorIndex: 0)
                        KidBand(colorIndex: 1).frame(width: 340, height: 100)
                        MissionCircle(picture: .toothbrush, name: "Teeth", colorIndex: 0, isDone: true, isCurrent: false)
                        MissionCircle(picture: .shirt, name: "Get dressed", colorIndex: 0, isDone: false, isCurrent: true)
                        MissionCircle(.tick, name: "3 done", colorIndex: 0)
                        MissionCircle(.text("+3"), name: "3 more", colorIndex: 0)
                    }
                    GlyphText("Drag %@ to change the order.", glyph: .handle, color: CrayonColor.softText)
                }
                section("A2 · Live bubble and tags") {
                    HStack(alignment: .bottom, spacing: Spacing.l) {
                        LiveBusBubble(service: "1", minutes: "28 min", face: KidFace.Badge(face: "kidGirl", colorIndex: 0), myBus: "my bus")
                        LiveBusTag(.bus(number: "1", then: nil, minutes: "4 min"))
                        LiveBusTag(.bus(number: "3", then: "4", minutes: "12 min"))
                    }
                    // The legend's faded plates: a bus that changes by its first buses.
                    HStack(spacing: Spacing.xxs) {
                        LiveBusTag.Plate(number: "34", then: nil)
                        LiveBusTag.Plate(number: "12 · 34", then: "33")
                    }
                }
                section("F1–F4 · Form cards") {
                    // Issue 024 (F7): the way home card.
                    BackCard(title: "Back",
                             choices: [.init(id: "pickup", picture: .pickup, caption: "Pickup", isPicked: true),
                                       .init(id: "none", picture: nil, caption: "None", isPicked: false)],
                             takes: .init(label: "Takes", value: "20 min", canMinus: true, canPlus: true), done: "Done",
                             cancel: "Cancel", onPick: { _ in }, onStep: { _ in }, onDone: {}, onCancel: {})
                        .frame(height: 540)
                    VStack(alignment: .leading, spacing: Spacing.s) {
                        PickRow("End of this term", caption: "Fri 20 Nov", isPicked: true) {}
                        PickRow("No end", isPicked: false) {}
                    }
                    FormCard(title: "Ends", size: CGSize(width: 560, height: 420), done: "Done", cancel: "Cancel",
                             onDone: {}, onCancel: {}) {
                        PickRow("No end", isPicked: true) {}
                    }
                    .frame(height: 520)
                }
                section("G1 · Day button, picker, save changes") {
                    DayButton(today: "Today", date: "Tue 10 Nov") {}.frame(width: 472)
                    DayPickerCard(month: "November", weekdays: Self.sampleWeekdays, weeks: Self.sampleWeeks,
                                  today: "Today", onPage: { _ in }, onPick: { _ in }, onToday: {})
                    ConfirmCard(title: "Save the changes?", message: "Dinner 6:30 pm %@ 7:30 pm, this day",
                                messageGlyph: .arrowRight, cancel: "Cancel", confirm: "Save", isDestructive: false,
                                onCancel: {}, onConfirm: {})                    // C2c: the bus that changes in the title, the arrow drawn.
                    ConfirmCard(title: "Remove 12 · 34 %@ 33?", titleGlyph: .arrowRight, message: nil, cancel: "Keep",
                                confirm: "Remove", isDestructive: true, onCancel: {}, onConfirm: {})
                }
                section("C3g · Going") {
                    ChoiceCircles([.init(id: "none", picture: nil, caption: "None", isPicked: false),
                                   .init(id: "walk", picture: .shoe, caption: "Walk", isPicked: false),
                                   .init(id: "bus", picture: .busDouble, caption: "Bus", isPicked: false),
                                   .init(id: "car", picture: .car, caption: "Car", isPicked: true),
                                   .init(id: "taxi", picture: .taxi, caption: "Taxi", isPicked: false)]) { _ in }
                }
                section("A3 · Medal on the ring") {
                    HStack(spacing: Spacing.l) {
                        ForEach(MedalKind.allCases, id: \.self) { kind in
                            ZStack {
                                CrayonRing(progress: 1, colorIndex: 0)
                                KidFace(KidFace.Badge(face: "kidGirl", colorIndex: 0), size: 56)
                            }
                            .overlay(alignment: .topLeading) { MedalBadge(kind, ring: 76) }
                        }
                    }
                }
                section("A2 · Live status") {
                    HStack(spacing: Spacing.l) {
                        StatusDot("On time", tone: .onTime)
                        StatusDot("Leave now!", tone: .hurry)
                        StatusDot("Ask a grown-up", tone: .quiet)
                    }
                    HStack(spacing: Spacing.l) {
                        StatusDot("On time", tone: .onTime, compact: true)
                        NumberPlate("1", isMine: true, small: true)
                    }
                }
                section("A2 · Way strip") {
                    WayStrip(trip: .init(destination: .wolfie, destinationLabel: "School", homeLabel: "Our stop",
                                         showsStops: true, mover: .busDouble, moverX: WayStrip.liveX(minutes: 12),
                                         cardTitle: "School at 7:30 am", cardCaption: "by bus · timetable",
                                         owner: KidFace.Badge(face: "kidGirl", colorIndex: 0)))
                        .frame(height: 340)
                    WayStrip(homeAllDay: "Home all day").frame(height: 340)
                    HStack(spacing: Spacing.l) {
                        DrivingKitIcon(.busDouble, size: 120)
                        DrivingKitIcon(.busShuttle, size: 120)
                        DrivingKitIcon(.car, size: 104)
                        DrivingKitIcon(.shoe, size: 96)
                    }
                }
                section("C5 · Routines") {
                    VStack(spacing: 16) {
                        BundleButton("Morning routine", isPicked: true) {}
                        BundleButton("Swim day", isPicked: false) {}
                        AddRow("New bundle") {}
                    }
                    .frame(width: 472)
                }
                section("K1 · School calendar") {
                    CrayonTabs(selection: .constant(2026), items: [(2026, "2026", nil), (2027, "2027", nil)],
                               itemSize: CGSize(width: 150, height: 72), spacing: 12, neutral: true)
                    CalendarLegend(items: [
                        .init(face: KidFace.Badge(face: "kidGirl", colorIndex: 0), swatch: .init(number: "", kids: [0]), label: "Kid A off"),
                        .init(face: KidFace.Badge(face: "kidBoy", colorIndex: 1), swatch: .init(number: "", kids: [1]), label: "Kid B off"),
                        .init(swatch: .init(number: "", kids: [0, 1]), label: "Both off"),
                        .init(swatch: .init(number: "25", isHoliday: true), label: "Public holiday"),
                        .init(swatch: .init(number: "22", isToday: true), label: "Today"),
                    ])
                    HStack(alignment: .top, spacing: Spacing.m) {
                        MonthCard(title: "November", weekdays: ["M", "T", "W", "T", "F", "S", "S"],
                                  weeks: Self.november, size: .card)
                        MonthCard(title: "November 2026", weekdays: ["Mon", "Tue", "Wed", "Thu", "Fri", "Sat", "Sun"],
                                  weeks: Self.november, size: .open, names: [
                                      .init(swatch: .init(number: "8", isHoliday: true), date: "Sun 8 – Mon 9", name: "Deepavali"),
                                      .init(swatch: .init(number: "", kids: [0]), date: "21 Nov – 31 Dec", name: "End-of-year holidays"),
                                  ], more: { "+\($0) more" })
                    }
                }
                section("G1 · Edit clock parts") {
                    HStack(spacing: Spacing.m) {
                        ClockKnob(.idle)
                        ClockKnob(.dragging)
                        ClockKnob(.locked)
                        RoundButton(glyph: .plus) {}.size(56)
                    }
                }
                section("0g3 · Picture rigs (tap to play)") {
                    RigPlayground()
                }
                section("0f · Frames") {
                    KidFullScreen {
                        Text("Home: the clock uses the whole screen").crayonType(.head).padding(Spacing.m)
                    }
                    .frame(height: 160)
                    KidFullScreen(look: .night) {
                        HStack(spacing: Spacing.l) {
                            SkySwitch(look: .night, isAnimating: false) {}
                            Text("Night look").crayonType(.head)
                            KitPlate(look: .night, size: 72) { KitIcon(.actDinner, size: 72) }
                            InkButton("Diary", arrow: true, look: .night) {}.frame(width: 384)
                        }
                        .padding(Spacing.m)
                    }
                    .frame(height: 160)
                    GrownupScreen {
                        Text("Add a weekly activity").crayonType(.title)
                    } content: {
                        VStack(spacing: Spacing.s) {
                            ForEach(0..<6, id: \.self) { i in CrayonField("Field \(i + 1)", text: .constant("")) }
                        }
                    } primaryAction: {
                        InkButton("Save") {}
                    }
                    .frame(height: 640)
                }
            }
            .padding(GridMetrics.margin)
            .foregroundStyle(CrayonColor.ink)
        }
        .background(CrayonColor.paper.ignoresSafeArea())
        .navigationBarBackButtonHidden()
        .toolbar(.hidden, for: .navigationBar)
    }

    private func section(_ title: String, @ViewBuilder content: () -> some View) -> some View {
        VStack(alignment: .leading, spacing: Spacing.m) {
            Text(title).crayonType(.title)
            content()
        }
    }
}

/// Taps play each picture's rig once (spec "Picture rigs"); wolfie has no rig and hops whole.
private struct RigPlayground: View {
    @State private var plays: [KitSlot: Int] = [:]
    private let slots: [KitSlot] = [.actBreakfast, .toothbrush, .actSwim, .flagKR, .busSingle, .wolfie]

    var body: some View {
        HStack(spacing: Spacing.m) {
            ForEach(slots, id: \.self) { slot in
                RiggedKitIcon(slot, size: 104, playID: plays[slot, default: 0])
                    .onTapGesture { plays[slot, default: 0] += 1 }
            }
        }
    }
}

extension ComponentGallery {
    /// The picker's header row.
    public static let sampleWeekdays = ["Mon", "Tue", "Wed", "Thu", "Fri", "Sat", "Sun"]
    /// Two weeks from Mon 9 Nov, today Tue 10, Sat 14 picked.
    public static let sampleWeeks: [[DayPickerCard.Chip]] = (0..<2).map { week in
        (0..<7).map { day in
            let index = 7 * week + day
            return DayPickerCard.Chip(index: index, day: 9 + index, isPicked: index == 5, isToday: index == 1)
        }
    }
}
#endif
