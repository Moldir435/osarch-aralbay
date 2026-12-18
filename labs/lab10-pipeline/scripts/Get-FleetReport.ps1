# --- Шаг 1: живые данные этой машины ---
$os = Get-CimInstance Win32_OperatingSystem
$cs = Get-CimInstance Win32_ComputerSystem
$disk = Get-CimInstance Win32_LogicalDisk -Filter "DeviceID='C:'"

$live = [PSCustomObject]@{
    Hostname   = $env:COMPUTERNAME
    OS         = "$($os.Caption) $($os.Version)"
    MemoryGB   = [math]::Round($cs.TotalPhysicalMemory / 1GB, 1).ToString([cultureinfo]::InvariantCulture)
    FreeDiskGB = [math]::Round($disk.FreeSpace / 1GB, 1).ToString([cultureinfo]::InvariantCulture)
    UptimeDays = [math]::Round((Get-Uptime).TotalDays, 1).ToString([cultureinfo]::InvariantCulture)
    LastUser   = ($cs.UserName -split '\\')[-1]
    ReportedAt = Get-Date -Format 'yyyy-MM-dd HH:mm'
}

# --- Шаг 3: очистка (часть 1) ---
$staffPath = Join-Path $PSScriptRoot '..\input\staff.csv'
$staff = Import-Csv $staffPath

$deptMap = @{
    'it' = 'IT'; 'i.t.' = 'IT'; 'information technology' = 'IT'
    'fin' = 'Finance'; 'finance' = 'Finance'
    'hr' = 'HR'; 'human resources' = 'HR'
    'sales' = 'Sales'
    'logistics' = 'Logistics'
}

foreach ($p in $staff) {
    foreach ($prop in $p.PSObject.Properties) {
        $prop.Value = "$($prop.Value)".Trim()
    }
    $p.Email = $p.Email.ToLower()
    $key = $p.Department.ToLower()
    if ($deptMap.ContainsKey($key)) { $p.Department = $deptMap[$key] }
}

# --- Шаг 3: очистка (часть 2): даты ---
$ci = [cultureinfo]::InvariantCulture
$dateFormats = [string[]]@('yyyy-MM-dd', 'dd.MM.yyyy')

foreach ($p in $staff) {
    $p | Add-Member -NotePropertyName Issue -NotePropertyValue ''
    if ($p.HireDate) {
        $d = [datetime]::MinValue
        if ([datetime]::TryParseExact($p.HireDate, $dateFormats, $ci, 'None', [ref]$d)) {
            $p.HireDate = $d.ToString('yyyy-MM-dd', $ci)
        } else {
            $p.Issue = "unreadable HireDate '$($p.HireDate)'"
        }
    }
}

# --- Шаг 3: очистка (часть 3): пустые обязательные поля ---
$required = 'EmployeeId', 'FullName', 'Department', 'HireDate', 'Hostname'

foreach ($p in $staff) {
    foreach ($field in $required) {
        if (-not $p.$field) {
            $reason = "empty $field"
            if ($p.Issue) { $p.Issue = "$($p.Issue); $reason" } else { $p.Issue = $reason }
        }
    }
}

# --- Шаг 3: очистка (часть 4): дубли ---
$rowsIn = $staff.Count
$seen = @{}
$unique = foreach ($p in $staff) {
    if (-not $p.EmployeeId) { $p; continue }
    if ($seen.ContainsKey($p.EmployeeId)) { continue }
    $seen[$p.EmployeeId] = $true
    $p
}
$duplicatesRemoved = $rowsIn - @($unique).Count
$staff = @($unique)

# --- Шаг 4: соединение с машинами ---
$inventory = Import-Csv (Join-Path $PSScriptRoot '..\input\inventory.csv')

$machines = @{}
foreach ($m in $inventory) { $machines[$m.Hostname.Trim()] = $m }
$machines[$live.Hostname] = $live   # живые данные заменяют запись из inventory

