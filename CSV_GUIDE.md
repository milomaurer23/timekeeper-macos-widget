# CSV Import/Export Guide — Timekeeper

## Overview

Timekeeper stores all your time entries in a local database. You can **export** to CSV (for backup/payroll) and **import** to load historical data from other systems.

---

## CSV Format

```
Date,Clock In,Clock Out,Duration (Hours),Notes
2024-01-15,09:00:00,17:30:00,8.50,Project Alpha - frontend
2024-01-15,18:00:00,19:30:00,1.50,Overtime meeting
2024-01-16,08:45:00,17:00:00,8.25,Project Beta - testing
```

### Column Details

| Column | Format | Required? | Example |
|---|---|---|---|
| **Date** | `YYYY-MM-DD` | Yes | `2024-01-15` |
| **Clock In** | `HH:MM:SS` (24-hour) | Yes | `09:00:00` |
| **Clock Out** | `HH:MM:SS` (24-hour) | No* | `17:30:00` |
| **Duration** | Decimal hours | Ignored on import | `8.50` |
| **Notes** | Any text | No | `Project Alpha` |

*If Clock Out is empty, entry is treated as "currently clocked in" (use with caution on import).

---

## Exporting Data

### From Dashboard

1. Open Timekeeper Dashboard (Cmd+Shift+D or click "Dashboard" in menu)
2. Navigate to the pay period you want to export
3. Click **"Export CSV"** button (bottom left)
4. Choose where to save the file
5. File saved as `timekeeper_export.csv`

### To Use the Export

- **Payroll:** Send to HR/accounting with employee name & period
- **Backup:** Store in Drive/Dropbox for safekeeping
- **Spreadsheet:** Open in Excel/Sheets for analysis
- **Sync:** Import into another system

---

## Importing Data

### Use Cases

1. **Migrate from another system** (CalTime, Toggl, Harvest, etc.)
2. **Restore from backup** after reinstalling
3. **Bulk-add** historical entries you forgot to log
4. **Consolidate** time from multiple devices

### Steps

1. Prepare your CSV file (use format above)
2. Open Timekeeper Dashboard (Cmd+Shift+D)
3. Click **"Import CSV"** button
4. Select your CSV file
5. Wait for "Import Complete" dialog
6. Check results: shows number imported + any errors

### Example: Convert from CalTime

If you export from CalTime, you'll get something like:
```
Date,Start Time,End Time,Hours
01/15/2024,9:00 AM,5:30 PM,8.50
```

**Convert to Timekeeper format:**
```
Date,Clock In,Clock Out,Duration (Hours),Notes
2024-01-15,09:00:00,17:30:00,8.50,Imported from CalTime
```

(Use Find & Replace in a text editor to speed this up)

---

## Handling Errors

### Common Import Issues

**"Invalid date/time on line 5"**
- Check format: Date must be `YYYY-MM-DD`, times must be `HH:MM:SS`
- No spaces around colons in times

**"Missing clock in on line 7"**
- Every entry needs at least `Date` and `Clock In` columns

**"X entries imported, 3 errors"**
- Some rows failed to parse; check the line numbers and reformat

### Tips

- Use a plain text editor (TextEdit, VS Code) not Word
- Test on one entry first before bulk import
- Keep a backup of your CSV before importing to Timekeeper
- Check the dashboard after import to verify entries loaded correctly

---

## Advanced: Batch Add with CSV

If you want to add 20 entries at once:

1. Create a CSV file with all entries
2. Test it imports correctly (you'll see the import count)
3. Entries are added to the database immediately
4. View them in Dashboard to confirm

**Example: Backfill last week's hours**

```
Date,Clock In,Clock Out,Duration (Hours),Notes
2024-01-08,09:00:00,17:00:00,8.00,Monday - backfill
2024-01-09,09:00:00,17:30:00,8.50,Tuesday - backfill
2024-01-10,08:45:00,17:15:00,8.50,Wednesday - backfill
2024-01-11,09:00:00,17:00:00,8.00,Thursday - backfill
2024-01-12,09:00:00,16:30:00,7.50,Friday - backfill
```

→ Import this file → All 5 days appear in dashboard instantly.

---

## Privacy & Security

- ✅ All CSV files are stored locally on your Mac
- ✅ Timekeeper never sends data to the cloud
- ✅ You own your time data — export anytime
- ✅ No account required, no login

---

## Troubleshooting

**Import says "0 entries imported"**
- Did you include the header row (`Date,Clock In,...`)?
- Are there blank lines at the end of the file?
- Try removing and re-adding the header

**Times are off by an hour after import**
- Make sure times use 24-hour format (09:00 not 9:00 AM)
- Check your system timezone — imports use local time

**Can't find the exported file**
- Check your Downloads folder (Cmd+Shift+D opens Finder downloads)
- Save dialog defaults to Downloads; you can change this

---

## Template

Copy this into a text file, fill in your data, and import:

```
Date,Clock In,Clock Out,Duration (Hours),Notes
YYYY-MM-DD,HH:MM:SS,HH:MM:SS,0.0,
YYYY-MM-DD,HH:MM:SS,HH:MM:SS,0.0,
YYYY-MM-DD,HH:MM:SS,HH:MM:SS,0.0,
```

Save as `my_entries.csv` and import to Timekeeper.

---

**Questions?** The entries are stored locally in `~/Library/Application Support/com.vibecodingprojects.timekeeper/`. You can always export and examine the data yourself.
