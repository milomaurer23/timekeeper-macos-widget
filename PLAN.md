# Timekeeper — macOS Punch Clock Widget

A menu-bar based time tracking app for macOS, modeled on UC Berkeley's **CalTime**
system: punch in/out, automatic entry logging, daily totals, and biweekly
pay-period summaries (timecard view).

Sources on CalTime behavior used as reference:
- [About CalTime](https://caltime.berkeley.edu/about)
- [Real-time employees: Punching in and out](https://caltime.berkeley.edu/faqs/real-time-employees-punching-and-out-real-time)
- [Time Reporting System (TRS)](https://caltime.berkeley.edu/timekeeping-replacement-project/time-reporting-system-trs)

CalTime's core UX we're borrowing:
- One-tap **Punch** (clock in / clock out toggle)
- A **Timecard** view: rows per day, columns for in/out times and daily total
- A **Current Pay Period** selector showing biweekly totals (incl. overtime)
- Automatic meal-break style adjustments are out of scope for v1 (can add later)

---

## 1. Platform & Architecture Decision

**Recommendation: Native SwiftUI menu-bar app (`MenuBarExtra`), macOS 13+**

Why not a true WidgetKit desktop widget:
- WidgetKit widgets (Notification Center / desktop widgets) are mostly
  **read-only snapshots** refreshed on a timeline — they can't reliably handle
  a stateful "punch in/out" button with instant feedback without heavy
  App Intent plumbing.
- A `MenuBarExtra` app gives a persistent menu-bar icon, an instant-toggle
  punch button, live elapsed-time display, and a dropdown timecard — all the
  things CalTime's UI does — with a much simpler build.

**Stretch goal (Phase 4):** add a companion WidgetKit widget (Notification
Center / desktop) that shows "Clocked in — 2h 14m" as a read-only glance,
driven by the same data store via an App Group.

### Tech Stack
| Layer | Choice |
|---|---|
| UI | SwiftUI, `MenuBarExtra` (macOS 13+) |
| Persistence | SwiftData (or Core Data if SwiftData feels limiting) |
| State | `@Observable` view model, `AppStorage` for small prefs |
| Notifications | `UserNotifications` for optional reminders ("Still clocked in?") |
| Export | CSV export via `FileExporter` |
| Optional widget | WidgetKit extension target + shared App Group container |

---

## 2. Data Model

```swift
@Model
final class TimeEntry {
    var id: UUID
    var clockIn: Date
    var clockOut: Date?       // nil while currently punched in
    var note: String?         // optional label, e.g. "Project X"

    var duration: TimeInterval {
        (clockOut ?? .now).timeIntervalSince(clockIn)
    }
}
```

- One open entry (`clockOut == nil`) at a time = "currently punched in" state.
- Edits/corrections: allow editing `clockIn`/`clockOut` on past entries
  (CalTime calls this a "Timekeeping Edit Request").

---

## 3. Pay Period Logic (Biweekly, CalTime-style)

- CalTime's biweekly pay periods are fixed 14-day cycles anchored to a known
  start date (Sundays, per UC payroll calendar).
- Store one **anchor date** (configurable in Settings) representing the start
  of pay period #1.
- Compute the current pay period as:
  ```
  daysSinceAnchor = today - anchorDate
  periodIndex = floor(daysSinceAnchor / 14)
  periodStart = anchorDate + periodIndex * 14 days
  periodEnd = periodStart + 13 days
  ```
- Group `TimeEntry` rows by calendar day within `[periodStart, periodEnd]`,
  sum durations per day, and sum all for the period total.
- Flag overtime: daily > 8h or period total > 80h (configurable thresholds,
  since UC OT rules vary by employee type).

---

## 4. UI Screens

### A. Menu Bar Icon
- Shows a clock icon; when punched in, shows live elapsed time
  (e.g. "⏱ 2:14:33") updating every second/minute.
- Click opens the dropdown panel.

### B. Dropdown Panel (`MenuBarExtra` content)
1. **Punch button** — big toggle: "Punch In" / "Punch Out", shows current
   status and elapsed time since last punch.
2. **Today summary** — total hours worked today, list of today's punch
   segments (in/out pairs).
3. **Biweekly Timecard** — table view:
   | Date | In | Out | Hours |
   with a totals row, matching CalTime's "Timecard" tab. Pay-period
   navigation arrows (prev/next period).
4. **Footer** — buttons for "Edit Entries" (opens a window) and "Export CSV".

### C. Entry Editor Window
- Full list of all entries (searchable/filterable by date range).
- Add manual entry, edit clock in/out times, delete entry, add notes.
- This is the "database of entries" the user asked for.

### D. Settings Window
- Pay period anchor date
- Daily/period overtime thresholds
- Idle/reminder notifications ("You've been clocked in for 8 hours")
- Launch at login toggle

---

## 5. Build Phases

### Phase 1 — Core punch clock (MVP)
- Xcode project, `MenuBarExtra` app target
- SwiftData model + local store
- Punch in/out button with live timer in menu bar
- Today's entries list

### Phase 2 — Timecard & biweekly view
- Pay period calculation logic + anchor date setting
- Biweekly table view (per-day rows + totals, like CalTime Timecard)
- Pay period navigation (prev/next)

### Phase 3 — Entry management & export
- Entry editor window (add/edit/delete past entries, notes)
- CSV export for payroll/personal records
- Overtime flags/highlighting

### Phase 4 — Polish & extras
- Launch-at-login (via `SMAppService`)
- Optional reminder notifications (forgot to punch out)
- Optional read-only WidgetKit desktop/Notification Center widget
- App icon, menu bar icon refinements, dark/light mode polish

---

## 6. Next Steps

1. Confirm: macOS-only menu bar app is the right form factor (vs. a true
   desktop widget).
2. Create Xcode project skeleton (`MenuBarExtra` app, SwiftData model).
3. Implement Phase 1 (punch in/out + live timer + today list) and test on
   device before moving to Phase 2.
