# Apex Tactical — Garmin fēnix® 9 Pro (47 mm) Watch Face

Custom Connect IQ watch face built for the **fēnix® 9 Pro – inReach® (47 mm)** `454 × 454` round AMOLED display (`fenix9pro47mm`, API Level 6.0 / SDK 9.3.1). Also lists `fenix947mm`, `fenix9pro51mm`, `fenix943mm`, and `fenix9pro43mm` in `manifest.xml`.

## Features

- **Pure black AMOLED design** with 60-tick tactical bezel and live seconds indicator
- **4 Curved Perimeter Gauge Arcs**
  - **Top**: Battery percentage & estimated days remaining
  - **Left**: Body Battery
  - **Right**: Daily steps goal progress
  - **Bottom**: Training Readiness (with Sleep Score fallback)
- **Status & Date Strip**: Bluetooth link, notification count, alarm / DND state, date, and weather temperature
- **Biometrics Row**: Live Heart Rate, Body Battery / HRV status, Training Readiness / Sleep Score
- **Environment & Activity Strip**: Steps, calories, active minutes, sunrise/sunset, altitude, and barometric pressure
- **Burn-In-Safe Always-On Display (AOD)**: Drops to <10% lit pixels on sleep with a 4-minute diamond pixel-shift cycle `(0,-2) → (2,0) → (0,2) → (-2,0)` and hides seconds
- **5 Customizable Accent Themes** via Garmin Connect Mobile / Connect IQ settings:
  - Tactical Amber (default), Signal Cyan, Stealth Lime, Night Ops Red, Titanium Ice

## Project Structure

```
apex-tactical-fenix9pro/
├── manifest.xml
├── monkey.jungle
├── build.sh
├── resources/
│   ├── drawables/
│   │   ├── drawables.xml
│   │   └── launcher_icon.png
│   ├── settings/
│   │   ├── properties.xml
│   │   └── settings.xml
│   └── strings/
│       └── strings.xml
└── source/
    ├── ApexTacticalApp.mc
    ├── ApexTacticalView.mc
    ├── DataProvider.mc
    └── Settings.mc
```

## Build & Sideload

1. **Install the Connect IQ SDK Manager** (latest SDK: **9.3.1**):
   - Download from [developer.garmin.com/connect-iq/sdk](https://developer.garmin.com/connect-iq/sdk/)
   - Install the **fēnix® 9 Pro** device configs via SDK Manager
2. **Generate a developer key** (one-time):
   - In VS Code with the *Monkey C* extension: Command Palette → `Monkey C: Generate a Developer Key`
   - Or via `openssl` (save as `~/developer_key.der`)
3. **Test in the Simulator**:
   - Open this folder in VS Code → `F5` → select **fēnix 9 Pro 47mm**
   - Toggle **Settings → Display Mode → Low Power Mode** to preview AOD burn-in protection
   - Adjust theme & units via **File → Edit Persistent Storage → Edit Application.Properties Data**
4. **Compile & Sideload to your watch**:
   ```bash
   chmod +x build.sh
   ./build.sh fenix9pro47mm
   ```
   Connect your fēnix 9 Pro via USB and copy `bin/ApexTactical-fenix9pro47mm.prg` into:
   - `Internal Storage/GARMIN/Apps/` (MTP on Windows/macOS via OpenMTP)
   Unplug and select **Apex Tactical** from your watch face switcher.
