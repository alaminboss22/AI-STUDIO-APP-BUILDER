<p align="center">
  <img src="assets/branding/AI-Studio-App-Builder-Banner.png" alt="AI Studio App Builder Banner" width="100%">
</p>

## Install

Run these commands in Termux:

```bash
pkg update
pkg install git bash nodejs-lts openjdk-21 unzip zip
git clone https://github.com/alaminboss22/AI-STUDIO-APP-BUILDER.git
cd AI-STUDIO-APP-BUILDER
bash install.sh
```

Then run:

```bash
aiab
```

If the command is not found, add `$HOME/.local/bin` to your PATH.

## Features

- Import Google AI Studio ZIP projects without modifying the originals.
- Build web projects into a test APK with a local WebView wrapper.
- Check required tools, storage, and build logs.
- Low-RAM-aware, sequential build process.
- AAB workflow for existing Android Gradle projects.

## Requirements

For web APK builds, configure `ANDROID_HOME` with Android SDK files and make sure `aapt2`, `d8`, and `apksigner` are available.

## Low-RAM Note

Designed to reduce memory usage on low-RAM phones, but large projects may still fail on 2 GB devices. Keep enough free storage and close other apps before building.

## Safety

- Original project files are preserved.
- Debug APKs are for testing.
- Never put Gemini/API keys or release-signing secrets in app source.

**Created by Al Amin** · MIT License
