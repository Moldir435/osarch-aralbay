# Ticket 3 — Network fault diagnosis

## 1. What was asked

> From: Madina S. (Accounts)
> Subject: internet not working on the new machines
>
> The intern cannot open the shared folder and says the internet is broken. I checked on my machine and everything is fine. Both new computers have the problem. It was working on Friday. Please fix today, we have reporting.

## 2. What was actually needed

- **Where the request is wrong:** The requester describes the issue as "the internet is broken," but the intern also cannot access the local office shared folder. Since Madina's machine works fine, the issue is neither the ISP connection nor the file server itself—both new machines (one Linux, one Windows) have local host-level network blocks preventing all outbound traffic.
- **What was left out:** The ticket does not specify the hostnames, IP addresses, or operating systems of the two affected computers, nor how the shared folder is mapped (by hostname or IP), or what configuration changes occurred on Friday.
- **Assumptions made:** I assumed physical network cabling, DHCP (`192.168.219.0/24`), and the default gateway (`192.168.219.2`) are healthy based on Madina's working PC, and that I have local administrative (`sudo` / Administrator) CLI access to diagnose and fix both machines persistently.

## 3. What I did

1. **Diagnosed Linux (`lab01`, `192.168.219.131`):** Verified interface state (`ip addr`) and routing (`ip route`), ruling out DHCP and gateway issues. Checked DNS (`ping google.com`), which failed as a secondary symptom, and inspected `sudo ufw status verbose`, discovering `Default: deny (incoming), deny (outgoing)`.
2. **Fixed Linux persistently:** Changed the default UFW policy to `allow outgoing` and disabled UFW (`sudo ufw disable`). When `ping 8.8.8.8` still failed due to residual kernel netfilter rules, I flushed `iptables` (`sudo iptables -F && sudo iptables -P OUTPUT ACCEPT`), reapplied `sudo netplan apply`, and verified connectivity.
3. **Diagnosed Windows (`192.168.219.132`):** Verified IPv4 routes via `route print -4` (ruling out gateway errors) and checked Windows Defender Firewall policies via `netsh advfirewall show allprofiles firewallpolicy`, finding `BlockInbound,BlockOutbound` across all profiles, causing `General failure` on `ping 8.8.8.8`.
4. **Fixed Windows persistently:** Updated the firewall policy via `netsh advfirewall set allprofiles firewallpolicy blockinbound,allowoutbound` (which writes directly to the registry and survives reboots) and verified `0% packet loss` to `8.8.8.8`.
5. **Shell comparison (`bash` vs. `CMD`):** `bash` on Linux made troubleshooting faster and clearer because utilities like `ip route` and `ufw status verbose` produce concise, human-readable output and pipe cleanly, whereas `CMD` required verbose output parsing (`route print -4`) and separate `netsh advfirewall` subcommands to inspect state versus policy.

## 4. Evidence

- `evidence/01-linux-ip-addr.png` — Proves the Linux interface `ens33` was UP and had a valid DHCP lease (`192.168.219.131/24`) prior to troubleshooting.
- `evidence/01-linux-fault.png` — Proves Linux had a valid default route (`192.168.219.2`) while outbound pings failed due to `ufw` blocking outgoing traffic (`deny (outgoing)`).
- `evidence/02-linux-fixed.png` — Proves outbound IP (`8.8.8.8`) and DNS (`google.com`) connectivity on Linux were restored with `0% packet loss` after flushing `iptables` and applying `netplan`.
- `evidence/03-windows-fault.png` — Proves Windows Defender Firewall (`BlockOutbound`) caused `General failure` (`100% loss`) when pinging `8.8.8.8` despite valid routing.
- `evidence/04-windows-fixed.png` — Proves Windows outbound network connectivity (`0% loss` to `8.8.8.8`) was restored after setting `firewallpolicy` to `blockinbound,allowoutbound`.

## 5. What I would do differently

On Linux, after disabling `ufw`, I assumed the underlying firewall rules were immediately cleared and tested `ping` before checking `iptables -L`; next time, I would inspect active netfilter chains directly after modifying firewall services, and verify shared folder access (`smbclient` / `net use`) explicitly alongside external ICMP checks.
