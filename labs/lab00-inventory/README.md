# Lab 0 — Inventory your own machine

Pair:None   Driver first half:Moldir
Machine:Huawei
Date:22.12.2026

## What I did
Collected the hardware data with PowerShell 7 only. Commands and raw output are in `evidence/`.

## Result
| What | Value | Where I got it |
|---|---|---|
| CPU model | Intel Core i5-12450H | `Get-CimInstance Win32_Processor` (Name) |
| Cores / threads | 8 / 12 | `Get-CimInstance Win32_Processor` (NumberOfCores, NumberOfLogicalProcessors) |
| Total memory | 16 GB | `Get-CimInstance Win32_PhysicalMemory` (sum of Capacity) |
| Memory modules | 8 devices x 2 GB, probably soldered | `Get-CimInstance Win32_PhysicalMemory` (DeviceLocator) |
| Memory speed | 4267 MT/s | `Get-CimInstance Win32_PhysicalMemory` (ConfiguredClockSpeed) |
| Disk model | WD PC SN740 SDDPNQD-512G-1127 | `Get-PhysicalDisk` (FriendlyName) |
| Disk type | NVMe SSD | `Get-PhysicalDisk` (MediaType, BusType) |
| Free space on C: | 353.3 GB | `Get-Volume -DriveLetter C` (SizeRemaining) |
| Firmware type | UEFI | `Get-ComputerInfo` (BiosFirmwareType) |
| Firmware version / date | 1.12 / 09.04.2025 | `Get-ComputerInfo` (BiosSMBIOSBIOSVersion, BiosReleaseDate) |
| Virtualization | Present and enabled (hypervisor running) | `Get-CimInstance Win32_ComputerSystem` (HypervisorPresent) |

## What did not work the first time
`VirtualizationFirmwareEnabled` showed `False`, which looked like virtualization was disabled. `HypervisorPresent` showed `True`: a hypervisor is already running, so Windows does not report the firmware flag correctly. No BIOS change was needed.

## Evidence
- [evidence/cpu.txt](evidence/cpu.txt) — CPU model, cores, threads
- [evidence/memory.txt](evidence/memory.txt) — memory devices, size, speed
- [evidence/disk.txt](evidence/disk.txt) — disk model, type, free space
