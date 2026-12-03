# M2 screen spec: the day and the home clock

Boards: A1, E1, E3, C0, C3, C4, C3k, G0–G8 (design canvas, page "v3 · Crayon").
Public-safe: children are **Kid A** (older, school) and **Kid B** (toddler, at home). No school, stop, route or bus numbers appear here. Times in examples are seed values, not real ones.

**Goal** (the user's words): *See today's schedule on this iPad, and do today's missions.* **No MVP stage** (user, 2026-11-08): one build plan, in order; nothing is designed or built twice as a cut-down version first. "Later" means not planned yet; open work lives in local issues, and Later designs in their own notes (multi-iPad sync, automatic rigs, reference time zone). The bus needs the network; without live times the morning screen shows its timetable look, so everything else works offline.

## Change log
This file is the only copy: the design session edits it on its own branch (PR into develop) and the building session reads it. Each change is dated; the newest is last.
- 2026-11-07: first version.
- 2026-11-07: hub text on M1 type steps (24 / 48 / 30); midnight day change; sleep stored as two slots and merged; E5 save rule.
- 2026-11-08: E3 shows the day above both kids; C1 "Day" opens C6, "Holidays" opens C7 (later); new C6 and C7 sections.
- 2026-11-08: seed templates with exact times (Mon–Fri, Sat, Sun) and every-week items; day types are only Mon–Fri / Sat / Sun; a weekday school holiday uses Sun (E3, C6, model); free time drawn as plain paper; slot picture sizes 104 / 84 / 56 with radii 0.68R / 0.8R; snack and play share green, sky stays for after-school items.
- 2026-11-08: Saturday "Weekend school" 9:00–12:00 as an every-week item (sky); weekend activities are every-week items, not template slots, because holidays use Sun; E3 line "No bus today"; E3 example hub "Weekend school" / "until 12:00".
- 2026-11-08: new E3b (Sunday, Sun template + a Sunday every-week item) and A1n night look (switch at the evening routine and back at wake-up, colours with contrast, lit paper clock face, plated pictures, chalk button).
- 2026-11-08: Sky switch (kid day/night switch on home screens, looks, tap rule, 1.2 s animation, Reduce Motion); Motion catalogue with what is in M2; B2n diary at night (M5).
- 2026-11-08: Sky switch looks are kit slots skyDay / skyDusk / skyNight (kit now 62 slots).
- 2026-11-08: Picture rigs proposed (tap a slot to play its picture; rigid-part rules; 18 rigs + default hop; draft rigs.json). Not decided yet.
- 2026-11-08: Picture rigs approved; pipeline (rig run imagesets + KitRigs.dataset/rigs.json from kit.js); scale 1 by default with a debug slider 1.0–1.5; the dancer now has long hair (part of the head).
- 2026-11-08: rig scale default 1.5 (user checked the × 1.5 board).
- 2026-11-08: Seed data: Kid B day table, picture choices (actPlay on weekends, blocks on weekdays), "Free time" title, school hours 7:30–3:00, birthday over the nap (values set by the main session, accepted).
- 2026-11-08: Hub first line is the weekday instead of "NOW" (A1, A1n, E1, E3, E3b boards). Seed School picture is wolfie (public kit, user choice). Weekend school picture is a swappable flag (8 country flags, kit 0d3).
- 2026-11-08: hub "until" line uses 12-hour time with am/pm.
- 2026-11-08: every time shown on any screen (kid or grown-up) is 12-hour with "am"/"pm"; ranges in the same half may put it once at the end ("3:30–4:30 pm"). Video lengths (0:24) are not times.
- 2026-11-08: home "now and next" is one rule for every kid and every home screen: Kid A now = hub, Next = one row (any kind of slot, start time only, head 36 bold) + time left "in 38 min" (display 96); Kid B now/next circles. `KidFace` replaces `KidDot`.
- 2026-11-08: `KidFace` defined (ringKidA/B kit slots + `Kid.face` slot, sizes 40/34/30); replaces `KidDot` on every screen.
- 2026-11-08: `KidFace` sizes follow the type line heights on the 8 pt grid (48 / 40 / 32), face at 86 % of the box, gaps 16 / 8.
- 2026-11-08: `KidFace` ring moves to `CrayonKit` (UI shapes are drawn in code); kit slots ringKidA/B withdrawn.
- 2026-11-08: "CrayonKit UI parts added on the boards": chevrons, arrows, plus/minus, crayon ring, KidFace ring, KidBand, number plate, card, pill, swatch, small marker icons, with sizes and phase.
- 2026-11-08: A2-MVP mission screen (board A2-MVP, build step 5): A2 layout with no live data, a way strip at the top (home → destination, mover = how the kid goes, placed by the clock), "All done!" per kid.
- 2026-11-08: E3 / E3b right panel = A1 (no day name, no "No bus today"); weekday holiday caption "Holiday · no school today" under Kid A.
- 2026-11-08: hub title may wrap: title 48 on one line, else head 36 on up to two lines (284 wide), else "…" (user decision; "Weekend school" was cut to "Weekend…").
- 2026-11-08: two-line hub spacing: title lines 38 apart (1.05), group gaps 44; baselines 466 / 510 / 548 / 592; alternative numbers if the weekday moves to the right panel.
- 2026-11-08: weekday moves from the hub to the top of the right panel on every kid home screen (head 36, 24 below; "· Holiday" on weekday holidays); hub = title (540, or 512/550) + until (590 / 594). (User decision.)
- 2026-11-08: principle audit of every board. Type sizes off the scale moved onto it (26 → 24, 28 → 30, 32 → 30, 44 → 48); gaps moved onto the tokens, which now include 4 and 12 (inside one part only); bus bubble unit "min" at 24 so "29 min" fits; Next row gap 24; `KidFace` 48 + gap 16 in the A1/E3 kid blocks, 40 in tabs; E3 keeps the weekday line (stale "no day name" removed). New board 00 Principles (rules, also under Shared rules) and 0c2 kid parts; 0a/0b/0c updated (NowRow, KidDot, "for Kid B" and "wakes up once missions are done" removed).
- 2026-11-08: one colour per kid, day and night: `kidA` #56B4E9, `kidB` #E69F00. #2E8FE0 is renamed `pickBlue` (✓, picked, focus, any kid); #F28C28 dropped.
- 2026-11-08: build step 5 data: missions (seed lists, name = circle caption), trips (`way` + `leaveBefore` on any slot or item; an outing = has a trip; seed school bus 5, weekend school car 25, swimming car 10), done state per kid per date (resets at midnight, 14 days kept), "Missions →" on home in the mission morning (wake-up to 12:00 pm, board A1-MVP: "{Place} in" + time left), C5 section, E6 "Cards" shown from step 5. Editing trips is N1.
- 2026-11-08: step 5 review of the main session's calls: full-screen cover, centred C5 editor, mover rule, "1 mission" / "Nothing yet" accepted; changed: C5 footer uses an inline `MarkerGlyph.handle`, way line "on foot" and "· timetable" only for bus and shuttle, "+n" circle in the kid's crayon colour with "{n} more".
- 2026-11-08: A2-MVP back circle on the last page: kid's crayon circle, chevron, caption "Back" (main session's call, accepted).
- 2026-11-08: A2-MVP way strip drawn out in full (boards A2-MVP and A2-MVP-w redrawn: home at the left, as the text said): ground, three hills, four trees, a waving road (ink 28 + green 17, no grey road), stops, stems, labels, mover track and card place; reference `handover/crayon-ui-ref/way-strip.js`. A1 mission-morning panel fit (board stack, pinned button, what shrinks first).
- 2026-11-08: status bar (user decision; replaces a same-day "hide it on kid screens" line): shown on every screen, band y 0–24 empty; board coordinates are full-screen coordinates (the boards already keep the band empty), so the 1032 frame is laid out in full-screen space, not inside the safe area; other sizes scale the whole frame by min(W/1376, H/1032) (12.9": 0.992); snapshot check for the band.
- 2026-11-08: A2-MVP strip shows the family's next outing whichever kid is chosen (user asked why it vanished for Kid B); the card starts with the owner's `KidFace` 40; "leave at" only for a kid with their own outing; strip hidden only when no kid has an outing left (boards A2-MVP, A2-MVP-w updated).
- 2026-11-08: Fixed regions (Shared rules, user): regions are fixed frames from the board and never move up or resize by content; a region with nothing to show uses its empty look. A2-MVP: no outing left keeps the strip region with a meadow, home and "Home all day"; the kids and missions stay at 536–968.
- 2026-11-08: A2-MVP empty look card moved to (120, 38) so it clears the house; `TimeLeft` speaks full words ("38 minutes").
- 2026-11-08: A2-MVP stems start at each stop marker's top edge and run 32 up (same visible length on the wave); pictures sit on the stem by their drawn bottom (boards updated, v127).
- 2026-11-08: sizing formulas for landscape full screen on every iPad replace "Board = screen" and "Other screen sizes": one scale s = min(W/1376, H_safe/1008), positions from the safe top and per-region anchors (left / right / stretch; home panel stretches), type and spacing with floors (caption 24 fixed), pictures and strokes × s. Portrait and windows not covered yet (backlog N10).
- 2026-11-08: A2-MVP last line: live bus, "Leave in", slide to go and medals are build step 6 of the MVP (user scope change); the timetable strip stays as the car / taxi / walk and no-live view.
- 2026-11-08: new A2-live (board A2-live): live strip (our stop in the middle, next two buses placed by minutes, chosen bus = first one you can catch, "too soon" faded), header "Leave in" + On time / Leave now! / Ask a grown-up, 30 s refresh and 2 min fallback to the timetable strip, slide to go for kids with an outing, medals from the time only (L1 / L2 rule), done state gains medal; C2 MVP cut (Plan A only, stop code, buses, walk, ride, late grace, LTA key in the Keychain); "Going" row on C3/C4/E5 [proposed].
- 2026-11-08: **no MVP stage** (user): the morning is one screen, "A2 · Morning", with a timetable look and a live look; ids renamed A2-live → A2, A2-MVP → A2t, A2-MVP-w → A2t-w, A1-MVP → A1m, the old plan-B board → A2b; "MVP data" → "Morning data"; E4 retired (the timetable look replaces it). Change log lines above keep the old names.
- 2026-11-08: way strip back to the first design (user): straight road at y 240, our stop and home in the middle (x 860), destination at 1150, stops at 170 / 380 / 620 by bus, four trees, no hills; the same strip for the live and the timetable look; timetable mover rules and card place updated; stems and drawn-bottom rule kept. 0a gains "Sizes on every iPad".
- 2026-11-08: "Going" row drawn (board C3g): Going slots None / Walk / Bus / Car / Taxi, Leave stepper 0–90 step 5 with the leave time, Bus → "Uses Our buses ›".
- 2026-11-08: answers on the sizing build: the way strip keeps its 1248:340 shape (× s, centred in its region), mission captions take up to two lines in a pitch-wide label (never under 24), "All done!" grows to fit its title (min 400 s).
- 2026-11-08: full check after the cleanup: stale M3 / N2 / E4 / "Next" wording fixed; board 0c2 re-cut from the current boards; home "Missions →" points to A2. "{Place} in" is gone: home and the morning header always say "Leave in" (to start − "leave before", or to the chosen bus when live). A kid with an outing slides to go on the timetable look too (boards A2t, A2t-w, A1m, 0b, 0c2 updated).
- 2026-11-08: bus setup (user): the LTA key is built into the app from a git-ignored local config; C2 only offers "Change key". The stop and buses are set in first-run setup: new S3 "Getting to school" (stop code with name check, bus pills, walk, ride); the old map step is archived.
- 2026-11-09: after the slide (user): the slide stays green "Ready!" and a tap offers "Not yet"; "All done!" turns "Ready!" the same way; no "Back to the clock" button (← is the way back). The local config holds the LTA key only; no pre-filled route.
- 2026-11-09: medal badge size and place on the kid row ring written out (from board A3).
- 2026-11-09: A2 redlines (shared lines x 64 / 448 / 1312, baselines 107 / 584 / 757, kid rows, KidBand notch, circle pitch = (column − 112) / 5, slide and pill boxes); missions column stretches; boards A2, A2t, A2t-w, A3 now place circles on that even pitch (v135).
- 2026-11-09: done view restored (user: it was on the earlier A3, around canvas v40): medal 200 + "Gold!" in the missions area, the slide stays green "Ready!" (board A3r, new); the next kid is chosen after 3 s. Undo is dragging the knob back past the middle (no tap, no dialog).
- 2026-11-09: mission taps play the picture's rig (user); new rigs shirt, backpack, shoe, babyBottle in kit.js RIGS (boards 0g3 / 0g3b redrawn smaller to fit 35 tiles).
- 2026-11-09: Layout contract (board → layout JSON → redlines page → layout test); canvas page "Redlines" added; layout v2 adds A3r.
- 2026-11-09: "All done!" pill retired (user): every kid slides; a kid with no outing reads "All done? Slide!" with a star knob, done look "Ready!" with the check picture, undo by dragging back (boards A3, 0b, 0c2, 00, 0f).
- 2026-11-09: the slide's knob picture animates while it is held and dragged (bus rocks, wheels turn with the finger; star twinkles) (user; boards A2, 0b, 0g2).
- 2026-11-09: done view geometry and Kid B's done view written out; safe top is read from the system (12.9" under iPadOS 26 reports 32, s 0.984); the way strip fills its region (x proportional, sizes by s, nothing stretched).
- 2026-11-09: home boards put on fixed panel lines (132 / 187 / 301 / 402 / 446 / 584 / 825, circles bottom 792); layout v5.
- 2026-11-09: first-run setup S1–S4 brought to the current rules and moved to "Building now" (new section "S1–S4"; S3 moved there; S1 uses the kit home picture, no draw-a-face slot; S4 rows for later features hidden, side summary and "Start →"). A1n night order written as on the board (time left, then Tomorrow). C3/C4 "What": 5 slots + "More" popover. C4 date paging (‹ at 104, › at 772). C6 bottom stack placed from the button up. Layout v6 (adds S1–S4).
- 2026-11-09: copy from the user's iPad review (PR #21): "Grown-ups only" without "· behind the parent lock"; C2 board redrawn to the built screen with "5 digits", "Type the stop code first", "Walk", "Late up to"; C4 note without the midnight sentence; C5 footer "Drag ≡ to reorder. Tap a row to change it.", no Evening note; C6 hint without "Tap +", day tabs label + 16 inset; C1/E6 side without the footer caption and without "›" on schedule rows, days over time when the line does not fit. Layout v7.
- 2026-11-09: morning strip after the outing has started: new "arrived look" (road kept, mover at the destination, no countdown); the empty look only on a day with no outing (user's iPad review). C2 "Live bus times" card and "Change key" removed (user, PR #22). Crown kit picture replaces the check for a kid who is ready with no time rule.
- 2026-11-09: home Kid B block follows Kid A (name box 40 below Kid A's last box, never below baseline 584) instead of the fixed 584 line (user: the Next row and Kid B looked too far apart); A1n Tomorrow plate 80. Layout v8.
- 2026-11-09: user review PR #24: stop field searches by name or code (C2, S3; list of up to 8, tap to pick); morning kid list face has no colour ring of its own (colour only from the progress arc); C6 new slice takes the first hour of free time, any day picture (sleep too) sets the slice kind, picture grid 3 per row, freeing joins free neighbours. Layout v9.
- 2026-11-09: S2 school search (boards S2 picked, S2s list open): MOE and international schools searched together, last row "Not in the list?", hours prefilled from the school website with a source caption, MOE terms row set from `followsMoeTerms` (own dates / ask when unknown). Layout v10 adds S2s.
- 2026-11-09: new-slot motion (0g2): the hub title swipes sideways inside the hub disc, new from the left (from the right when time goes back), 0.45 s, not at launch; it no longer slides up (user, PR #26).
- 2026-11-09: time left over an hour reads "1h 20m" / "2h" (was "1 h 20 min", cut off in the home panel; PR #27). First run: the app starts empty and runs S1–S4; the seed family is only the debug action "Load sample family", which overwrites after a confirm (user).
- 2026-11-09: S1–S4 build details accepted from the setup session (starter templates and missions, school default by age with a switch, Latest on the school record for every way of going, S3 leave-before rule, Data sources screen, debug links).
- 2026-11-09: S2 asks where each kid goes in the day (School · Preschool · At home) instead of guessing from age (user: preschool from about 2).
- 2026-11-09: A2 is a navigation push over home, not a full-screen cover; "←" only, no edge swipe; kid-screen rules; stays open in the background (user, PR #29).
- 2026-11-09: slide knob motion made visible (user): the bus bobs 6 pt; the star gets a rig (trail + star parts, new move `dash`) and flies forward with its lines; all knob boards (0c2, A2, A2t, A3, A3r) animate.
- 2026-11-09: bus 1st and 2nd choice (user): the 2nd (another direct bus or one that changes) shows faded on the same road, never switched to; Leave in and medals from the 1st. C2 redrawn (1st/2nd tags, Ride 2nd, link), new board C2c (change buses), A2 shows a faded 2nd. Layout v12.
- 2026-11-09: S1–S4 build notes (PR #30): labels caption-size on one line; MOE question row fits in one row; S4 says Face ID only with the MarkerGlyph lock; unpicked face = colour dot; debug setup links need no unlock but Start over a family confirms; Data sources link at the foot of C1.
- 2026-11-09: S1 remove-a-kid is a round × (RoundButton 48, MarkerGlyph.close) on the card corner with a confirm when the card has data; a face is required for Next (user); crayon rounded boxes keep 6 samples per corner. Layout v13.
- 2026-11-09: events get one shape (user): From home or after another event (linked events skip when the event before them does not happen), trip with its own bus route and a way back (`homeAfter`), Bring, missions before/after, medal on/off per event (School on by default); mission windows replace the wake–12:00 rule; slide and done state per outing. New section "Events: one shape for every item".
- 2026-11-09: result list card fixed (610 wide, rows 72, opaque, veil behind, rows that fit then scroll); map stop picker planned as a later item (spec "Pick the stop on a map", backlog N11). Layout v14.
- 2026-11-09: S3 becomes one screen with kid tabs ("Getting there", Next goes to S4 once every tab is done) and a Home card (map picker, kept only on this iPad); S2 Preschool searches the bundled ECDA preschool list (private resource), drop-off / pick-up typed, "Closed on public holidays". Layout v15 (S3 header and side).
- 2026-11-09: S4 becomes a list of feature switches (user): Grown-up lock, Live bus times, Medals now (new part CrayonSwitch, row kinds switch / permission / link); lock off keeps the 2 s hold as the gate, keeps the idle return home, drops the app-switcher cover; turning it on asks Face ID once; later screen C9 "This iPad" from the foot of C1. Layout v16.
- 2026-11-09: home Kid A block takes look ① (user): picture on the left (96 way picture / 104 Next picture), label over the time (72) or Next title stacked to its right, status under the words; Kid B follows 40 below as before. Layout v17.
- 2026-11-09: S2 Preschool uses the researched ECDA list (address as the second line, international early years too), hours prefilled from the ECDA listing or type default, closures by centre type (child care: public holidays + Teachers' / Children's Day; kindergarten: MOE terms), Development Days added by the grown-up.
- 2026-11-09: v17 build notes accepted: S3 Home card ships with N11 (hidden until then); S3 tab finished rule (bus = has a stop; numbers optional); Live bus times off stops live arrivals only, stop search keeps using LTA stop data; S4 captions may wrap to two lines within the 140 pitch; caption without "› This iPad".
- 2026-11-09: school data delivery planned (user): public lists bundled, all lists refreshed from the CloudKit public DB with a manifest and schema check, a "School lists" refresh row with its states on S2 and C9 (sketch SK5), remote data safety rules. Later, N14.
- 2026-11-09: drift-sweep calls: crayon outlines 6 pt inside every box; body/caption weight 500; clock fill = long hachure at −50° over a light wash (boards); sky switch on every kid home (E1, E3, E3b added) with the night pill the same size as the day pill; DayChip 56 for read-only rows. Layout v19.
- 2026-11-09: CrayonSwitch track is a 92 × 28 pill centred in its 96 × 52 box; line heights are total line boxes (title 1.15, head 1.2, body 1.25, caption 1.3), not added to the font leading; A2 legend plate shows the 1st-choice bus number (PR 34, 35).
- 2026-11-09: "Repeats, dates and changes" (user): Repeat, Runs (start + end: end of term / date / count / none), Skip school holidays from the term data, linked time "School end + n" worked out per day, "No school days" (Skip or At a set time), two edit tabs with "Change from when?" on Save, exception rule on series change, skipped slices fade with "Bring back" (no change list, no undo; SK6 hub shows "Mon", day tabs 140/200 without ›); SK7 School card drops "Skip today" from the "School days" tab. Sketches SK10–SK11.
- 2026-11-09: built copy from the drift-sweep fixes (PR 37/38) written in: C2 has no route heading or "For {kid}", side column adds "On the morning map", row captions "to the stop" / "on {bus}" / "still Bronze", "Buses"; C1 "Getting there" is a section with "To school", "More" in the side column; S3 side copy; A2 weekend greeting; C5 rows 88 and Add ring 56; no problem caption before the first change. Main session's calls: S2/S3 kid tabs follow the title (boards fixed); C4 star row = CheckMark 48 + star picture 40 + text (board fixed); S2 medal caption shortened to "Later: just “Ready!”. No medal, no sad face." Layout v20.
- 2026-11-09: one scope rule (user): every item except a just-once event (template slots, School, every-week items) edits with "This day" / "Every week" and "Change from when?" on Save; a clock drag changes this day; tab renamed "This day".
- 2026-11-09: plain again (user): scope tabs renamed "This day" / "All days"; edit screens reuse E5 (All days: Days + Runs + holidays; This day: "Skip this day") and the C6 slice card; Runs only on repeating items, type fixed after adding; no explanatory text on screen; no divider lines inside any card (C5 mission rows and the S2s/S3 result lists lose theirs). Sketches SK6–SK10 redrawn, SK11 retired. Layout v21.
- 2026-11-09: School keeps its terms (Terms row, no Runs); changing where a kid goes (transfer, preschool → school, → at home) uses "Starts on" (Next term / Date), splits the School item, refills terms, hours and medals, then opens S3 for the new trip (user). Sketch SK7b.
- 2026-11-09: the way in (user): a pencil `RoundButton` 80 at the top right of every kid home (mirror of the sky switch) → Face ID → grown-up mode; the 2 s clock hold stays, and on a slice it opens with that slice picked; grown-up header adds "Settings". New kit slot `pencil` in kit.js (yellow; built by `make art`). Sketch SK5b.
- 2026-11-09: a pending place change can be changed ("Pick another school") or cancelled ("Cancel the change" → "Stay at {old place}?") until its date; after the date, going back is another change (user).
- 2026-11-09: night mapping table (user): every day token maps to one night token; no pure white at night; `nightText` #D8D2E8, `nightSoft` #A6A0C2, white surfaces → `moonPaper` #D8D2E8, buttons → `nightControl` (#2E2C4A fill, chalk #E9E4F5 outline, same shapes). Replaces the chalk-filled main button and the white hub at night.
- 2026-11-09: School edits on the E5 screen like any event (Terms instead of Runs, plus Going, Bring, Missions, Medal); only day-template slots use the C6 slice card. Fixes a clash between the plain-screens rule and "Events: one shape".
- 2026-11-09: grown-up mode final (user): boards G0–G8; C6 absorbed into G1, C1 becomes Settings (G6), a List view (G8) is kept; School edits on G4; sketches SK1–SK11 archived.
- 2026-11-10: event form rows for 6b (main session asked): From / Bring / Missions / Medal rows and what each opens, the home button labels per window, C5 days per mission; board G2b in layout v24.
- 2026-11-10: copy "…later in Our kids" → "…later in Settings" everywhere (S2, S3, S4), since G6 Settings replaces C1 (built, PR 55).
- 2026-11-10: night mapping extended (main session, iPad review): chrome vs picture grounds split, `nightLate`, lit way strip, crayon on-states keep ink labels, dim black 45 %, status bar light on night; night boards G1, G6, C3, G2/E5 and A2; form cards F1–F5 drawn (From 640 × 420, Bring 640 × 420, Ends 560 × 420, No school days 640 × 560, Missions sub-page); add-screen feedback: buttons stay enabled, the first problem shows under its field on tap, the preview shows the new item live.
- 2026-11-10: form card rules as built (close only on Done / Cancel, Cancel restores the form; No school days end time and Walk/Bus/Car; Bring row of 4 with More swapping in; Ends controls under the picked row); ChoiceCircles at a 112 pitch with wrapping 104 captions; "Shoes" label; the C0 line above the card removed.
- 2026-11-10: G1 as built (PR 60) written in; template All days also asks G5 "from when?"; G1 always opens with a slice picked (no empty card, no hint).
- 2026-11-10: home right panel widened to x 928–1336 (user: right margin 40 = left; use the width), main button 408 wide; pencil x 1260. Layout v29 (v28 moved the panel instead and is replaced).
- 2026-11-10: the midnight moon (40) sits centred above the top "12" (x 428, y 48) and the noon sun (44) centred below the bottom "12" (x 426, y 964), not beside them (user). Layout v30.
- 2026-11-10: scrolling: the G1 clock and header never scroll; the right column is its own scroll view (day button pinned top, Save pinned bottom); main card and side column scroll separately on every grown-up screen (user).
- 2026-11-10: grown-up screens use 40 side margins like home (user): header 40–1336, form card 40–840 (w 800), labels 80, controls 208, side column 864–1336 (w 472) with every side part widened to 472; the G1 clock moves 66 left so its hour labels line up with the home clock (x 30). Layout v31.
- 2026-11-10: grown-up top lines like home (user): header row 44–124 (← on the home pencil's row), content from 148 (was 176; the 48 gap was off the spacing tokens), main card 148–968; the G1 clock moves up 23 to sit centred in 148–968. Layout v32.
- 2026-11-14: event missions before / after dropped (user): Bring covers what to take and From already links an event to the one before it. Gone: the Missions row (C3 / C4 / E5 / G2b / G4), board F5 (archived with the F5a / F5b sketches), the "after coming home" window and its `after:{outingId}` record, the "After {item} →" home label. Added: a linked event's Bring is checked before the first leave of its chain (swimming after school → before school). Event-form row lines updated to v31 (80 / 208 / 790). Layout v33.
- 2026-11-14: G1d loses "Don't save" (user): Save · Cancel only; discarding is Undo back to the last Save. Every confirm / alert is the shared `ConfirmCard` with at most two buttons.
- 2026-11-14: Every month (user): G8 gets an "Every month" section and "Add every month"; Repeat gets an "Every month" tab ("1st Sat" or "Day 15" from the first date). Layout v34 (G8).
- 2026-11-14: answers to the main session's iPad check: C2 label "Late up to" → "Late" and a 112 label rule; keyboard: the header and side column stay, only the form card's scroll area shrinks and scrolls the focused field into view (C3k). Layout v35 (C2).
- 2026-11-14: G8 right column is one "Add" (user); long list rows wrap to two lines, no sideways scroll. Layout v36 (G8).
- 2026-11-14: School hours move on the clock (user): the padlock knobs are gone; a drag on School's edges follows This day / All days (G5), updates arrive-by, leave time and medals. Boards G1, G1c, G1d and the night G1 use the unlocked clock art; no geometry change.
- 2026-11-14: clock editing (user): no forced 5-minute gaps — slices can touch exactly, and a free gap under 15 minutes snaps shut; tap a shared knob for a "+" that inserts a 30-minute slice between (new board G1e).
- 2026-11-14: plain-screens pass (user): explanatory sentences removed from C2, C2c, C3g, C5, S2, S2s, S3, S4 and the G1 slice card (values, pictures and short labels stay); C5 "Ready by" reads "{time} today". Superseded boards C1, E6 (→ G6), C6 (→ G1) and E5 (→ G2) moved to Archive. No geometry change.
- 2026-11-14: new board C3m (add, every month); Repeat is three tabs (180 / 200 / 220, gap 4) on C3, C3g and C4 too. Layout v39 (C3, C3g, C4, C3m).
- 2026-11-14: new board G1f (new-slice card after "+"). Layout v40 (G1f).
- 2026-11-14: G1f picture grid 4 per row (7 pictures + More), not 3 (user). Layout v41 (G1f).
- 2026-11-14: fill rule (user): equal choice groups alone on a row fill it — scope tabs 2 × 230 in the side column, 2 × 206 in the G1 slice card, C3m pattern tabs 2 × 299. Layout v42.
- 2026-11-14: G1 slice card pass (user): times on one row (176 + arrow + 176) on G1 and G1f, picture grid edge to edge, card height hugs its content. Layout v43 (G1, G1c, G1d, G1e, G1f).
- 2026-11-14: Live bus times switch removed (user): no row on S4 or in Settings; live arrivals always on, the timetable look is the automatic fallback. New board G6f (Settings, Family tab). Confirm and form cards (G1d, G5, G7, F1–F4) hug their content, centred on the screen. Layout v44 (S4, G6f).
- 2026-11-14: Repeat labels shortened to Once · Weekly · Monthly (3 × 180, gap 12) on C3, C3g, C4, C3m, E5 / G2 (user). G8 section heads keep "Every week / Every month / Just once". Layout v45.
- 2026-11-14: new board G2m (edit an every-month item): Days row = rule tabs 2 × 299, side "Every 2nd Sat" / "Remove every month". Layout v46 (G2m).
- 2026-11-14: new board C3x ("Leave without adding?" ConfirmCard at ←); G4 row destinations reuse S2 / S3 / F2 / G7 (no new screens); night C3 gets the Once · Weekly · Monthly tabs. Layout v47 (C3x).
- 2026-11-14: clock-drawing tools rebuilt (home clock and G1 editor clock, now driven by a config file); new boards A1b (home before an outing, "Before Birthday →") and G1g (slice skipped this day, "Bring back"). Layout v48.
- 2026-11-14: bring kit batch drawn (swimsuit = unisex two-piece, all blue (rash-guard top + swim shorts, slim), goggles, towel = kids' hooded robe, slim (label "Robe"), rollerblades, helmet, libraryBag; kit.js lines 435–491, board 0d4; no pink; libraryBag has backpack's face, the rest none; tap rig = default hop).
- 2026-11-15: swim shorts narrowed to the top's width (top body 86, shorts 88–98); robe body slimmed from 96 to 72 wide with shorter sleeves (kit.js swimsuit / towel, board 0d4).
- 2026-11-15: bring colours: helmet red (grey buckle), rollerblades ivory boot (yellow cuff kept), libraryBag navy with white face (white eyes r7 and a white smile, both ink-ringed) and a yellow book.
- 2026-11-15: Bring picker clash fixed (main session asked): the first row stays the F2 row of 4 with Shoes; the batch of six leads the More list, as built in PR #83.
- 2026-11-15: G1 slice card link (main session asked, PR #90): This day shows "Skip this day" in place of "Make this free time" (one link per card); School can be skipped this day; G1g hub text is `softText`.
- 2026-11-15: board G4 follows the build (main session asked): When and Arrive by are inline time fields, no ›; Terms › opens the S2 term rows in the G4 card (no new board); G6 "Home" row is backlog 6b (way back), "evening" missions are the evening-and-screens item; both rows hidden until built. Layout v49.
- 2026-11-15: G4 This day skip built (PR #95): School's G1 card has "Edit School ›" instead of Skip; G4 This day "Skip this day" ↔ "Bring back this day", saved at once.
- 2026-11-15: C2c built rules confirmed (tight < 2 min incl. the walk, link "2nd choice · 34 › 33", Then = all buses but the first until N11, ← uses the C3x ConfirmCard); G7 "Goes to" reuses S2's Goes to row and search geometry, At home also asks Starts on.
- 2026-11-15: G7 Goes to built (PR #98) and confirmed: a kid at home keeps a School section with "School · At home ›"; a new place moves / renames the School slice (School or Preschool), a day without one gets a slice over the hours, At home makes it free time.
- 2026-11-15: 11" iPad pass (main session, branch feature/m2-ipad11-fixes). User decisions: on narrower iPads the spare width goes to the grown-up form card (the card ends 24 × s before the side column, as on 13"), not the gap; form labels stay on one line (the 70 % shrink was dropped the same day: Part floors). Design decision: S2s / G7 search with the keyboard up scrolls the field to the content top with the list between the field and the keyboard.
- 2026-11-15: search with the keyboard up gets one-line 48 rows and runs to the keyboard top − 8 (2½ rows on the 11"); home pencil 96 (user, built), x 1240–1336, y 36–132. Kid home boards still draw the 80 pencil; next board batch.
- 2026-11-15: Part floors, one rule set for every iPad (user via main session; checked by a design-system audit and an accessibility review): measured text minimums, 13" stays the board, touch floors grown-up / kid, floors per part, floored padding, label column, header flow, no text shrink, Dynamic Type, give-way order, G1 times row worked example.
- 2026-11-15: SlideToGo stays slide-only (user: it is part of the fun), an accepted exception to the "alternative to every drag" guideline.
- 2026-11-15: one spec (user): the design session edits this repo file, the layout JSON and the crayon-design skill directly on its own branch; the separate design copy is retired.
- 2026-11-15: Part floors rulings for the build (main session asked): label column `max(128 s, longest + 12)`; FieldButton width `max(200 s, text + padding)`; pictures keep board ratios; search list ends at the column foot over the keyboard; G6 About label "Face".
- 2026-11-15: contrast rule (user: no new tokens): body / caption 4.5 : 1, title and up 3 : 1, UI parts 3 : 1; the G1 drag readout in `pickBlue` (title 48) passes at 3.4 : 1.
- 2026-11-15: Keyboard rule (user): keyboard looks apply only when the keyboard covers the screen bottom (> 100 pt); floating, split and hardware keyboards count as none; one injected keyboard dependency decides it for every screen.
- 2026-11-15: 11" pass rulings (main session asked): touch floors apply to the frame, drawn box = frame − 12 (≥ 44 grown-up, ≥ 60 kid); give-way step 2 also takes small-card insets to their floor, and centred text in formula-width controls (TimeField, tabs) adds no padding, only 16 clear; the G1 times stay one row on the 11" (s 0.788, measured).
- 2026-11-15: mini pass rulings (main session asked, S4): " · " value lines wrap at a separator onto 2 lines; a board row pitch is a minimum, so rows with a wrapped caption grow and push the next row down.
- 2026-11-15: header row controls fixed at 72 on every iPad, one height (user: Settings size fits on the 11"); kid tab face 40 with 10 clear.
- 2026-11-15: Layout model (user): tokens → parts → layouts (FormScreen slots, FormLayout lines) → screens; one Sizing from the window drives every token; alignment contract (frames on lines, one crayon inset, touch outside, rings overlay); second-column, row-height, right-edge (818) and centred-label rules; layout JSON as the test oracle. Board S1 redrawn to the second-column rule.
- 2026-11-15: supported screens (user): landscape, mini and up; s from the device screen read once at launch; smaller windows (Split View, Stage Manager) keep the layout, cropped and scrolled; minimum window = mini where the system honours it. Board fixes: C3g / C3k controls on 208; C2 / C2c / S3 stop field stretches to the map button on 818 (layout v52); C2c label "Change at" → "Change" (fits the 112 label column).
- 2026-11-15: S1 values as built in the FormLayout pilot (main session asked): Name field stretches to the second-column label − 24, Age 140 × 80 on the second column, swatch frame 68 with gap 12, remove × centred on the card's drawn corner (inside the gap to the side column).
- 2026-11-15: ConfirmCard has no tail: it hangs under its trigger with the matching edge aligned, over the dim layer (as board C3x); covering the rows below while open is expected.
- 2026-11-15: ConfirmCard looks confirmed as built (user): destructive or leave = outlined lateText CardButton + softText text; otherwise InkButton + softText text. Board C3x redrawn to match (layout v53).
- 2026-11-16: Layout balance (user): gaps measured on drawn edges; ladder group ≤ 16 ≤ label 16 < row 24 < card padding 32 < card gap 40; 32 joins the spacing tokens; main form and overlay cards pad 32 fixed, nested cards 24; one label column 114 for every grown-up form (label 78, control 192, right edge 808); labels "Arrive by" → "Arrive", "No school" → "Off days"; ConfirmCard width max(520 s, content + 64); S1 rebuilt on these lines (layout v55).
- 2026-11-16: grown-up boards redrawn to Layout balance (layout v56): every form on 78 / 192 / 808, rows 24 apart, overlay cards hug their content; S1 "Add a child" flows 40 under the last card; F4 card title "Off days"; parts drawn to their frame edge line up drawn on 802.
- 2026-11-18: S2 time fields start on the default times, which count as values, so Next works untouched (user via the S2 session); the same for Preschool drop-off / pick-up and Change school.
- 2026-11-18: 11" check (main session): label-row tabs keep `max(board w × s, content + 32)` and wrap when the row does not fit; C3 side preview time column 116 (widest time "10:00 am"), summary caption wraps.
- 2026-11-18: several buses (user, after trying S3 and A2): any number of buses per route, all equal, no 1st / 2nd; one Ride row per bus; a bus that changes keeps both buses with Change minutes and no change stop or live fit; A2 takes the catchable bus that reaches the place first for Leave in, status and medal, and shows every other bus faded with a number + minutes tag (colliding tags take two rows above the buses or one under, then merge); S3 pills wrap and the row grows.
- 2026-11-18: TimeField keeps `max(176 s, 142)` with the widest time "10:00 am" (116) and 13 clear, so the 11" G1 times row stays one row (user); G6 "To school" → "Going", G6 values on the 192 control line (user).
- 2026-11-19: several-buses details from the build (main session): one Ride row "stop to school" with no bus picked; C2c Then checked against LTA BusServices (placeholder "Bus", "No bus with that number"); the "+ A bus that changes…" link hides once one exists; a shared first bus counts once by the faster trip; Settings value names a bus that changes by its first bus; tag width 8 + plate + 8 + minutes + 8; leave before uses the fastest ride. A2 tags (user, on the iPad): one row above the bus or one under, else no tag (the faded bus stays), no merged listing; a bus too soon to catch shows its real minutes, not "too soon".
- 2026-11-21: kid card (user, after a second look): S1 and G6f "Add a child" share one two-row `KidCard` (Name + Age, Colour + Face; second column 656–808); new board G6a "Add a child" (layout v62).
- 2026-11-21: S2 Days toggles, so it uses the editor `DayChip` 72 (gap 8), the row 72 tall (user); Hours 485, Arrive 621, terms 719 on the 13" (layout v60).
- 2026-11-21: buses that change (user, after the 13" check): one or more first buses per bus that change ("12 · 34 → 33", one Ride 1 row each), any number of them per route (the link always shows, on S3 too), "Remove this bus" in the C2c side column; `ChoiceCircles` pick ring 4 outside the drawn circle (84), not 104; S2 school-hours caption only when there is one (layout v61).
- 2026-11-21: no VoiceOver work in this phase (user): every VoiceOver and spoken-text rule removed from the spec.
- 2026-11-21: A3 done view (user): no automatic switch to the next kid; the done view stays until a kid row is tapped. Medal and confetti draw in a screen-level layer so nothing clips them.
- 2026-11-21: one scale, no floors (user, from the review session's proposal): every size is board × s for kid and grown-up screens, leftover space is paper, touch area = visible box, the iPhone Duo inner screen joins the supported screens (small parts under 44 accepted there); the Part floors, fluid() tokens, fixed captions and the give-way order are gone. s comes from the app window, so a smaller window shows the whole board smaller (no cropping).
- 2026-11-21: Our Day editing (user, after a UX pre-screen): one slice card for day slices, items and School ("Skip this day" on This day, "Remove" on All days, "Details ›" for items and School); the "+" between two slices shows on every shared knob all the time; a new slice added on the clock is a just-once item (This day) or an every-week item (All days). Moving a whole slice by long-press: later. Boards G1, G1c, G1d, G1e.
- 2026-11-21: one touch rule (user): taps hit only what is drawn; drags grab the nearest handle; draw bigger only as the last resort. Clock knobs stay 36. Our Day build answers: overlapping "+" show only the earlier one; School's Remove opens G7 At home; monthly items confirm "every month"; the confirm sits centred; "Details ›" in body weight.
- 2026-11-21: G1c day picker: weekdays once in a header row, chips 68 × 68 with the number only (13" check: the weekday touched the chip outline). Layout v66.
- 2026-11-21: cleanup: layout JSON for the retired boards C1, E6, C6 and E5 removed (G6, G1 and G2 replace them); G1c gaps written out.
- 2026-11-21: touching "+" on short slices use rings 64 / 120 / 176 in from the rim (the outermost free ring; hide only when none is free); live text no longer points at the retired C1, E6 and E5. The retired C1 and E6 sections are removed (G6 Settings replaces them).
- 2026-11-22: G1c vertical gaps (month → weekday row 16, weekday row → first week 12); "+" overlap measured on the drawn circle, 44 (37 / 46 / 62 minutes per ring); a tap area is the part's drawn shape, a RoundButton's its circle (user); G1 overview points at the G1c bullet.
- 2026-11-22: the country flags (kit 0d3) are pictures in the What "More" popover, after the item pictures, so a weekend school can wear its country's flag.
- 2026-11-22: G1f "More" card geometry: 472 × 300 under the More slot, 4 per row (gap 24), scroll area two rows and a 44 peek, 16 above Save.
- 2026-11-22: the country flags' picture names are their languages ("Korean" … "Vietnamese"); the plain flag is "Weekend school".
- 2026-11-22: from the 13" walkthrough: the free-paper "+" is the same RoundButton 56 (drawn 44) as the edge "+"; G1f's times row (176 × 80 fields) shows once a picture is picked.
- 2026-11-22: the slice card bullets match G1: 472 wide, one times row with two TimeField 176 × 80 (no Starts / Ends labels).
- 2026-11-22: home "next" is one row (user): picture 104 + "Next" / title / "in {n} min" within 60 minutes, else "at {h:mm}"; the item shows once (no time-left block plus a second row). Kid B shows a Now row and a Next row of the same shape instead of the now / next circles. Layout v68 (A1, A1m, A1b, A1n, E1, E3, E3b, G0).
- 2026-11-22: from the UX flow review (user): G5 opens on the day being looked at and names its middle day ("Tomorrow" or "Wed 18 Nov", not "Next Wed"); the 2-minute idle relock and its countdown are gone (backgrounding still relocks); C0 points at G0 / G1 for the pencil and the header; home shows a saved change on return. Layout v69 (G5).
- 2026-11-22: home edges from the #216 build: E1's Next row names the next thing other than the Leave row's item (board E1 "Snack"); Kid B "Free time" with no time line when nothing is later, "Nothing planned" on an empty day; Kid B's Next skips like Kid A's and looks past the wake-up at night. Layout v70 (E1).
- 2026-11-22: the retired E5 and C6 sections are now "G2 · Edit an every-week item" and "G1 · Our day: the clock and its rules", with only their current rules (no "Skip just", no day-type tabs, no hint, no "Changes start tomorrow"; Save on All days asks G5); live references say G1 / G2.
- 2026-11-22: G5 edges from the #238 build: G4 asks G5 too; a screen opened from G1 carries the shown day ("This day" = that day, G5 opens on it); the middle tab is the next day the thing still happens (day type for templates, weekdays within Runs for items); the card stays 620 and follows the overlay card parts inside.
- 2026-11-22: more G5 edges from the #244 build: drawn-edge gaps, the ConfirmCard Save row, Date 16 under the tabs, the middle tab counts only days the thing happens, a past or off carried day moves to the next one (G2 and G4), Remove from a later day ends the series there, holidays read across the year boundary.
- 2026-11-22: a School change from a later day keeps today's hours; the Hours row shows today's and "From {d Mon} · {new hours}" while it waits; skipped dates never count for the G5 middle tab.
- 2026-11-22: a waiting School hours change is stored like the waiting school move (one per school); its row opens G4 with the waiting hours and "Cancel this change"; a second save replaces it.
- 2026-11-22: "Cancel this change" also removes the template version it would start; a save from "Today" drops a waiting change.
- 2026-11-22: on a weekday school holiday the home weekday line uses the short weekday ("Wed · Holiday"), so it clears the top-right buttons (user).
- 2026-11-22: a moved carried day counts from after the carried day, and G5 opens on the moved day.
- 2026-11-22: school calendar K1 (user): one read-only year screen from a calendar button left of the pencil on every kid home; month cards open in place; kid colours for school days off, red for public holidays, a disc for today. The home right panel moves down 36 (y 132). The holiday weekday is red with the holiday's name under it (the break's name in ink on a school holiday); "· Holiday" and the short weekday are gone. Layout v71 (A1, A1m, A1b, A1n, E1, E3, E3b, G0, E3h, K1, K1o, K1n).
- 2026-11-22: after bedtime Kid A shows one row for the next day's first thing ("Tomorrow" / School / "leave 7:25 am"), so the block is never empty (a state the UX review tool found with no board). Layout v72 (A1z).
- 2026-11-22: waiting School change, more rules: holds the whole G4 record, G5 opens on its day, the same G4 switches to it, Cancel asks first, cancel removes only its own writes, later versions read School by date instead of copying it.
- 2026-11-22: home rows are small (user, look B): picture 80, "{Now|Next|Tomorrow} · {title}" (body bold) over the time line (caption); Leave / Bed time left 48 with a caption label; rows 96 apart; Kid B values. Layout v73.
- 2026-11-22: waiting School change, from the #257 build: the medal waits in the change; one-day versions and later versions read School by date (a "Today" save reaches them); cancel card centred, "Cancel it" / "Keep"; G5 carried day never before today.
- 2026-11-22: from the #259 build: K1 text 24 and up (numerals, M T W T F S S, today pill 38 × 28), calendar colours and rules written down; the Tomorrow row names the next day's first outing, else its first thing, and shows whenever today has nothing left; Kid B block ends at least 40 above the main button. Layout v74 (K1 boards in their own `calendar` family; home lines at v73 values).
- 2026-11-22: K1 night numerals dark on every kid fill (night lilac #8E7BC4), the picked year tab is the filled one, "Both off" needs two school kids, Tomorrow caption becomes the weekday 2–6 days away and the short date from 7 days.
- 2026-11-22: home redesigned (user, design note 2026-11-22-home-redesign-design.md): the clock shows the picked kid's day (kid-colour rim, hub r 104 with face, weekday and time; weekday leaves the panel), the right panel is one family list of next things in time order climbing from the bottom (next card above the kid chips), time cell with six time-left dots within the hour, mission rows replace the main button, faces under titles, no "Leave in" / "On time" / "Now ·" / "Next ·" on home, kid chips pick the clock and dim other kids for 10 s, holiday scene behind the clock; disabled look 40 % everywhere (Undo / Redo off, steppers at a limit, Medal without a trip). Boards A1 … G0 redrawn, new E3s, E3x, A1k; layout v75.
- 2026-11-22: event lists (user, issue 024, design note 2026-11-22-event-lists-design.md): outings carry a before list (bundles + Bring) and, on a chain's last event, an after list and a way home (pickup / bus / walk / none); C5 edits bundles; no mission windows and no missions on a day without an outing; done per event and list; home rows: "›" on rows with a list, hatch on the nearest unfinished one, pickup and back-home moment rows, titles on two lines; A2 opens on the tapped event's list; kid chips sized for 2 / 3 / 4 kids; the clock opens on the card's first kid.
- 2026-11-22: K1 month cards and the open month draw their outline on the box (inset 0), an exception to the crayon part inset, so six-row months fit (#259 build).
- 2026-11-21: S2 / G4 Terms (user): a school our data knows shows "MOE terms" or "Own terms · {n} breaks" as read-only text (no check); only an unknown or typed school asks, and only it can switch MOE terms in Settings (layout v63).
- 2026-11-22: holiday scene (user, issue 023): full background kept; public-holiday scenes drawn in next-date order (Christmas Day, New Year's Day first), an "(observed)" day uses its holiday's scene; scenes are HEIC @2x from `make art-scenes` in an Apple-hosted Background Assets pack (prefetch), none until downloaded; Debug builds bundle them, tests pin one through a dependency.
- 2026-11-23: issue 024 boards (layout v77): G2b / G4 rows Before, After, Back; cards F2 Before (F2k with kid tabs), F6 After, F7 Back with a "Takes" minutes stepper; C5 "Routines" with the bundle list in the side column and a Name row; A2h back-home list. The way-home row is labelled "Back" (designer's call: "Way home" does not fit the 120 label column).
- 2026-11-23: the after list (After row, back-home row, A2h) moves to a later step (user); pickup and the before list build first. A1p shows the pickup row only.
- 2026-11-23: issue 024 rules from the build questions: migration puts the Morning routine bundle on School and the Sat / Sun first outing; after-list missions are shared by the event's kids, done per kid.
- 2026-11-28: the product backlog is retired (local issue 052): the goal moves to this spec's head; sync, automatic rigs and the reference time zone move to their own design notes; open items are local issues; build-status history stays in git.
- 2026-11-28: the slice card's "Details ›" opens G2 / G4 on All days (user feedback on the iPad: Going could not be found from Details on This day).
- 2026-11-28: the scope tab "All days" is renamed **"Every time"** (user: on an every-Saturday item "All days" read as "every day"). The heading under the tabs still names the days ("Every Saturday"). The G1 card's 206 tabs draw a 24 crayon cap so the label fits.
- 2026-11-28: edit screens (G2, G2m, G3, G5) drop the For row and show the item's kids after the title; the What row keeps the kit order (picked stays in place, a More pick takes the last slot) (user feedback on the iPad). Every pick ring is 84 (`pickRing`), inside the 88 slot.
- 2026-11-28: G2 opens on Every time from every entry (List and Settings too, as G4 already does), not only from "Details ›" (#297 build question).
- 2026-11-28: home hub back to r 142 (G1's share of R), time 48; the kid-colour rim is gone, the face in the hub says whose clock it is (user). Layout v81.
- 2026-11-28: the hub's public-holiday name drops "(observed)" (a day in lieu shows the holiday's own name); the data keeps MOM's wording (user).
- 2026-11-28: A2 opened without an event picks the hatched row, else the nearest list today; a template slot's done marks key on kind + title (+ start when repeated) (024 build question).
- 2026-11-28: the open month (K1o) gets a names column for its days off (public holidays and each kid's breaks); the card grows to 1200 wide (user). Layout v82.
- 2026-12-01: holiday scene: a school kid without calendar data counts as not off; the scene's layers, fade and paper disc get numbers (023 build question).
- 2026-12-03: S2 Preschool (034 build questions): the caption after a pick shows the street address (the list has no area); the child-care check reads "Closed on Teachers' Day and Children's Day"; the Development Days link waits for 045; drop-off / pick-up reuse the Arrive row's shape at the Hours line, no new board.
- 2026-12-03: S2 Preschool fits its lines (#326 on the 13"): the row label is "Centre"; the child-care check reads "Off on Teachers' & Children's Day".

Markers used below:
- **[board]**: drawn on the canvas, implement as written.
- **[proposed]**: the board does not show it; this is the design decision for M2. Change it here first if you disagree.
- **[later Mx]**: on the board but owned by a later milestone. In M2 the part is hidden, not shown disabled, unless stated.

---

## 0. Shared rules

### Principles (board 00, 2026-11-08)
Every board and the app follow these. Change them here and on board 00 first.
- **Time**: every time is 12-hour with am / pm. One now and one next per kid, never a list; Next skips free time and slots that only resume. Medals come from time only.
- **Kids**: never locked (every kid's slide is always on). Each kid finishes on their own. Kid screens never scroll; more turns a page ("+n"). No shame: late = no medal, never a sad face.
- **Who is who**: a kid = face + name, colour never alone. One colour per kid day and night (#56B4E9 / #E69F00). Pick blue #2E8FE0 = ✓, picked, focus, for any kid. 2+ kids: list on the left, chosen kid's missions on the right.
- **Type and space**: Playpen Sans, six sizes (144 · 96 · 48 · 36 · 30 · 24), nothing under 24 on the board (all × s on screen, **Sizing**). Gaps 4 · 8 · 12 · 16 · 24 · 40 · 64 (4 and 12 inside one part). 12 columns, margin 64; header 48–128, content 176–968.
- **Drawing**: UI shapes are CrayonKit Shapes; pictures come from the kit only (`KitIcon`); the kid's own drawings swap into the same slot later. Motion 1.2 s, rigid parts; reduced motion = still.
- **Privacy**: public repo uses Kid A / Kid B; no home, stops, routes, school names or keys; real family times stay on the canvas. Wolfie is public; the home drawing is not.
- Parts: board 0b (controls), 0c (content), 0c2 (kid parts: `KidFace`, `MissionCircle`, `KidList`/`KidBand`, `NextRow`, `WayCard`, `DonePill`).
- **Disabled look** (one rule, 2026-11-22): any control that cannot be tapped (`InkButton`, `RoundButton`, `CrayonSwitch`, the crayon "›") draws at **40 %** opacity, day and night, and does not respond. This includes a stepper's − / + at its limit (ItemEditor, `MinutesStepper`) and the School editor's Medal switch when School has no trip. A clock slice skipped for a day (G1g) is a state, not a disabled control, and keeps its own look.

- **Crayon rounded boxes** (main session, 2026-11-09): every rounded rect keeps at least 6 outline samples per corner so corners draw round (at 12 pt sampling a 24 pt corner had only 3 and looked cut off). Small circles such as the 28 step dots use a calmer line: width 3, roughness 0.4.

- **Crayon part inset** (2026-11-09, drift sweep): every crayon outline (InkButton, RoundButton, CrayonTabs, TimeField, cards, chips) is drawn **6 pt inside its box on every side**, so the spill of the crayon stays inside and the touch area is the whole box. Some boards show extra side margins (InkButton ≈ 337 × 90 in 382 × 96, tabs ≈ 173 × 54 in 180 × 72): that is an artwork aspect artefact on the canvas, not intended; do not copy it.
- **Text weights**: body and caption 500 (Playpen medium), labels and emphasis 700. The boards set 500 too; a heavier look there comes from the web font rendering, not from the spec.
- **DayChip** sizes: 72 wherever the chips toggle (editors, S2 "Days", which starts from the school data), 56 (pitch 64) in read-only rows; a Days row is as tall as its chips.
- **Line height is total** (boards, 2026-11-09): the type steps' line heights are the whole line box, font size × factor: title 1.15, head 1.2, body 1.25, caption 1.3 (caption 24 → 31.2 per line). Never add the factor on top of the font's own leading (that made iPad captions about 25 % taller per line than the boards).

### Grid and frame (iPad landscape 1376 × 1032 pt)
- 12 columns of 82, gutter 24, margin 64 (`GridMetrics`). Column n (1-based) starts at x = 64 + (n − 1) × 106.
- Header band y 48–128. Content y 176–968. Main button bottom edge at y 968.
- **Fixed regions** (2026-11-08, user): every screen is a fixed frame of named regions taken from its board (for example header 48–128, strip 176–516, kids and missions 536–968). A region's place and size never come from its content, and a region never disappears so that the regions below can move up: when it has nothing to show, it shows its empty look (each screen names one). Content inside a region is top-aligned (or aligned as the board shows) and capped to the region; it never pushes, centres or resizes the frame. The y values are board coordinates, which already sit below the 24 pt status bar band (see "Status bar"); on other iPads they turn into screen values through "Sizing formulas" below.
- **Layout contract** (user, 2026-11-09: screens kept drifting off the board lines). One source, three views, one check:
  1. **Source**: the board. Every part of every screen sits on a named line or in a named region; a part that needs a new line gets the line named first (board + this spec), never an ad-hoc offset.
  2. **Machine copy**: `docs/superpowers/layout/<board>.json` (exported from the boards, versioned `layout vN`; public-safe). The app copies it as its layout table and places every listed part from it through one modifier. Inside a part, padding is the part's own; between parts, only the table decides. No stack spacing, no centring, no guessed offsets for anything that is in the table.
  3. **Human view**: the canvas page "Redlines" shows every screen with its lines, regions and part boxes, generated from the same JSON (do not edit by hand). Read a screen's redline before building or fixing it.
  4. **Check**: the app's layout test compares part frames with the table (shared lines ±1 pt after scaling) at s = 1 (1376 × 1032) and once on the smallest screen (every value × s; **Sizing**), and a debug overlay draws the same lines on the device.
  - Any board change re-exports the JSON and the redlines together and bumps `layout vN`; the message to the main session names the version and the changed ids. A part missing from the table is a question to the design session, not a guess.
  - Global lines (all screens): status band 0–24, header 48–128 with baseline 107, content 176–968 (grown-up screens since v32: header 44–124, baseline 103, content 148–968). Side margins: **40 / 1336 on home and every grown-up screen** (since 2026-11-10, layout v31; user: use the width, no extra inset on the right), 64 / 1312 on the morning screens. Screen lines (home panel 928–1336; morning 172 / 448, baselines 584 / 757; grown-up 78 / 192 / 808 / 840 / 864) belong to their screens and are listed in each JSON.
- Spacing tokens: **4 · 8 · 12 · 16 · 24 · 32 · 40 · 64**. 4 and 12 are for the inside of one part only (icon to label, chip padding, caption under a picture); between parts use 16 or more; 32 is the card padding only. No other gaps (2, 6, 10, 14, 20, 48, 56 map to the nearest token). How each gap is chosen: **Layout balance**. Line pitch inside a text block (e.g. the two-line hub, 38) is type, not spacing.
- Type: `CrayonType` hero 144, display 96, title 48, head 36, body 30, caption 24. Nothing smaller than 24.
- Kid screens use `KidScreen` (no scrolling; cap content). Grown-up screens use `GrownupScreen` (header and main button pinned; only the named area scrolls).
- **Status bar** (user decision, 2026-11-08): the iPad status bar shows on **every** screen, kid and grown-up. Its band, y 0–24, holds nothing; only full-bleed backgrounds (paper, night sky) run under it. Status bar text is dark on day screens and light on night screens (A1n, B2n).
- **Keyboard** (user, 2026-11-15): "keyboard up" means the on-screen keyboard covers the bottom of the screen by more than 100 pt. Only then do the keyboard looks apply (C3k card and button above the keyboard, side column heading only, one-line search rows). A floating or split keyboard, or a hardware keyboard with only its shortcut bar, counts as no keyboard: every screen keeps its normal look. Built as one injected keyboard dependency that reports the covered height; screens never read keyboard notifications or focus to decide this themselves.
- **Sizing: one scale, no floors** (user, 2026-11-21, replacing the part floors). The boards stay drawn at 1376 × 1032, and every screen is the board scaled as one picture.
  - **Inputs**: W = the app window's width, H = its height (landscape; full screen on most days, smaller in Split View or Stage Manager), `safe.top` = the top safe-area inset the system reports. H_safe = H − safe.top. When the window changes size, s is worked out again.
  - **One scale**: s = min(W / 1376, H_safe / 1008). 13": 1.0 · 12.9" (1366 × 1024, safe top 32): 0.984 · iPad Pro 11" (1210 × 834): 0.804 · iPad / Air 11" (1180 × 820): 0.790 · mini (1133 × 744): 0.714 · iPhone Duo inner screen (890 × 626): about 0.60.
  - **Every size is board × s**: positions, region frames, gaps, card padding, control boxes, touch areas, pictures, strokes and type. No value is floored or kept fixed, so proportions never break on a small screen. At s = 1 every value is the board value.
  - **Place**: the scaled board (1376 s × 1008 s, from the board's y 24 down) sits centred horizontally, its top on `safe.top`. The space left over on the sides or at the bottom is paper (night sky at night), with nothing on it.
  - **Type**: the board sizes × s, kept fractional (fonts are vectors, so 23.8 pt is crisp; round to 0.5 only where text measuring needs it). Never draw a whole screen with `scaleEffect`: it rasterizes and blurs. Text sizes come from s only; the system text size (Dynamic Type) does not change them in this phase.
  - **Touch** (user, 2026-11-21: one rule for every screen, in this order):
    1. **Taps hit only what is drawn.** A tap's area is the part's drawn shape, × s. For parts with the crayon outline inset (`InkButton`, `RoundButton`, `CrayonTabs`, `TimeField` / `FieldButton`, cards, chips) that is the frame less the 6 pt inset (**Crayon part inset**), and a `RoundButton`'s is its drawn circle, not its square frame (user, 2026-11-22). Parts drawn to their frame edge (faces, chevrons, switches, borderless rows, links, clock slices) use their frame. Drawn shapes never overlap, so a tap never reaches a neighbour. No invisible touch floors, no hit areas bigger than the drawing, so a tap never lands on a neighbour by accident.
    2. **Drags grab the nearest handle, inside its own area only.** A drag that starts on a part with no drag of its own (a slice, the paper) goes to the nearest handle of that area; a tap there stays that part's, and a part that drags or is a button (a "+", a knob itself) keeps its own drag and tap. The areas are named, nothing else: the **clock ring** (between the hub and the rim; the nearest knob by angle, up to half the angle to the next knob) and a **slider's own track** (`SlideToGo`). A swipe anywhere else never moves a handle.
    3. **Draw it bigger only as the last resort**, as a board change, when 1 and 2 still miss on the iPad.
    On the Duo inner screen some grown-up parts fall under 44 pt (the S1 remove × 48 → about 29); the user accepted that (2026-11-21).
  - **Text that does not fit**: a label is reworded on the board. Typed names wrap to 2 lines, then end with "…", in rows, fields and cards; in a one-line control (a tab, a pill, a button) they stay on one line and end with "…". Value lines joined by " · " wrap at a " · " onto at most 2 lines. No `minimumScaleFactor`.
  - **Rows grow** only for wrapped text (a typed name, a value line), by the same amount on every screen, since everything scales together; the card scrolls if its content is taller than the card.
  - **Supported screens and windows**: landscape on iPads from the mini up to the 13", and the iPhone Duo inner screen. The Duo outer screen (phone width) is out of scope. W and H are the window (user, 2026-11-21), so a smaller window (Split View, Stage Manager) shows the whole board smaller, with paper around it; nothing is cropped and no screen scrolls because of the window. Portrait comes later.
- **Bottom**: the lowest control's bottom (968 on the board: the kid chips on home, the main button on other screens) stays above the home indicator area.
- **Check**: snapshot tests render with a 24 pt status bar band and fail if any part other than a full-bleed background starts above y 24 (in board coordinates, after scaling). Layout tests run at s = 1 against the layout JSON; one more size (the mini) checks that everything scales by the same s.
- Colour never carries meaning alone. **One colour per kid, day and night** (changed 2026-11-08): Kid A `kidA` #56B4E9, Kid B `kidB` #E69F00 (the `KidFace` ring, the `KidBand` edge; fills use sky #8FD3F4 / apricot #FBC97A crayon), always with the face and name (`KidFace`). `pickBlue` #2E8FE0 (was `kidABlue`) marks ✓ done, picked and focus for any kid; it is not a kid colour. #F28C28 (`kidBOrange`) is dropped.
- **Contrast**: body and caption text 4.5 : 1 on its ground, day and night; title size and up 3 : 1 (WCAG large text); UI parts and outlines 3 : 1. No extra colour tokens just to pass: change the size class or use ink.

### Grown-up form layout (every grown-up screen: C2–C5, C3k, S1–S4, G1–G8, F1–F5; layout v31, 2026-11-10)
- Side margins 40, like home (user, 2026-11-10: the old 64 + 18 inset wasted the right side). Header 40–1336: ← at 40, the right group ends at 1336.
- Top (layout v32, user: use the top like home): header row **44–124**, so the ← (80) sits on the same row as the home pencil (1260, 44, 80); title baseline 103. Content starts at **148** (24 below the header). Bottom stays 968.
- Form card: `PaperCard`, x 40, w 800 (to 840), y 148–968 (h 820). The marker stroke stays 6 inside its box. Like everything else it is its board size × s on every screen (**Sizing**).
- Card padding 32 on all four sides, measured from the card's drawn edge (frame + 6) to the content's drawn boxes: content runs x 78–802 drawn and starts at y 186 drawn (first row frame 180) on the 13".
- Labels: x 78, caption-weight body text in `softText`, centred on their control's drawn box, at every size, each at most 104 wide (**Label column**).
- Controls start at frame x 192. Stretching controls (fields, search, value areas) end at frame x 808 (drawn 802); full-width rows run 78–808. Choices next to a label keep label-sized widths (Fill rule) and may end short.
- Gap 24, then the side column: x 864, w 472 (to 1336). Every side part that spans the column is 472 wide: day button, slice card, tabs row, list rows and their highlight, "Remove every week" / "Skip" buttons.
- Main button: `InkButton`, side column, 864–1336 × 96, y 872–968.
- **Fill rule** (user, 2026-11-14): a group of equal choices that sits **alone on its row** fills that row, split equally (gap 12): the scope tabs This day / Every time fill the side column (2 × 230), and the G1 slice card (2 × 206, drawn with a 24 crayon cap so "Every time" fits) and the G1 slice card (2 × 206); C3m's "2nd Sat" / "Day 14" fill the controls column (2 × 302). Choices that share a row with a label keep label-sized widths on the controls line (For, Repeat, Goes to). Wide parts that stand alone fill too: main and secondary buttons (472), text fields (to 808 or the card inside), picture grids pick the count that fills (4 × 88 in a 424 card). Tabs wider than their art keep their crayon ends: the art is used as a 9-slice (40 pt ends, the middle stretches). **Inside the G1 slice card** (inside 424, 2026-11-14): one times row "[start] → [end]" with two time fields 176 × 80 and the arrow 40 (gap 16), the same on G1 and G1f (no Starts / Ends labels; the field being changed is `pickBlue`); the picture grid spreads to both edges (4 × 88, columns space-between); Name 424. **The card hugs its content** (24 inside, gap 16): no empty band under the last row; its paper art is a 9-slice.
- G1 / G1c / G1d: the clock moves 66 left with the main column, so its hour labels start at x 30 as on the home clock, and sits centred in 148–968 (centre 410, 549; top 12 near y 178). Undo / Redo 656 / 744, y 880, 72 (beside Save).

### Layout model (user, 2026-11-15)
Screens are assembled from layouts; they never place parts by coordinates. Four layers, each using only the ones before it:
1. **Tokens** (DesignSystem): the shared lines (label 78, control 192, right edge 808, side 864, header 44–124), row heights (field row 80, choice row 72, header 72 fixed, list rows 72 / 88, main button 96), the crayon part inset 6, and the spacing tokens. Every token is a function of the one `Sizing` that the app root builds from the app window (**Supported screens and windows**) and puts in the environment, so tokens follow the iPad by themselves; nothing passes a reference size, and a window resize rebuilds `Sizing` with the new s.
2. **Parts** (DesignSystem): each part owns its board size (`TimeField` 176, picture circle 88, chips 72 / 56, round buttons 56 / 72 / 80), scaled by s. A screen may pick a part's size variant or override it with a token, never with a number.
3. **Layouts** (DesignSystem): they own placement and alignment.
   - `FormScreen`: the slots header, main card, side column and action button. It gives the spare width to the main card and moves the card and button for the keyboard (**Keyboard**).
   - `FormLayout`: the card's rows on the lines above. Labels are centred on their control. A second column has one label line and one control line per card: its controls end on the right-edge line, its label line is its control line − (longest second-column label + 10), and it drops under the first column when the column gap (first column's drawn end → second-column label) would fall under 40. One height per row for controls of the same kind; other kinds are centred on the row. Rows grow with their content (**Rows**).
   - Kid screens and drawings (home clock, way strip, medal) are **scenes**: their outer slots (header, kid rows, main button) come from a screen layout; inside a scene, parts sit by proportion of the scene, and those numbers stay inside the scene.
4. **Screens** (Features): fill the slots with parts and rows. No numbers, no offsets.
- **Alignment contract**: a part's frame sits on the line; every part draws its crayon outline 6 inside its frame (one inset for all parts); pick rings draw outward as an overlay and never move layout. Drawn edges then line up by themselves. A part drawn to its frame edge (faces, chevrons, switches, borderless rows) lines up by its drawn edge: it ends on 802, not 808.
- **Layout JSON** is the test oracle, not a runtime source. Layout tests check relations on every checked iPad: the same line, one row height, the right edge, labels centred. Scenes alone compare coordinates.
- **Known difference**: canvas art draws its outline 0–4 inside its box; the app draws it at 6, so drawn edges sit about 3 further in than on the boards.

### Layout balance (user, 2026-11-16)
How far apart things sit, in board points (every value × s on screen). Every gap here is measured between **drawn** edges: a control's drawn box (frame − 6 per side), a card's drawn edge, a text's box. Frames are invisible and may touch; the layout turns these gaps into frame positions (±6), so a screen never adds the inset itself.
- **Proximity ladder**, closest first: inside one group ≤ 16 ≤ label → control 16 < row → row 24 < card padding 32 < card → card 40. Things that belong together sit closer than things that don't, at every step.
  - Inside one group: chips, tabs and swatches 12; a caption under its control and a body line under its title belong to that row, 4–12 below it.
  - Label → control 16.
  - Row → row 24.
  - Card padding 32 on all four sides.
  - Card → card 40, and the column gap between a card's two columns 40.
  - Region gaps (header → card, card → side column) come from the screen grid (**Grid and frame**) and sit outside the ladder.
- **Card kinds**, by role, not by size:
  - Main form card (`FormScreen` main slot) and overlay cards over the dim layer (`ConfirmCard`, `FormCard` pickers F1–F4, "Change from when?", "Starts on", the G1d leave card, the G0 lock card): padding 32.
  - Nested cards inside a region (G1 slice card, the search result list under a field, side-column cards): padding 24 and rows 16 apart, one step tighter than the main card, as their own small ladder.
- **Card height**: the main form card is a fixed region (148–968); it keeps its height, and the spare height stays below the last row in one piece. Every other card hugs its content: padding + rows + padding, no empty band.
- **Shared lines**: one label line, one control line and one right edge for every grown-up form (**Grown-up form layout**), so the controls stay put when you move between screens. Labels longer than the column are reworded.
- **Second column**: its controls end on the right edge; a fixed-size control there (Age, the face picks) keeps its size and the spare width stays on its left. A first-column control that stretches ends 40 before the second-column label.
- **Spare width** on a row goes to the row's stretching control; fixed-size controls (Age, swatches, time fields at their width) never stretch to fill.

### Seed data in M2
- **First run** (user, 2026-11-09): the app starts empty on every build and runs first-run setup S1–S4, where the grown-up enters the real kids and settings. Nothing below is loaded on its own.
- **"Load sample family"** is a debug-tools action only. It loads the seed below and **overwrites** the stored family, so it asks first: "Replace your family with the sample family? Everything you entered here is deleted." with "Replace" (`lateText`) / "Cancel". Tests and previews use the seed directly.
- **Kid A, Mon–Fri template** (user-approved 2026-11-08; generic canvas values, safe for the public repo). It matches boards A1, E1 and G1:

  | slot | time | kind (colour) | picture |
  |---|---|---|---|
  | Sleep | 20:00–6:30 | sleep | actSleep |
  | Breakfast | 6:30–7:30 | morning routine | actBreakfast |
  | School | 7:30–15:00 (includes the trip) | school | wolfie |
  | Snack | 15:00–16:00 | play / free (green) | snack |
  | free | 16:00–17:00 | free time (paper) | — |
  | Play | 17:00–18:30 | play / free (green) | blocks |
  | Dinner | 18:30–19:15 | dinner | actDinner |
  | Shower | 19:15–20:00 | evening routine | actShower |

- **Kid A, every-week items**:
  - "Swimming", Mon and Wed 15:30–16:30, after-school (sky), actSwim, skip school holidays on.
  - "Art club", Fri 15:00–16:00, actArt.
  - "Weekend school", Sat 9:00–12:00, actLanguageSchool, skip school holidays off (its breaks are not the school's).
    - actLanguageSchool is a flag on a pole with a plain cloth. Grown-ups can swap it for a country flag through the What "More" popover (C3 / C4 / G2 / G1f): flagKR, flagJP, flagCN, flagUK, flagFR, flagIN, flagTH, flagVN (kit 0d3). A flag's picture name, which a pick puts in the Name field, is its **language**: flagKR "Korean", flagJP "Japanese", flagCN "Chinese", flagUK "English", flagFR "French", flagIN "Hindi", flagTH "Thai", flagVN "Vietnamese". It is the language alone, not "{language} school", so it stays within the 14-character name limit ("Vietnamese school" is 17). The plain flag is "Weekend school". The seed keeps the plain flag.
  - Weekend activities are **every-week items, not template slots**. A weekday holiday uses the Sun template, so anything in it would also appear on holidays. A Sunday activity (e.g. church, actChurch) is added by grown-ups as an every-week item; the seed has none, on purpose.
  - On a Monday the clock shows snack 15:00–15:30, swimming 15:30–16:30, free 16:30–17:00.
- **Kid A, just-once item**: "Birthday", the coming Saturday 14:00–16:00, for both kids, star on.
- **Kid B** (one template for every day; morning cards Wake up · Milk (babyBottle) · Shoes; no every-week items):

  | slot | time | picture |
  |---|---|---|
  | Sleep | 19:30–6:30 | actSleep |
  | Breakfast | 6:30–7:30 | actBreakfast |
  | Play | 7:30–13:00 | blocks |
  | Nap | 13:00–15:00 | teddy |
  | Snack | 15:00–16:00 | snack |
  | Play | 16:00–18:00 | blocks |
  | Dinner | 18:00–18:45 | actDinner |
  | Shower | 18:45–19:30 | actShower |

  - On the seed Saturday the Birthday (14:00–16:00) covers the second half of the nap; that follows the priority rule.
- Pictures: Kid A weekday Play = blocks, weekend Play = actPlay, Snack = snack. The empty slot is titled "Free time" and has no picture.
- School hours (C4 "Hours") in the seed: 7:30 am – 3:00 pm, the same as the School slot.
- **Sat and Sun templates** (seed; the same for both days; matches board E3):
  - Sleep 20:45–7:30, Breakfast 7:30–8:30, Play 8:30–19:00, Dinner 19:00–20:15, Shower 20:15–20:45.
  - On the seed Saturday, Weekend school (9:00–12:00) and the Birthday (14:00–16:00) sit on top. At 9:15 the hub says "Weekend / school" (head 36 on two lines, because it does not fit 260 on one) / "until 12:00 pm", as on E3.
  - Real Sunday activity times are not in the repo; grown-ups add a Sunday every-week item in C3 (e.g. with `actChurch`).
- Debug time machine: at 6:52 on a Monday, A1 shows Kid A's clock at breakfast and the next card "34 min · School" (live look, build step 5), as on the board.

### Schedule model the screens assume [proposed]
- Each kid has **three day templates**, one per day type, plus **every-week items** and **just-once items**. A template covers sleep, routines, the school or nursery block, dinner, evening and bedtime.
  - Day types: **Mon–Fri**, **Sat**, **Sun**. There are no others.
  - **A weekday school holiday uses the Sun template** (user decision, 2026-11-08). Holidays come from the holiday list (seed in M2, C7 later).
  - "Free time" is a real template slot with no picture; it is drawn as plain paper.
- Priority when two things share time on one kid's clock: just-once > every-week > day template. The higher one is drawn and named; the lower one is cut around it. Nothing is deleted by an overlap.
- "Skip school holidays" on an every-week item hides it on dates in the holiday list. M2 uses seed holidays; importing them is later.
- The clock's day changes at **midnight**. A just-once item is on the clock on its date only, so it leaves at midnight. The G8 List's "Just once" section keeps it until the kid's next wake-up time, so a grown-up can still see last night's event in the morning. (Agreed with the main session, 2026-11-07.)
- **Sleep across midnight** is stored as two slots, 0:00–wake and bedtime–24:00. The clock merges touching slots of the same kind into one sector with no edge line between them, and the merged slot is what "current", the 6 pt outline and "until" use (at 23:00 the hub says "until 7:00 am").

---

## A1 · Home: the picked kid's 24-hour clock and the family's next things [boards A1, A1m, A1b, A1n, A1z, A1k, E1, E3, E3b, E3h, E3s, E3x, G0; layout v75; design note 2026-11-22-home-redesign-design.md]

### Layout
- Screen: `KidScreen` with an **empty header**. The clock uses the full height.
- Clock area: x 0–900, y 0–1032 in full-screen coordinates (see "Grid and frame": the status bar band y 0–24 stays empty; the labels start near y 100). It is not on the grid; the disc centre is at (448, 528).
- Right panel: x 928–1336 (w 408), from under the two top buttons (y 132) to 968. It stacks **from the bottom up** (user, 2026-11-22): the kid chips at the bottom, the next card above them, then the later rows climbing above it. The space a short day leaves sits at the top, under the buttons.
- Long-press anywhere on the clock disc for 2 s → C0.

### Pie clock: one kid's day
- The clock shows **the picked kid's day** (the kid chips below pick it). It opens on the kid of the next card (the most urgent thing); a kid picked by a tap goes back to that kid after 10 s without a touch, and at once when the next card's kid changes.
- Disc radius R = 372 (diameter 744), centre (448, 528).
- **Edge**: the disc's 4.5 pt marker outline only; no kid-colour rim (user, 2026-11-28: the face in the hub already says whose clock it is).
- **Angle**: 0:00 at the top (12 o'clock position), clockwise, 15° per hour. angle(h) = h × 15° measured from straight up; x = cx + r·sin, y = cy − r·cos. Noon is at the bottom.
- **Hour ticks**: every hour, a marker line from r 378 to r 392, 3 pt.
- **Hour labels**: 24 labels around the rim, reading 12, 1 … 11, 12, 1 … 11 (12-hour numbers on a 24-hour face).
  - Label radius about 410; use the label positions on the board.
  - 12 (midnight, top), 6 (right, 6 am), 12 (noon, bottom) and 6 (left, 6 pm) are 30 pt semibold `ink`. The rest are 24 pt semibold `softText`.
  - A 40 pt moon picture sits above the top 12, and a 44 pt sun below the bottom 12.
- **Slots**: one sector per schedule slot of the picked kid, from its start angle to its end angle. Touching slots of the same kind (the two halves of sleep) are merged into one sector first.
  - Fill: a light wash plus long parallel hachure strokes in the slot colour with paper showing between them. **Free time has no fill**: plain paper with the normal radial edges, and no picture.
  - Edges: radial marker line 2.5 pt between slots, outer ring 4.5 pt.
  - The **current slot** gets a 6 pt outline.
- **Slot colours** (token group `ClockSlot`):

  | kind | colour | hatch angle |
  |---|---|---|
  | sleep | goYellow #FFD23F | −40° |
  | morning routine | mint #7FD6B5 | 60° |
  | school / nursery | orange #F7A84B | −55° |
  | after-school item | nowSky #8FD3F4 | 40° |
  | play / free | green #A8DB7A | −30° |
  | dinner | coral #F9A88A | 50° |
  | evening routine | lilac #B9A3F0 | −60° |
  | just-once event | pink #F7A8CF | 50° |

  - Snack and play share the green; sky is kept for after-school every-week items. Free time has no colour (paper).
  - Text is never placed on these fills, so contrast rules do not apply to them.
- **Slot pictures**: each slot's kit picture (`KitIcon`) at the slot's middle angle, between the hub (r 150) and the edge (r R − 8).
  - Size by slot length: ≥ 3 h → 104; 1–3 h → 84; 30–60 min → 56; under 30 min → no picture.
  - Radius: 0.68R (about 253) for 104 and 84; 0.8R (about 298) for 56.
- **Hub**: white disc r **142** (the same share of R as G1's hub, 130 / 340; user, 2026-11-28) (by night `moonPaper`), 4 pt marker outline, on top of the slots.
- **Hand**: the "lollipop" in `handRed` #E5484D: line 9 pt from r 144 to r 312 at the current time's angle; disc r 24 at r 336, crayon-filled red with a 4 pt outline. Moves once a minute (`TimelineView(.everyMinute)` / `@Dependency(\.date)`).
- Art: `pie-clock.js` (crayon-design skill) draws the disc with `hub` (142) in its config.

### Hub: whose clock, which day, what time
- Three parts, centred on x 448: the picked kid's face 48 (top at y 436), the weekday (28 bold, baseline 524) and the time ("6:52" 48 bold + "am" 24 `softText`, baseline 578). The weekday is the full name.
- **Public holiday**: the weekday is red (`lateText`; at night `nightLate`), the holiday's name sits under the time (24 `softText`), and the face is left out to make room: weekday 494 / time 548 / name 586. The name drops a trailing "(observed)": the Monday in lieu shows the holiday's own name ("Deepavali"); the bundled list keeps MOM's wording, only the screen drops it (user, 2026-11-28). A name that does not fit the hub (about 250 wide at that line) ends with "…".
- School holidays have no words in the hub: they show as the holiday scene (below) when every school kid is off.
- **No schedule at all** for the picked kid: the disc is plain paper with ticks and labels; the hub keeps face, weekday and time.

### Holiday scene
- A crayon picture behind the clock area (900 × 1032 at the clock region's origin; board layer `clock.clockArt.1`), under a paper disc of the clock's size so it never shows through the slots; it fades out over its right 20 % so the right panel stays plain.
- Layers, back to front: scene → paper disc → pie (`clock.clockArt.2`) → slot pictures and hub. The fade is a linear alpha mask: opaque to x 720, 0 at x 900. The disc is a plain `paper` (#F6F2EA) circle, r 376, centre (448, 528), no edge; it is drawn only under a scene.
- **Full background**: sky and ground fill the whole area, behind the hour labels; the scene's things (tree, presents, balloons, umbrella) sit in the corners, off the hour labels.
- Which scene: a public holiday's own scene first; else the school-holiday scene (beach) when **every** kid who goes to a school or preschool is off for a school break (vacation, school holiday, day off in lieu, preschool closure); else none. A kid whose school or preschool has no calendar data counts as not off (no beach that day: a wrong beach tells a kid there is no school); a kid with no school or preschool is left out, and a family with no school kid has no beach. A public holiday without its own scene shows none. An "(observed)" day uses its holiday's scene.
- Public-holiday scenes so far: Christmas Day, New Year's Day. The rest are drawn in next-date order from the bundled list: Chinese New Year, Hari Raya Puasa, Good Friday, Labour Day, Hari Raya Haji, Vesak Day, National Day, Deepavali.
- Art: `make art-scenes` runs `tools/crayon-art/scenes.js` (the drawing code is the source; beach, Christmas Day, New Year's Day so far). It writes each scene's SVG (900 × 1032) to `build/scenes/svg/`, renders it at 1800 × 2064 (headless Chrome, as the board shots) and encodes HEIC quality 0.8, opaque, to `build/scenes/holiday/<key>@2x.heic`, then packs `build/scenes/HolidayScenes.aar` with `xcrun ba-package` (`assetPackID` `HolidayScenes`, prefetch on first installation and each update, platform iOS). Key = the holiday's name without " (observed)", or `school-break`. About 0.33–0.43 MB per scene, about 5 MB for 10 holidays and 3 school-holiday scenes (issue 023).
- Delivery: an Apple-hosted Background Assets asset pack, not in the app (user, 2026-11-22). Needs a downloader extension (`StoreDownloaderExtension`, rules_apple `ios_extension(extensionkit_extension = True)`), one App Group for app and extension, and `BAAppGroupID`, `BAHasManagedAssetPacks`, `BAUsesAppleHosting` in the app's Info.plist. The `.aar` is uploaded to App Store Connect apart from the app (Transporter). A scene that is not on the device yet shows none; home never waits for it.
- Dev and tests: Apple-hosted packs reach only App Store Connect installs (TestFlight, App Store), so Debug builds (`make run`, `make device`) also bundle `build/scenes/holiday/` as app resources and read them when the pack has no file; Release reads the pack only. Scenes come through a dependency (live: pack, then the Debug bundle; test: a fixed scene or none), so snapshots and tests pin the scene. `xcrun ba-serve` can serve the `.aar` from the Mac to check the pack path on a device.
- Hidden in the night look (the sky switch's night, by time or by a tap).

### Overlap and short slots [proposed]
- Overlaps resolve by the priority in section 0 before drawing, so sectors never overlap.
- A slot shorter than 10 minutes (2.5°) is drawn with 10 minutes' width, centred on its real time. It still shows no picture.
- Two short slots next to each other keep their order and push apart by up to 5 minutes each. If they still collide, the lower-priority one is dropped from the drawing; it stays in the data and in the side lists.

### Next things: one family list (2026-11-22)
- The right panel lists **what comes next for the whole family, in time order**, nearest at the bottom (user, 2026-11-22; why: design note). What is on **now** lives in the kid chips and on the clock.
- **Items**: every kid's next things of any kind (template slot, every-week, just-once), after the priority rule, from now to the end of the day; skip free time and a slot that only continues after an item ends. After bedtime, or when the day has nothing left, the next day's first things. As many rows as fit above the next card; the farthest drop off the top.
- **Same thing, one row**: two kids doing the same thing at the same time show one row with both faces. Same thing = the same `ScheduleItem` id (`audience == .both`, slot `source` .weekly / .once), or template blocks whose kind, title, start and end all match. Same name at another time is a different thing.
- **Moments** (issue 024): an event can make up to three rows, each at its own time (board A1p: Swimming 3:30–4:30 pm, pickup 4:10 pm).
  - The event row: leave time, or start for no trip. Its picture is the way (bus, car, walk) or the item's picture.
  - **Pickup**: when its way home is pickup, at end − `homeAfter`. Picture `pickup` (kit: a grown-up waving beside the car). Faces: the kids being picked up. A grown-up row: never tappable, never hatched.
  - **Back home** (later step, with the after list): when its after list is not empty, at end + `homeAfter`. Picture `home`.
  - The title is always the event's name; the picture tells the moment. Moments are not drawn on the clock.
- **The time cell** says when the kid must act: the start, or for an outing its **leave time** (start − leave before). Within 60 minutes: "{n} min" (30 bold `ink`, "min" 24) over the **time-left dots**; past an hour: "{h:mm am}" (24 bold `softText`); another day: "Tomorrow" / weekday (2–6 days) / "Tue 1 Dec" (7 days and more) over the time, both 24 bold `softText`.
- **Time-left dots**: six dots 11 pt, gap 5; one dot is 10 minutes. Red (`handRed`) dots are the time left (rounded up), the rest are empty: paper with a `softText` 2 pt ring at 40 % (night: `nightControl`). They go out from the right. When an item comes within the hour the dots pop in one by one (0.6 s); each dot goes out with a small pop; on the next card only, the last red dot breathes (opacity 100 → 60 %, 2 s). Reduce Motion: no pop, no breathing.
- **The row**: time cell (right edge at 1040), picture 56 at 1052 (`opacity` 75 %; night: on a 56 night plate), then the title (30 bold, `laterText` #6F6980, by night `nightSoft`) at 1120, **up to two lines** broken between words (line height 1.1; "…" at the end of line two if it still does not fit), with the kids' faces under it (32, overlapping by 8). Rows 16 apart.
- **Tappable rows**: a row whose event has a list (before or after) that is not empty for that kid today shows the crayon "›" (ink, 6.5 pt) at the right and opens the list on A2. Other rows have no "›" and do nothing.
- **Highlight**: only the **nearest row with an unfinished list** gets the kid's colour as a crayon hatch behind the whole row (an event for two or more kids: one warm neutral hatch, `sand` #E3D5B8; the faces say whose), title in `ink`. The hatch bleeds 12 left of the panel; inside, padding is 12 left and 10 right, so every column and every "›" lines up. List progress is not shown on home.
- **The next card**: the nearest item, 24 above the chips, in the same columns at a larger size: time 36 bold over the dots, picture 72, title 36 bold (two lines as rows), faces 36 under it; gap 8 between them, padding 16 top and bottom. Hatched when it is the nearest unfinished list, with "›" when it has a list. Nothing next at all: no card.
- **No "Leave in", "On time", "Now ·" or "Next ·" words** on home: the bus picture and the time cell say it. Live bus times stay on A2.
- A grown-up's saved change shows on home when the grown-up comes back; there is no reload to do.

### Kid chips
- One chip per kid at the bottom: y 872–968 (96 tall), equal widths across 928–1336, gap 12, radius 48, drawn one art inset (6) inside its frame. Inside: the kid's face and the picture of what the kid is doing now (sleep at night: the moon): two kids face 56 · gap 10 · picture 60; three kids face 46 · gap 8 · picture 46; four kids the face 56 alone, centred.
- The picked kid's chip: the kid's colour at 40 % with a 4 pt ink outline (night: chalk); the others `chip` #EFE9DD (night `nightControl`).
- **Which kid the clock shows**: the kid of the next card (a shared card: the first of its kids in family order; no card: the first kid in family order). **Tap a chip**: the clock turns to that kid's day, and for 10 s the rows and card of the other kids drop to 30 % so the kid sees "now" (the chip) and "my next" (the rows left strong); then everything goes back to the family view and the card's kid.
- One kid (E1): one full-width chip that also shows the kid's name; tapping it does nothing.

### Right panel numbers (layout v75)
- Panel x 928–1336; top buttons 36–132; chips 872–968; next card bottom 848 (24 above the chips); rows above it, 16 apart. Row columns: time cell 928–1040 (right-aligned), picture 1052, title 1120. Card and mission rows: hatch x 916–1336.
- Text sizes: card time and title 36, row title and minutes 30, everything else 24 (nothing under 24).
- Contrast (day on `paper`): `laterText` 4.7 : 1, `softText` 5.7 : 1; night `nightSoft` 6.3 : 1. Fading is done with colour, not opacity, except the 30 % of a tapped-away kid (10 s).

### States
- One child → E1 (one chip with the name). Three kids → A1k (three chips; the list is the same).
- A kid with nothing planned now: their chip shows the play picture.
- Nothing left today and nothing tomorrow within 14 days: no rows, no card; the chips stay.

---

## A2 · Morning: missions and the way there (new 2026-11-08) [boards A2t, A2t-w (timetable look), A2 (live look), A3 (done), A2m (many missions), A2h (back-home list)]
One morning screen. Its strip region has two looks: the **timetable look** (this section: car, taxi, on foot, and the bus when there are no live times) and the **live look** (the bus with live times, see "A2 live look" below). Going somewhere is the point of the morning, so the top shows the way there (user, 2026-11-08).
- **Opened without an event** (the `missionsTapped` action, the `missions` link, debug and journeys): A2 opens as if the hatched home row were tapped (the nearest unfinished list). With none, it opens the nearest list today that has not passed, for the kid the clock shows (else the first kid in family order). With none at all, the current "nothing to do" state.
- **Opened from a home row** (issue 024): A2 shows **that event's list for that kid**. The kid column lists only that event's kids, starting on the kid whose row was tapped (a shared row: the first in family order). The way strip shows that event's trip. A **back-home list** (later step; board A2h, its top area still open): title "Back from {event}" (title 48), nothing on the header's right; no strip: the kit `home` picture 240 centred in the strip area (568, 226); the kid column and the circles keep their places (536 / 548), the circles in list order (Swimming: the Swim day bundle's Shower and Hang towel, then Hang swimsuit); no slide (the last check shows the done view). Before list order: the bundles' missions (bundle order, filtered by the mission's days), then Bring (own, then the linked events'), each picture once. The circles, done marks, slide and medal work as below, per event and list.
- **Header** (48–128): `RoundButton` 80 with `MarkerGlyph.chevronLeft` 40 → home; "Good morning!" title 48 ("Good morning! {Weekday}" on a weekend, built PR 38); right: "Leave in" (body, `softText`) + "{n} min" (title 48), counting to the family outing's leave time (start − "leave before"); the live look adds the status (below).
- **Way strip** (x 64–1312, y 176–516; boards A2, A2t, A2t-w, A3; the first design, back by user request 2026-11-08): a straight crayon road with our stop and home in the middle and the destination on the right. Reference: `handover/crayon-ui-ref/way-strip.js` → `svg/way-bus.svg` (with stops), `svg/way-car.svg` (no stops). Coordinates are in the strip's own frame (0–1248 × 0–340). Everything is one `CrayonKit` `WayStrip` view except the home, destination and mover pictures (`KitIcon`s). No new kit slot.
  - **Layers, back to front**: ground → trees → stems → road → stops → pictures → labels → movers and bubbles → legend or card.
  - **Ground**: crayon rounded rectangle (4, 4, 1240 × 332, radius 36), fill #D6ECC3 (wash 0.22, hachure −35°, gap 12), marker edge 4 ink.
  - **Trees**: four lollipop trees, crown (crayon #3FAE5A, hachure −40°, gap 4, marker 4 ink) on a trunk (marker 5 ink, from the crown centre + r − 4 down 22): (745, 150, r 26), (1010, 120, r 24), (300, 300, r 20), (980, 300, r 22).
  - **Road**: straight, y 240 from x 28 to 1220. Two strokes, round caps, one pass each: ink #1E1B22 28 wide (roughness 1, bowing 0.6), then green #3FAE5A 17 wide on top (roughness 1.3).
  - **Our stop / home** at x 860, **destination** at x 1150. Each stands on a dotted stem that starts at the top edge of its stop marker and runs 32 up (marker 5 ink dashes 5 long every 10); the picture's drawn bottom (opaque bounds, not its box) sits on the stem top. Home picture 150 (`home`; the canvas shows the private drawing), destination picture 120: `wolfie` for school, the flag school for weekend school, `actChurch`, `actSwim`, …
  - **Stops**: home stop = white r 28, marker 6, ink dot r 11. Destination stop = white r 15, marker 4.5. By bus, three stops before ours at x 170, 380, 620 (white r 15, marker 4.5). By car, taxi or on foot: no stops.
  - **Labels** (caption 24 bold, `ink`, centred on the stop, top at y 274): "Our stop" by bus, "Home" otherwise; the place name under the destination. A label that would cross the strip's right edge (x 1232) is right-aligned to it ("Weekend school").
  - **Timetable look, mover** (no live times):
    - By bus: one bus (120, no number) on the road before our stop at x = 860 − min(minutes to "leave", 30) × 800 / 30 (30 min or more sits at x 60); it reaches our stop at "leave". Box bottom at y 260.
    - By car, taxi or on foot (car or taxi 104, `shoe` 96): waits right of home at x 990 until "leave", then moves linearly to x 1070 at the start time. Box bottom at y 260.
    - It rocks as on A2 (Reduce Motion: still).
  - **Timetable look, card**: `CrayonCard` with the outing owner's `KidFace` 40 (gap 16), "{Place} at {h:mm am}" (head 36) over the way line (caption): "by bus · timetable", "by shuttle · timetable", "by car", "by taxi", "on foot". At (236, 38) by bus, (56, 30) otherwise; never over a picture or the mover.
  - **Arrived look** (2026-11-09, user's iPad review): once today's family outing has started and no other outing is left, the strip keeps that outing's road and pictures, with the mover parked at the destination (bus at the school, car or taxi at its end). The header countdown is empty. It stays until midnight or until the next outing of the day becomes the one shown.
  - **Empty look** (only on a day with no outing at all): ground and trees only, no road; home picture 150 in the middle (x 624) on its own short stem; `CrayonCard` "Home all day" at (120, 38), no face.
  - **Whose outing** (changed 2026-11-08, user: the road should not vanish when Kid B is chosen): the strip and the header countdown show **the family's next outing**: the earliest slot or item today, of any kid, that has a trip and has not started. It stays the same whichever kid is chosen (a younger kid goes along to the stop, so the morning has one road). "leave at {h:mm am}" next to the chosen kid's name shows only when the chosen kid has their own outing left today; otherwise nothing is there. When the last outing of the day has started, the strip shows that outing's **arrived look** and the header countdown is empty. Only a day with no outing at all uses the **empty look** (see "Way strip"); the strip region keeps its place and size either way (Fixed regions). The kids and missions stay at 536–968.
- **Kids and missions** (536–968): the A2 family layout. Kid list on the left (`CrayonRing` 76 + face, `KidBand` on the chosen kid), the chosen kid's name + "leave at {h:mm am}" and one row of 112 mission circles on the right (6 a kid; fold / "+n" rule of A2m beyond that).
- **Every kid slides** (user, 2026-11-09; the "All done!" pill is retired): the bottom control is always `SlideToGo` 864 × 96 on the missions column. A kid with an outing: "Ready? Slide to go", knob = the way picture. Always on; missions help but never lock it. Done look and undo (see "After the slide"): green, knob at the end, "Ready!", drag back past the middle to undo. A list has a slide only when its event is an outing with a trip (a back-home list has none; the last check shows the done view). The no-outing slide ("All done? Slide!", crown) is retired with issue 024: a kid with no outing has no list.
- **Presentation** (user, PR #29, 2026-11-09): A2 is pushed over home (navigation push), not a full-screen cover. The way out is "←" in the header only: no system back bar and no edge swipe. It is a kid screen, so the grown-up rules (idle relock, app-switcher cover) do not apply, and it stays open when the app goes to the background.
- **Folded and "+n" circles** (board A2m): the folded circle is the kid's 112 crayon circle with the done tick, caption "{n} done". The "+n" circle is **also the kid's crayon circle** (not paper), "+{n}" title 48 bold, caption "{n} more"; tapping it turns the page. On the last page that place holds the back circle: the kid's crayon circle with `MarkerGlyph.chevronLeft`, caption "Back"; tapping it returns to the previous page (with at most 8 missions that is page 1).
- **Tapping a mission** toggles it (undo allowed); the check draws itself in 0.35 s (Reduce Motion: appears). The tap also plays the mission picture's rig once, as on the clock (see "Picture rigs": ≤ 1.2 s, taps during the play still toggle but do not restart it; Reduce Motion: no play). New rigs for the seed mission pictures (user, 2026-11-09): `shirt` swings on its collar (rock 8°, origin 120, 40), `backpack` bounces (bob 10, twice), `shoe` taps its toe (rock 10° about the heel, 40, 200), `babyBottle` tips to drink (rock 12°, origin 120, 220); other pictures use the default hop.
- **Live look**: on a bus morning with live times the same region shows the live look (below); the timetable look is its fallback.


### A2 redlines (board values at 1376 × 1032, measured from boards A2, A2t, A2t-w, A3, v135) [board]
Every part sits on these lines; on other iPads apply "Sizing formulas" (y = safe.top + (y − 24) s; the anchors named here).
- **Shared vertical lines**: **x 64** = ← button left = strip left = kid list left. **x 448** = missions column left = name line left = first circle left = slide left. **x 1312** = header right = strip right = last circle right = slide and pill right. **x 172** = text left inside the kid rows.
- **Anchors**: the kid list is left-anchored; the missions column **stretches** from 448 s to W − 64 s (named exception, like the home panel); the circle pitch, the slide width and the pill's right edge follow the column.
- **Header** (48–128): ← `RoundButton` (64, 48, 80 × 80). Title left 168 (button + 24), **baseline 107**. Right group, right edge 1312, all on **baseline 107**: "Leave in" (body) · gap 12 · "{n} min" (title 48, "min" 24) · gap 16 · status (head 36 with a 28 dot, gap 8; live look only). Without status the minutes end at 1312.
- **Strip**: (64, 176, 1248 × 340), see "Way strip".
- **Kid list** (left-anchored): rows (64, 536 + 108 i, 340 × 100), gap 8. The chosen row's `KidBand` is (64, row y, 354 × 100): the extra 14 is the notch, its tip at x 418, centred on the row (y + 50), pointing at the missions column. Ring 76 at (80, y + 12) (16 in from the row edge); face 66 at the ring's centre (118, y + 50). The face here is the bare kid picture, **no colour ring of its own** (user review PR #24, 2026-11-09: two rings read as confusing): at 0 missions only the beige track shows, and the kid's colour arrives with the progress arc. Name (body 30 bold) left 172, baseline y + 48 (584 for row 1); caption (24) left 172, baseline y + 78.
- **Missions column** (448–1312, top 548): name line 48 tall: kid name (head 36) left 448, **baseline 584** (the same line as row 1's name); "leave at {h:mm am}" / "home today" (caption 24) right after the name with gap 12, same baseline.
- **Circles**: six tracks of 112 across the column, **first circle left 448, last circle right 1312, pitch = (column width − 112) / 5** (150.4 at 13"). Fewer than six keep the same pitch and start at 448 (Kid B's three at 448, 598, 749). Circle top 612 (64 below the name line top), so the row is 612–724. Caption: top 732 (circle + 8), baseline 757, centred on the circle in a label one pitch wide, up to two lines.
- **Bottom control** (bottom 968): slide (448, 872, column width × 96). Pill (right edge 1312, 872, 400 s × 96).
- A layout test checks these shared edges (64 / 448 / 1312 and baselines 107 / 584 / 757) on the four sizing-test iPads.

### Morning data: missions, trips, done state (2026-11-08) [proposed]
- **Bundles and missions**: `Bundle { id, kid, name, missions }`, `Mission { id, name, picture: KitSlot, order, days }`; at most 8 missions per bundle; kept in the local store with the schedule.
  - The circle caption is the name itself: caption 24, centred under the circle in a label as wide as the circle's column (pitch 136), **up to two lines**, broken between words; "…" only if it still does not fit after two lines. The first mission not done is bold. C5 limits a name to 14 characters, which fits two lines at 24 on every iPad. Never shrink below 24.
  - Seed bundle "Morning routine", Kid A: Wake up (`sun`) · Brush teeth (`toothbrush`) · Get dressed (`shirt`) · Breakfast (`actBreakfast`) · Pack bag (`backpack`) · Shoes on (`shoe`).
  - Seed bundle "Morning routine", Kid B: Wake up (`sun`) · Milk (`babyBottle`) · Shoes (`shoe`).
- **Trip** (what makes something an outing): an optional `Trip { way, leaveBefore }` on a template slot, an every-week item or a just-once item. **An outing is anything with a trip**; the picture or the name does not decide it.
  - `way`: walk, bus, car, taxi, and shuttle (shuttle stays hidden until N1b). Mover picture: walk `shoe`, bus `busDouble`, car `car`, taxi `taxi`, shuttle `busShuttle`.
  - `leaveBefore`: minutes, 0–90 in steps of 5. leave = start − leaveBefore. The clock still draws the slot or item from its start; the start is the time at the place.
  - Seed: Kid A School slot (Mon–Fri) bus, 5 → "leave at 7:25 am". Kid A Weekend school (Sat) car, 25 → "leave at 8:35 am". Kid A Swimming car, 10. Art club, Birthday and all of Kid B: no trip.
  - Editing trips: G6 "Going" → C2 for the bus, and the "Going" row on C3 / C4 / G2 (below); an item without a trip shows no strip.
- **Done state**: see "Events: one shape" (per kid, per date, per event, per list); a new date starts at midnight; keep 14 days.
- **Entry**: tap an event's row (or the next card) on home → A2 on that kid and that event's list. Grown-ups reach C5 (bundles) from G6 Settings → Routines.

### A2 live look: the bus with live times (new 2026-11-08) [board A2; A3 for the done state; C2 for settings]
The same screen with live bus arrivals: same fixed regions, same kids-and-missions block; only the strip region, the header right and the bottom control change. Shuttle (A2s, local issue 027), crowding (026), the plan B buses (A2b) and the plan B screen (025) come later.
- **When**: the family's next outing (see "Whose outing" above) goes by bus, and live times for its stop are fresh (last good answer under 2 min old). Otherwise: the timetable look, whose card line reads "by bus · no live times"; the header then counts to "leave" from the trip's "leave before" with no status.
- **Header right**: "Leave in" (body, `softText`) + "{n} min" (title 48, unit 24) + status (head 36 with a 28 dot, gap 16):
  - "On time" (`onTimeText` #17744D, green dot) while the chosen bus still reaches the place by its start.
  - "Leave now!" (`hurry`) once "Leave in" reaches 0, until the kid slides or the bus is gone.
  - When the chosen bus can no longer be caught, the next one becomes the chosen bus and "Leave in" counts to it (no "late" word, no red face). No bus reaches the place by the latest time: status "Ask a grown-up" (`softText`), no dot.
  - "Leave in" = the chosen bus's minutes to our stop − walk minutes (C2). "leave at {h:mm am}" next to the kid's name = now + "Leave in", rounded down to the minute.
- **Strip region** (176–516), live look: the same way strip (straight road, our stop and home at x 860, stops at 170, 380, 620, destination at 1150; see "Way strip" above).
  - **Buses**: the kid's buses are all equal (**Several buses**, C2). The strip shows every arrival of every one of them at our stop that LTA gives (up to three per number) and that is under 30 min away or already within reach, so the grown-up sees every bus and how far it is. x = 860 − min(minutes, 30) × 800 / 30 (30 min or more sits at x 60); box bottom at y 260. Picture from the LTA bus type: double deck `busDouble`, single `busSingle`, bendy or mini `busMini`; 120 pt; no passengers (crowding is N1a). Wheels turn and the bus rocks as on A2 (Reduce Motion: still). Between refreshes a bus glides linearly to its new x over 1 s (Reduce Motion: jumps).
  - **Chosen bus** = among the catchable arrivals (minutes ≥ walk minutes), the one that reaches the place first: arrival at our stop + its ride minutes (a bus that changes: + change minutes + second ride, as set; nothing is worked out at the change stop). On a tie, the one that comes to our stop first. "Leave in", the status and the medal follow the chosen bus only; the other buses are information for the grown-up. The chosen bus is the only one at full strength, with the big bubble (`bubble` art, 220 × 132) above it: number plate (white, 76 × 40, 30 bold) + "{n} min" (head 36, unit 24); second line `KidFace` 32 + "my bus" (caption bold).
  - **Every other bus** is drawn at 50 % with a **tag**: cream plate (52 × 28, 24 bold; a bus that changes reads "34 → 33") + "{n} min" (caption bold), on paper, 44 tall: 8 + plate (52, wider for a longer number) + 8 + minutes + 8, about 130–160 wide ("22 min" ≈ 160). An arrival too soon to catch shows its real minutes ("4 min"), like any other. **Tag rows**: tags are placed in arrival order, each centred on its bus, in the first free row of two: above the bus (ending 8 above the bus top), then under it (starting 8 below the bus box). A row is taken when the tag would overlap an earlier tag or the my-bus bubble. When both rows are taken, that bus has no tag; the faded bus still shows. Tags stay inside the strip (x 8 … 1240 − width, y within 176–516). Tags never merge.
  - **Legend** at (946, 16): the white plate with the **chosen bus's** number (it changes when the chosen bus changes; an empty plate read as broken on the iPad, PR 35) + "my bus" (caption bold). Under it, one faded cream plate per other bus number of the kid, in pill order (up to 3, then "+{n}"). No `CrayonCard` on the live look.
  - A bus that has reached our stop leaves the map on the next refresh.
- **Refresh**: every 30 s while the screen is open, and on open; nothing in the background. A failed call keeps the last answer until it is 2 min old, then the timetable fallback shows (no error text for kids; C2 shows the state for grown-ups).
- **Bottom control** (536–968 region, bottom 968, right-aligned 864 wide): for a kid with an outing today, `SlideToGo` 864 × 96, label "Ready? Slide to go", knob = the way picture (bus). Always awake; missions help but never lock it. On the timetable fallback the slide stays.
- **After the slide** (boards A3r and A3; restored 2026-11-09 from the earlier A3, user): the kid stays chosen and the missions area becomes their **done view** (board A3r): the medal picture 200 at the column's left line (448) on the circle row, then, 40 to its right, "Gold!" / "Silver!" / "Bronze!" (display 96) over "Ready in good time!" (body 30); a kid with no medal gets the crown picture (kit `crown`, with its rig; 2026-11-09, user) and "Ready!". The medal drops in and swings, crayon confetti (0g2; Reduce Motion: fades in). The medal and confetti draw in one layer over the whole screen, never inside the missions column, so no container clips them; confetti may cross the kid column and the strip. The slide stays in its done look: green (`slider` done art), knob at the right end with a check, "Ready!" (head 36) to its left. The kid's row turns "Ready! Gold" / "Ready! Silver" / "Ready! Bronze" / "Ready!" (caption bold, `onTimeText`) and the medal sits on the progress ring (medal 36 on the 76 ring, right edge 8 outside it and bottom edge 6 below it, i.e. 0.47 of the ring with offsets 0.1 / 0.08). The done view stays: nothing switches kids by itself. The other kid is chosen only when someone taps their row (board A3); tapping the ready kid's row shows the done view again. The header title becomes "Ready, {name}!" and keeps counting "Leave in" for the family's outing. Done view geometry (board A3r, layout v4 ids `missions.doneMedal`, `missions.doneTitle`, `missions.doneSubtitle`, `bottom.slide`, `bottom.knob`, `bottom.knobCheck`, `bottom.doneLabel`): medal 200 × 200 at (448, 612), the circle-row top; title left 688 (448 + 200 + 40), baseline 728; subtitle left 688, baseline 776. A kid with no outing (Kid B) gets the same view with the crown picture (kit `crown`, with its rig; 2026-11-09, user) in the medal's place, title "Ready!" and subtitle "All done for the morning!". Confetti: 24 crayon pieces in the kit colours burst from the medal centre (548, 712) over about 360 × 240, clipped to the missions column, 1.5 s with the medal drop. A kid with no time rule (no outing, or slid after L2) gets the crown on the done knob instead of the check. **Undo by dragging back** (user, 2026-11-09): drag the knob from the right end back toward the start; past the middle it lets go and slides home, the done view turns back into the missions, the medal is dropped. Released before the middle, it springs back to "Ready!". No tap-to-undo and no dialog on the slide.
- **Medal from the time only** (missions never count):
  - arrive-by = the outing's start (seed school 7:30 am); latest = start + late grace (C2, default 15 min).
  - L1 (ideal leave) = the leave time of the last arrival of any of the kid's buses (live, at the moment of the slide) whose arrival at the place (as for the chosen bus) ≤ arrive-by. L2 = the same with latest.
  - Gold: slid at or before L1 − 5 min. Silver: at or before L1. Bronze: at or before L2. After L2: "Ready!" with no medal, never a sad face.
  - Timetable fallback: L1 = start − leave before; L2 = L1 + late grace.
- **Done state** gains `readyAt` and `medal: gold | silver | bronze | none` (per kid per date, as in "Morning data").
- **Home (A1)** on a live bus morning: the outing's time cell counts to the chosen bus's leave time; the timetable look counts to start − "leave before". The status ("On time", "Leave now!") shows on A2 only.

### Bus settings (C2 "Our buses") [board C2, redrawn 2026-11-09 to the built screen]
- One route per kid with a bus outing. No route heading and no "For {kid}" line (built, PR 38). The Plan B card and "+ Add a route" are hidden (plan B comes later). The Buses row label reads "Buses".
- Layout: the S3 form without the "Going" row. Header "←" 80 → G6, "Our buses" (title 48), "Grown-ups only" (caption) at the right. Rows (on the shared lines): **Stop**, **Buses**, **Walk**, **Ride** (one per picked bus), **Late up to**, then the link "+ A bus that changes…" → C2c. Rows grow with their content.
- Rows (copy from the iPad review, 2026-11-09): **Stop** (search by name or code; user review PR #24, 2026-11-09: families do not know the 5-digit code): a stretching field from 192 to 808 (80 tall), placeholder "Stop name or code". Caption "Type the stop name, or the 5-digit code on its pole". With 2 or more letters, up to 8 matching stops (by stop name or road) list under the field: the caption reads "Tap your stop" (y field bottom + 8) and the list card (400 wide, `CrayonCard` white) starts 40 below the field, over the rows below it. **Result list card** (shared by the stop and school searches; fixed 2026-11-09 after the iPad check: rows overlapped, names were cut, rows below showed through): as wide as the control column (192–808), a nested card, opaque white `CrayonCard`, padding 12 top and bottom; rows **72** tall: the name (body bold, `link`, one line, "…" only past 610) over the caption (one line), gap 2, divided by a 2 pt paper line. While the list is open, everything outside the field, its caption and the card is veiled with paper at 72 % (no tap goes through; tapping the veil closes the list). The card shows as many rows as fit above the form card's bottom (968 − 16): S3 6, C2 8, S2 6; more rows scroll inside the card. No match: "No stop with that name" (caption `hurry`). Tapping a row closes the list, fills the field with the stop name, shows the check picture 32 + "{road} · {code}" as the caption, and fills the bus pills. Five digits still work as before (the code match fills the same way). Board S3 shows the list open; board C2 shows a stop picked. **Buses**: pills (180 × 72) of the numbers that call at that stop; pick any number, all equal (**Several buses**). Before a stop is picked the row reads "Pick the stop first" (caption). **Walk**: −/+ minutes, "to the stop" (default 10). **Ride**: one row per picked bus, −/+ minutes, "on {bus}" (default 10). **Late up to**: 0–30, step 5 (default 15), "still Bronze". Labels stay on one line in the label column.
- Side column: "{Kid} to school" (head) only (explanations removed 2026-11-14, keep screens plain). Row captions: Walk "to the stop", Ride "on {bus}", Late "still Bronze". Button "Done" → G6.
- **Several buses** (user, 2026-11-18; boards S3, C2, C2c, A2): a kid's route has any number of buses, all equal. There is no 1st or 2nd. On the morning the app takes whichever of them gets the kid there first (A2 "Chosen bus").
  - **Buses pills** (S3, C2): each pill toggles on (`tab-on`) or off (`tab-off`); no tags, no order. A long list wraps onto more lines (gap 12), and the row grows so the rows below move down (**Rows**); pills never overlap the next row.
  - **Ride**: one row per picked bus, in pill order ("on 12", "on 34"), each with its own minutes, because buses can take different ways. The label "Ride" shows on the first of these rows only. With no bus picked, one Ride row reads "stop to school" (default 10).
  - **A bus that changes** (board C2c, "A bus that changes"): one or more first buses from our stop to the change, then one second bus. It joins the kid's buses as one more equal pill on C2, reading "12 · 34 → 33" (the pill is as wide as its text + 80 and wraps like the others; tap it to open its C2c). A route can have any number of buses that change (12 · 34 → 33, 97 → 56). Rows: From (our stop, read-only); **First bus** (pills of the buses at our stop, pick one or more, like C2); **Then** (a bus number field, 160 × 80, placeholder "Bus", digits and a letter, checked against the LTA BusServices list, read once per app run; with no key or no network the typed number is accepted; a number not on the list shows "No bus with that number" (caption `hurry`) under the field); **Ride 1** (one row per first bus, in pill order, −/+ minutes, "on {first}"; the label shows on the first row only); **Change** (−/+ minutes, "to change buses", default 5: the walk and the wait together); **Ride 2** (−/+ minutes, "on {then}"). No change stop: only the first buses have live times; an arrival of any first bus counts, and its trip time is its Ride 1 + Change + Ride 2 as set. Side column: the bus as a head ("12 · 34 → 33") and, when it already exists, "Remove this bus" (88 tall, full width, `lateText` bold, as "Remove every week" on G2) → ConfirmCard "Remove {12 · 34 → 33}?" with "Remove" (`lateText`) / "Keep", then back to C2. Save → back to C2. "←" with changes → the shared ConfirmCard "Leave without saving?" (C3x rule); with none it just goes back.
  - The link "+ A bus that changes…" always shows, under the last Ride row on C2 and S3 (on S3 it opens C2c and comes back to S3).
  - **Same first bus**: a direct bus and a bus that changes (or two buses that change) may start with the same bus (34 and 34 → 33). One live arrival of 34 is then one trip, timed by the faster of the two, with one tag.
  - **Settings value** (G4, G6, G7): "Bus 12 · 34 · 56 · leave 7:05": the buses in pill order, a bus that changes named by its first buses (plain text has no "→"), each number once; the leave time uses the fastest trip.
  - S3 sets the same buses as C2, with the same "+ A bus that changes…" link.
- **Pick the stop on a map** (later, user 2026-11-09; local issue 033) [proposed]:
  - Entry: a map `RoundButton` 64 at the right end of the Stop field row (S3, C2, C2c "Change"), ending on the 808 line; the field stretches up to 20 before it.
  - The screen: a full-screen grown-up sheet "Find your stop" with "←" and a search field at the top ("Search a place or stop"). The map (MapKit, standard style, the crayon paper tint only on the frame) fills the rest; a side card 382 wide on the right shows the picked stop.
  - **At first** the map centres on the school of this kid (lat/lng from the school data) at about 1.5 km across, so no location permission is needed. A "Near me" button (RoundButton 64, bottom right of the map) asks for location only when tapped. The app never stores where the map was.
  - **Stops** are LTA BusStops markers: a small crayon bus-stop pin (new MarkerGlyph `busStop`, 40) for every stop inside the visible area; below about 16 zoom they cluster into a count bubble. Typing searches stop names, roads and codes first (the bundled stop list), then places (MKLocalSearch) to move the map.
  - **Tapping a stop** selects its pin (pick-blue ring) and fills the side card: stop name (head), "{road} · {code}" (caption), the bus numbers that call there (pills, from LTA BusRoutes), and "Use this stop" (`InkButton`).
  - **Back in the form**: "Use this stop" closes the sheet and fills the field exactly as picking a search row does (name in the field, check + "{road} · {code}" caption, bus pills filled). Only the stop code is stored.
- **Get-off stop and worked-out times** (later, same item N11; user 2026-11-09) [proposed]:
  - **Route form** (S3, C2, and the event's bus route): after the Buses row comes **Get off at**: the same search field with its map button. Under it, up to 3 suggestion pills: the stops of the picked buses that come after the boarding stop, nearest to the school (or the event's place) first, each "{name} · {n} m walk". Picking one fills the field like any stop.
  - **Map picker, get-off mode**: the same sheet titled "Where do you get off?", centred on the school. Only the stops of the picked bus after the boarding stop are shown as pins; the bus line between them is drawn as a dashed crayon line; other stops are hidden.
  - **Times are worked out, then editable**: the Walk, Ride and new "Walk at the end" rows each show the computed minutes with a small source caption: "from Apple Maps" (walks, car, taxi: MapKit ETA; car and taxi with the departure time for traffic), "from the bus route" (ride: LTA BusRoutes distance between the two stops along the service, at an average bus speed, rounded up to the minute). The −/+ steppers still work: a changed value reads "set by you" and gets a "↺ use estimate" link. The ride stays an estimate; live arrivals still come from BusArrival at the boarding stop.
  - **Walk from home**: uses the family Home set in S3 (or G6 → Getting there → Home). **Home stays on this iPad only**: a local store entry that is not synced to other iPads, never in seeds, previews, snapshots, logs or the layout JSON; tests use a made-up coordinate. Without a Home the walk and car rows stay manual.
  - **No bus links the two stops** (the picked bus does not call at the get-off stop after the boarding stop, in either direction): the Get off row shows "Bus {n} doesn't stop there after {boarding stop}." (caption `hurry`) and, from BusRoutes, the buses that do link them as pills to switch to; if none, a link "Change buses on the way…" (→ C2c). Save stays on; the Ride row falls back to the plain stepper with no source caption.
  - Medals and "Leave in" use the same numbers: leave = bus at the stop − walk; arrive = bus + ride + walk at the end ≤ arrive-by.
  - Data check before building: confirm the BusRoutes field names (ServiceNo, Direction, StopSequence, BusStopCode, Distance in km from the route start) in the official DataMall guide, and test MKDirections transit ETA in Singapore (it may return no result even where the Maps app has transit), so the ride never depends on it.
- **School data delivery and refresh** (user, 2026-11-09; later, local issue 036, with CloudKit) [sketch SK5]:
  - **Bundled**: every public list ships in the app (MOE schools, calendar, hours, the ECDA preschool list; files that cannot sit in the public repo come in through `make private`), so S2 search works offline from the first run.
  - **Fetched**: the newest version of every list (public and private, including the international list) is published to the CloudKit public database from the private data repo, independent of app releases. The app reads a small **manifest** first (per file: dataVersion, schemaVersion, sha256, size) and downloads only files that are newer **and** whose schemaVersion it can read; otherwise it keeps what it has. Publishing can keep an older schema alongside a new one so older apps still get updates.
  - **Refresh row** ("School lists"): `RoundButton` 56 with a refresh glyph + title (body bold) over a status caption. On S2 at the bottom of the side column above Next, and in C9 "This iPad". States: Idle "Updated {d Mon yyyy}"; Checking "Checking for new lists…" (arrow turns; Reduce Motion: still); Getting "Getting new lists · {n} of {m}"; Done (check picture, `onTimeText`) "Up to date · {date}", back to Idle after 3 s; Offline (`hurry`) "No internet. Using {date} lists."; Failed (`hurry`) "Couldn't update. Tap to retry." A list this app version can't read is skipped quietly ("Up to date for this app version"). The row never blocks Next. Tap = check now; the app also checks at most once a day on its own.
  - **Remote data safety rules** (no crash from data): use a file only after its checksum matches; decode with errors caught (never `try!`), per record (skip bad records, keep the rest), with tolerant enums (unknown → other); no force-unwrap or force-index on fetched data; range-check times and dates; refuse files over the manifest's size cap; swap the whole snapshot at once after it is fully decoded; a stored pick (school id) that is missing from a new list keeps its copied values. The publish job runs `validate.py` and the app's own Swift decoder on the files before upload; unit tests feed truncated, unknown-value and empty files and expect the old data kept.
- **Live bus times** (user, 2026-11-08): the LTA key belongs to the app, not to each family. It is built in from a git-ignored local config file (the repo is public); a build without it (CI, clones) has no live times and every bus morning shows the timetable look. There is no key field and no "Live bus times" card in C2 ("Change key" removed, user decision, PR #22, 2026-11-09): the key is built in only. When live times are off, the morning shows the timetable look.
- Privacy: stop codes, bus numbers and the key never go into the repo, the seed or tests (tests use made-up values such as stop "00000", bus "1").
- Entry: first-run setup step S3 "Getting to school" (below) sets it up; for later changes, G6 Settings → Getting there → Going → C2. The stop, buses, walk and ride are each family's own data; the local config holds only the LTA key.

### Events: one shape for every item (user, 2026-11-09) [direction approved; sketches SK1–SK4 on "Sketches (review)"; details proposed]
School is no longer special in the model. Every item that can sit on a kid's clock (template slot, every-week item, just-once item) has the same optional parts. School only differs in where it comes from (S2 and the school data), MOE terms and holidays.
- **From**: "Home" (default) or "After {event}" (linked). A linked event starts when the event before it ends, at the same place: no trip, no stop at home. Its days can only be days on which that event happens. **When the event before it does not happen** (school holiday, "skip just once", another day), the linked event is skipped too (user).
- **Trip** (only with From = Home): `way` + `leaveBefore` as now, plus **`homeAfter`** minutes (the way back; 0–90, step 5). A chain of linked events uses the last one's `homeAfter`. By bus the trip has its **own route** (stop and its buses, see C2 **Several buses**); the kid-level "Our buses" route becomes the School event's route (migration: move it as is). G6 "Going" stays as a shortcut to the School event's route; the C3/C4/G2 Going row by Bus opens that event's route instead of "Uses Our buses".
- **Lists** (user, 2026-11-22; design note 2026-11-22-event-lists-design.md): an **outing** (an item with a trip, or an item linked into a chain that starts with one) can carry a **before list** and an **after list**, both empty by default; items that are not outings carry none, so a day with no outing has no missions.
  - **Before list** = picked **bundles** (reusable mission sets, C5) + **Bring** (things to take, kit pictures, up to 4). Its missions follow each mission's days. The chain's first before list also shows the Bring of every event linked after it (packed in the morning), each picture once; a linked event's own list holds only its other items.
  - **After list** = bundles + missions to do back home (unpack, hang the swimsuit). Only on the **last** event of a chain. Its missions are shared by the event's kids (like Bring), with done marks per kid; a kid's after list = their own bundles + the shared missions.
  - Lists are **per kid**: on an event for two kids each kid has their own before list (their bundles + the shared Bring).
  - Seed: School's before list = the kid's "Morning routine" bundle (no Bring; "Pack bag" is a mission).
- **Way home** (on the last event of a chain): `pickup` · `bus` · `walk` · `none` (default none), with its minutes (`homeAfter`, 0–90 in steps of 5; a linked event with no trip keeps them on its way home). **Pickup** means a grown-up leaves at end − `homeAfter` to fetch the kid; it shows on home as a grown-up row. When the last event is skipped on a day, the event before it ends the chain that day with its own way home.
- **Medal**: an on/off switch per event (user). On by default for School, off for others. An event with the medal on needs a trip and uses its own arrive-by (= start) and latest (= start + its late grace; School keeps its S2 values). Several medals a day are fine; each is kept for the diary (M5).
- **No mission windows**: lists are reached from their event's row at any time (home, "Next things"); time only decides which row is highlighted.
- **Done state** is per kid, per date, per event, per list: `{ kid, date, eventId, list: before | after, doneMissionIds }`. A template slot has no id: it is named by kind + title, plus its start when the same kind + title happens twice that day (so a small time change that day keeps the ticks; a This-day edit that adds a second slot with the same kind + title changes the key of both slots (each gains its start), so ticks made before that edit no longer match and both lists start unticked). The slide and medal stay per outing: `{ kid, date, outingId, ready, medal }`; an after list has no slide. A list is **unfinished** while any item is unticked; when its row's time passes it lapses with the row (no carry-over, no reminder).
  - **Migration** (records are kept 14 days): a window's done ids → that window's outing's before list (the morning window → the day's first outing); records with no outing are dropped. Each kid's morning missions become their "Morning routine" bundle, picked on School's before list and on the first outing of the kid's Sat and Sun templates (e.g. Weekend school); every-week and just-once items get none. A kid with no outing keeps the bundle unused. A kid who later gets a school or preschool (Change school, or a kid added in G6f) gets the Morning routine on that School's before list; a school change keeps the old place's before and after lists and Bring.
- **Board A1b**: Saturday 1:15 pm, Birthday at 2:00 by car, leave 1:30: the next card "15 min · Birthday" (both kids' faces, sand hatch) opens the Birthday before list on A2.
- **Home**: every row whose event has a list for that kid shows "›" and opens it; only the nearest unfinished one is hatched (A1, "Next things").
- **C5** edits **bundles** (per kid: name, missions with days); events pick bundles in their Before / After rows.
- Build order: the model first (bundles, event lists, way home, done per event and list, migration), keeping today's screens working; then the event form rows (Before, Back), C5 as bundles, A2 per event list, and the home rows with pickup. **Later step** (user, 2026-11-23): the after list (form After row and card F6, the back-home home row, A2h); the model keeps an empty `after` from the start so it needs no second migration. A2h's top area is still open.

### Repeats, dates and changes (user, 2026-11-09) [proposed; sketches SK10–SK11 on "Sketches (review)"]
Research: reports/calendar-event-features.md (Apple, Google, Outlook, RFC 5545 / 9253, family apps). No mainstream calendar links one event's start to another's end, and none skips school holidays. Both are this app's own rules. **One scope rule for everything except a just-once event** (user, 2026-11-09): day-template slots (wake, meals, bed), School and every-week items all open their edit screen with two tabs, **"This day"** and **"Every time"** (the screen opens on Every time from every entry: the slice card's "Details ›", the List and Settings) (not "Every week": that is the type picked when adding, so the scope uses other words), and Save on Every time asks "Change from when?". For a template slot "Every time" means every day of its day type (Mon–Fri, Sat or Sun) and the split makes a new template version from that date; for School it means every school day. A just-once event has no tabs. Dragging a dot on the clock changes this day; the card opens on "This day" and switching to "Every time" applies the same change to the series. The parts below (Repeat, Runs, holidays, linked time) are on events; template slots only get the tabs.
- **Repeat**: every week on chosen days (DayChips, in a sub-page of the card), every 2–4 weeks, or every day (built 2026-11-10: weekly; every 2–4 weeks, every day, monthly and Notes are still to come). **Monthly** (user, 2026-11-14: in G8 now): Repeat gets a third tab "Every month"; under it two choices made from the first date, "{nth} {weekday}" ("1st Sat", default) or "Day {d}" ("Day 15"; a month without that day skips it). **Board C3m** (2026-11-14): Repeat is three `CrayonTabs` **"Once" · "Weekly" · "Monthly"**, 180 each, gap 12 (user, 2026-11-14: the long labels ran past the card), on every add / edit form (C3, C3g, C4, C3m, G2). With Every month: the C4 date strip (‹ 5 dates ›) picks the first date, then two tabs 180 "{nth} {weekday}" · "Day {d}" at 824, then Skip school holidays at 912. The side preview shows that date with the new item highlighted. **Editing a monthly item** (G2, board G2m, 2026-11-14): side heading "Every 2nd Sat" (or "Every 14th"), side button "Remove every month"; in the form the Days row holds the two rule tabs (2 × 299) instead of day chips, then Runs, Skip school holidays and the lower rows as weekly; no date strip (Runs' start holds the date). Runs, Skip school holidays and the one scope rule work as for every week; the List caption reads "{1st Sat} · {time}" or "Day {d} · {time}". Yearly, multi-day all-day events and an extra one-off session (a make-up class) come next in the same plan (local issue 054).
- **Runs** (sub-page, SK10 ②): **Starts** {date} (default: the next day it happens) and **Ends**: "End of this term" (from the term data: MOE, or the school's own `termDates`; the caption names the date), "On a date" (inclusive), "After … times", or "No end". Stored as `startDate` + `end {kind: term | date | count | none, value}`. A `term` end is resolved when the days are worked out, so a term-data update moves it.
- **Skip school holidays** (switch, in Runs): on by default for School and for events linked to School, off for others. Applied when the days are worked out, from the bundled calendar (vacation, school holiday, public holiday, day off in lieu), never stored as skipped dates, so a data update leaves nothing stale. An event linked to School always follows School's days, so for it the switch is replaced by "No school days".
- **Linked time** (Time row): "School end + {n} min" (0–60, step 5) with the length kept; the caption shows that day's worked-out time ("1:45 – 2:45 pm today"). Worked out per day: a half day or a shorter school day moves the class and the bus home with it. Chains as in "Events: one shape": the bus home follows the last event of the chain on that day (the class when there is one, else School).
- **Off days** (the row for days with no school; row and sub-page, only on linked events, SK10 ③; user, 2026-11-09): "Skip" (default; today's rule) or "At a set time" with its own time and **Going** row: on those days the event starts from Home and needs a trip.
- **Edit scope** (user, 2026-11-09: two tabs, no third choice; sketches SK6–SK10 redrawn from the built boards, see "Keep it as plain as the built screens"): "This day" changes that day only (the label is "This day", not "Today", so it reads right on Tomorrow or any other day). It is stored as an exception keyed by the original date (`EventException { eventId, originalDate, cancelled?, start?, end?, bring? }`); only the fields changed override the series. "Every time" asks one thing on Save: **"Change from when?"**, a small card with tabs "Today", the next day (the next day of the changed series, named as itself: "Tomorrow" when it is tomorrow, else its short date ("Wed 18 Nov"), never "Next {weekday}", which reads as next week) and "Date", one caption when changed days no longer fit, and Save / Cancel (SK10). The series is split there: the old part ends the day before and the new part starts on that date. Days before it never change.
- **Keep it as plain as the built screens** (user, 2026-11-09: the sketches had grown wordy; the built C4, G2 and G1 are the measure):
  - The type (Just once / Every week) is picked once, when adding (C3/C4 Repeat tabs). Every week there adds only **Runs**: two fields "{start date}" → "End of term" (or a date, or "No end"), under the Days chips. A just-once item has no Runs and no scope tabs. The type is not changed later: remove it and add it again.
  - Editing a repeating activity is **G2** with the scope tabs at the top of the side column. **Every time** (SK7): the Repeat row becomes **Days** (chips) and **Runs**, then "Skip school holidays"; side column: "Every {days}" (head) and "Remove every week". **This day** (SK8): Days, Runs and holidays are hidden; side column: "{Day d Mon} only" (head) and "Skip this day". "Save changes" as now.
  - Day-template slots (wake, meals, bed) edit in the **G1 slice card** with the same tabs under the title (SK6); the right column's day tabs become "Today" / "Tomorrow" in grown-up mode. "Changes start tomorrow." goes away (Save on Every time asks from when).
  - **School is an event, so it edits on the same G2 screen as an activity** (fixes a clash with "Events: one shape", 2026-11-09): Every time shows Days, Hours, Arrive, **Terms** (no Runs), then Going, Bring, Medal as one-line rows; This day shows the hours and "Skip this day" (side column, as G3: "{Day d Mon} only" head, then the link). School is skipped for a day from its G1 slice card ("Skip this day" on This day, **G1 · Slice card**), or on G4 This day; either way it marks School skipped that day only, and the school record stays. "Details ›" on the card opens G4.
  - **No explanatory sentences on these screens.** Values, pictures and short labels only; rules live in this spec. Sketch notes are drawn outside the screen, never as screen text.
  - Linked time, Off days and the event parts (From, Bring, Medal) stay as rows further down the G2 form (as C3g), each one line, no caption.
- **School keeps its terms** (user, 2026-11-09): School has no Runs. Its days come from the term data (MOE, or the school's own `termDates`), so its Every time screen shows **Days**, **Hours**, **Arrive** and a **Terms** row ("MOE 2026 · Term 4 ends 20 Nov ›", opening the term and holiday list) instead of Runs.
- **Where the kid goes changes: "from when?"** (user, 2026-11-09). One rule for a school transfer, preschool → school (Primary 1 starts), school or preschool → at home, and adding a place later:
  - Entry: Settings → the kid's School section → the "School" row (Goes to, then the S2 search). The G7 screen reuses S2's top rows: **Goes to** row at y 208 (tabs School · Preschool · At home 180 × 72, gap 12, on the control line, current kind picked), then the School search field where S2 has it (y 304); Preschool shows S2's typed name + drop-off / pick-up rows; At home shows no more rows. No new board (S2 is the board). After a pick (or picking At home), Save asks **"Starts on"**: tabs "Next term" (default; the first day of the next MOE term, e.g. Term 1 for Primary 1) and "Date". A small card like "Change from when?", with Save / Cancel.
  - The kid's School item is split there: the old place ends the day before, the new one starts that day. Past days never change (the diary keeps the old school).
  - From the new place: terms and holidays, hours, arrive-by and latest (the medals), the medal switch (on for a school, off for a preschool). The trip is new too: after Save, **S3 "Getting there" opens** for that kid; until a route is set the new place has no strip.
  - Kept: items linked "After School" follow the new School's end; every-week items and missions stay.
  - Until the date: the School section shows one extra row "From {d Mon}" → "{new place}" with "›". It opens the same "Starts on" card with the picked place, plus **"Pick another school"** (back to the search; the date stays) and **"Cancel the change"** (`lateText`; user, 2026-11-09: the plan can change or fall through). Cancel asks once ("Stay at {old place}?" Stay / Keep the change), then removes the split and the new trip; the old place simply carries on. Nothing else on screen.
  - After the date has passed there is nothing pending to cancel: going back (or to a third place) is just another change with its own "Starts on". Days already lived keep the place they had.
- **Exceptions when the series changes**: an exception is kept when its original date is still a day of the new series; otherwise it is removed, and the save card lists them first ("2 changed days no longer fit", one caption line each, "They will be removed." in `lateText`) with Save / Cancel.
- **Board G1g** (2026-11-14): a slice skipped this day stays on the clock at 30 % (crayon faded, picture 35 %), selected; the hub reads "{name} / Skipped / this day" (all three `softText`, "Skipped" title 48 bold; not `pickBlue`, which is kept for a drag in progress); the card shows the picture (faded), name, "{start} → {end}" (soft) and the link "Bring back". No scope tabs (a skip is always this day).
- **Skipped today** (replaces the "Changed today" list and Undo, user comment 2026-11-09): a skipped slice stays on the clock, faded; tapping it opens the card with **"Bring back"** where "Skip today" was. There is no change list; "Bring back" and the G1 Undo (until Save) take a skip back.
- **Notes** row: free text, grown-up screens only.
- **Not in this app**: attendees and invitations, attachments, busy/free, privacy flags, URL field, per-event time zone (the family zone is N4). Live-traffic leave times stay later (the fixed `leaveBefore` covers it); export to Apple Calendar is later and writes plain times (EventKit keeps one rule, no skipped or added dates, no links).
- Order of work: after "Events: one shape" (the anchor model is its `From`), before the grown-up mode boards (SK6–SK9) are redrawn as real boards.

### Event form rows for 6b (2026-11-10; boards G2b, G4, F1, F2, F2k, F6, F7, layout v77)
At the end of the C3 / C4 / G2 form (the card scrolls, as C3g), one line each, on the shared lines (70 apart), "›" ending on 808: **From**, **Before**, **After**, **Back**, **Medal** (G2b: Swimming after School, 449 / 519 / 589, Medal 659; G4 School: 635 / 705 / 775, Medal 845). (Off days and Runs come with 6c.)
- **From** → a centred `ConfirmCard` (like the C5 editor, tap outside = cancel) with `ChoiceCircles`: **Home** (`home` picture) first, then each of the kid's items that ends at or before this item's start on every one of its days (School first, then by end time), up to 5. Picking "After {item}" sets the start to that item's end, hides the Going / Leave rows (same place, no trip) and makes the start field read-only ("after {item}"). Picking Home shows Going / Leave as C3g. Row value: "Home" or "After {item}".
- **Before** (was Bring) → a centred `ConfirmCard` 640 × 580 (board F2): title "Before" (head); with more than one kid, the kid `CrayonTabs` (200 × 72, `KidFace` 40) sit right of the title on the same line (board F2k); caption "Bundles" (bold, `softText`) over the kid's bundles as chips (`CrayonTabs` look, 72 tall, multi-pick, picked = hatched and bold); caption "Bring" over the `IconPicker` row (4 + "More", as built). Every `ChoiceCircles` / `IconPicker` slot in a card is 104 wide with gap 8 (pitch 112), captions centred and wrapping. Row value: the bundle names and the Bring names, with the first Bring picture ("Swimsuit · Water bottle", "Morning routine · Library bag"); "Nothing" (soft) when empty. Shown on outings only.
- **After** (later step) → a `ConfirmCard` 640 × 530 (board F6): title "After"; "Bundles" chips as Before; caption "Missions" over the event's own missions (rows 72: `KitIcon` 48, name (body), "›" opens the C5 mission editor) and "Add a mission" (`plus` 56 + body `link`). No Bring. Only on the last event of a chain.
- **Back** (the way home) → a `ConfirmCard` 640 × 480 (board F7): title "Back"; `ChoiceCircles` Pickup (`pickup`), Bus (`busDouble`), Walk (`shoe`), None ("–" in `softText`); under them "Takes" (caption bold, `softText`) `−` 64 · "{n} min" (body bold, 160 wide) · `+` 64, 0–90 in steps of 5, hidden for None. Row value: "{Way} · {n} min" with the way's picture, or "None" (soft). Only on the last event of a chain.
- ~~Missions~~ row and its sub-page (board F5): dropped 2026-11-14 with the event missions; F5 and the F5a / F5b sketches are archived.
- **Medal** → a `CrayonSwitch` 96 × 52 on the row itself (x 232, centred on the row), no sub-page. Off and at 40 % (not tappable, the disabled look) when the item has no trip (From = After, or Going = None; G2b Swimming).
- **Home**: the event's rows carry its lists (A1, "Next things"); there is no per-window label.
- **C5 days per mission** (kept inside bundles): the mission editor's **Days** row: seven `DayChip` 56 (all on by default). A mission with fewer days shows them as the caption under its name ("Thu", "Mon · Wed").

- **Form cards, built rules** (main session, 2026-11-10; boards F1–F4): every card closes only on Done (keeps) or Cancel / a tap outside (puts the whole form back as it was when the card opened); picking a choice never closes it. Off days "At a set time" has a start → end (without an end the item keeps its length; moving the start moves the end) and Going offers Walk / Bus / Car, Walk picked first. Bring shows the kit's bring group in one row of 4 (Backpack, Lunch box, Water bottle, Shoes); a "More" pick takes the place of an unpicked slot so all picks always fit. Ends shows the date field or the − n times + stepper under its picked row, indented 56; "End of this term" has the short date as caption.
- The bring label for the kit `shoe` picture is **"Shoes"** (things to bring are named as said aloud).

### Trips on items: the "Going" row [board C3g]
- C3, C4 and G2 get two rows at the end of the form, under "Skip school holidays" (the form card scrolls to them; board C3g shows it scrolled down, with the top edge fading into the card):
  - **Going** (label as the other rows; part `ChoiceCircles`, also usable for any one-of picker with pictures): five 88 slot circles with a caption under each, at a 112 pitch (the pick ring sits `pickRing` 4 outside the drawn circle: 84 on the 13"; captions up to 104 wide that wrap, e.g. "After / School"; the same for every `ChoiceCircles`): None ("–" in `softText`), Walk (`shoe`), Bus (`busDouble`), Car (`car`), Taxi (`taxi`). The chosen one has the pick-blue ring and a bold caption, like "What". Default None.
  - **Leave** (shown when Going is Walk, Car or Taxi): `−` 72 · "{n} min" (body bold, 112 wide) · `+` 72 · "before · {h:mm am}" (body `softText`, the leave time from the item's start). 0–90 in steps of 5; default 10.
  - By Bus the Leave row reads "Uses Our buses ›" (body) and opens C2: the stop, buses and walk time come from there.
- The preview line under the day list adds "Leave {h:mm am} by {way}."
- Until it is built, trips come from the seed.

## S1–S4 · First-run setup (boards S1–S4 on "Building now", 2026-11-09; build step 6) [board]
- Shown once, on an iPad with no family yet, before any kid screen. Four steps, one screen each, on the grown-up frame and lines (layout `grown`, form card 40–840 from 148, labels 78, controls 192, side column 864–1336, action button 864 / 872, 472 × 96).
- Header: "←" `RoundButton` 80 goes back one step (S2–S4; S1 has none), title (title 48) at 168 (64 on S1), then on the right "Step {n} of 4" (caption) and four 28 dots, filled up to the current step.
- No grown-up lock during setup (there is no family yet). S4 turns it on.
- Going back keeps every value. Nothing is saved until "Start" on S4; if the app quits before that, setup starts again at S1.
- **What "Start" creates** (main session's build, accepted 2026-11-09):
  - Each kid gets starter day templates from the seed shapes. A kid with a school, Mon–Fri: Sleep → Breakfast (wake 6:30) → School (arrive-by … hours end, with the S3 trip) → Free time → Dinner 6:30 pm → Shower → Sleep 8 pm. Sat and Sun: the seed weekend. A kid without a school: Kid B's every-day template. The grown-up then fixes the times in G1.
  - Starter missions: a kid with a school gets Wake up · Brush teeth · Get dressed · Breakfast · Pack bag · Shoes on; a kid at home gets Wake up · Brush teeth · Shoes.
  - Templates apply from 1 January of the setup year, so today already uses them.
- **Where the kid goes in the day** (S2; user, 2026-11-09: kids go to preschool or childcare from about 2, so age decides nothing): each kid's tab starts with a three-way `CrayonTabs` row "School" · "Preschool" · "At home", nothing picked for kids under 7 and "School" picked from 7. "School" shows the school search form. "Preschool" shows the same form (row label "Centre": "Preschool" does not fit the 120 label column), searching **the preschool list** (`preschools-sg.json`, 2026-11-09: 1,784 active ECDA centres plus MOE-registered kindergartens and named upcoming ones; open data, bundled from the private data repo like the international list) together with international schools that have early years. Result rows: the centre name over its **address** (many centres share a brand, e.g. "My First Skool"), tagged "Preschool"; active centres first. After a pick: the field shows the name with the `playground` picture (until a `preschool` kit picture exists), the caption becomes check + "Preschool · {street address}" (the address without the postal code, one line, ellipsis when long; it confirms the branch, since many centres share a brand). Rows: Days (Mon–Fri on), **Drop-off** and **Pick-up** on one row at the Hours line (label "Drop-off"; time field, "pick-up" caption, time field, as the Arrive row: 180 × 80, gap 16; source caption on the Hours caption line), **prefilled as a suggestion** from the centre's declared hours ("from the ECDA listing") or the type default (child and infant care 07:00–19:00, "ECDA standard hours"; kindergarten blank); editing removes the caption. Closures, set from the centre type: child and infant care: a check "Off on Teachers' & Children's Day" (on; one line in the control column; from `preschool-calendar-rules.json`; public holidays are always days off, so they get no check), no MOE row; kindergarten (incl. MOE Kindergartens): "Use MOE school terms for holidays" on. Both, once the closure editor exists (issue 045; hidden until then): a link "Add your centre's Development Days" (6 for child care, 3 for kindergarten; each centre picks its own) with the caption "Add other closure days later in Settings." Never assume an early closing on holiday eves. It makes a "Preschool" block on that kid's clock with its own trip in S3 and no medals. "At home" hides the form and shows "{Name} is at home in the day." Kids at home skip S3.
- **Latest lives on the school record**, for every way of going: late grace = Latest − Arrive (0–30). The medal's L2 uses it whether the kid walks, rides or takes the bus; C2's "Late" row shows and edits the same value. The default 15 min applies only when no school was entered.
- **S3 trip time**: by bus, the school trip's "leave before" = walk + the fastest ride (a bus that changes: Ride 1 + Change + Ride 2), rounded up to 5 (the timetable look; the live look counts from the real bus). Walk, car, taxi: a "Leave {n} min before" stepper (default 10). S3 shows every kid with a trip as a tab (see "S3 · Getting there").
- **Data sources**: a grown-up screen with the data.gov.sg and OneMap attribution, opened from a "Data sources" link under the S2 school caption and from a caption link "Data sources" at the foot of G6 Settings, next to the action area.
- **Row labels** on S2 and S3 (and every grown-up form) are caption bold (24, the app ships Playpen medium and bold only) `softText` on one line in the label column (**Grown-up form layout**).
- **Debug only**: "Load sample family" (confirm copy in "Seed data in M2"); links familyplanner://s1 … s4 open a setup step (s2–s4 prefilled with the sample family, no unlock, nothing saved unless Start is tapped; over an existing family Start asks first: "Start over with this setup? The family on this iPad is replaced." with "Replace" (`lateText`) / "Cancel").
- Joining a family from another iPad (sync; design note 2026-11-28-multi-ipad-sync-design.md) comes later. The "Start a new family / Join" choice is not shown yet.

### S1 · Family [board S1]
- Title "Hello! Who's in the family?".
- One **kid card** per kid in the main slot (40–840): the shared part `KidCard`, also used by G6f "Add a child" (one card, board G6a). Padding 32, the card hugging its two rows (Name row frame 180–260, Colour / Face row drawn 278–342; card 232 tall on the 13"), cards 40 apart (148 and 408):
  - "Name": `CrayonField` 80 tall with the kid's `KidFace` 40 inside, from the control line to 40 before the second-column label (frame 192–556 on the 13"). Second column (**Layout model**): labels "Age" / "Face" on one label line (590), controls drawn on one line 662–802; its drawn width is 2 × face + 12 (140), so "Age" is a fixed field drawn 140 × 68 (frame 656–808 × 80) that never stretches.
  - "Colour": four swatches 56 drawn (frame 68 = 56 + 2 × 6, gap 12, first frame on the control line, first drawn edge 198), radios named by colour; picked = ring overlay. Two kids never share a colour: picking a taken one swaps the two kids' colours.
  - "Face": `kidGirl` and `kidBoy` 64 drawn on the second column (662–802, gap 12; the row's tallest part, swatches centred on it); picked = ring overlay. A face the kid draws is M6 (hidden).
  - Defaults: first kid blue, second orange; face not picked until tapped (the field shows the colour dot until then).
- Under the cards: "Add a child" (plus 72 + link body), 40 drawn below the last card (it moves with the cards, never pinned to the bottom; 13" frame 670), and the caption "One child? Every screen shows just one panel." with its text box starting on the row's 80 frame bottom (13": 750), part of that row. Up to 4 kids (3–4 kids use the A2f family layout). **Remove a kid** (board S1, 2026-11-09, replaces the "Remove" text link): a `RoundButton` 48 with `MarkerGlyph.close` (× , two strokes M14 14 L34 34 M34 14 L14 34, width 5, ink, drawn 24) sits on each card's top-right corner, centred on the card's drawn corner (card frame right − 6, card frame top + 6; 13": 810–858 × 130–178 and 390–438), overlapping the card edge and staying inside the 24 gap before the side column; touch area 64 around it, outside its frame. A corner badge never reaches into the next region. It shows on every card while there are 2 or more cards, and hides when only one is left. A card with nothing typed is removed at once; a card with a name or age asks first in a `ConfirmCard` hanging under the ×, right edges aligned: "Remove {name}?" with "Remove" (`lateText`) / "Keep".
- Side column: the kit `home` picture 280, "This iPad is for the whole family." (head), "Names, ages and colours show on every screen." (body). The family's own home drawing is never used here.
- "Next →" is off until every card has a name, an age and a face (user, 2026-11-09: a face is not optional). Until a face is picked the field shows the colour dot.

### S2 · School [boards S2 (picked), S2s (search open)]
- Header: one `CrayonTabs` tab per kid (200 × 72 with `KidFace` 40), as in G6. The tabs follow the title at gap 24 (no fixed x); "Step {n} of 4" and the dots stay at the right end (S2, S2s, S3; board fixed 2026-11-09, layout v20).
- **School** (search, 2026-11-09; data: bundled `schools-sg.json` (MOE, 337) and `international-schools-sg.json` (81), searched together):
  - Field 610 × 80 at (232, 304), placeholder "School name". Caption "Type your school's name" (y 392).
  - **With the keyboard up** (2026-11-15, found on the 11" iPad; applies on every size): while the search field has focus, the card scrolls so the field sits at the top of the content area (board y 148), the rows above it scroll out, and the list card opens under the field down to the keyboard top. While the keyboard is up, the "Tap your school" caption is hidden, the list starts at field bottom + 8 and ends at the card column foot above the keyboard (keyboard top − 28 × s), its padding drops to 8, and rows turn into **one line of 48**: "{school name} · {area}" (name body, " · {area}" caption soft). Measured on the 11" (field 154–218, keyboard top 398): 2 rows plus half of a third, which shows the list scrolls. With the keyboard down the rows are the two-line 72 rows as before. The keyboard stays up while typing; a pick closes it.
  - From 2 letters: caption "Tap your school"; a list card 610 wide at field bottom + 40 (y 424), over the rows below, with up to 8 matches, rows 64: the school name (body bold, `link`) over a caption: MOE school "MOE primary · {planning area}" (secondary / mixed by level); other school "International · {first curriculum}" plus " · own term dates" when it does not follow MOE terms. The **last row is always** "+ Not in the list? Type the name" (plus 32 + body bold `link`).
  - Matching: every typed word is the start of a word in the school's `searchKeys`, or the whole text equals a key (initials such as "PLMGS"). Order: exact key, name prefix, word prefix; primary before others; then A–Z.
  - No match: only the "Not in the list?" row, caption "No school with that name".
  - **Picked** (board S2): the field shows the school picture 48 + the name (body bold); the caption becomes the check picture 32 + the match caption ("MOE primary · Woodlands"). Days default Mon–Fri.
  - **Hours from the school**: when the school's own website states them (`school-hours.json` / `dailyHours`, status found or partial), Hours, Arrive and Latest are prefilled, and a caption under Hours reads "From the school website, checked {d Mon}" (the caption shows only then; without it Arrive sits the usual 24 under Hours). Arrive by = the stated start; Latest = start + 10 min unless the site gives a later "gate closes" time. Everything stays editable; editing a value removes the caption. Nothing known: the fields start on the default times (the seed values: start, end, Arrive, Latest; for Preschool, drop-off and pick-up, also in Change school). They show in normal ink and count as entered values, so Next works without touching each field.
  - **Not in the list**: the field keeps the typed text as the school name; no picture (school picture slot as before); hours empty; MOE terms off.
- Rows (shared lines; picked state): **Goes to** 208 (School · Preschool · At home, tabs 180 × 72, gap 12), School 304 (caption 392), Days 448, Hours 544 (source caption 632), **Arrive** 680: time field, "latest" (caption), second time field (one row; both 180 × 80, gap 16), MOE terms row 792. The "no school" line is gone: "At home" replaces it on that kid's tab.
- **Terms row**, set from the pick (user, 2026-11-21: when our data knows, the app shows it and never asks, so a school's own dates are never overridden):
  - MOE school, or `followsMoeTerms: true`: label "Terms", value "MOE terms" (body), read-only text, no check.
  - `followsMoeTerms: false`: label "Terms", value "Own terms · {n} breaks" (body) when `termDates` exist, otherwise "Own terms" with the caption "Add the school's holidays later in Settings". Read-only. The app fills the holiday list from `termDates`.
  - Not known (`null`) or typed by hand: off, and the row asks "Does your school follow the MOE term dates?" on one row so the card still ends at 968: the question (caption) at y 792, then "Yes" / "Not sure" pills 180 × 64 (the tab width; "Not sure" in body 30 needs it) at y 828 (gap 12); "Yes" turns it into "MOE terms" with a `CheckMark` the grown-up can turn off again ("Use MOE school terms for holidays"). Nothing scrolls.
- Side column "Medals come from these times" (head): Gold, Silver and Bronze, each with its medal picture 64, the name (body bold) and one caption filled from the fields ("ready 5 min before it's time to leave", "ready when it's time to leave, in by {arrive by}", "ready in time to be in by {latest}"). The rule itself is in "A2 live look", Medal.
- Only the chosen school's id and the values the grown-up confirmed are stored, on the iPad. The app never sends which school was picked.
- Data sources are shown on an About / Data sources screen (Singapore Open Data Licence attribution for data.gov.sg and OneMap). **School data in builds** (user, 2026-11-09): the school, preschool and calendar data is public information and **every real build ships with all of it**, so search works offline from the first run. Files that cannot sit in the public repo (the international and preschool lists) are versioned in a **private data repo**, and the build copies them into the git-ignored resource paths (a `make private` step); "private" means not tracked in git, never left out of the build: every build anyone installs (local, device, TestFlight, App Store) must contain them, and a device or release build fails with "run make private" when they are missing. Only CI and public clones, behind an explicit flag, build without them (MOE-only search plus "Not in the list?"). Later the app fetches the latest data from a data store, with the bundled copy as the offline fallback. Before the app goes to other families, the international names and addresses are rebuilt from the schools' own sites (local issue 055).
- **Side column on the other tabs**: Preschool: "Drop-off and pick-up go on {Name}'s clock." (body) and "No medals for preschool. Missions are picture cards a grown-up taps." (caption). At home: "{Name}'s day is on the clock: naps, meals and play." (body) and "Change the times later in Our day." (caption). The medals list shows only on a School tab.
- **Preschool picture**: kit `playground` until a `preschool` kit picture exists (next kit batch).
- "Next →" goes to S3 for each kid with a school, in tab order. Kids without a school skip S3.

### S3 · Getting there (new 2026-11-08; kid tabs 2026-11-09) [board S3]
- Third first-run step, right after S2. One screen for all kids who go somewhere (School or Preschool); kids "At home" are not in it.
- **Header** (user, 2026-11-09: one kid at a time with Next felt clumsy): "←", title "Getting there" (shorter than "Getting to school", so the row fits), then the kid `CrayonTabs` as on S2 (200 × 72 with `KidFace` 40, gap 12), a 24 space, "Step 3 of 4" (no kid name) and the dots. With 3–4 kids the tabs become face-only (88 × 72). A tab whose route is not finished shows a small `hurry` dot on its face.
- "Next →" goes to S4 once every tab is finished; it does not step through the kids. **Finished** (main session, accepted 2026-11-09): by bus, once the route has a stop (bus numbers stay optional, since a build without live times cannot list them); walk, car and taxi are always finished.
- **Home** (side column, top; also in G6 → Getting there; **ships with N11**, hidden until the map picker exists, so there is never a dead button): "Home" (head), a map `RoundButton` 64 with a pin glyph, "Set on the map" (body bold) (no caption). It opens the map picker in "Where is home?" mode: centred on the school, "Near me" asks for location once (the grown-up is usually at home during setup), drag a pin, "Use this place". Set: the row reads "Home · set" with "Change". Skipped: walk and car steppers stay manual. One home for the family, shared by all kids' routes.
- **Going**: `ChoiceCircles` Walk · Bus · Car · Taxi (shuttle comes with N1b). Default Bus.
- **Stop** (Bus only): the same search field as C2 (see "Bus settings (C2)"): name or code, list of up to 8 matches, tap to pick. Board names are made up ("Opp Sunny Park"). No match leaves Next on.
- **Buses** (Bus only): pills (180 × 72) for the numbers that call at that stop; pick any number, all equal (**Several buses**, C2). The pills wrap and the row grows. No caption.
- **Walk** and **Ride** (one Ride row per picked bus, "on {bus}"): −/+ steppers, minutes (default 10 each). Car, taxi or walk: only "Leave {n} min before" (as the Going row).
- Side column: the Home block only (N11); no explanation text (removed 2026-11-14). Next → S4.
- Bus pills on the board read 12 / 34 / 56: made-up numbers. The real list comes from the LTA stop.

### S4 · Almost done [board S4; switch list 2026-11-09]
- **A list of feature switches** (user, 2026-11-09: S4 is where on/off features go, now and later). Rows 120 tall on a 140 pitch from y 216: picture 56 at x 104, title (body bold) over one caption line (what "off" means where that matters), and the control ending at 842. The same list is the grown-up screen **C9 "This iPad"** later; S4 is its first-run view.
- **Row kinds** (one `SettingRow`): switch (`CrayonSwitch`), permission ("Allow" pill that asks the system), link ("Settings ↗"). Rows for features not built yet stay hidden and leave no gap.
- **Rows now**, all on by default:
  - **Grown-up lock** · "Face ID before grown-up screens" (`MarkerGlyph.lock`).
  - ~~Live bus times~~ switch removed 2026-11-14 (user): live arrivals are always used when they come; without them the morning shows the timetable look by itself.
  - **Medals** · "Gold, silver and bronze for leaving on time" (`medalGold`). Off = no medal anywhere; the slide still ends on "Ready!". This is the family-wide switch; the per-event medal switch (Events) applies only while it is on.
  - Later rows, hidden until their feature is built: Notifications (the leave-time nudge; permission row), Microphone (M5), Camera and photos (M6), Screen Time (link).
- A row caption may take two lines (the lock-off caption does at 738); the row then grows up to 140 and stays on the 140 pitch.
- **`CrayonSwitch`** (new part): box 96 × 52; the drawn track is a pill **92 × 28 centred in the box** (`tab-on` art when on, `tab-off` when off; the art has its own margins), so the knob 44 stands taller than the track; knob 44 (`slot` art) at x 48 on / 4 off with the check picture 28 inside when on; 0.2 s slide; touch area the whole row.
- **Grown-up lock off** (user, 2026-11-09):
  - The 2 s hold on the clock stays the only gate; Face ID is skipped. The caption then reads "Off: anyone who holds the clock for 2 s can change the plan." (caption `hurry`), shown while it is off. No dialog when turning it off.
  - The app-switcher cover is dropped while the lock is off.
  - Turning it **on** (S4 or C9) asks for Face ID once to check it works. If Face ID is not set up or fails, the switch stays off with "Set up Face ID in iPad Settings first."
  - Per iPad: the lock is a setting of this iPad (a parent's iPhone can differ). Medals is a family setting.
- **C9 "This iPad"** (later screen, same list): opened from a "This iPad" caption link at the foot of G6 (next to "Data sources").
- Side column "You're set up" (head), gap 24:
  - the kids' faces 40 and names (body);
  - the school picture 56 with "School" (body) over "{start} – {end}" (caption);
  - the way picture 56 (bus, car, taxi or shoe) with "Bus from Our stop" over "walk {n} min · ride {n} min" (car, taxi, walk: "Leave {n} min before");
- "Start →" saves everything, turns the lock on and opens the home (A1, or E1 with one kid).

## E1 · Home, one child [board]
- A1 with one kid: the same clock, hub and next list; **one chip** across the panel width with the kid's face 56, name (36 bold) and now picture 60 at the right (user, 2026-11-22: the one kid still sees "this is mine").

## E3 · Home, weekend or holiday [board]
- Same home as A1. Slots come from the **Sat** or **Sun** template; a weekday school holiday uses the **Sun** template.
- The holiday signs are the hub (public holiday: red weekday and name) and the holiday scene (school holiday, every school kid off): boards E3h, E3s, E3x.
- No item left today [proposed]: no rows.

## E3b · Home, Sunday [board]
- Same home as E3, with the **Sun** template; a Sunday every-week item (the board's example uses `actChurch`) sits on top in sky.
- The seed has no Sunday item (see Seed data), so in the app the seed Sunday shows the plain Sun template until a grown-up adds one.

## A1n · Home at night: the night look (new 2026-11-08) [board + proposed]
Applies to the kid screens of M2 (A1, E1, E3, E3b). Board A1n shows A1 at 7:40 pm.
- **When**:
  - Kid screens switch to the night look at the start of the kid's **evening routine** (the first evening-routine slot of the day's template, 19:15 in the seed).
  - They switch back at the kid's **wake-up**.
  - The change is a 2 s crossfade, never a flash.
  - Grown-up screens follow the iPad's own light/dark setting instead.
- **Night mapping** (user, 2026-11-09: "map the base design set to dark"). On the canvas the one picture of this table is board **0a2 · Night colours** (next to 0a); board A1n is drawn with it (layout v22). Every day token has one night token, and no screen picks night colours by hand. **No pure white at night.** Contrast is on `night` #22213A.

  | day token | day | night token | night | contrast / note |
  |---|---|---|---|---|
  | `paper` (page) | #F6F2EA | `night` | #22213A | — |
  | `ink` (text) | #2B2833 | `nightText` | **#D8D2E8** (was #F4EFFF) | 10.6:1 |
  | `softText` (soft text, placeholders) | #625D6E | `nightSoft` | **#A6A0C2** (was #C9C3E0) | 6.2:1 |
  | `lateText` (problems, Remove) | #C62F35 | `nightLate` | **#FF8A8E** | 6.9:1 |
  | picture grounds: clock hub, picture slots and circles, plates, speech bubbles (#FFFFFF, #FBF8F1) | white | `moonPaper` | **#D8D2E8**, ink outline, ink text on it | ink on it 9.9:1 |
  | lit grounds: clock face under the slots, A2 way strip | #EFE8D8 | same | #EFE8D8 (lit, not dimmed; the way strip gets this ground behind its art) | the crayon colours and labels read as by day; labels on it stay ink |
  | chrome: `PaperCard`, `CrayonField` / `TimeField`, off `CrayonTabs` / `DayChip` / `DateChip`, white `RoundButton`, `InkButton`, list row highlight | white / ink | `nightControl` | fill **#2E2C4A**, marker line `chalk` **#E9E4F5** (4 pt), label and glyphs `nightText` (soft glyphs `nightSoft`) | same shapes and sizes as by day (e.g. `InkButton` 382 × 96, corner ≈ 26) |
  | crayon on-states: picked `CrayonTabs`, on `DayChip` / `DateChip`, kid row pill, `SlideToGo` track | sky / yellow crayon | same | crayon unchanged, outline `chalk`, **label stays ink** | — |
  | dim layer behind a card | ink 35 % | dim | black 45 % | — |
  | Kid A / Kid B dots | blue / orange | night kid colours | #56B4E9 / #E69F00 | non-text |
  | `link` | #2F6FD0 | `nightLink` | #56B4E9 | — |
  | kit pictures | — | same | unchanged; on `moonPaper` grounds | the yellow pencil sits on a `nightControl` round |

  - The clock's hour ticks and numbers use `nightText` for 12/6 and `nightSoft` for the rest. The red hand is unchanged.
  - Grown-up screens follow the iPad's own dark mode with the same table: boards **G1, G6, C3, G2 night** on the "Grown-up mode" page (2026-11-10). A2 after dusk uses it too (board **A2 night**). The status bar follows the page: light content on `night`. No text may fall back to a system colour; every text colour comes from a token.
- **Right panel at night** (boards A1n, A1z): the same list and chips as by day in night colours; pictures on night plates. At 7:40 pm the next card is "20 min · Bed" (both kids' faces) with "Tomorrow 7:25 am · School" above it; after bedtime the next day's first things (A1z). The holiday scene is hidden. The diary (M5) will hang on the Bed row.

## K1 · School calendar (new 2026-11-22) [boards K1, K1o, K1n; design note 2026-11-22-school-calendar-design.md]
A read-only year of each kid's school days off and the public holidays, opened from the calendar button on every kid home (see G0), without the lock. Kids and grown-ups both use it.

### Layout
- Header (44–124): `RoundButton` 80 "‹" back to the home it came from; then the year tabs "2026" | "2027" (`CrayonTabs` 150 × 72, gap 12, at x 144; the picked one on a neutral ground, not a kid colour). Only the years the school data has (2026–2027 now).
- Legend (x 480–1336, y 44–124, caption 24, may wrap to two lines): each kid's face 36 and colour swatch with "{Name} off"; a split swatch "Both off"; a light red swatch with a red "25" "Public holiday"; a dark pill "22" "Today" (swatches 48 × 36, numerals 24 bold). "Both off" shows only when the family has exactly two kids and both go to a school or preschool.
- Twelve month cards, 4 × 3, 312 × 268 (the K1 month cards and the open month draw their outline on the box edge, inset 0, as the boards do: the exception to "Crayon part inset", so a six-row month fits), gap 16 across and 12 down, from (40, 148). Each card: the month name (30 bold) at 20 / 8 in; the weekday row "M T W T F S S" (24, `softText`) at 48 in; six rows of day cells 36 × 28 on a 30 pitch, gap 4, numerals 24 (nothing on the screen is under 24); Saturday and Sunday columns lightly shaded.
- **Tap a card**: that month opens over the year (dim layer, as other cards): card 1200 × 800 centred at y 160 (x 88); title "{Month} {Year}" (48 bold) at 40 / 24 in; a `RoundButton` 72 "×" at its top right; weekday row "Mon … Sun" (24); day cells 104 × 96 on a 104 pitch, gap 8, numerals 32 bold. "×" or a tap outside closes it. No paging arrows anywhere.
  - **Names of the days off** (user, 2026-11-28: say which holiday it is): a column right of the grid (x 928, 320 wide, 40 in from the card's right edge, from the weekday row's top; a long name wraps to a second line), one item per day off that touches the month, by date, gap 24. Item: a swatch 48 × 36 (as in the legend: the public-holiday swatch with the day number, or the kid's off colour), then the date(s) (24 bold: "Sun 8" for a single day, "21 Nov – 31 Dec" for a break) over the name (24 `softText`). Public holidays use their own name; a day in lieu drops "(observed)" (as on the hub). Breaks use the calendar's name ("End-of-year holidays"); a preschool closure reads "Preschool closed". Consecutive public-holiday days with the same name are one item ("Sun 8 – Mon 9" · Deepavali). Items fill the column down to 40 above the card's bottom (about 6; fewer when names wrap); when the rest do not fit, the last line reads "+{n} more" (24 `softText`), since K1 never scrolls. The year cards stay without names.

### Marks (the same on cards and on the open month)
- A kid's **school day off** (vacation, school holiday, day off in lieu, a preschool closure): the cell in the kid's colour (Kid A sky, Kid B apricot, …); two or more kids off the same day split the cell diagonally.
- A **public holiday**: red numeral (`lateText`) on a light red cell; inside a break the kid colour stays and the numeral sits on a light red chip inside it (32 × 24 on cards, 76 × 64 open), day and night.
- **Today**: a dark pill behind the numeral (38 × 28 on cards, a 70 disc open; by day ink #2B2833 with a white numeral, by night paper #F6F2EA with a dark numeral #22213A); the cell keeps its colour.
- A kid's days off include the weekends inside a break (they take the kid colour too).
- **Colours** (day / night): public holiday cell #FBE0DE / #5C3347; public holiday numeral #C62F35 / #FF8A8E; kid fills are the kid's face colour (sky #8FD3F4 / #4F8FB3, apricot #FBC97A / #A8823F, green by night #628C5F, lilac by night #8E7BC4); numerals on a kid fill are ink by day and #22213A by night on every fill (4.0–4.4 : 1; 24 pt counts as large text, 3 : 1); the **picked** year tab is filled #EDE7DC / #3E3B5E with a bold label, the unpicked one sits on the card colour with a `softText` label (board K1); weekend shade #F1ECE2 / #353352. Red numerals are 24 bold and up, so the large-text contrast of 3:1 applies; red is only ever drawn on the holiday colour: 4.36 by day, 4.59 by night (red straight on a night kid colour would be about 1.6).
- Nothing else: no event names, no counts, no sentences.

### Data and states
- From the bundled school data (`SchoolCalendar` / `FamilyCalendar`): each kid's own school or preschool calendar and the public holidays. A kid at home has no school days off; only public holidays show for them.
- 3–4 kids: the cell splits into that many diagonal bands.
- Night: the night mapping (board K1n) with the colours above.
- Phase 2 (Later, local issue 045): open from Settings → School → Terms, edit own terms and closures, family events, Google Calendar sync.

## Sky switch: the kid's day/night switch (new 2026-11-08) [board 0g; on every kid home: A1, A1m, A1n, E1, E3, E3b]
- On every kid home screen (A1, E1, E3, E3b): top-left of the clock area at x 40, y 36, 160 × 96. That is clear of the hour labels and is a ≥ 96 pt target.
- **Looks**: `SkySwitch` shows kit slots `skyDay`, `skyDusk` and `skyNight` with `KitIcon` (5:3 pills in the 240 box, aspect-fit into 160 × 96):
  - day: a sky pill with a smiling sun on the left and a cloud
  - mid: a sunset pill with the sun half down in the middle (used during the animation)
  - night: a navy pill with a sleepy crescent moon on the right and three stars, with a chalk outline for the dark page
- **What a tap does**:
  - It swaps the look between day and night. It never changes the clock, the plan or the time.
  - The swap lasts until the next planned change (night at the evening routine, day at wake-up), which clears it.
  - One tap is one change; taps during the animation are ignored.
- **Animation, day → night, 1.2 s**:
  - 0 ms: soft haptic.
  - 0–300 ms: the sun rolls right and sets, and the pill turns sunset, then navy.
  - 300–900 ms: the night colour spreads over the page as a circle growing from the switch. The clock face stays lit paper.
  - 900–1200 ms: three stars pop in (staggered 80 ms) and the moon blinks once. Success haptic at the end.
  - Night → day reverses it: the moon rolls left, the sun rises with one ray spin, stars fade, and day spreads from the switch.
- **Reduce Motion**: a 0.3 s crossfade between the two looks, with no wipe and no popping.
- Grown-ups can hide the switch (a G6 Family setting, "Day/night switch", on by default) [proposed].
- Accessibility: a button labelled "Day. Tap for night." or "Night. Tap for day.".

## Motion: every moment (new 2026-11-08) [board 0g2]
| moment | what moves | time | Reduce Motion |
|---|---|---|---|
| Sky switch | as above | 1.2 s | crossfade 0.3 s |
| New slot | the slot picture hops 1 → 1.15 → 1; the hub title swipes sideways inside the hub disc (clipped to the disc): the new title comes in from the left and pushes the old one out to the right; when time goes back (time machine) it comes from the right. Not played for the first slot at launch (user, 2026-11-09) | 0.45 s | text changes in place |
| On the hour | the red hand disc pulses once | 0.6 s | none |
| Mission done | the check draws itself, 6 crayon sparks | 0.35 s | check appears |
| Slide to go (build step 5) | from touch-down to release the knob picture plays (user, 2026-11-09): the bus **bobs up and down** (6 pt at knob size, with a ±2° rock, 0.9 s per bob) and its wheels turn at the finger's speed, backwards when dragged back; the star knob plays its rig: the star **dashes forward** up-right twice with its speed lines following 80 ms later, then twinkles (rig `star`, move `dash`); a hop and a green wash at the end | while dragging | colour change only |
| Gold (build step 5) | medal drops in and swings, crayon confetti | 1.5 s | medal fades in |
| Living lines (later, ST-8) | outlines redraw in 3 frames at 6 fps, celebration screens only | 2 s | still |
| Idle wink | after 20 s without a touch, the sun or moon picture on the clock blinks | 0.3 s | none |

- In M2: Sky switch, New slot, On the hour and Idle wink. The rest belong to the milestone of their screen.

## Picture rigs: tap a slot, its picture plays (new 2026-11-08) [board 0g3 / 0g3b, approved by the user 2026-11-08; shipped at scale 1.5]
- Tapping a slot on the kid clock (A1, E1, E3, E3b) plays that slot's picture once: ≤ 1.2 s, then still. A second tap during the play is ignored.
- **Rules**, so nothing looks strange:
  - Only rigid parts move: a part is rotated or moved whole, never bent or stretched.
  - Faces move only with their head part; eyes may blink once.
  - Rotation ≤ 15°; movement ≤ 20 units in the 240 box.
  - Pivots sit where the part is attached (flag on the pole, spoon at the handle end, arms at the shoulders).
- **Data**: inside kit.js (`RIGS`), so `make art` writes it as `KitRigs.dataset/rigs.json`. For each slot it lists parts (kit layer indices), a pivot, and moves from a small set: hop, rock, bob, slide, spin, rise, fall, press, blink, flicker, twinkle.
  - 18 slots have rigs.
  - Any other slot gets "hop": up 14 and down, with a 5 % squash on landing.
- **Pipeline**:
  - For each rigged slot, `make art` splits the picture into ordered **runs** (consecutive layers that belong to the same part, or to no part). It writes one imageset per run, named `rig-<slot>-<n>`, drawn with the same seeds. Stacked in order, the runs equal the normal picture exactly; this is checked for all 18.
  - `rigs.json` lists, per slot, `runs` (`{image, part}` in draw order, `part: null` = still), and `parts` (`{origin, moves}`).
  - The app stacks the runs and animates every run of a part with that part's moves.
  - The dancer's head part has two runs (hair behind the arms, face in front), which move together.
- **Size**:
  - The user liked the motion and wants to try bigger moves. Board 0g3b shows every move × 1.5 (≈ 21°, ≈ 27 units).
  - The user checked × 1.5 and finds it fine, so `rigs.json` ships `"scale": 1.5` (≈ 22° / 30 units at most). The app multiplies rock/bob/slide/rise/fall/press/hop amounts by it.
  - Keep the **debug-menu slider "Rig scale" (1.0–1.5)** for checking on the iPad; its default is the value from rigs.json.
- **Reduce Motion**: no movement; the slot's outline thickens for 0.3 s instead.

## B2n · Diary at night (new 2026-11-08) [board, M5]
- The paper page stays paper with ink text. Only the page around it turns night: header, the "This week" list text and the league text.
- Today's row keeps its white card with ink text. Kid dots use the night colours.
- Recorded here so M5 starts from it; not built in M2.

---

## Grown-up mode (final design 2026-11-09; boards G0–G8 on page "Grown-up mode (next to build)") [board, ahead of build]
User decisions, 2026-11-09: C6 is absorbed into grown-up mode; C1 becomes Settings; a List view is kept. Screens are as plain as the built ones (values, pictures, short labels; no explanatory sentences; no lines in cards).
- **G0 · Way in**: the pencil `RoundButton` **96** (user, 2026-11-15, built: as tall as the sky switch, on its centre line, 40 from the glass: x 1240–1336, y 36–132; was 80 at 1260, 44) on every kid home → C0 Face ID → G1. **Left of it, 16 apart, the calendar button**: `RoundButton` 96 with the kit picture `calendar` (x 1128–1224, y 36–132) → K1, no lock. The 2 s clock hold stays; a hold on a slice opens G1 with that slice picked.
- **G1 · The day on the clock** (boards G1, G1c): the clock, drag rules and slice card of "G1 · Our day: the clock and its rules", on a real date. Header: "←" (back to the kid home; locks again), "Our day", kid tabs, then `CrayonTabs` **List** 110 · **Settings** 160 at the right (always these two; Undo / Redo live by the clock, below). Right column: one **day button** (382 × 72, `CrayonTabs` off look): "Today" (body bold) + "Mon 9 Nov" (body soft) + a down chevron; on another day it reads "Sat 14 Nov". Tap → **G1c** day picker (user, 2026-11-09: look ahead, e.g. at the weekend): a small card with the month (head) and ‹ › round buttons, a weekday row and two weeks of date chips (see the G1c bullet below), and a "Today" link. Picking a day closes the card and shows that day on the clock. Any slice (a template slot, an item, School) opens the one slice card with "This day" / "Every time" under the title (**G1 · Slice card**); items and School reach their full form through "Details ›" (G2 / G4). Every "+" adds on the clock (**Add between two slices**, **Free time**). "Save" (InkButton). **Undo / Redo** (user, 2026-11-09): two `RoundButton` 72 at the bottom right of the clock area (x 722 and 810, y 880), with the new marker glyphs `undo` / `redo` (36, ink). Always shown; **off** = the one disabled look (40 %, not tappable; nothing to undo / redo), **on** = full ink. One tap = one step: Undo takes back the last change (one finished drag, one time typed in the slice card, one skip, one remove, one add), Redo puts it back; they only reach back to the last Save, and Save clears them. To throw changes away, Undo back to the last Save ("Don't save" was dropped 2026-11-14, user). The header right end is always List · Settings. **Leaving with unsaved changes** (List, Settings, ←, a kid tab, another day) asks first (G1d), with the shared `ConfirmCard`: "Save the changes?" (head), one line naming the change (body soft), then two buttons, Save (ink) · Cancel (stay on G1). Never a third button.
- **G1 as built (PR 60) and the calls on it** (2026-11-10):
  - Template slots follow the one scope rule fully: Save on **Every time** shows **G5 "Change from when?"** too (Today / the next day / Date); the day type's template changes from that day, never before today.
  - **This day** on a template slot is stored as that date's own template; it wins on that date and is kept when Every time changes later (its date always still exists).
  - G1c card 600 wide. Like a calendar: the month line, 16 below it one weekday row ("Mon" … "Sun", caption 24 `softText`, one label centred over each column), then, 12 below the weekday row, two weeks of square date chips **68 × 68** with the day number only (body 30 bold), 8 between columns and 16 between the two weeks, today underlined, the picked day sky; ‹ › move two weeks. (The weekday no longer sits inside the chip: "Wed" and a number did not fit a 74 × 84 chip with its outline, 13" check 2026-11-21.)
  - G1d line: the first changed slice's new times, then the scope ("Dinner 6:30 pm → 7:30 pm, this day").
  - Save reads "Save"; no holiday note, no "Changes start tomorrow.".
  - **No empty slice card**: G1 always opens with a slice picked (the slice the hold started on, else the one at the current time on today, else the first of the day), so the card is never empty and needs no hint sentence.
- **Scrolling on G1 / G1c / G1d** (user, 2026-11-10): the header and the clock never scroll; the clock is fixed in its 0–900 area at every size. Only the right column is its own scroll view: the day button stays pinned at the top, Save stays pinned at the bottom, and the slice card scrolls between them when it is taller than the space (small iPads, long cards). Undo / Redo stay fixed with the clock. The same split holds on every grown-up screen with a side column: the main card and the side column scroll on their own, never together. On **G8** the list scrolls inside its card (the card frame stays put; rows scroll under its top edge), and the side column ("Add every week", "Add once") is a separate scroll view; on G6 and G2 the same. A scroll view that fits shows no bounce and no bar.
- **G8 · List**: the kid's repeating and one-off items in one card, sections "Every week" (School, activities), "Every month" and "Just once" (a section with nothing in it is not shown); rows: picture 56, title (body) over "{days} · {time}" (caption), "›" → G2/G4/C4. Right column: one "Add" (plus 56 + link) → the add form, Repeat on Every week (user, 2026-11-14: the form already picks Just once / Every week / Every month). **Long rows**: the title and the caption each wrap to at most two lines (the row grows from 88 to 136, picture and "›" stay centred); past two lines the text ends in "…". No sideways scrolling. The list card scrolls up and down on its own (scroll rule). Day-template slots are not listed (they are the day).
- **G2 · Edit an item, Every time**: What, Name, When, **Days**, **Runs** ("{start}" → "End of term"), Skip school holidays; scrolling on (**G2b**): From, Off days, Bring, Medal (switch), one line each. Side column: tabs "This day" / "Every time", "Every {days}" (head), "Remove every week". "Save changes" → G5.
- **Edit screens have no For row** (user, 2026-11-28): an item already belongs to its kids, so G2, G2m, G3 and G5 show them as `KidFace` 48, 24 after the header title ("Edit Weekend school" + face; both faces, 8 apart, for an item for both kids, in family order), and the rows move up one row: What 180, Name 280, When 372, Days 464, Runs 548. For stays on the add screens (C3, C4). Who an item is for does not change on an edit: remove it and add it again.
- **G3 · This day**: Days, Runs and holidays hidden; side column "{Day d Mon} only" and "Skip this day". This day keeps any change on the form for that day only, name and picture included (built, 6c). G5's middle tab is the first day after today that is one of the new series' weekdays.
- **G4 · Edit School**: School (name ›), When, Days, Arrive + latest, **Terms**, Going, Bring, Medal (on). Side column: tabs, "Every school day". Changing the school itself is G7. **Where each row goes** (2026-11-14, user: no new screens): School › → G7; When, Days, Arrive edit on the G4 form itself (time fields, day chips, the S2 Arrive / latest pair, as on S2); Terms › → the S2 term rows shown in the G4 form card: the term list, plus the MOE switch only for a school our data does not know or one typed by hand (a known school shows "MOE terms" or "Own terms · {n} breaks" as text); Going › → the S3 screen for this school's trip (stop, buses, walk, ride), opened from Settings with "←" back to G4; Bring › → F2.
- **G5 · From when?**: the small card on Save in Every time ("Today" / the next day / "Date", one caption when changed days no longer fit, Save / Cancel). The middle tab names the day itself: "Tomorrow" when it is tomorrow, else its short date ("Wed 18 Nov") (user, 2026-11-22: "Next Tue" read as next week). When the series has no day in the next 14 days, the middle tab is hidden (no "Next " with an empty day). Board G5: the card is **620** wide (centred, padding 38), tabs "Today" 150, the middle tab **232** (art as a 9-slice) and "Date" 130, gap 12. **It opens on the day being looked at** (user, 2026-11-22): from G1 showing a day after today, the card opens with that date picked (the middle tab when it is that day, else "Date" with that date); from today or an earlier day (the split is never before today), or from G2 / G4 opened from the List, on "Today". **Which screens and days** (2026-11-22, from the #238 build): every save on Every time asks G5: G1, G2 and **G4** (School, as "School edges move like any other" says). A screen reached from G1 (the slice card's "Details ›") carries the day shown on the clock: G2 / G4 "This day" means **that day**, and G5 opens on it when it is after today. **G2 / G4 open on Every time from every entry** (the slice card's "Details ›", the List G8, Settings) for a repeating item and for School, whichever tab G1 is on (user feedback 2026-11-28: the way there could not be found from Details, because This day hides Going, Before, Back and Medal); "This day" stays one tap away on the side tabs. A just-once item has one form and no tabs. Reached from the List (G8) or Settings, "This day" is the next day the item happens (today or later) and G5 opens on "Today". **The middle tab's day** is the first day after today that the changed thing still happens: for a template slot, the next day of its day type; for an item, its next day **within its Runs** (no day after its end): the next of its weekdays for an every-week item, the next matching day of the month ("2nd Sat", "Day 14") for a monthly one. **The card** stays 620 wide when the middle tab is hidden (its height hugs its content); inside it follows the overlay card parts (padding 38, as the board and `ConfirmCard`; title → tabs 24; tabs → caption 16; the Save row 24 below; Save · Cancel gap 40). Board G5 follows in the next board pass. **More G5 edges** (2026-11-22, from the #244 build): gaps are measured between drawn edges, as `ConfirmCard`. The Save row is the `ConfirmCard` one (`InkButton` 240 × 72, "Cancel" body bold). The "Date" field sits 16 under the tabs. The middle tab's day is a day the thing **actually happens**: School skips its days off; an item skips school holidays only when its "Skip school holidays" is on. Dates already skipped with "Skip this day" never count either. If the day carried from G1 is past, or is not a day the thing happens, "This day" moves to the next day it does **after the carried day** (never before today) (a Mon / Wed item opened from Thu 12 Nov reads "Mon 16 Nov only"), on G2 and G4 alike, and G5 then opens on that moved day, not on the carried one. "Remove every week" opened from G1 on a later day ends the series **from that day** (its confirm names the date). School has no exception list, so G4 shows no "no longer fit" caption. Holidays are read for every year the 14-day window touches (a late-December search reads January too). **What Settings shows meanwhile**: a School Every time change from a later day keeps today's hours in force until then. G6's Hours row (and G4's) shows the hours that apply today, and while a change waits it reads "From {d Mon} · {new hours} ›", as the School row does for a waiting move. It is **stored like the waiting school move**: one waiting change per school, kept apart from the record until its day. Tapping the "From …" row opens G4 with the waiting hours and a "Cancel this change" link (`lateText`); saving again replaces the waiting change (G5 asks from when again). "Cancel this change" removes the School times that change wrote into that day's template version, so the clock does not change that day either. A save from "Today" while a change waits drops the waiting change. **More rules** (2026-11-22, from the build): the waiting change holds the whole G4 record (days, hours, Arrive by, Latest, Bring, terms), not just the hours. While it waits, its medal switch is held in the waiting change too and is written to the template on its day; a cancel drops it. Editing it opens G5 on its day. Tapping "From …" inside G4 turns the same G4 to the waiting values (no second G4). "Cancel this change" asks first with a `ConfirmCard` centred on the screen, as G7's ("Cancel the change from {d Mon}?", "Cancel it" (`lateText`) / "Keep"; the button fits the shared 240 width). Cancelling, or a save from "Today", removes **only what this change wrote**: other edits in that day's template version stay. Later template versions do not copy the waiting values; they read School from the record that applies on their date, so a cancel leaves nothing behind. The same holds for one-day versions after the change day ("This day" edits, "Skip this day"): they read School by date and never copy it. A School save from "Today" therefore shows on every later version as well (except a version that set its own School times). Opened any other way, G4 starts from today's record. The same holds for the day template: today's clock keeps today's times.
- **G6 · Settings** (replaces C1): tabs per kid + "Family". Kid tab: About (Age, Face: the row shows the face and its colour; label "Face"), School (School, Hours, Terms; a kid at home shows only "School · At home ›" → G7, and while a change waits "From {d Mon} · {new place} ›"; built PR #98), Getting there (Going, Home), Routines (Missions). Label + value rows use the shared lines: label 78, value on the control line 192, "›" ending drawn on 802. **Family tab** (board G6f, 2026-11-14): "This iPad" — Grown-up lock and Medals switches (the S4 rows; Live bus times was dropped, user); "Children" — one row per kid (face 48, name bold, "{age} · {place}", "›" → that kid's tab), then "+ Add a child" (→ G6a: header "←" + "Add a child", one `KidCard` at 148 for the new kid, the next free colour picked, no face picked at first, no remove ×; "Add" works once the card has a name, an age and a face; side column empty; "Add" `InkButton` at the bottom of the side column; up to 4 kids). Foot as on the kid tabs: "School lists · {d Mon}" and "Data sources".
- **G7 · Change school**: "Starts on" card ("Next term" / "Date"); then S3 for the new trip; pending row and cancel as in "Where the kid goes changes".
- Night: grown-up screens follow the iPad's dark mode through the night mapping table.

## C0 · Grown-up lock [board + proposed details]

### Entry: the pencil button (user, 2026-11-09; proposed with grown-up mode, sketch SK5b)
- The pencil button is **G0** (see "Grown-up mode": `RoundButton` 96 with the kit picture `pencil`, x 1240–1336, y 36–132, on every kid home; same look by day and night).
- Tap → C0 (Face ID) → grown-up mode on today's clock (SK6). The 2 s hold on the clock stays as a second way in; a hold that starts on a slice opens grown-up mode with that slice picked.
- Grown-up mode opens on **G1**; its header is as G1 ("←", "Our day", kid tabs, List · Settings).

### Entry: hold the clock for 2 s
- The long-press starts on the clock disc only (not the right panel).
- Feedback while holding [proposed]:
  - An ink ring 8 pt grows around the hub, from 0° to 360°, over 2 s (r 160).
  - A light haptic at the start and a success haptic at 2 s.
- Releasing before 2 s drains the ring back in 0.2 s; nothing else happens.
- At 2 s: the dim overlay appears and Face ID starts at once.

### Layout [board]
- Overlay: marker colour #1E1B22 at 60 % over the home screen. The home stays visible underneath.
- No line above the card (user rule: no explanatory text; it was wrong for the pencil and debug links anyway). The card's "Grown-ups only" title says enough.
- Card: `PaperCard`, 818 wide, centred horizontally, y 320, hugging its content. Padding 32 (overlay card), gap 24.
  - Lock icon + "Grown-ups only" (title 48).
  - Message line (body).
  - Buttons row, gap 24: `RoundButton`-style tabs 240 × 72.
- The caption under the card on the board ("Opens grown-up mode. Locks again after 2 minutes.") is an old design note, not UI text; there is no idle relock.

### Face ID only
- Use `LAContext` with `.deviceOwnerAuthenticationWithBiometrics`.
- Set `localizedFallbackTitle = ""` so the system sheet shows no passcode button.
- On iPads with Touch ID, the same flow says "Touch ID" (read `biometryType`).

| state | message line | buttons | next |
|---|---|---|---|
| scanning | "Look at the iPad to unlock." | "Cancel" | success → G1 |
| not recognised (system gave up) | "That didn't unlock." | "Try again", "Cancel" | Try again → scan |
| cancelled by the user or the system sheet | — | — | overlay closes, back to home |
| Face ID not set up / not available | "Face ID is off on this iPad. Turn it on in Settings to open grown-up screens." | "Open Settings", "Cancel" | Settings app |
| locked out (too many tries) | "Too many tries. Unlock the iPad with its passcode, then try again." | "OK" | back to home |

- The board's "Use passcode" button is removed (Face ID only).

### Relocking
- Grown-up screens stay open until the grown-up goes back home with "←". There is no idle timer and no "Locks in" countdown (user, 2026-11-22: the 2-minute relock threw away unsaved clock edits and was not needed). The header caption stays "Grown-ups only".
- Backgrounding the app relocks at once: the app returns to the home screen and the next grown-up entry needs Face ID again (with the lock off, no Face ID). Unsaved form changes are discarded then; this is the only exit without the "leave without saving?" question.
---

## C5 · Bundles (grown-up editor) [board C5, layout v77]
- `GrownupScreen`. Header: `RoundButton` "←" 80 → G6, "Routines" (title 48), kid `CrayonTabs` (Kid A, Kid B with `KidFace` 40) at the right.
- **Bundles** (issue 024): a kid has named bundles ("Morning routine", "Swim day"); events pick them in their Before / After rows. The side column lists the kid's bundles from 148, one 472 × 88 button each, 16 apart (the picked one hatched and bold, the others `rowsel`), then "New bundle" (`plus` 56 + body `link`). The form card edits the picked bundle: a **Name** row first (label 78, `CrayonField` 192–802 at 180, max 14), then its missions as below (rows from 298). Above "Done": "Used by {events}" (caption at 672; "Not used yet" when none) and "Remove {bundle}" (472 × 88 `rowsel`, `lateText` bold) at 720; it asks first when an event uses the bundle ("Remove Morning routine? School will lose it." / "Remove" / "Keep"). A new bundle starts as "New bundle" with no missions.
- Left: `PaperCard` 40–840, y 148–968:
  - One row per mission, 88 tall (built, PR 38), no divider lines (user, 2026-11-09: no lines inside cards; rows are separated by space): drag handle `MarkerGlyph` ≡ (soft), `KitIcon` 48, name (body), "›" (body `softText`). Drag ≡ to reorder; the order is the circle order on A2t.
  - "+ Add a mission ({n} of 8)" (`MarkerGlyph.plus` in a 56 ring + body `link`). At 8 the row is replaced by "8 is the most" (caption).
- Tap a row or "Add" → a `ConfirmCard`-style editor, **centred over a dimmed screen** (tapping the dim area cancels without saving; main session's call, accepted 2026-11-08): Name `CrayonField` (max 14), `IconPicker` (kit pictures, no "+" until M6), "Remove" (`lateText`, edit only; asks "Remove {name}?" / "Remove" / "Keep") and "Save" (`InkButton`). A new mission defaults to `star` and an empty name; Save is off while the name is empty.
- Main button "Done" → back. Changes save at once and show in every event list that uses the bundle; done marks of kept missions stay.

---

## C3 · Add to the day, every week [board]

### Layout
- `GrownupScreen` header:
  - `RoundButton` "←" 80.
  - "Add to the day" (title 48).
  - Caption "Grown-ups only".
- Form card rows (label at x 88, control at x 232, tops given):

  | y | label | control |
  |---|---|---|
  | 200 | For | `CrayonTabs` single-select, 3 options of 180 × 72: Kid A, Kid B (each with `KidFace` 40), "Both" |
  | 296 | What | `IconPicker`: 5 slots 88 with gap 16, then a "More" slot. Every slot is the same 88 circle as `ChoiceCircles` (the kit `slot` art, drawn 76), never a rounded square; the picked one gets the pick-blue ring 4 outside the drawn circle (84), not a link-coloured outline. The same for every `IconPicker` (C5 editor, F2 Bring). |
  | 412 | Name | `CrayonField` 610 × 80 |
  | 524 | When | `TimeField` 200 × 80, "→" (head `softText`), `TimeField` 200 × 80, then the duration caption ("1 hour", "1 hr 30 min", "45 min") |
  | 636 | Repeat | `CrayonTabs` 2 options of 220 × 72: "Just once", "Every week" (on) |
  | 732 | — | seven `DayChip` 72, multi-select, M T W T F S S |
  | 836 | — | `CheckMark` 48 + "Skip school holidays" (body) |

  - **What** (board, changed 2026-11-09): one row of 5 picture slots, then a **"More"** slot (88 circle, "More" caption bold). The 5 are the pictures this kid uses most (ties by kit order), **shown in kit order**, so the row looks the same each time it opens (user, 2026-11-28). The picked one keeps its place and only gains the ring. "More" opens a `PickerPopover` pointing at it with every item picture, 6 per row (slots 88, gap 16; in G1f's side column, 4 per row in a scroll area, see G1f), and after them one more row group with the country flags (kit 0d3), in the same order as the kit. Picking one closes it and puts that picture, picked, in the **last** of the 5 slots (just before "More"); a current picture that is not among the 5 sits there too. The row never wraps or scrolls, so the rows below keep their lines and C3k still fits. Asking for a drawing (D1, the old "+" slot) moves into the popover in M6.
- Side column:
  - Preview heading "{Kid}'s {weekday}" (head, h 56), e.g. "Kid A's Monday". The weekday is the first picked day. For "Both", the heading is the weekday only.
  - `TodayRow`s, 72 tall: start time (caption `ink`, w 116 fixed: the widest time, "10:00 am" at caption 24 medium, is 115.5), 48 picture, title (body; a typed title may end with "…", the time never does).
  - The new item's row uses the today style (paper card + bold) and sits in time order.
  - Summary caption: "On the clock every {Monday and Wednesday} from {d Mon}." It wraps onto as many lines as it needs, never "…".
    - Day lists: "Monday", "Monday and Wednesday", "Monday, Wednesday and Friday", "school day" (Mon–Fri).
- Main button: `InkButton` "Add to the clock".

### Defaults when opened [proposed]
- For = the kid of the G1 / G8 tab (Kid A from home).
- What = none picked. Name empty.
- When = the next full hour, for 1 hour.
- Repeat = Every week. Days = today's weekday. Skip school holidays = on.
- Picking a picture fills an empty Name with that picture's label ("Swim" → "Swim"). It never overwrites a typed name.

### Transitions
- Repeat → "Just once" switches the same screen to the C4 layout. Values kept: For, What, Name, When.
- "Add to the clock" → save, pop back to the screen that opened it (G1, G8 or home). The new item appears there and on the clock.
- "←" with changes → the shared `ConfirmCard` pointing at "←" (board C3x, 2026-11-14): title "Leave without adding?" (C3 / C4) or "Leave without saving?" (G2–G4); buttons main first, "Leave" (`lateText`) · "Keep editing".
- "←" without changes → back at once.

### Validation [proposed]
- The button stays enabled (user, 2026-11-10: a grey button gave no reason). Tapping it with a problem scrolls to the first problem field, outlines it in `lateText` and shows the caption right under that field; nothing goes under the button. A fresh form shows no problem caption. The side-column preview shows the new item live as soon as it has a time (its picture and name, "New" in soft until named); after the Bring / Missions cards close, the row value and the preview line ("· bring {first thing}") update at once:
  - Name empty: "Give it a name"
  - End not after start: "Ends before it starts"
  - No day picked: "Pick at least one day"
- **Overlap** with another item for the same kid: caption (not blocking) under When, in `softText`: "Overlaps {Name} {start}–{end}. This one shows on the clock then."
  - The new item wins only if it has higher priority (section 0); otherwise the caption says "{Name} shows on the clock then."
- **Save failed** (storage error): the button stays, and a caption under it in `lateText` says "Couldn't save. Try again." Nothing is lost from the form.

## C4 · Add to the day, just once [board]
- Same header and form as C3, with:
  - Repeat → "Just once" on.
  - At y 732, a row of `DateChip` 96 × 104 instead of day chips: weekday (24 `softText`) over date number (36 bold). One date picked.
    - Shows 5 dates starting today. **Paging** (board, 2026-11-09): "‹" `RoundButton` 64 in the free label column at x 104, and "›" `RoundButton` 64 at x 772 (12 after the fifth chip, ending at 836). Both are centred on the chip row (y 752). The chips stay 96 wide and 12 apart, from x 232. "›" moves 5 days on. "‹" moves 5 days back and hides on the first page, since past dates are not shown.
    - Past dates are not shown.
  - At y 864: `CheckMark` 48, the star picture 40 (what it adds; not a state), then "A star on the clock that day" (body); gap 12. On by default for events. It adds a star picture at the slot on the clock.
- Side column:
  - Heading "{Weekday d Mon}" (head), e.g. "Saturday 14 Nov".
  - Caption "Just this day, for {Kid A | Kid B | both kids}." (The midnight sentence was dropped in the iPad review, 2026-11-09.)
  - `TodayRow` preview of that date for the chosen kid (Kid A for "Both"), the new item in today style.
- Main button "Add to the clock".
- **Edit mode** (opened from a just-once item in G8 or on the G1 clock) [proposed]:
  - Title "Edit {Name}". Main button "Save changes".
  - Under the preview, a row button 88 tall "Remove {Name}" in `lateText` bold.
    - Confirm: title "Remove {Name}?", body "It leaves the clock on {Weekday d Mon}.", buttons "Remove" (`lateText`) / "Keep".
- Validation and errors as C3, without the day rule. A start time already past today: "That time has passed" (blocking).

## C3k · Add, keyboard open [board]
- With the keyboard up (see **Keyboard** in Shared rules), the iPad keyboard covers about y 612–1032 (≈ 420 pt in landscape).
- The form card shrinks to 800 × 352 at y 148 and becomes a scroll area. It keeps the field with focus in view. **The header never moves** (main session's iPad check, 2026-11-14): the screen itself does not shift up for the keyboard; only the form card's scroll area shrinks and scrolls the focused field into view (16 above the keyboard top). The side column keeps its place; only the main button moves up as below.
- Inside it, rows are tighter: label at card x 40, controls at card x 168, rows at 20 / 136 / 248 / 360.
- Focus: the focused field gets the blue focus outline (`pickBlue`, 610 wide) and a 3 × 36 caret in `pickBlue`. Its label turns `pickBlue`.
- Side column: the preview heading only; the rows are hidden.
- "Add to the clock" moves up to y 488 (bottom 584, 28 above the keyboard). It is the only control that moves.
- Keyboard return on Name = dismiss keyboard (not submit).

## G2 · Edit an every-week item [boards G2, G2b, G2m, G3]

### Layout
- Header: "←" + "Edit {Name}", caption "Grown-ups only" (the grown-up header).
- Form: the rows listed under "Grown-up mode" → G2 (For, What, Name, When, Days, Runs, Skip school holidays; scrolling on: From, Off days, Bring, Medal). The type stays every week; turning it into just once is not offered (remove it and add it again).
- Side column, gap 16: the tabs "This day" / "Every time", then "Every {Mon and Wed}" (head), then the row button 88 "Remove every week" (body bold, `lateText`). On **This day** (G3) the side column reads "{Day d Mon} only" (head) and "Skip this day".
- Main button: `InkButton` "Save changes". On Every time it opens **G5 "Change from when?"**; on This day it saves that date only.

### Remove every week
- A confirm card pointing at the row:
  - Title: "Remove {Name} every week?"
  - Body: "It leaves {Kid A}'s clock from {Day d Mon}. Days before stay in the diary."
  - Buttons: "Remove" (`lateText` bold) / "Keep".
- After Remove: back to G8; the item is gone from the list. Past days are untouched.
- "←" with unsaved edits → "Leave without saving?" with "Keep editing" / "Leave".
- Validation and errors as C3.

---

## Navigation summary (M2)

```
A1/E1/E3 home --pencil or hold clock 2 s--> C0 lock --Face ID--> G1 Our day (kid tabs)
G1 --tap a slice--> slice card (Skip this day / Remove / Details ›) --Details ›--> G2 (item) or G4 (School), both on Every time; This day (G3) by its tab; a just-once item opens its one form with no tabs
G1 --"+"--> new slice card (just-once or every-week item)
G1 --List--> G8 --row--> G2 / G4 / C4 · G8 --Add--> C3 (Repeat: Once / Weekly / Monthly)
G1 --Settings--> G6 (kid tabs + Family)
G2 / G3 / G4 / C3 / C4 --save / remove--> back where it was opened
any grown-up screen --app backgrounded--> home
```

## New parts for M2 [proposed]
- `PieClock` (the A1 disc). Inputs:
  - slots: start, end, kind, picture, isCurrent
  - now
  - hold progress 0–1 for C0
- `ClockSlot` colour tokens (table above). They extend `CrayonPalette`.
- `NextRow` (time cell + picture 56 + title over faces; mission rows add the kid-colour hatch and "›") and `NextCard` (the same at 36 / 72): home's next list. `KidChip` (face 56 + now picture 60): the kid picker at the bottom of home.
- `KidFace` (2026-11-08, replaces `KidDot` everywhere a kid is named; the only colour-only circles left are the S1 colour swatches):
  - Layers: a `CrayonKit` crayon ring in the kid's colour (the same Shape as the progress ring at 100 %, stroke about 9 % of the box, fixed seed per kid), then the kid's face `KitIcon` centred at **86 %** of the box (the face drawing fills about 68 % of its own box, so it nearly fills the ring without touching it). The ring is a UI shape, so it is drawn in code like every other crayon UI part (roadmap rule); only the face is a kit picture.
  - Face source: a new `Kid.face: KitSlot`, seed Kid A = `kidGirl`, Kid B = `kidBoy`. S1 (M4) sets it ("Girl face" / "Boy face"); M6 can swap in the kid's own drawing later, same slot.
  - Size = the line height of the text beside it, rounded up to the 8 pt grid: **48** beside head 36 (home names, panel headers), **40** beside body 30 (tabs, rows, fields), **32** beside caption 24 (bubbles). Gap to the name: 16 beside a 48 face, 8 beside 40 / 32 (space tokens). Ring stroke is part of the picture (about 9 % of the box).
  - Kid list chips (A2 family layout): the 76 progress ring takes the place of the colour ring, with the bare face (no ring) at the same 86 %; the colour comes only from the progress arc.
  - Night: same pictures. The ring colours are the night-safe pair already (#56B4E9 / #E69F00, ≥ 6.8:1 on `night`).
  - Accessibility: one element, label = kid name; the face picture is decorative.

### CrayonKit UI parts added on the boards (2026-11-08)
UI shapes are drawn in code by `CrayonKit` (roadmap rule); only pictures are kit SVGs. Common rules: marker stroke = one wobbly pass (seeded, same look every time), round caps and joins; crayon fill = 30–35 % wash + hachure (gap 4–6, weight 2.2–2.6). Stroke widths stay fixed when a part is resized. Look reference (scripts + SVGs, not assets): `handover/crayon-ui-ref/` in the design session folder.

| Part | Geometry (in its own box) | Stroke | Colours | Sizes and use | Phase |
|---|---|---|---|---|---|
| `MarkerGlyph.chevronLeft` | 48 box: M30 10 L16 24 L30 38 | 5 | ink | back button (inside `RoundButton` 80): 40 | M2 |
| `MarkerGlyph.chevronRight` | M18 10 L32 24 L18 38 | 5 | soft #625D6E | row end "›": 28 | M2 |
| `MarkerGlyph.arrowRight` | M10 24 H38 M26 12 L38 24 L26 36 | 5 | white on ink buttons, ink or soft in text | "Missions →", "Next →": 32 after the label, gap 12; inline arrows at the text size (24 / 30 / 36) | M2 |
| `MarkerGlyph.plus` / `minus` | M24 10 V38 M10 24 H38 / M10 24 H38 | 5 | ink | stepper buttons: 40 | M2 (C3, C4) |
| `CrayonRing` (progress) | circle r 0.43 of the box | track 0.08 (paper-beige #E2D9C6); arc: wash 0.10 at 35 % + line 0.07 | kid colour | 0–100 % from 12 o'clock clockwise; kid chips 76 | M3 (missions) |
| `KidFace` ring | `CrayonRing` at 100 %, seed per kid | as above | Kid A #56B4E9, Kid B #E69F00 | see `KidFace` | M2 |
| `KidBand` (chosen kid) | rounded band r 28 with a 14 pt notch, notch toward the content it controls | soft edge line 3 in a darker tint | wash + hachure in the kid's light tint (Kid A #BFE3F7 / edge #8CCBEE, Kid B #FCD9A6 / #F2B35E) | 340 × 100 kid row (A2 family layout) | M3 |
| `NumberPlate` | rounded rect r 8 | 3 | ink line; fill white (my bus) or cream #FFF0BF (other buses) | bus numbers 64 × 36 (52 for two digits, 76 × 40 in the big bubble) | N1 |
| `CrayonCard` | rounded rect r 18 | 3.5 | ink line, white fill | small floating cards, e.g. "Shuttle at 7:20 am" | N1 |
| `CrayonPill` (status) | rounded rect r = h/2 | 3 | ink line, white fill | status chips, e.g. "Timetable times · live times are off" (48 tall) | N1 |
| Colour swatch | circle r 24 in 56 | 3 | crayon fill in the colour, ink line | S1 colour picker only | M4 |

Small marker icons that were inline SVG on the boards are now marker-drawn too: search (S3), drag handle ≡ (C5, soft), clock (was E4, retired), lock (S4, yellow crayon body). They are `MarkerGlyph` cases in the same style.

- `ConfirmCard`: small `PaperCard` with title (head), body, and two choices, main first. Two looks (user, 2026-11-15): when the main choice removes or leaves something, it is a `CardButton` (outlined paper capsule 240 × 72, text `lateText` head); otherwise an `InkButton` 240 × 72. The other choice is plain bold body text in `softText`, 72 tall. It hangs directly under the control that opened it, the matching edge aligned (left edge under "←", right edge under the S1 ×), over the dim layer; it has no tail (board C3x). **Every confirm or alert in the app is this one part** (G1d, G5, G7, "Leave without saving?", "Remove {name}?", the S-step and C5 removes): at most two buttons, the main one first; when several controls can open it (G1d: List, Settings, ←, a kid tab, a day), it sits centred over the dim layer.
- `LockOverlay` (C0 overlay and card with the state table).
- Everything else uses M1 parts:
  - Screens: `KidScreen`, `GrownupScreen`
  - Controls: `CrayonTabs`, `DayChip`, `DateChip`, `CrayonField`, `TimeField`, `IconPicker`, `CheckMark`, `InkButton`, `RoundButton`
  - Content: `ListRow`, `TodayRow`, `PaperCard`, `KidFace`, `TimeLeft`

---

## G1 · Our day: the clock and its rules [boards G1, G1c, G1d, G1e, G1f]

Edits a kid's day on the clock: the **day template** (wake-up, routines, school block, dinner, shower, sleep), with every-week and just-once items on top of it. Every slice opens the same slice card (**One card for everything on the clock**), and items reach their full form through "Details ›". The screen's frame (header, day button, List · Settings, Save, Undo / Redo) is "Grown-up mode" → G1.

### Layout
- Edit clock: `PieClock` in edit mode in the main area, centre (410, 549) (layout lines `clockCentre`), R 340, hub r 130.
  - Hour labels at R + 40; ticks at R + 4…16. Same 0:00-top, clockwise rule as A1.
- Right column: the day button (G1c), then the slice card. Each date uses its day type's template (Mon–Fri, Sat or Sun); **a weekday school holiday uses the Sun template**, so Every time on such a date changes Sun.
  - **Slice card** 472 wide (inside 424), its height hugging its content (the Fill rule):
    - picture 64 + name (head)
    - one times row "[start] → [end]": two `TimeField` 176 × 80 and the arrow 40, gap 16, with no Starts / Ends labels. The field being dragged is outlined in `pickBlue`.
    - **One card for everything on the clock** (user, 2026-11-21): a day slice (wake, meals, shower, sleep), an item (swimming, a just-once event) and School all open this same card, with the same action in the same place under the times (body bold, `lateText`): on **This day** "Skip this day" (School too, in one tap); on **Every time** "Remove" (a day slice becomes free time; an every-week or every-month item asks first with the shared ConfirmCard "Remove {Name} every week?" or "Remove {Name} every month?" / "Remove" · "Keep", centred over the dim, then its series ends from that day; on **School** "Remove" opens G7 with "At home" picked, so where the kid goes changes the one way it always does, school record included). A **just-once item** has one date, so its card has no This day / Every time tabs and one action, "Remove" (ConfirmCard "Remove {Name}?"). Remove and Skip wait for Save like every change on the clock: the confirm only guards the tap, and Undo brings the slice back until Save. Items and School add **"Details ›"** (body, `link`) under it, which opens G2 (items) or G4 (School) for days, runs, Bring and the rest. Free time has neither action. A skipped slice shows only "Bring back" (G1g).

### Drag rules
- Every boundary between two slices has a **knob on the rim**: 36 pt drawn. A tap on it is the knob's; a drag that starts on a slice in the clock ring grabs the nearest knob by angle, while a tap on the slice still picks the slice (**Sizing → Touch**, rule 2).
- **Dragging a knob moves the shared edge**: the end of one slice and the start of the next move together, so the day stays gap-free unless a slice is made free on purpose.
- **Snap**:
  - Times snap to 5 minutes.
  - Light haptic per step, a stronger one on the hour.
  - At 340 pt radius, 5 minutes is about 7.4 pt along the rim.
- **Feedback**:
  - While dragging, the knob turns `pickBlue` with a ring.
  - A dashed line stays at the old position.
  - **The hub shows the time** ("7:30 pm", title 48 `pickBlue`) between "Dinner ends" and "Shower starts" (caption). The finger covers the knob, so the time is never shown under it.
- **Limits**:
  - A slice cannot get shorter than 15 minutes. The knob stops there with a bump haptic.
  - A knob cannot cross another knob.
  - **No forced gaps** (user, 2026-11-14): a slice can always end exactly where the next one starts. A free gap shorter than 15 minutes never stays on the clock: when a drag, a typed time or a new slice would leave one, the edge snaps onto its neighbour and the two share one knob (0 gap). No 5-minute spacing is kept between slices anywhere (drag, typed time, "+", a deleted slice made free and filled again).
- **Add between two slices** (user, 2026-11-21: always visible; board G1): every shared knob (two slices that touch, not free time; an item's edges too) shows a `RoundButton` 56 "+" on its boundary line, just inside the rim (its centre 64 in from the knob), all the time; the "+" of the knob being dragged hides while it moves. When two "+" would touch, they sit on rings 56 apart: 64, 120 and 176 in from the rim. Each "+", in day order, takes the outermost ring where its drawn circle touches no earlier "+"; if no ring is free (four or more short slices in a row), that "+" hides. Overlap is measured on the drawn circle (44, its tap area): at the 13" size two "+" touch below about 37 minutes apart on the outer ring, 46 on the middle and 62 on the inner, so a 30-minute item keeps both of its "+" on two rings. Tapping "+" adds a new 30-minute item that starts at the knob and covers the first 30 minutes of the slice after it (the last 30 minutes of the slice before it when the one after is shorter than 45 minutes); the new-slice card opens with the times filled in. The item sits on top of that slice on the clock; the day template underneath stays as it is (the slice shows around the item), so removing the item gives the slice its time back. The item's two edges are knobs like any other: they drag (moving only the item's start or end, never the slice under it), and they get the "+" too, since every boundary on the clock shows one (user, 2026-11-21). 
- **School edges move like any other** (user, 2026-11-14; the padlock knobs are gone): dragging the School slice's start or end, or typing it in the slice card, changes School's hours with the one scope rule. **This day** changes that date only (a late start, an early dismissal); **Every time** asks G5 "Change from when?" and changes the Hours row of School (G4 / G6). Arrive by follows the new start and Latest keeps its grace; the trip's leave time and the medals are worked out again from them. School can still not get shorter than 15 minutes or cross another knob.
- **Tap a slice** → it becomes selected (6 pt outline) and the slice card shows it. Typing a time in the card moves the knob the same way, with the same limits.
- **Free time**:
  - "Remove" (Every time) on a day slice turns it into blank paper with a "+" in the middle. That "+" is the same part as every other "+" on the clock: `RoundButton` 56 (drawn 44), at the paper's middle angle, halfway between the hub and the rim. A tap anywhere on the blank paper does the same as the "+".
  - **Tapping "+"** (on free paper or between two slices) opens a new slice in the card. **What it becomes** (user, 2026-11-21): on **This day** a just-once item for that date; on **Every time** an every-week item on that weekday (it shows in the List too), never a change to the day template. The free-paper "+" covers the **first hour** of that free span (all of it when it is an hour or less). The rest stays free; a leftover shorter than 15 minutes joins the new slice instead. The time is prefilled; you pick a picture and a name (user review PR #24, 2026-11-09).
  - The new-slice card shows the day pictures in a grid, **4 per row** (slots 88, gap 24: 4 × 88 + 3 × 24 fills the 424 card inside; changed from 3 per row 2026-11-14, user). **Board G1f** (2026-11-14): the right-column card 472 × 572 holds, top to bottom with gap 16: This day / Every time tabs (the scope rule), the picture grid (4 × 2; the last slot is "More" for the whole kit; the picked one has the ring), a Name field 424 × 72 (filled with the picture's name, editable, max 14), and the times "{start} → {end}" (two time fields 176 × 80, the times row of the slice card). The times row shows once a picture is picked, because the slice exists only then; before that the hub already shows the times. The hub reads "New" / "{start}" / "until {end}". The slice shows on the clock as soon as a picture is picked; Undo takes it back. Every day picture can be picked, sleep included, and **the picture sets the slice kind** (sleep picture = a sleep slot, and so on). **G1f "More" card** (2026-11-22): the same `PickerPopover` content as C3 "What" (item pictures, then the flags from a new row), sized for the side column: a card **472 × 300** at the side column's x (864–1336 on the 13"), its top **8 under the More slot** (13": 556) and its bottom 16 above Save (13": 856). Inside 24 on every side. The pictures sit **4 per row** (88, gap 24: 4 × 88 + 3 × 24 = 424, the same columns as the grid under it) in a scroll area **424 × 252**: two rows (88 + 16 + 88), 16, and a **44 peek** of the third row, so the card shows there is more. The scroll indicator stays hidden. The pick ring sits inside the 88 slot, so the scroll area needs no extra margin. It covers the Name and times rows while open; picking one closes it and puts that picture, picked, in the grid's first slot.
  - Making a slice free joins it with free time on either side, so the number of slices on a template is not fixed.
  - Free time on the home clock is plain paper with no picture; the hub shows only the face, weekday and time, and the kid's chip shows the play picture.
- **Undo** steps back one change at a time (drag, typed time, skip, remove, add), back to the last save. Every change on the clock waits for Save, Skip and Remove included; Undo takes each back, one step per tap.
- **Save**: This day changes save for that date; Every time changes ask **G5 "Change from when?"** first. Leaving with unsaved changes asks first with G1d ("Save the changes?", Save · Cancel).

## C7 · School calendar: add from a photo or PDF (new 2026-11-08) [board, later]
Later (local issue 044); not in M2. Opened from the Terms row in G4 / G6.
- Left card:
  - "Found in {file name}" (head).
  - "Read on this iPad. Tick what to add; tap a row to fix it." (caption).
  - Rows 88: `CheckMark` 48, date or range (body bold, 230), title (body, ellipsis), kind (caption: event · change · holiday · other class).
  - Rows the reader is unsure of are marked and start unticked.
- Right column:
  - "Add from" with four buttons 182 × 72: "Photo", "PDF", "Paste text", "Link".
  - Summary "Adds {n} · changes {m}" (head), then two captions:
    - "Holidays hide school mornings and the bus. Every-week items set to skip holidays hide too."
    - "No Apple Intelligence on this iPad? The text is still read, and you pick the dates by hand."
  - `InkButton` "Add {n} dates".
- Reading: PDFKit / Vision `RecognizeDocumentsRequest` → Foundation Models `@Generable` items behind `ScheduleExtractor`.
  - When `SystemLanguageModel.availability` is not available, the rows are empty date fields prefilled with the recognised text lines.
  - This is the only feature that needs Apple Intelligence.
