| Command | Expected | Got | Concluded |
| :--- | :--- | :--- | :--- |
| `ip addr` | Interface `ens33` is UP with an IPv4 address | `ens33` is UP, IP `192.168.219.131/24` assigned via DHCP | Network interface and local IP assignment work properly |
| `ping -c 2 8.8.8.8` | Reply from external IP `8.8.8.8` | `2 packets transmitted, 0 received, 100% packet loss` | Traffic is not reaching external networks; either routing or firewall issue |
| `ip route` | Missing or broken default route | `default via 192.168.219.2 dev ens33` is present | Dead end: routing table is intact, so the fault is not missing routes |
| `ping -c 2 google.com` | Reply from `google.com` | `Temporary failure in name resolution` | Dead end: DNS lookup fails, likely because outbound packets are blocked rather than DNS server failure |
| `sudo ufw status verbose` | Firewall inactive or allowing outbound traffic | `Status: active`, `Default: deny (incoming), deny (outgoing)` | Root cause found: local UFW firewall is blocking all outbound connections (both internet and local SMB share) |
| `sudo ufw default allow outgoing && sudo ufw disable` | Outbound traffic allowed and firewall disabled persistently | `Default outgoing policy changed to 'allow'`, `Firewall stopped and disabled on system startup` | Configuration updated persistently, though kernel netfilter state needs verification |
| `ping -c 2 8.8.8.8` | Reply from `8.8.8.8` | `100% packet loss` | Dead end: disabling UFW alone left residual rules/state active in `iptables` |
| `sudo iptables -F && sudo iptables -P OUTPUT ACCEPT && sudo netplan apply` | Flush netfilter chains and reapply network config | No errors returned | Residual `iptables` rules cleared and `OUTPUT` policy set to `ACCEPT` |
| `ping -c 3 8.8.8.8 && ping -c 2 google.com` | Replies from both `8.8.8.8` and `google.com` | `0% packet loss` for both targets | Full connectivity and DNS resolution restored and verified persistent across reboot |