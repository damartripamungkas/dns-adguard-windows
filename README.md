# dns-adguard-windows

System-wide ad and tracker blocking via AdGuard DNS, toggled from a single batch file for windows. Zero dependencies. One file. Run as administrator.

## ❔ Why dns-adguard-windows?

This is a thin opinionated wrapper around `netsh` and `ipconfig` — the Windows built-in commands for network interface configuration and DNS cache management. It does not invent new primitives; it codifies a repeatable toggle pattern into a single executable. The value is in what you stop needing to do manually every time:

- **No manual `netsh` incantations.** Enabling custom DNS on an interface requires at minimum two `netsh interface ip` commands (primary + secondary), each with the exact interface name, DNS IP, and index arguments. Disabling requires a different subcommand (`dhcp` vs `static`). Forgetting an argument or mistyping an IP silently produces a misconfigured interface. This script wraps both flows behind a single keystroke.

- **No DNS cache staleness.** After changing DNS resolvers, the local resolver cache retains entries resolved against the previous server until their TTL expires — or until `ipconfig /flushdns` is executed. Every enable/disable operation here flushes the cache automatically, ensuring immediate resolver cutover.

- **No interface name guessing.** Windows interface names vary by hardware, driver, and locale (`Wi-Fi`, `Ethernet 2`, `本地连接`). This script auto-detects the first connected interface via `netsh interface show interface` and falls back to a configurable default. Multi-homed systems can override the detection by setting `IFNAME` explicitly.

- **No repeated elevation prompts.** A single UAC elevation at launch covers all `netsh` operations in the session. No per-command elevation, no `runas` prompts mid-flow.

- **Single-file distribution.** No installer, no PowerShell execution policy negotiation, no package manager dependency. One `.bat` file, copy to any Windows machine, run as admin.

<br>

## 📋 Requirements

| Requirement  | Details                            |
| ------------ | ---------------------------------- |
| OS           | Windows 10 / 11 / Server 2016+    |
| Privileges   | Administrator                      |
| Runtime      | `cmd.exe` (default Windows shell)  |
| Dependencies | None — built-in `netsh`, `ipconfig` only |

<br>

## 📥 Install

Download `dns-adguard-windows.bat` to any location. No installation step.

```
Right-click → Run as administrator
```

<br>

## 🚀 Quick Start

```
  ================================================
            DNS AdGuard Windows
  ================================================

   Repository: github.com/damartripamungkas/dns-adguard-windows 
   Interface : Wi-Fi
   DNS       : 94.140.14.14  /  94.140.15.15

   -----------------------------------------------
    [1] ENABLE   Activate AdGuard DNS
    [2] DISABLE  Revert to auto DNS
    [3] STATUS   Show current DNS
    [4] FLUSH    Clear DNS cache
    [0] EXIT
   -----------------------------------------------

   Select [0-4]: _
```

Enable on first run, disable to revert. The interface auto-detects and the DNS cache flushes on every mutation.

<br>

## ⚙️ Configuration

Edit the variables at the top of the script:

```bat
set DNS1=94.140.14.14
set DNS2=94.140.15.15
set IFNAME=Wi-Fi
```

| Variable | Default (auto-detected) | Description                       |
| -------- | ----------------------- | --------------------------------- |
| `DNS1`   | `94.140.14.14`          | Primary DNS server                |
| `DNS2`   | `94.140.15.15`          | Secondary DNS server (index 2)    |
| `IFNAME` | `Wi-Fi` (fallback)      | Target network interface name     |

> `IFNAME` is overridden at runtime by auto-detection. Set it explicitly only for multi-interface systems or when the detected interface is incorrect.

### Alternative DNS Providers

| Provider    | Primary          | Secondary        |
| ----------- | ---------------- | ---------------- |
| **AdGuard** | `94.140.14.14`   | `94.140.15.15`   |
| Cloudflare  | `1.1.1.1`        | `1.0.0.1`        |
| Google      | `8.8.8.8`        | `8.8.4.4`        |
| Quad9       | `9.9.9.9`        | `149.112.112.112`|
| OpenDNS     | `208.67.222.222` | `208.67.220.220`|

<br>

## 💡 How It Works

### Enable Flow

```
User selects [1] ENABLE
        │
        ▼
netsh interface ip set dns ──► Static primary (DNS1)
        │
        ▼
netsh interface ip add dns ──► Secondary at index 2 (DNS2)
        │
        ▼
ipconfig /flushdns            ──► Purge stale cache
        │
        ▼
All system DNS routes through AdGuard resolvers
```

### Disable Flow

