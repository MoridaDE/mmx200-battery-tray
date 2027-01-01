# MMX 200 Battery Tray (Linux / KDE)

StatusNotifier / Plasma tray for the **Beyerdynamic MMX 200 wireless** over the
**LL USB dongle** (`2e50:002f`): RF link state plus a calibratable battery
estimate. **Live percentage only via Bluetooth GATT** (same path as the official
beyerdynamic app).

> ## 100% AI-generated
>
> **Development, implementation, protocol analysis, and this documentation were
> created entirely by an AI (Cursor Agent).** There is no hand-written application
> code — only requirements, testing, and feedback by **Morida**. Please treat the
> project accordingly (review, security, support).

<details>
<summary>Deutsch (Kurzfassung)</summary>

Tray für MMX 200 über LL-Dongle: HID-Link + Akku-Schätzung; Live-% nur per
Bluetooth. Vollständig KI-generiert (Cursor Agent), Feedback durch Morida.
</details>

## Features

- Tray icon (Freedesktop battery theme, painted fallback)
- **HID link** via interrupt report `0x55` (byte 2: `0x00` = linked, `0x01` = unlinked; verified with usbmon)
- **Bluetooth GATT** (`org.bluez.Battery1`) for real battery %
- Discharge estimate (~40 h default); **learns runtime** from BT sync pairs
  (connected drain time + `%` drop → `drain_hours`)
- **USB-C cable:** the headset enumerates as `2e50:002d` (not the LL dongle).
  That is treated as charging; the estimate counts up (~2.5 h empty→full)
  instead of draining. The cable device has no percentage of its own.
  Bluetooth GATT still works in that mode and, when connected, replaces the
  estimate. A kernel `power_supply` % is shown if one appears.
- Calibrate via voice prompt / menu / BT (each sync also resets the estimate)
- CLI: `mmx200-battery-status`
- systemd user service + autostart `.desktop`
- **Combined tray:** if [`8bitdo-2c-battery-tray`](https://github.com/MoridaDE/8bitdo-2c-battery-tray) is also installed, this service hosts **one** StatusNotifier icon for both devices (repos stay separate)
- **Open goal:** live % over the LL dongle (not solved yet — see [Open goal / contributing](#open-goal--contributing))

## Requirements

- Linux (PipeWire/Pulse optional; not required for HID link)
- Python 3.11+, PyQt6, dbus-python
- KDE Plasma / any StatusNotifier host
- udev `uaccess` for hidraw (see `packaging/`)

## Installation

Shell install on CachyOS, Arch, and other desktops (user prefix, `~/.local`):

```bash
git clone https://github.com/MoridaDE/mmx200-battery-tray.git
cd mmx200-battery-tray
pip install --user -r requirements.txt   # or distro packages: python-pyqt6, python-dbus
./install.sh
sudo cp packaging/71-mmx200-hidraw.rules /etc/udev/rules.d/
sudo udevadm control --reload && sudo udevadm trigger
```

Arch / CachyOS package from a checkout:

```bash
./packaging/build-arch.sh
sudo pacman -U dist/mmx200-battery-tray-1.4.0-1-any.pkg.tar.zst
systemctl --user daemon-reload
systemctl --user enable --now mmx200-battery-tray.service
```

The AUR recipe is `packaging/aur/PKGBUILD`. It expects the `v1.4.0` tag.

Debian package:

```bash
./packaging/build-deb.sh
sudo apt install ./dist/mmx200-battery-tray_1.4.0-1_all.deb
systemctl --user daemon-reload
systemctl --user enable --now mmx200-battery-tray.service
```

```bash
mmx200-battery-status
systemctl --user status mmx200-battery-tray.service
```

Config: `~/.config/mmx200-battery/` (`estimate`, `link`, `last_bt`, `drain_hours`, `drain_samples.json`, `state.json`).

## Usage

| Situation | Display |
|---|---|
| Dongle + headset on (HID) | connected + `~`estimate |
| Briefly paired over Bluetooth | live % (GATT), resets estimate, may learn runtime |
| Headset off | HID: disconnected |
| Right-click → calibrate from announcement | sets estimate from voice prompt |

**Important:** The 2.4 GHz dongle does **not** expose a live battery %. That matches
MMX 150 research and the beyerdynamic app (battery over Bluetooth).

## Open goal / contributing

The real goal is to read the battery **live and directly from the manufacturer
dongle** (2.4 GHz path), without needing Bluetooth. No working method has been
found yet, so this project uses a Bluetooth GATT workaround (plus a local
estimate when only the dongle is connected).

If you find a way to query capacity over the LL dongle / HID interface, please
open an issue or pull request — contributions that replace or improve on the
Bluetooth detour are very welcome.

## Development journal (protocol)

Hardware notes (CachyOS / kernel 7.x, dongle on bus 3):

1. **Goal:** Battery + link in a Linux tray. There is no stock Windows / macOS tray
   indicator for this headset either (beyerdynamic app uses Bluetooth for %).
2. **HID scan:** Feature `0x55` / `GET_FEATURE` often junk (`0x80bb` / later `0x3d ff 01…`).
3. **usbmon** text capture during power toggle:
   - Interrupt IN report `0x55`, payload contains ASCII `"MMX 200 wireless"`.
   - Byte 2: **`0x00` = RF up / `0x01` = RF down** (initially inverted, corrected live).
   - Byte 3 (`0x48`) is **not** battery (briefly misread as 72%).
4. **Mic silence proxy** abandoned — PipeWire holds the device; false positives.
5. **Persistence:** last HID link in `link`. Reports arrive only on power toggle; until one does, a USB-mic silence check recovers the current RF state after restart.
6. **Battery over dongle:** feature sweep + vendor commands on `0x55`/`0x3d` — no live %.
7. **Bluetooth:** device `MMX 200 wireless`, `Battery1.Percentage` → calibrates `estimate`.
8. **Split:** extracted from a combined “device-battery” tray into this repo.

Related (MMX 150, different PID): dongle report `0x3a` is link-only — see the public
`mmx-battery` GNOME extension analysis (3dns).

More detail: [`docs/JOURNAL.md`](docs/JOURNAL.md).

## Layout

```
src/backend.py        # HID listener, BlueZ, EstimateStore
src/tray.py           # PyQt6 StatusNotifierItem (solo or hosts combined)
src/combined_tray.py  # Unified UI when both sister apps are installed
src/status.py         # JSON CLI
packaging/            # udev, systemd --user, .desktop
install.sh
```

## Sister project

8BitDo Ultimate 2C: [`8bitdo-2c-battery-tray`](https://github.com/MoridaDE/8bitdo-2c-battery-tray).
Install both → one combined tray icon (this unit hosts it; pad unit is disabled).

## License

MIT — see `LICENSE`.

## Disclaimer

Not official beyerdynamic software. HID/Bluetooth behaviour may change with
firmware. Use at your own risk.
