import ComposableArchitecture
import CrayonKit
import DesignSystem
import KitArt
import SwiftUI

/// G7 · Change school: the school now and the new school (the S2 search); picking one opens the
/// G7 card, "Starts on" (Next term / Date) with Save / Cancel. While a change waits for its day,
/// the pending line with "Cancel the change".
public struct ChangeSchoolView: View {
    @Environment(\.sizing) private var sizing
    @Bindable var store: StoreOf<ChangeSchoolFeature>
    /// The search comes to the card's top once the keyboard is up (spec "Keyboard").
    @State private var searchFocus = 0
    @State private var fieldIsFocused = false
    @Environment(\.keyboardTop) private var keyboardTop
    private static let searchID = "g7.search"

    public init(store: StoreOf<ChangeSchoolFeature>) {
        self.store = store
    }

    public var body: some View {
        // Nothing about the kid's school is drawn before the store answers (no stand-in values).
        ZStack {
            switch store.phase {
            case .loading:
                GrownupScreen(scrolls: false) {
                    GrownupHeader(title: store.title, caption: store.headerCaption,
                                  onBack: { store.send(.backTapped) })
                } content: { _ in EmptyView() } primaryAction: { _ in EmptyView() }
            case .failed:
                GrownupScreen(scrolls: false) {
                    GrownupHeader(title: store.title, caption: store.headerCaption,
                                  onBack: { store.send(.backTapped) })
                } content: { _ in
                    Text(store.loadFailedText).crayonType(.body).foregroundStyle(CrayonColor.lateText)
                } primaryAction: { _ in EmptyView() }
            case let .ready(form):
                ready(form)
            }
        }
        .keyboardHidden(when: store.hidesKeyboard)
        .task { await store.send(.task).finish() }
    }

    @ViewBuilder private func ready(_ form: ChangeSchoolFeature.Form) -> some View {
        GrownupScreen(scrolls: false) {
            GrownupHeader(title: store.title, caption: store.headerCaption,
                          onBack: { store.send(.backTapped) })
        } content: { layout in
            PaperCard(seed: 39) {
                ScrollColumn(scrollTarget: searchFocus == 0 ? nil : GrownupScrollTarget(id: Self.searchID, request: searchFocus),
                             anchor: .top) {
                    rows(form, layout).frame(width: layout.editorRowsWidth, alignment: .leading)
                }
                .onPreferenceChange(FieldFocusKey.self) { focused in
                    Task { @MainActor in fieldIsFocused = focused }
                }
                .onChange(of: keyboardTop) { _, top in
                    if top != nil, fieldIsFocused, form.place != .home { searchFocus += 1 }
                }
            }
            .frame(width: layout.form.width, height: layout.form.height, alignment: .top)
        } primaryAction: { layout in
            if form.place == .preschool {
                InkButton(form.saveTitle, isEnabled: form.canContinuePreschool) { store.send(.preschoolSaveTapped) }
                    .frame(width: layout.side.width)
            }
        }
        if form.isShowingStartsOn {
            // Board G7: the card over the screen; tap outside = Cancel.
            CrayonColor.dim.fullBleed().onTapGesture { store.send(.cardCancelled) }
            VStack(spacing: sizing(Spacing.xs)) {
                FromWhenCard(title: form.cardTitle, tabs: form.startsOnTabs,
                             selection: Binding(get: { form.startsOn }, set: { store.send(.startsOnTapped($0)) }),
                             dateChoice: ChangeSchoolFeature.StartsOn.date, dateLabel: form.startLabel,
                             date: Binding(get: { form.dateValue }, set: { store.send(.datePicked($0)) }),
                             caption: form.startsOnCaption, save: form.saveTitle,
                             cancel: form.cardCancelTitle, board: .startsOn,
                             onSave: { store.send(.saveTapped) }, onCancel: { store.send(.cardCancelled) })
                if let error = form.saveError {
                    Text(error).crayonType(.caption).foregroundStyle(CrayonColor.lateText)
                }
            }
        }
        if form.isConfirmingCancel {
            CrayonColor.dim.fullBleed().onTapGesture { store.send(.cancelKept) }
            ConfirmCard(title: form.cancelTitle, message: nil, cancel: form.keepTitle,
                        confirm: form.stayTitle, isDestructive: true,
                        onCancel: { store.send(.cancelKept) }, onConfirm: { store.send(.cancelConfirmed) })
        }
    }

