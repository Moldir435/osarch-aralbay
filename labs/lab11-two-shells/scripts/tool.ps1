while ($true) {
    Write-Host "`n1 - место на диске"
    Write-Host "2 - 10 самых больших файлов"
    Write-Host "3 - последние 20 записей лога"
    Write-Host "4 - кто сейчас в системе"
    Write-Host "0 - выход"
    $choice = Read-Host "Выберите пункт"

    switch ($choice) {
        "1" { Get-PSDrive -PSProvider FileSystem | Format-Table Name, Used, Free | Out-Host }
        "2" {
            $path = Read-Host "Введите путь к папке"
            if ($path -and (Test-Path -LiteralPath $path -PathType Container)) {
                Get-ChildItem -LiteralPath $path -File -Recurse -ErrorAction SilentlyContinue |
                    Sort-Object Length -Descending |
                    Select-Object -First 10 Length, FullName |
                    Format-Table -AutoSize | Out-Host
            } else {
                Write-Host "Ошибка: такой папки нет. Пример: C:\Users\Huawei\Downloads"
            }
        }
        "3" { Get-WinEvent -LogName System -MaxEvents 20 | Format-Table TimeCreated, Id, ProviderName -AutoSize | Out-Host }
        "4" { Get-CimInstance Win32_ComputerSystem | Select-Object UserName | Format-Table -AutoSize | Out-Host }
        "0" { exit }
        default { Write-Host "Ошибка: введите 1, 2, 3, 4 или 0" }
    }
}