foreach ($p in $staff) {
    $m = $null
    if ($p.Hostname) { $m = $machines[$p.Hostname] }

    $p | Add-Member -NotePropertyName OS -NotePropertyValue $(if ($m) { $m.OS } else { '' })
    $p | Add-Member -NotePropertyName MemoryGB -NotePropertyValue $(if ($m) { $m.MemoryGB } else { '' })
    $p | Add-Member -NotePropertyName FreeDiskGB -NotePropertyValue $(if ($m) { $m.FreeDiskGB } else { '' })
    $p | Add-Member -NotePropertyName UptimeDays -NotePropertyValue $(if ($m) { $m.UptimeDays } else { '' })

    if ($p.Hostname -and -not $m) {
        $reason = 'no machine report'
        if ($p.Issue) { $p.Issue = "$($p.Issue); $reason" } else { $p.Issue = $reason }
    }
}

# --- Шаг 5: статус и экспорт CSV ---
foreach ($p in $staff) {
    $status = if ($p.Issue) { 'FLAGGED' } else { 'OK' }
    $p | Add-Member -NotePropertyName Status -NotePropertyValue $status
}

$columns = 'EmployeeId','FullName','Department','Email','Hostname','HireDate',
           'OS','MemoryGB','FreeDiskGB','UptimeDays','Status','Issue'

$sorted = $staff | Sort-Object Department, FullName
$outDir = Join-Path $PSScriptRoot '..\output'
$sorted | Select-Object $columns |
    Export-Csv (Join-Path $outDir 'fleet-clean.csv') -Encoding utf8BOM

$flagged = @($staff | Where-Object Status -eq 'FLAGGED').Count
$ok = @($staff | Where-Object Status -eq 'OK').Count
"In: $rowsIn  OK: $ok  Flagged: $flagged  Duplicates: $duplicatesRemoved"

# --- Шаг 4 (продолжение): списки для отчёта ---
$needsAttention = @($machines.Values |
    Where-Object { [double]$_.FreeDiskGB -lt 10 -or [double]$_.UptimeDays -gt 30 } |
    Sort-Object Hostname)

$ownerHosts = @($staff | ForEach-Object { $_.Hostname })
$ownerless = @($inventory | Where-Object { $_.Hostname.Trim() -notin $ownerHosts } | Sort-Object Hostname)

# --- Шаг 5: HTML-отчёт ---
$cols = 'EmployeeId','FullName','Email','Hostname','HireDate','OS','FreeDiskGB','UptimeDays','Status'
$parts = @()

$parts += "<h2>Summary</h2><ul><li>Rows in: $rowsIn</li><li>Duplicates removed: $duplicatesRemoved</li><li>Rows flagged: $flagged</li><li>Rows OK: $ok</li></ul>"

foreach ($g in ($staff | Group-Object Department | Sort-Object Name)) {
    $name = if ($g.Name) { $g.Name } else { '(no department)' }
    $parts += "<h2>$name ($($g.Count))</h2>"
    $parts += ($g.Group | Sort-Object FullName | Select-Object $cols | ConvertTo-Html -Fragment)
}

$parts += "<h2>Needs attention ($($needsAttention.Count))</h2>"
$parts += ($needsAttention | Select-Object Hostname, OS, FreeDiskGB, UptimeDays | ConvertTo-Html -Fragment)

$parts += "<h2>Machines with no owner ($($ownerless.Count))</h2>"
$parts += ($ownerless | Select-Object Hostname, OS, LastUser | ConvertTo-Html -Fragment)

$flaggedRows = @($staff | Where-Object Status -eq 'FLAGGED')
$parts += "<h2>Flagged rows ($($flaggedRows.Count))</h2>"
$parts += ($flaggedRows | Select-Object EmployeeId, FullName, Hostname, Issue | ConvertTo-Html -Fragment)

$style = '<style>body{font-family:sans-serif;margin:2em}table{border-collapse:collapse;margin-bottom:1em}th,td{border:1px solid #999;padding:4px 8px;text-align:left}th{background:#eee}</style>'
$html = "<!DOCTYPE html><html><head><meta charset=`"utf-8`"><title>Fleet report</title>$style</head><body><h1>Fleet report</h1>$($parts -join "`n")</body></html>"

$htmlPath = Join-Path $outDir 'fleet-report.html'
Set-Content -Path $htmlPath -Value $html -Encoding utf8BOM
"Report written: $htmlPath"