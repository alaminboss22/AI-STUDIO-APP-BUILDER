<div align="center">

<img src="assets/screenshots/03-aiab-main-menu.jpg" alt="AI Studio App Builder" width="130"/>

# AI Studio App Builder (AIAB)

### Build Android APK & AAB on Termux — No PC Required

![Android](https://img.shields.io/badge/Platform-Android-brightgreen)
![Termux](https://img.shields.io/badge/Environment-Termux-blue)
![Build](https://img.shields.io/badge/Output-APK%20%7C%20AAB-orange)

**Build, sign, and verify supported Android projects directly on your phone.**

</div>

---

## About

AI Studio App Builder (AIAB) is a command-line tool for building supported Android and Web projects in Termux.

### Features
- Build Release APKs from supported Android Gradle and Web projects
- Build AAB files from Android Gradle projects
- Import project folders or ZIP files
- Create and reuse a Release Keystore
- Sign APKs and verify APK signatures
- Check the build environment and SDK setup

> Projects must be build-ready. A plain HTML file or random ZIP cannot automatically become an APK.

## Preview

<div align="center">
<img src="assets/screenshots/01-storage-permission.jpg" width="150" alt="Storage permission"/>
<img src="assets/screenshots/02-file-path-guide.jpg" width="150" alt="Project path"/>
<img src="assets/screenshots/03-aiab-main-menu.jpg" width="150" alt="AIAB menu"/>
</div>

## Requirements

- Android phone with Termux (ARM64 recommended)
- Internet for installation and SDK downloads
- Sufficient RAM and free storage
- Java, Android SDK, Gradle and required packages
- Storage permission to access Downloads

## Install

Run in Termux:

```bash
pkg update -y && pkg install -y git
git clone https://github.com/alaminboss22/AI-STUDIO-APP-BUILDER.git
cd "$HOME/AI-STUDIO-APP-BUILDER"
bash install.sh
```

Launch anytime:

```bash
aiab
```

## Import a Project

Allow storage access:

```bash
termux-setup-storage
```

Enter a project folder or ZIP path in AIAB, for example:

```text
/storage/emulated/0/Download/my-project
/storage/emulated/0/Download/my-project.zip
```

AIAB uses folders directly and extracts ZIP files into its workspace. Back up important projects before building: Gradle or npm may create files in the project folder.

## Supported Projects

- **Android:** Gradle project with `gradlew` and `build.gradle` or `build.gradle.kts`
- **Web:** Build-ready project with `package.json` and a `scripts.build` entry; packaged as a WebView APK

**AAB builds require a Native Android Gradle project.**

## Menu

| Option | Action |
|---|---|
| 1 | Build Release APK |
| 2 | Build AAB |
| 3 | Sign APK |
| 4 | Verify APK Signature |
| 5 | Check Build Environment |
| 6 | Create Signing Key |
| 0 | Exit |

## Output & Signing

APK output:

```text
$HOME/.ai-studio-app-builder/output/
```

With storage permission, copies are saved to:

```text
$HOME/storage/downloads/AI-Studio-App-Builder/
```

Reusable signing key:

```text
$HOME/.ai-studio-app-builder/keys/aiab-release.jks
```

**Keep your Keystore and passwords private. Never commit them to GitHub.**

## Update

```bash
cd "$HOME/AI-STUDIO-APP-BUILDER"
git pull --ff-only
bash install.sh
```

If the update fails, check local changes and back them up. Do not use destructive reset commands.

## Troubleshooting

- **`aiab: command not found`:** Run `bash install.sh` from the repository.
- **Storage denied:** Run `termux-setup-storage` and allow permission in Android settings.
- **Build fails:** Select **5 — Check Build Environment** and inspect the first real error in the build log.
- **SDK package missing:** Follow AIAB's SDK setup prompt and ensure Internet/free storage are available.

## FAQ

**Can I build APKs without a PC?** Yes, supported projects can be built on a compatible Termux phone.

**Can any AI Studio ZIP become an APK?** No. It must contain a supported, build-ready Web or Android project.

**Can I build an AAB from a Web project?** No. AAB requires a Native Android Gradle project.

## Verified Build

A PureNote Release APK was successfully built, signed, and copied to Downloads during project testing.

## Contributing & Support

Report issues or suggest improvements through the [GitHub repository](https://github.com/alaminboss22/AI-STUDIO-APP-BUILDER). Never include credentials or signing keys in issues.

**Developer:** Al Amin  
**License:** Proprietary — All rights reserved; resale prohibited.
