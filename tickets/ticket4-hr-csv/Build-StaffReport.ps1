<#
.SYNOPSIS
    Cleans the HR staff CSV export and generates a department report.
.DESCRIPTION
    Imports a raw HR CSV file, normalises names, emails, department names, and dates,
    removes duplicate records by normalised email, flags unrepairable rows instead of
    dropping them, writes staff-clean.csv and staff-report.html, and prints a summary.
.PARAMETER InputPath
    Path to the source raw CSV file.
.PARAMETER OutputDir
    Directory where staff-clean.csv and staff-report.html will be saved.
.EXAMPLE
    .\Build-StaffReport.ps1 -InputPath .\input\staff-raw.csv -OutputDir .\output
#>
[CmdletBinding()]
param(
    [Parameter(Mandatory = $true)]
    [string]$InputPath,

    [Parameter(Mandatory = $true)]
    [string]$OutputDir
)

if (-not (Test-Path -Path $InputPath -PathType Leaf)) {
    Write-Error "Input file not found: $InputPath"
    exit 1
}

if (-not (Test-Path -Path $OutputDir)) {
    New-Item -Path $OutputDir -ItemType Directory -Force | Out-Null
}

$rawRows = @(Import-Csv -Path $InputPath -Encoding UTF8)
$rowsIn = $rawRows.Count

$departmentMap = @{
    'it'                     = 'IT'
    'i.t.'                   = 'IT'
    'information technology' = 'IT'
    'hr'                     = 'HR'
    'human resources'        = 'HR'
    'fin'                    = 'Finance'
    'finance'                = 'Finance'
    'ops'                    = 'Operations'
    'operations'             = 'Operations'
    'sales'                  = 'Sales'
}

$textInfo = [System.Globalization.CultureInfo]::InvariantCulture.TextInfo
$dateFormats = [string[]]@('yyyy-MM-dd', 'dd.MM.yyyy', 'M/d/yyyy', 'd/M/yyyy')
$culture = [System.Globalization.CultureInfo]::InvariantCulture

$seenEmails = @{}
$cleanedRows = New-Object System.Collections.Generic.List[object]
$duplicatesRemoved = 0
$flaggedCount = 0

foreach ($row in $rawRows) {
    $id = ([string]$row.EmployeeID).Trim()
    $rawName = (([string]$row.FullName).Trim() -replace '\s+', ' ')
    $email = ([string]$row.Email).Trim().ToLowerInvariant()
    $rawDept = (([string]$row.Department).Trim() -replace '\s+', ' ')
    $position = (([string]$row.Position).Trim() -replace '\s+', ' ')
    $rawDate = ([string]$row.HireDate).Trim()
    $rawSalary = ([string]$row.Salary).Trim()

    $fullName = if ($rawName) { $textInfo.ToTitleCase($rawName.ToLowerInvariant()) } else { '' }

    $deptKey = $rawDept.ToLowerInvariant()
    $department = if ($departmentMap.ContainsKey($deptKey)) {
        $departmentMap[$deptKey]
    } else {
        $rawDept
    }

    # Deduplicate by non-empty normalised email (keep first occurrence)
    if ($email -ne '') {
        if ($seenEmails.ContainsKey($email)) {
            $duplicatesRemoved++
            continue
        }
        $seenEmails[$email] = $true
    }

    $parsedDate = [datetime]::MinValue
    $dateOk = [datetime]::TryParseExact(
        $rawDate,
        $dateFormats,
        $culture,
        [System.Globalization.DateTimeStyles]::None,
        [ref]$parsedDate
    )
    $hireDate = if ($dateOk) { $parsedDate.ToString('yyyy-MM-dd') } else { $rawDate }

    $salaryValue = 0
    $salaryOk = [int]::TryParse($rawSalary, [ref]$salaryValue) -and ($salaryValue -ge 0)

    $issues = New-Object System.Collections.Generic.List[string]
    if (-not $fullName)   { $issues.Add('Missing FullName') }
    if (-not $email)      { $issues.Add('Missing Email') }
    if (-not $department) { $issues.Add('Missing Department') }
    if (-not $dateOk)     { $issues.Add("Invalid HireDate ($rawDate)") }
    if (-not $salaryOk)   { $issues.Add("Invalid Salary ($rawSalary)") }

    $needsReview = $issues.Count -gt 0
    if ($needsReview) { $flaggedCount++ }

    $cleanedRows.Add([PSCustomObject]@{
        EmployeeID  = $id
        FullName    = $fullName
        Email       = $email
        Department  = if ($department) { $department } else { 'UNASSIGNED' }
        Position    = $position
        HireDate    = $hireDate
        Salary      = if ($salaryOk) { $salaryValue } else { $rawSalary }
        NeedsReview = $needsReview
        IssueReason = ($issues -join '; ')
    })
}

$cleanCsvPath = Join-Path -Path $OutputDir -ChildPath 'staff-clean.csv'
$reportHtmlPath = Join-Path -Path $OutputDir -ChildPath 'staff-report.html'

$cleanedRows | Export-Csv -Path $cleanCsvPath -NoTypeInformation -Encoding UTF8

