# SmartDock Harmony

An experimental HarmonyOS NEXT (ArkTS/ArkUI) port of the Android desktop-mode launcher Smart Dock. This is work in progress, not an official upstream release.

## Current scope
- Desktop grid and configurable dock
- Application drawer, discovery, search, sorting and favorites
- Settings and local layout persistence
- Prototype recent-task, widget and notification panels

System-level tasks, notification access and privileged device actions still require platform validation. Voice-agent migration is out of scope for this snapshot. No production readiness or physical-device test is claimed.

## Build
Open the repository root in DevEco Studio with HarmonyOS SDK 6.1.0 (API 23). Sync dependencies, select the default product and build the HAP with your own local signing setup. Build caches, IDE state and local SDK paths are intentionally excluded.

## Search regression checks

Run the platform-independent app drawer search checks with Node.js 24 or later (no package installation needed):

```sh
node --test tests/app-drawer-search.test.cjs
```

These exercise the actual pure search utility, including mixed-language queries, ASCII fuzzy matches and bundle names. They are not an ArkTS compilation, HAP build or device test; use DevEco Studio and a supported device or emulator for platform validation.

## License and attribution
This port is based on [Smart Dock by axel358](https://github.com/axel358/smartdock). The original GPL-3.0 license and upstream authors' rights are retained. HarmonyOS migration changes are distributed under GPL-3.0-only as part of this port. The public snapshot uses neutral placeholder images in place of unverified local artwork; no proprietary Super Dex Android or Mac code is included or licensed here.

## Screenshots
No verified shareable screenshots are included yet. This section will be updated with actual screenshots when available.
