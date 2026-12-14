# Router checklist

Guided review, without giving Claude access to the router. Three sources of information.

## 1. Admin panel (screenshots)

The owner opens the router's panel in the browser and sends screenshots of the pages below.
**Before sending them:** cover the Wi-Fi password and the admin password. Never send the
configuration backup file: it holds the passwords in clear text.

| Page | What is checked | Desired value |
|---|---|---|
| Status / information | model, firmware version, date | firmware up to date, latest release from the vendor or the ISP |
| Administration | access password changed, remote access from the internet | non-default password; remote access off |
| Wi-Fi | encryption, WPS, guest network | WPA2-AES or WPA3; WPS off; guest network for guests and smart devices |
| Port forwarding / Virtual server | ports open towards inside devices | none, or only justified and recorded ones |
| UPnP | on or off, list of automatic openings | off, or on with a checked list |
| DMZ | on or off | off |
| IPv6 firewall | incoming traffic | blocked by default |
| DNS | servers in use | the ISP's or chosen by the owner, not unknown ones |
| Connected devices | list | no unknown device |
| ISP remote management (TR-069/CWMP) | present | record it: normal on ISP-supplied routers |

## 2. Scan from inside

From a machine of the owner, only if `nmap` was installed through a ticket from the official
repositories. TCP scan without root towards the router's address:

```
nmap -sT -Pn --top-ports 1000 <router-address>
```

Compare the services found with the expected ones (web panel, DNS). Services such as Telnet,
FTP, SMB or unknown ports must be understood.

## 3. View from the internet

What the outside world sees. The authoritative check is the port forwarding and UPnP page of
point 1. As an extra check:
- a reputable online scan service, launched from the home browser, knowing it is a third-party service;
- a machine of the owner outside the home (e.g. a cloud VM), if one exists.

A scan from inside the home network towards the home's own public IP is **not** reliable:
many routers answer differently from inside.

## Notes per model

Add here what you learn about your router model (menu quirks, firewall levels, how the guest network shows up).

## Result

The answers go into the router's sheet in the inventory. Changes to the router go through an
approved plan and are made by the owner in the panel, one at a time, with screenshots before and after.
