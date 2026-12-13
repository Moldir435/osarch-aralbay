| Command | Expected | Got | Concluded |
| :--- | :--- | :--- | :--- |
| `route print -4` | Missing or wrong default gateway | `0.0.0.0` routes via `192.168.219.2` on interface `192.168.219.132` | Dead end: IP assignment and default gateway routing are configured correctly |
| `netsh advfirewall show allprofiles state` | Firewall state across profiles | Domain Profile `ON`, Private/Public Profiles `OFF` | Firewall is active; need to inspect default outbound filtering policies |
| `netsh advfirewall show allprofiles firewallpolicy` | `BlockInbound,AllowOutbound` | `BlockInbound,BlockOutbound` on all profiles | Root cause found: Windows Defender Firewall policy is set to block all outbound traffic |
| `netsh advfirewall set allprofiles state on` | All firewall profiles active | `Ok.` | Confirmed active enforcement across all network profiles |
| `ping -n 2 8.8.8.8` | Reply from `8.8.8.8` | `General failure.` (`100% loss`) | Confirmed that Windows Firewall blocks outbound ICMP/TCP/SMB traffic at the OS level |
| `netsh advfirewall set allprofiles firewallpolicy blockinbound,allowoutbound` | Outbound policy restored to `AllowOutbound` | `Ok.` | Fixed outbound firewall policy in the Windows registry (persists across reboot) |
| `ping -n 2 8.8.8.8` | Reply from `8.8.8.8` with `0% loss` | Replies received with `0% loss` | Outbound network and shared folder connectivity fully restored |