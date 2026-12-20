# Ticket 4 — HR staff report script

## 1. What was asked

> From: Aliya B. (HR)  
> Subject: staff list  
>
> Attached is our staff list. I need it by department with totals, and some people are in there twice I think. Also the names look strange in some places. Could you just clean it up? We will need this every month from now on.

## 2. What was actually needed

**What the request left out (and where a literal "just clean it up" fix fails):**
- **Monthly automation instead of a one-off Excel edit:** "We will need this every month from now on" means editing the spreadsheet by hand is the wrong solution. The job requires a reusable, parameterized PowerShell script (`-InputPath`, `-OutputDir`) with no hardcoded paths so it works on future monthly exports and on any machine.
- **"Totals" is ambiguous:** The request asks for the list "by department with totals" without specifying whether totals mean headcount, total salary payroll, or flagged record counts. Both headcount and salary sums (in KZT) are needed for an HR/finance overview.
- **More than just "strange names" and duplicates:** Inspecting `staff-raw.csv` shows inconsistent department spellings (`it`, `i.t.`, `information technology`, `fin`, `ops`, `human resources`), four mixed date formats (`yyyy-MM-dd`, `dd.MM.yyyy`, `M/d/yyyy`, `d/M/yyyy`), extra whitespace, mixed email casing, and Kazakh Cyrillic characters (`Ә`, `Ғ`, `Қ`, `Ң`, `Ө`, `Ұ`, `Ү`, `І`) that corrupt if UTF-8 encoding is not enforced.
- **Unrepairable records:** Four rows have missing or impossible data (`1039` missing `Email`, `1040` missing `Department`, `1041` missing `FullName`, and `1042` with impossible date `31.02.2023`). Silently deleting them hides real employees and payroll costs; leaving them unflagged hides broken HR records.
- **Operational usability:** A repeatable tool needs built-in `Get-Help` documentation and clean failure behavior (a clear error message and exit code `1` when the input file is missing, rather than a raw stack trace).

**What I would have asked the requester, and what I assumed instead:**
1. *Duplicate rule:* "How do we identify the same person (by email or name), and when duplicates differ, which row should we keep?"
   - **Assumed:** Deduplicate by non-empty normalized (trimmed, lowercased) `Email`, keeping the **first occurrence**. Rows with an empty email (`1039`) are never merged together and are flagged for review.
2. *Meaning of "totals" and deliverables:* "Do you need headcount totals, salary totals, or both — and in what format?"
   - **Assumed:** Deliver both a clean machine-readable CSV (`output/staff-clean.csv`) for downstream systems and a readable HTML report (`output/staff-report.html`) grouped by department showing headcount, flagged count, and total KZT salary.
3. *Handling broken rows:* "Should records with missing fields or invalid dates like `31.02.2023` be excluded from the report or kept?"
   - **Assumed:** Keep all unique records without guessing missing values. Add `NeedsReview` (`True`/`False`) and `IssueReason` columns in the CSV, group missing departments under `UNASSIGNED`, highlight flagged rows in yellow in the HTML report, and include valid numeric salaries in department totals.
4. *Date and department standards:* "Are slash dates `M/d/yyyy` or `d/M/yyyy`, and what are the official department names?"
   - **Assumed:** Standardize valid dates to ISO `yyyy-MM-dd` (parsing `yyyy-MM-dd`, `dd.MM.yyyy`, `M/d/yyyy`, `d/M/yyyy` via `InvariantCulture`) and map department variants into five canonical names: `IT`, `HR`, `Finance`, `Operations`, and `Sales` (plus `UNASSIGNED`).

## 3. What I did

1. Created `Build-StaffReport.ps1` with `[CmdletBinding()]`, mandatory `-InputPath` and `-OutputDir` parameters, and comment-based help (`.SYNOPSIS`, `.DESCRIPTION`, `.PARAMETER`, `.EXAMPLE`).
2. Added input path validation (`Test-Path -Path $InputPath -PathType Leaf`) that writes a clean error message and exits with code `1` when the file is missing, and automatic creation of `-OutputDir`.
3. Read `input/staff-raw.csv` (kept unmodified) in UTF-8, trimmed/collapsed extra spaces, normalized `FullName` to Title Case, lowercased `Email`, and mapped department variants using a lookup hashtable.
4. Deduplicated rows by non-empty normalized email, removing 5 duplicates out of 47 input rows (leaving 42 unique rows).
5. Validated `HireDate` using `[datetime]::TryParseExact` and `Salary` using `[int]::TryParse`, flagging 4 unrepairable rows (`1039`, `1040`, `1041`, `1042`) with `NeedsReview = True` and specific `IssueReason` values.
6. Generated `output/staff-clean.csv` (UTF-8) and `output/staff-report.html` with KPI summary cards, a department totals table, and per-department staff tables with yellow highlighting on flagged rows.
7. Captured verification logs for `Get-Help`, missing-file handling, and execution on a partner's machine running PowerShell 7.7.1.

## 4. Evidence

- **Generated outputs (`output/`):**
  - `output/staff-clean.csv` — 42 unique normalized records (38 valid, 4 flagged with `NeedsReview` and `IssueReason`).
  - `output/staff-report.html` — Department report showing `Rows in: 47`, `Duplicates removed: 5`, `Unique rows: 42`, `Valid rows: 38`, `Flagged for review: 4`, and per-department headcount and KZT salary totals.
- **Verification logs (`evidence/`):**
  - `evidence/get-help-output.txt` — Output of `Get-Help .\Build-StaffReport.ps1 -Full` verifying built-in documentation and parameter descriptions.
  - `evidence/missing-file-error.txt` — Output when running against `.\input\does-not-exist.csv`, verifying the clean error message and `EXIT_CODE=1`.
  - `evidence/run-on-another-machine.txt` — Execution log from a partner's machine (`C:\Users\Админ\Desktop\test-ticket4`, PowerShell `7.7.1`) confirming portability and identical output counts.

## 5. What I would do differently

1. **Wrap filtered pipeline counts in `@(...)` for Windows PowerShell 5.1 compatibility:** In `Build-StaffReport.ps1`, `($group.Group \vert{} Where-Object {$_.NeedsReview }).Count` evaluates to `$null` (producing a blank cell instead of `1` in the HTML Department Totals table) on Windows PowerShell 5.1 when a department has exactly one flagged row, because a single scalar object does not return `.Count = 1` without an array subexpression. Wrapping it in `@(...)` makes the count consistent across PS 5.1 and PS 7+. 2. **Handle `-NoTypeInformation` conditionally across PowerShell versions:** Running on PowerShell 7.7.1 produced an obsolescence warning for `Export-Csv -NoTypeInformation` (needed in PS 5.1 to prevent `#TYPE` headers, redundant in PS 7+). Passing `-NoTypeInformation` only when `$PSVersionTable.PSVersion.Major -lt 6` would avoid warnings on newer runtimes.
3. **Export removed duplicates to a separate audit file:** Instead of silently skipping duplicate emails after counting them, writing skipped rows to `duplicates-removed.csv` (especially if salary or position differs between duplicate entries) would let HR verify nothing important was discarded.
