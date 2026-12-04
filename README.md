

<p align="center">
  <img src="assets/branding/AI-Studio-App-Builder-Banner.png" alt="AI Studio App Builder Banner" width="100%">
</p>


# AI Studio App Builder — Termux Tool

**Created by Al Amin**  
English-only terminal interface. Designed for Android ARM64 / Termux, including low-memory phones.

## Features
- Import Google AI Studio-exported ZIP projects without changing the original.
- Guided React/Vite web APK build using a local Android WebView wrapper.
- Environment and storage checks.
- RAM-aware build messaging and conservative single-task Gradle settings.
- Build logs and separate workspace/output directories.
- AAB workflow for existing Android Gradle projects; a web ZIP alone is not a complete Play Store AAB project.

## Install
```bash
pkg update
pkg install git bash nodejs-lts openjdk-21 unzip zip
git clone YOUR_REPOSITORY_URL
cd AI-STUDIO-APP-BUILDER
bash install.sh
```
Then ensure `~/.local/bin` is in PATH and run `aiab`.

## Android SDK tools
For the web APK option, configure `ANDROID_HOME` to a directory containing `android.jar`, and ensure `aapt2`, `d8`, and `apksigner` are on PATH. Tool checks report missing requirements.

## Low RAM
The tool detects total RAM and labels devices below 3 GB as LOW-RAM SAFE. Builds run sequentially; this reduces pressure but cannot guarantee every large project builds on 2 GB RAM. Close other apps and keep sufficient free storage.

## Important
- Original project is not overwritten or deleted.
- Debug APK uses a debug keystore and is for testing only.
- Do not embed Gemini/API secrets in frontend source or APK.
- Release signing and Play Store AAB requirements must be configured securely.
- No success message is shown for an unverified or missing artifact.

## License
MIT. Review and customize before publishing.


## Publish to GitHub from Termux
1. Create an empty repository on GitHub.com (do not add README/license if already included here).
2. In Termux, install Git: `pkg install git`
3. Open this extracted project folder and run:
```bash
git init
git add .
git commit -m "Initial release"
git branch -M main
git remote add origin https://github.com/YOUR_USERNAME/AI-STUDIO-APP-BUILDER.git
git push -u origin main
```
Replace `YOUR_USERNAME` with your GitHub username and use your own repository URL. GitHub may ask you to authenticate; use GitHub's supported sign-in/token method. Never paste a token into public files, scripts, or chat.

## Branding
The promotional banner is available at `assets/branding/AI-Studio-App-Builder-Banner.png`.