```
User selects [2] DISABLE
        │
        ▼
netsh interface ip set dns ──► Revert to DHCP-assigned
        │
        ▼
ipconfig /flushdns            ──► Purge stale cache
        │
        ▼
DNS reverts to network default
```

**Enable** writes static DNS entries to the target interface, overriding DHCP. All system DNS traffic is routed through AdGuard's filtering resolvers. **Disable** restores DHCP mode, allowing the network's DHCP server to assign resolvers. Both paths flush the local DNS cache to ensure immediate cutover — no waiting for TTL expiry.

<br>

## 🔌 Interface Detection

The script runs `netsh interface show interface` at startup and selects the first interface with `Connected` status. The interface name is extracted from the fourth column of the output:

```
Admin State    State          Type             Interface Name
-------------------------------------------------------------------------
Enabled        Connected      Dedicated        Wi-Fi
Enabled        Disconnected   Dedicated        Ethernet
```

Detection order:

1. First `Connected` interface found → assigned to `IFNAME`
2. No connected interface found → `IFNAME` retains its default value (`Wi-Fi`)

For multi-homed systems or non-standard adapter names, override `IFNAME` manually:

```bat
set IFNAME=Ethernet 2
```

Verify available interfaces with:

```cmd
netsh interface show interface
```

<br>

## 📖 Menu Reference

| Option | Command Executed                             | Side Effects          |
| ------ | -------------------------------------------- | --------------------- |
| `1`    | `netsh interface ip set dns` (static)        | Flushes DNS cache     |
|        | `netsh interface ip add dns` (secondary)     |                       |
| `2`    | `netsh interface ip set dns` (dhcp)          | Flushes DNS cache     |
| `3`    | `ipconfig /all`                              | None                  |
| `4`    | `ipconfig /flushdns`                         | Clears resolver cache |
| `0`    | `exit`                                       | Terminates session    |

### Netsh Commands Detail

| Operation         | Netsh Command                                                      | Effect                              |
| ----------------- | ------------------------------------------------------------------ | ----------------------------------- |
| Set primary DNS   | `netsh interface ip set dns "IFNAME" static DNS1 primary`          | Overrides primary resolver          |
| Set secondary DNS | `netsh interface ip add dns "IFNAME" DNS2 index=2`                 | Adds fallback resolver at index 2   |
| Revert to DHCP    | `netsh interface ip set dns "IFNAME" dhcp`                         | Restores DHCP-assigned resolvers    |

<br>

## 🧩 Troubleshooting

### Script closes immediately on launch

The `.bat` file was likely saved with incorrect encoding or file association.

1. Open `cmd.exe` manually (`Win+R` → `cmd` → Enter)
2. Drag the `.bat` file into the terminal window
3. Press Enter — the window stays open and errors are visible

### "Run as Administrator" prompt

Standard user sessions lack privileges to modify network configuration via `netsh`. Right-click the file → **Run as administrator**.

### DNS not changing after enable

- **Interface mismatch.** Run `netsh interface show interface` and confirm the detected interface matches the one you expect. Override `IFNAME` if needed.
- **Multiple active interfaces.** Auto-detection selects the first match. If the system has multiple connected interfaces (Wi-Fi + Ethernet), the wrong one may be selected. Set `IFNAME` explicitly.
- **Group Policy override.** Domain-joined machines may have DNS settings enforced by GPO. Check with `gpresult /r`.

### "The requested operation requires elevation"

The script was not run as Administrator. See the admin prompt section above.

### Anti-virus blocking `netsh`

Some enterprise endpoint protection suites block `netsh` and `ipconfig` execution from batch scripts. Whitelist the script path or run from a trusted `cmd.exe` session.

<br>

## 🖊️ Technical Notes

- **IPv4 only.** The script uses `netsh interface ip` commands. For IPv6 support, add corresponding `netsh interface ipv6 set dns` / `netsh interface ipv6 add dns` commands.
- **Persistent changes.** DNS modifications written via `netsh interface ip set dns` persist across reboots. They are stored in the interface configuration, not applied transiently.
- **DHCP restoration.** The `dhcp` subcommand reverts DNS to DHCP-assigned but does not trigger a DHCP renewal. An explicit `ipconfig /release` + `ipconfig /renew` may be needed if the DHCP lease is stale.
- **Single elevation.** The script checks `net session` once at launch to verify admin privileges. All subsequent `netsh` commands execute within the elevated session.
- **Encoding.** Save the `.bat` file as ANSI. UTF-8 with BOM corrupts the `@echo off` directive and produces invisible character errors.

<br>

## 📜 License

MIT