# Build HTML summary and grouped tables
$validTotal = ($cleanedRows | Where-Object { -not $_.NeedsReview }).Count
$groups = $cleanedRows | Group-Object -Property Department | Sort-Object -Property Name

$deptSections = New-Object System.Text.StringBuilder
$summaryRows = New-Object System.Text.StringBuilder

foreach ($group in $groups) {
    $groupSalarySum = ($group.Group | Where-Object { $_.Salary -is [int] } | Measure-Object -Property Salary -Sum).Sum
    if (-not $groupSalarySum) { $groupSalarySum = 0 }
    $groupFlagged = ($group.Group | Where-Object { $_.NeedsReview }).Count

    [void]$summaryRows.AppendLine("<tr><td>$([System.Net.WebUtility]::HtmlEncode($group.Name))</td><td>$($group.Count)</td><td>$groupFlagged</td><td>$('{0:N0}' -f $groupSalarySum) KZT</td></tr>")

    $tableRows = New-Object System.Text.StringBuilder
    foreach ($emp in ($group.Group | Sort-Object -Property EmployeeID)) {
        $rowClass = if ($emp.NeedsReview) { ' class="flagged"' } else { '' }
        $salaryText = if ($emp.Salary -is [int]) { '{0:N0}' -f $emp.Salary } else { [System.Net.WebUtility]::HtmlEncode([string]$emp.Salary) }
        [void]$tableRows.AppendLine(
            "<tr$rowClass>" +
            "<td>$([System.Net.WebUtility]::HtmlEncode($emp.EmployeeID))</td>" +
            "<td>$([System.Net.WebUtility]::HtmlEncode($emp.FullName))</td>" +
            "<td>$([System.Net.WebUtility]::HtmlEncode($emp.Email))</td>" +
            "<td>$([System.Net.WebUtility]::HtmlEncode($emp.Position))</td>" +
            "<td>$([System.Net.WebUtility]::HtmlEncode($emp.HireDate))</td>" +
            "<td>$salaryText</td>" +
            "<td>$([System.Net.WebUtility]::HtmlEncode($emp.IssueReason))</td>" +
            "</tr>"
        )
    }

    [void]$deptSections.AppendLine(@"
<h2>$([System.Net.WebUtility]::HtmlEncode($group.Name)) ($($group.Count) staff, total $('{0:N0}' -f $groupSalarySum) KZT)</h2>
<table>
  <thead>
    <tr><th>ID</th><th>Full Name</th><th>Email</th><th>Position</th><th>Hire Date</th><th>Salary (KZT)</th><th>Review Issue</th></tr>
  </thead>
  <tbody>
$($tableRows.ToString())
  </tbody>
</table>
"@)
}

$generatedAt = (Get-Date).ToString('yyyy-MM-dd HH:mm:ss')
$html = @"
<!DOCTYPE html>
<html lang="en">
<head>
  <meta charset="UTF-8">
  <title>HR Staff Report</title>
  <style>
    body { font-family: Segoe UI, Arial, sans-serif; margin: 24px; color: #222; }
    h1 { margin-bottom: 4px; }
    .meta { color: #555; margin-bottom: 20px; }
    table { border-collapse: collapse; width: 100%; margin-bottom: 24px; font-size: 14px; }
    th, td { border: 1px solid #ccc; padding: 6px 10px; text-align: left; }
    th { background: #f2f4f7; }
    tr.flagged { background: #fff3cd; }
    .kpi { display: flex; gap: 16px; margin-bottom: 20px; }
    .card { border: 1px solid #ddd; padding: 10px 16px; border-radius: 6px; background: #fafafa; }
  </style>
</head>
<body>
  <h1>HR Staff Report by Department</h1>
  <p class="meta">Generated: $generatedAt</p>
  <div class="kpi">
    <div class="card"><strong>Rows in:</strong> $rowsIn</div>
    <div class="card"><strong>Duplicates removed:</strong> $duplicatesRemoved</div>
    <div class="card"><strong>Unique rows:</strong> $($cleanedRows.Count)</div>
    <div class="card"><strong>Valid rows:</strong> $validTotal</div>
    <div class="card"><strong>Flagged for review:</strong> $flaggedCount</div>
  </div>
  <h2>Department Totals</h2>
  <table>
    <thead>
      <tr><th>Department</th><th>Headcount</th><th>Flagged</th><th>Total Salary</th></tr>
    </thead>
    <tbody>
$($summaryRows.ToString())
    </tbody>
  </table>
$($deptSections.ToString())
</body>
</html>
"@

Set-Content -Path $reportHtmlPath -Value $html -Encoding UTF8

Write-Output "=== Staff Report Summary ==="
Write-Output "Rows in:                  $rowsIn"
Write-Output "Duplicates removed:       $duplicatesRemoved"
Write-Output "Unique rows exported:     $($cleanedRows.Count)"
Write-Output "Flagged as unrepairable:  $flaggedCount"
Write-Output "Clean CSV:                $cleanCsvPath"
Write-Output "HTML report:              $reportHtmlPath"