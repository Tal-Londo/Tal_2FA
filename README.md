# Tal 2FA

Two-Factor Authentication (TOTP) app for HarmonyOS wearable devices.

## Overview

Tal 2FA generates time-based one-time passwords (TOTP) on your HarmonyOS smartwatch, providing secure two-factor authentication directly from your wrist.

## Tech Stack

- **Platform**: HarmonyOS 6.0 (API 20)
- **Language**: ArkTS
- **Device Type**: Wearable

## Project Structure

```
entry/src/main/ets/
├── pages/          # Entry pages
├── views/          # UI components
├── viewmodel/      # ViewModel layer
├── model/          # Data models
└── shares/         # Shared utilities
```

## Build

```bash
hvigorw assembleApp
```

## License

See [LICENSE.txt](LICENSE.txt)
