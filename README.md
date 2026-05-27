# Transcrybe

Transcrybe is a lightweight free menu bar macOS app for live YouTube subtitle translation without installing a Chrome extension.

It captures Chrome or system audio with ScreenCaptureKit, streams 24 kHz PCM16 audio to OpenAI's Realtime Translation WebSocket, and renders translated captions in a floating macOS overlay.

## Why This Shape

The cleanest no-extension product is a native macOS capture path:

1. ScreenCaptureKit captures Chrome/system audio with macOS permission.
2. `gpt-realtime-translate` performs live speech translation.
3. Realtime Translation transcript events provide translated subtitle deltas and optional source transcript deltas.
4. A floating overlay displays subtitles above YouTube, including full-screen spaces.

This avoids another browser extension, keeps your OpenAI API key in Keychain, and works beyond YouTube once macOS audio capture is allowed.

## Tradeoffs

Native app:

- No Chrome extension.
- Works with Chrome, Safari, desktop players, and browser tabs in principle.
- Requires macOS Screen & System Audio Recording permission.
- Subtitles appear in a floating overlay, not inside YouTube's native caption layer.

Chrome extension:

- Cleaner tab-specific capture and in-player overlay.
- Requires installing and maintaining a browser extension.
- Needs a local secret broker or server so the API key is not exposed to browser code.

For this repo, the native app is the default.

## Requirements

- macOS 14 or newer.
- Xcode command line tools with Swift 6.3 or compatible.
- An OpenAI API key with access to Realtime Translation.

## Run

```sh
./script/build_and_run.sh
```

Or use the Codex app `Run` action.

On first translation start, macOS may prompt for Screen & System Audio Recording permission. If it does, grant access in System Settings and relaunch Transcrybe.

## Usage

1. Launch Transcrybe from the menu bar.
2. Open `Settings...` and save your OpenAI API key.
3. Open a YouTube video in Chrome.
4. Choose the output language from the menu bar.
5. Press `Start` from the menu bar.

Transcrybe prefers Chrome audio when Chrome is running. If Chrome is not found, it falls back to system audio capture.

The floating subtitle overlay is hidden while idle. It only appears while translation is starting, actively listening, or reporting an error.

## Downloaded Builds

Release builds are signed locally but not notarized. If macOS blocks a downloaded zip, right-click the app and choose `Open`. If Finder still reports the app as damaged, remove the quarantine flag:

```sh
xattr -dr com.apple.quarantine ~/Downloads/Transcrybe.app
```

Building from source with `./script/build_and_run.sh` avoids browser download quarantine.

## Validation

```sh
swift build
swift test
./script/build_and_run.sh --verify
```

## Current Status

This is an MVP. The native app compiles, launches as a real `.app` bundle, stores API keys in Keychain, captures ScreenCaptureKit audio, streams audio to the Realtime Translation WebSocket, and renders subtitle deltas in a floating overlay.

Expected next hardening:

- Add a first-run permission checklist.
- Add audio-level meters so capture problems are obvious.
- Add per-app source selection instead of only preferring Chrome.
- Add subtitle history and reset heuristics for long continuous speech.
- Add a local WhisperKit mode for source transcription when offline or privacy mode matters.