    /// S2's top rows (design session 2026-11-15): Goes to (tabs 180 × 72, gap 12), then the place's
    /// rows where S2 has them: the school search, or the preschool's name and hours; At home has none.
    private func rows(_ form: ChangeSchoolFeature.Form, _ layout: GrownupLayout) -> some View {
        VStack(alignment: .leading, spacing: sizing(Spacing.m)) {
            ListRow(leading: form.goesToLabel, minHeight: sizing.tabHeight()) {
                CrayonTabs(selection: Binding(get: { Optional(form.place) },
                                              set: { if let place = $0 { store.send(.placeTapped(place)) } }),
                           items: form.placeTabs.map { (Optional($0.0), $0.1, nil) },
                           itemSize: CGSize(width: 180, height: 72),
                           spacing: Spacing.sm)
            }
            switch form.place {
            case .school: schoolSearch(form, layout)
            case .preschool: preschoolRows(form, layout)
            case .home: EmptyView()
            }
            if let pending = form.pendingLine {
                ListRow(leading: "", minHeight: sizing.tabHeight()) {
                    VStack(alignment: .leading, spacing: sizing(Spacing.xs)) {
                        Text(pending).crayonType(.body).foregroundStyle(CrayonColor.ink).lineLimit(2)
                        Button { store.send(.cancelChangeTapped) } label: {
                            Text(form.cancelChangeTitle).crayonType(.body, bold: true)
                                .foregroundStyle(CrayonColor.lateText)
                        }
                        .buttonStyle(.plain)
                    }
                }
            }
        }
    }

    private func schoolSearch(_ form: ChangeSchoolFeature.Form, _ layout: GrownupLayout) -> some View {
        ListRow(leading: form.schoolLabel, minHeight: sizing.fieldHeight) {
            VStack(alignment: .leading, spacing: sizing(Spacing.xs)) {
                CrayonField(form.schoolPlaceholder,
                            text: Binding(get: { form.text }, set: { store.send(.textChanged($0)) }))
                    .frame(width: sizing(400))
                if form.isSchoolListOpen {
                    ResultListCard(rows: form.matches.map { entry in
                        .init(id: entry.id, title: entry.name,
                              caption: entry.resultCaption(oneLine: layout.searchListHeight != nil)) { store.send(.picked(entry)) }
                    } + [.init(id: "not-listed", glyph: .plus, title: form.notListedTitle) { store.send(.schoolNotListedTapped) }],
                    visibleRows: 5, seed: 77, width: layout.controlWidth, fitHeight: layout.searchListHeight)
                }
            }
        }
        .id(Self.searchID)
    }

    /// S2's preschool rows (issue 034): the search over the preschool list (a typed name also
    /// counts), the pick's address caption, Drop-off · "pick-up" · Pick-up with the hours' source,
    /// then the closures check of a centre from the list.
    @ViewBuilder private func preschoolRows(_ form: ChangeSchoolFeature.Form, _ layout: GrownupLayout) -> some View {
        ListRow(leading: form.preschoolLabel, minHeight: sizing.fieldHeight) {
            VStack(alignment: .leading, spacing: sizing(Spacing.xs)) {
                CrayonField(form.preschoolPlaceholder,
                            text: Binding(get: { form.preschoolName }, set: { store.send(.preschoolNameChanged($0)) })) {
                    if form.preschoolIsPicked { KitIcon(.playground, size: sizing(48)) }
                }
                .frame(width: sizing(400))
                // A pick closes the keyboard, as on S2; typing keeps it up.
                .keyboardHidden(when: form.preschoolIsPicked || form.preschoolTypedByHand)
                if form.isPreschoolListOpen {
                    ResultListCard(rows: form.preschoolMatches.map { entry in
                        .init(id: entry.id, title: entry.name,
                              caption: entry.resultCaption(oneLine: layout.searchListHeight != nil)) {
                            store.send(.preschoolPicked(entry))
                        }
                    } + [.init(id: "not-listed", glyph: .plus, title: form.notListedTitle) { store.send(.preschoolNotListedTapped) }],
                    visibleRows: 5, seed: 77, width: layout.controlWidth, fitHeight: layout.searchListHeight)
                }
                HStack(spacing: sizing(Spacing.xs)) {
                    if form.preschoolIsPicked { CheckMark(isDone: true, size: 32) }
                    Text(form.preschoolCaption).crayonType(.caption).foregroundStyle(CrayonColor.softText)
                        .lineLimit(1).truncationMode(.tail)
                }
            }
        }
        .id(Self.searchID)
        ListRow(leading: form.hoursLabel, minHeight: sizing.fieldHeight) {
            VStack(alignment: .leading, spacing: sizing(Spacing.xs)) {
                HStack(spacing: sizing(Spacing.s)) {
                    time(form, form.dropOff) { store.send(.dropOffPicked($0)) }
                    Text(form.pickUpWord).crayonType(.caption).foregroundStyle(CrayonColor.softText)
                    time(form, form.pickUp) { store.send(.pickUpPicked($0)) }
                }
                if let source = form.hoursSource {
                    Text(source).crayonType(.caption).foregroundStyle(CrayonColor.softText)
                }
            }
        }
        if form.closuresRow != nil {
            ListRow(leading: "", minHeight: sizing.tabHeight()) {
                Button { store.send(.closuresRowTapped) } label: {
                    HStack(spacing: sizing(Spacing.s)) {
                        CheckMark(isDone: form.closuresIsOn, size: 48)
                        Text(form.closuresText).crayonType(.body).foregroundStyle(CrayonColor.ink)
                    }
                }
                .buttonStyle(.plain)
            }
        }
    }

    private func time(_ form: ChangeSchoolFeature.Form, _ minute: Int, set: @escaping (Date) -> Void) -> some View {
        TimeField(label: form.timeLabel(minute),
                  time: Binding(get: { form.timeDate(minute) }, set: set), width: sizing(180))
    }
}
