# Pace Bar

Codex, Claude, local inference, and OpenRouter in one quiet macOS menu bar.

<picture>
  <img src="PaceBar/docs/images/pace-bar.png" width="390" alt="Pace Bar showing four named Codex accounts with quota meters and estimated depletion dates, local inference and GPU metrics, and OpenRouter credit balance. All values are sample data.">
</picture>

**[Download for Apple Silicon](https://github.com/btuckerc/pace-bar/releases/latest)** · **[Download source](https://github.com/btuckerc/pace-bar/archive/refs/heads/main.zip)** · **[Setup](PaceBar/docs/setup.md)** · **[How it works](PaceBar/docs/reference.md)** · **[Contributing](CONTRIBUTING.md)**

- **Frontier:** one ring per Codex and Claude subscription, reset credits, and a pooled Codex forecast that flags quota about to reset unused; and private 7-day/30-day Codex and Claude API-equivalent costs calculated directly from Codex, OMP, and Pi usage.
- **Local inference:** llama-server token counts and speed, plus optional GPU, memory, and energy readings.
- **OpenRouter:** account balance and click-to-reveal lifetime credit spend, kept distinct from estimated API cost.

Built with SwiftUI and AppKit. No third-party runtime dependencies, web views, or analytics. Cloud usage refreshes every five minutes; local cost estimates and host metrics every minute. Sampling slows down in Low Power Mode.

## What do the numbers mean?

| Question | Read this | Source |
| --- | --- | --- |
| How much subscription quota is left? | The ring for that account and its reset time | [Provider usage windows](PaceBar/docs/reference.md#accounts-and-data-fidelity) |
| What would the same tokens cost at API rates? | **API equivalent** for 7 or 30 days | [Supported local session logs and list prices](PaceBar/docs/reference.md#independent-api-equivalent-cost) |
| How much OpenRouter credit remains? | **Balance** | [OpenRouter account setup](PaceBar/docs/setup.md) |

The API equivalent is an estimate. A missing local session can lower it
without changing the remaining quota reported by the provider.

## Install the app

Download the Apple Silicon ZIP from [GitHub Releases](https://github.com/btuckerc/pace-bar/releases/latest), unzip it, and move **Pace Bar.app** to **Applications**. Requires macOS 14 or later.

Release downloads are Developer ID–signed, notarized by Apple, and include a stapled ticket. No local signing or quarantine-removal command is needed; macOS may still ask you to confirm opening a downloaded app. There is no automatic updater; quit the app and replace it with the latest download to update.

## Install from source

Requires **macOS 14 or later** and **Xcode 26.2 or later** with Swift 6.2. Select Xcode as your active developer directory before building.

```sh
git clone https://github.com/btuckerc/pace-bar.git
cd pace-bar
make -C PaceBar install
```

`make -C PaceBar install` quits any running Pace Bar, packages the current source, replaces `/Applications/Pace Bar.app`, and relaunches it. Rerun it after every change so the menu bar never shows an old build. Set `INSTALL_DIR="$HOME/Applications"` to install elsewhere.

Open the menu bar icon, then the gear to set credential paths and your inference host. See [setup](PaceBar/docs/setup.md) for supported account layouts and optional host monitoring.

Source builds are ad-hoc signed. Intel Macs must build from source; the downloadable release is Apple Silicon only.

## Maintainer releases

Pace Bar uses the standalone `PaceBar/` packager, **not** the inherited root `Scripts/release.sh`, CodexBar signing certificate, or Sparkle configuration.

Distribution is through **GitHub Releases, not the Mac App Store**. [Apple Developer ID](https://developer.apple.com/developer-id/) and notarization provide Gatekeeper trust for direct downloads; notarization is not App Store review or listing. This follows the same separation of signing/notarization and GitHub hosting used by [OBS](https://github.com/obsproject/obs-studio/blob/master/.github/workflows/build-project.yaml). Users download the ZIP, extract the app, and move it to Applications—no developer account, signing commands, quarantine removal, or custom installer agreement. Normal macOS download confirmation and requested privacy permissions still apply.

```sh
python3 ../mac-releases/release.py --help
python3 ../mac-releases/release.py build pace-bar \
  --version 0.4.0 --build-number 10 --identity "Developer ID Application: Your Name (TEAMID)"
```

The sibling `mac-releases` checkout provides the shared Apple-toolchain release pipeline for all four apps. One-time setup: create/import a **Developer ID Application** certificate and its private key in macOS Keychain, then run `xcrun notarytool store-credentials mac-releases` interactively. Keep credentials and certificate exports outside Git. Apple Development and ad-hoc identities cannot produce public releases.

The workflow is `build` → `notarize` → `verify` → `draft` → `publish`. Builds require clean committed source and record the commit, architecture, Xcode version, signing team, app version, and build number. Notarization uses Apple's `notarytool`; accepted apps get a stapled ticket and must pass code-signature, deployment-target, Gatekeeper, and extracted-ZIP checks. Checksums and release metadata accompany downloads. A failed or pending notarization produces no finalized release.

Before a draft upload, explicitly create and push the intended `pace-bar-vVERSION` tag at the built commit. The namespace avoids colliding with inherited CodexBar `vVERSION` tags; older `usage-bar-v*` tags remain from before the rename. Draft/publish require `--confirm btuckerc/pace-bar@pace-bar-vVERSION`; publishing downloads and verifies the draft assets before making them public. The tool never commits, pushes, creates tags, or publishes as a side effect of building.

For build-only integration, use `python3 PaceBar/scripts/build-release.py --release --identity ... --version X.Y.Z --build-number N --output "/absolute/path/Pace Bar.app"`. Release output must be new and does not replace the development bundle. Both modes generate the app icon from `PaceBar/scripts/make-icon.swift`: the menu-bar Orbit's four arcs, rendered as a static mint mark on a dark teal macOS tile. The live menu-bar icon is drawn at runtime, as level bars by default or as Orbit when selected in Settings.

## A few details

Pace Bar reads existing sign-ins without modifying them. Account names are nicknames, and credentials stay in their original files. Local history powers the estimates; no usage data is sent to the project. Codex/OpenAI token usage is scanned directly from Codex, OMP, and Pi sessions and priced independently. An optional one-time T3 history bootstrap preserves older usage, but ongoing calculation does not require T3. Appended usage is read incrementally and history survives removal of the original logs.

The pooled forecast treats Codex accounts as one parallel pool, as OMP's load balancing uses them, at your average pace over active days in the last 30 days. It includes known resets. It is an estimate, not an account switcher. GPU energy is GPU-only, and local inference counters reset when the model process restarts. [Details and limitations →](PaceBar/docs/reference.md)

## Credit

A focused fork of [CodexBar](https://github.com/steipete/CodexBar) by Peter Steinberger and contributors. The standalone app lives in [`PaceBar/`](PaceBar/); the original source remains alongside it. The preview above is rendered by Pace Bar with synthetic data.

[MIT license](LICENSE).
