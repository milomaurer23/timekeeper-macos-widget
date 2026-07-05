# Timekeeper — macOS Menu Bar Punch Clock + Dashboard

A dead-simple time tracker that lives in your macOS menu bar, inspired by UC Berkeley's CalTime system. Includes a full dashboard for viewing, filtering, and importing/exporting timecard data.

**Status:** ✅ Phase 1-2 complete (MVP + Dashboard + CSV)

## Features

### Menu Bar (Always Visible)
- **Live timer** — Shows `⏱ H:MM:SS` elapsed time when clocked in, clock icon when out
- **One-tap punch** — Green "Punch In" / Red "Punch Out" button
- **Today's entries** — All punch pairs (in/out times) for today
- **Daily total** — Running sum of hours worked today
- **Dashboard shortcut** — Quick access to full timecard

### Dashboard Window (Cmd+Shift+D)
- **Biweekly pay-period view** — Navigate between pay periods, see totals
- **Entry table** — All entries with date, in/out times, hours, delete button
- **CSV export** — Export all entries to CSV for payroll/personal records
- **CSV import** — Import historical data from other timekeeping systems
- **Period stats** — Total hours & entry count for selected pay period

## Build & Run

1. Open `Timekeeper.xcodeproj` in Xcode
2. Press Cmd+R to build and run

Two ways to use:
- **Menu bar** — Quick punch in/out (default, always visible)
- **Dashboard** — Press Cmd+Shift+D or click "Dashboard" button in menu

## CSV Format

Import/export uses this format:
```
Date,Clock In,Clock Out,Duration (Hours),Notes
2024-01-15,09:00:00,17:30:00,8.50,Project Alpha
```

## Data

All entries stored locally: `~/Library/Application Support/com.vibecodingprojects.timekeeper/`

See [PLAN.md](./PLAN.md) for architecture details.

## Next: Phase 3-4

- **Phase 3** — Edit past entries, notes per entry, advanced filtering
- **Phase 4** — Launch at login, reminders, read-only WidgetKit widget
