<div align="center">

# AI Studio App Builder (AIAB)

### Termux Android APK & AAB Builder

<img src="assets/screenshots/03-aiab-main-menu.jpg" width="170" alt="AI Studio App Builder running in Termux on Android" />

**Build Android APK and AAB packages directly on your Android phone with Termux.**

Build supported Android Gradle projects and WebView apps, sign Release APKs, and verify APK signatures—without a PC.

[![Termux](https://img.shields.io/badge/Environment-Termux-009688?style=for-the-badge&logo=linux&logoColor=white)](https://termux.dev/)
[![Android](https://img.shields.io/badge/Platform-Android-3DDC84?style=for-the-badge&logo=android&logoColor=white)](https://www.android.com/)
[![APK](https://img.shields.io/badge/Build-APK%20%7C%20AAB-blue?style=for-the-badge)](https://github.com/alaminboss22/AI-STUDIO-APP-BUILDER)

</div>

---

## What Is AI Studio App Builder?

**AI Studio App Builder (AIAB)** is a Termux-based Android build utility. It brings a mobile Android app build workflow to the Linux command-line environment on your phone.

With AIAB, you can import supported project folders or ZIP files from Android storage, build Release APKs or Android App Bundles, manage a reusable signing key, and check APK signatures.

AIAB is designed for Android users who want to build apps on-device using Termux, Android SDK, Java, and Gradle. It is a command-line tool—not a desktop application.

## Main Features

- **Termux-first workflow:** Run the builder from the Android Termux terminal.
- **APK build:** Build supported Native Android Gradle projects and supported Web projects packaged as WebView APKs.
- **AAB build:** Build Android App Bundles from supported Native Android Gradle projects.
- **Project import:** Use an Android project folder or ZIP path from your phone's storage.
- **Release signing:** Create or reuse a Release Keystore.
- **Signature verification:** Verify APK signatures after signing/building.
- **Build environment check:** Check required tools and SDK configuration.
- **Phone-friendly output:** Keep build files in AIAB's private output directory and optionally copy APKs to Downloads.

## Project Preview

<div align="center">

<img src="assets/screenshots/01-storage-permission.jpg" width="160" alt="Termux storage permission setup" />
<img src="assets/screenshots/02-file-path-guide.jpg" width="160" alt="Android project ZIP path guide" />
<img src="assets/screenshots/03-aiab-main-menu.jpg" width="160" alt="AIAB main menu in Termux" />

</div>

## Termux and Android Requirements

- Android phone running a compatible Termux environment (ARM64 workflow).
- Termux installed from a trusted source.
- Internet access for initial package and SDK downloads.
- Sufficient free storage and RAM for the selected project.
- Java, Android SDK, Gradle requirements, and Termux build packages appropriate for the project.
- Android Shared Storage permission when importing projects from Downloads or copying output there.

AIAB's compatibility depends on the project build configuration and the Android/Termux environment. Not every ZIP or HTML file is automatically an Android app project.

## Quick Install in Termux

Run this command in Termux to install AIAB:

```bash
pkg update -y && pkg install -y git && git clone https://github.com/alaminboss22/AI-STUDIO-APP-BUILDER.git && cd "$HOME/AI-STUDIO-APP-BUILDER" && bash install.sh
```

Launch the Builder later with:

```bash
aiab
```


### Termux on Android: Storage Setup and Project Import

Follow these Android setup steps:

1. When Android asks **“Allow Termux to access photos, media, and files on your device?”**, tap **Allow**. This enables Termux Shared Storage access. This is an Android permission prompt, not an AIAB error.

<p align="center">
  <img src="assets/screenshots/01-storage-permission.jpg" alt="Termux storage permission prompt" width="85%">
</p>

2. Use the Android path of the ZIP file in your phone's Download folder. Example: `/storage/emulated/0/Download/purenote.zip`. You can copy or verify the exact path from your File Manager's Properties screen.

<p align="center">
  <img src="assets/screenshots/02-file-path-guide.jpg" alt="Guide to an Android ZIP file path" width="85%">
</p>

3. After installation, the AIAB terminal menu provides build and signing options such as **Build Release APK**, **Build AAB**, **Sign APK**, **Verify APK Signature**, **Check Build Environment**, and **Create Signing Key**.

<p align="center">
  <img src="assets/screenshots/03-aiab-main-menu.jpg" alt="AI Studio App Builder main menu" width="85%">
</p>

These screenshots show the permission prompt, project file path, and main menu. Grant storage access only to a Termux app that you installed and trust.

---

**A Termux tool for building Android APK/AAB packages, signing APKs, and verifying signatures.**

### Quick Update for Experienced Termux Users

To update an already cloned repository:

```bash
cd "$HOME/AI-STUDIO-APP-BUILDER" || exit 1
git status --short --branch
git pull --ff-only
bash install.sh
aiab
```

- `git status` shows whether local changes exist.
- `git pull --ff-only` performs a safe fast-forward update; it does not force-merge when separate local commits exist.
- If the pull fails, do not run `git reset --hard` or delete the project. Review the error and back up local changes first.

### Launch, Version, and Environment Checks

```bash
# Launch AIAB
aiab

# Enter the repository folder
cd "$HOME/AI-STUDIO-APP-BUILDER"

# Show branch and local changes
git status --short --branch

# Show the latest commit
git log -1 --oneline
```

To check build tools and the Android SDK, select **[5] Check Build Environment** from the AIAB menu.

### Common Termux Android APK Builder Issues

**`aiab: command not found`** — Run the installer again from the repository:

```bash
cd "$HOME/AI-STUDIO-APP-BUILDER" && bash install.sh
```

**Repository folder not found** — Clone it for the first time:

```bash
git clone https://github.com/alaminboss22/AI-STUDIO-APP-BUILDER.git
```

**Android storage permission issue** — Run the command and tap Allow in the Android prompt:

```bash
termux-setup-storage
```

**Package mirror or download error** — Select a Termux repository/mirror and refresh package lists:

```bash
termux-change-repo
pkg update
```

**Build error** — Run **[5] Check Build Environment** from the menu and inspect the first actual error in the Build Log. Do not delete the Keystore, password, or project files to troubleshoot.

## Frequently Asked Questions (FAQ)

### What is AI Studio App Builder?
AI Studio App Builder (AIAB) is a command-line Android APK/AAB build tool for Termux. It provides a workflow for creating release packages from supported Android Gradle projects and build-ready Web projects.

### Can I build an APK on my phone using Termux?
Yes. With a suitable Java version, Android SDK, Build Tools, required packages, and enough storage/RAM, supported projects can be built on a Termux-powered Android phone. Large projects may require more time and resources.

### Can a ZIP exported from Google AI Studio be converted directly into an APK?
No. The ZIP must contain a build-ready project. A Web project needs the required `package.json` and build script; a Native Android project needs Gradle build files and a wrapper. A plain HTML file or ordinary ZIP is not automatically an Android APK.

### Can AIAB sign APKs and verify their signatures?
Yes. AIAB can sign APKs with a Release Keystore and verify APK signatures. Back up your Release Keystore securely and never publish it on GitHub.

### Where can I get and install AIAB?
The source code and installation instructions are available in this GitHub repository. Clone it with Git in Termux and run `bash install.sh`. The complete command is provided in the Quick Install section above.

---

## First-Time Installation for New Termux Users

If Termux is newly installed or reset, copy and run this command **in one go**. It refreshes package lists, installs Git, downloads AIAB from GitHub, and runs the installer.

```bash
pkg update -y && pkg install -y git && git clone https://github.com/alaminboss22/AI-STUDIO-APP-BUILDER.git && cd "$HOME/AI-STUDIO-APP-BUILDER" && bash install.sh
```

**What the installer does:** Updates Termux package lists, checks/installs required build packages, attempts Shared Storage permission setup if needed, copies files into AIAB's private install folder, creates the `aiab` launcher, and starts the Builder.

**Tap Allow if Android requests permission.** Without storage permission, the APK will still be in the Builder's output folder, but it may not be copied to Downloads.

### Step-by-Step Installation

**Step 1 — Update packages and install Git**

```bash
pkg update -y && pkg install -y git
```

**Step 2 — Clone the GitHub repository**

```bash
git clone https://github.com/alaminboss22/AI-STUDIO-APP-BUILDER.git
```

If the repository folder already exists, do not clone it again. Use the update instructions instead.

**Step 3 — Run the installer**

```bash
cd "$HOME/AI-STUDIO-APP-BUILDER" && bash install.sh
```

The Builder starts automatically after installation. To launch it later:

```bash
aiab
```

## Build an APK from an Android Project Folder or ZIP: Import by Path

When building, enter the full path to the project folder or ZIP file in the Builder. No Android Document Picker or Termux:API app/package is required.

**You can enter an Android Download folder path directly:**

```text
/storage/emulated/0/Download/purenote
/storage/emulated/0/Download/purenote.zip
```

AIAB maps Android paths to Termux Shared Storage paths, so you usually do not need to enter a long Termux path.

A folder path is used directly—AIAB will not copy, move, or delete its files. A ZIP path is validated and extracted into a new numbered folder in the AIAB Workspace; the original ZIP and previous project folders remain untouched.

**Build safety:** When using a project folder directly, Gradle/npm may create or modify build files inside that folder. Back up the project first, or import a ZIP and build from the copy in the AIAB Workspace. AIAB does not automatically delete the original ZIP or previous project folders.

## Termux Shared Storage Permissions and Troubleshooting

**First, check Android permissions:**

1. Open **Settings → Apps → Termux** on your phone.
2. Open **Permissions** or **Special app access**.
3. If **All files access / Manage all files** is available, enable it for Termux. The option name may vary by Android version.
4. Fully close Termux and reopen it.

Then enable Termux Shared Storage:

```bash
termux-setup-storage
```

Tap **Allow** in the Android permission prompt. The Termux path to Downloads will then be:

```text
$HOME/storage/shared/Download/
```

If AIAB shows `Cannot access project folder` or `Permission denied`:

1. Check whether Termux can enter the folder:

   ```bash
   cd "$HOME/storage/shared/Download/purenote" && pwd
   ```

2. If you get `Permission denied`, grant Storage/Files permission under **Android Settings → Apps → Termux → Permissions**. If needed, close and reopen Termux.
3. Once access works, enter the Android path in AIAB again:

   ```text
   /storage/emulated/0/Download/purenote
   ```

**Remember:** Path mapping only converts paths; it cannot bypass Android permission errors.

**A Termux tool for building Android APK/AAB packages, signing APKs, and verifying signatures.**

## Menu Options

- `[1] Build Release APK` — Build a Release APK, sign it with your private Signing Key, and verify it
- `[2] Build AAB` — Build a Gradle Release AAB and verify its signature
- `[3] Sign APK` — Sign an APK
- `[4] Verify APK Signature` — Verify an APK signature
- `[5] Check Build Environment` — Check the build environment
- `[6] Create Signing Key` — Create/verify a reusable Release Signing Key before building an APK/AAB
- `[0] Exit` — Exit the tool

## Build a Release APK from an Android Project or Web App

Choose **Build APK** or **Build AAB**, then enter the project folder or ZIP path. A folder is used directly; a ZIP is extracted into the AIAB Workspace.

Supported project types:

- **Web App:** Must contain `package.json` and `scripts.build`.
- **Native Android:** Must contain `gradlew` and `build.gradle` or `build.gradle.kts`.

Not every ZIP exported from Google AI Studio is directly an APK. The project must contain the required Web or Android build structure.

## Android SDK Setup: Termux APK and AAB Build Environment

Web APK builds require Android SDK Platform API 35. If the SDK is missing, the tool will start setup.

<mark>**What should I do when this prompt appears?**</mark>

<mark>If you see `Download and install it now? [Y/n]:`, press **Enter** or type `Y` and press Enter. Wait while the download starts and the progress message appears, such as `[1/3] Downloading official Android SDK Platform 35...`. Do not close Termux during the download.</mark>

<mark>**Note:** An Internet connection and sufficient free storage for downloading and extracting are required. After the download completes, SDK setup will finish and the build will continue.</mark>

SDK path:

```text
$HOME/android-sdk/platforms/android-35/android.jar
```

Native Android builds require Android SDK, Java, and a correctly configured Gradle Wrapper.

## Automatic Gradle SDK Package and License Handling

If a Native Android build fails because a required SDK package is missing or its license has not been accepted, AIAB automatically:

1. Reads the required SDK package ID from the Gradle log.
2. Downloads official Google Android Command-line Tools if they are not installed, and verifies their SHA-256 checksum.
3. Accepts SDK license agreements using sdkmanager.
4. Installs the Build Tools / Platform package requested by Gradle.
5. Retries the same APK/AAB build once.

**You do not need to run sdkmanager commands manually.** This automatic fix may require Internet access and around 700 MB or more of free storage if Command-line Tools are not already installed. If setup fails, the complete Build Log will show the reason; existing projects, ZIP files, and Signing Keys will not be deleted.

## AAPT2 Compatibility in Termux

During Native Android APK/AAB builds, Maven's Linux AAPT2 binary may not run on Termux/Android ARM64. AIAB configures Gradle to use Termux's native `aapt2`. The installer checks and installs it; if it is missing, run:

```bash
pkg install aapt2
```

An SDK Metadata Version warning alone does not prove that the build failed. If the build fails, inspect the first actual Error/Exception in the complete Gradle Log; a later Shell or Wrapper Error may not be the root cause.

## Where Built Android APKs Are Saved

Built APKs are stored in the Builder's output folder:

```text
$HOME/.ai-studio-app-builder/output/
```

If storage permission is enabled, they are also copied to Downloads:

```text
$HOME/storage/downloads/AI-Studio-App-Builder/
```

Enable storage access with:

```bash
termux-setup-storage
```

After the build, AIAB shows an option to install the APK or save it to Downloads.

## Create a Separate Signing Key

Select `[6] Create Signing Key` from the main menu. You can create or verify a Release Keystore without building a project first. AIAB stores its reusable key at:

```text
$HOME/.ai-studio-app-builder/keys/aiab-release.jks
```

This key is used by default for later APK/AAB builds. If you have your own Keystore, provide its path. Keep the key and password securely backed up; do not commit them to GitHub or your project source.

## Release Signing Key Before Build

After selecting APK or AAB Build and entering the project folder/ZIP path, AIAB displays Signing Setup **before the build starts**.

1. If you already have a Release Keystore, enter its `.jks` / `.keystore` path.
2. If you do not have a key, press Enter at the Keystore Path prompt; AIAB will create/use a reusable `aiab-release.jks` in its private workspace.
3. Enter the Key Alias and Password. For a newly created key, the Alias and Password are requested before the build.
4. Gradle/Web Build starts only after the key is successfully verified or created. If Signing Setup fails, the build will not start.

AIAB's default reusable key is stored here:

```text
$HOME/.ai-studio-app-builder/keys/aiab-release.jks
```

The same default key can be reused across multiple projects. The key/password are not written into the project source folder; never commit them to GitHub. Back up the Keystore and password securely—a future update of the same app requires the same Signing Identity. If the Native Gradle Release configuration specifies an Alias (for example, `upload`), use that Alias in the prompt. AIAB provides `KEYSTORE_PATH`, `STORE_PASSWORD`, and `KEY_PASSWORD` to the build process; the project's Signing Configuration must be set up to use them.

## Release Build and Signing

- **Build APK:** Runs `assembleRelease` for Native Gradle projects. For Web projects, it creates a WebView APK and then signs it with your private Release Key.
- **Build AAB:** Runs `bundleRelease` for Native Android Gradle projects. If Gradle signs the output, AIAB verifies the signature; if it is unsigned, AIAB signs it with the private Release Key. If verification fails, it will not copy the file to Downloads.
- A Web ZIP alone cannot directly produce an AAB; an Android Gradle project is required.

## Sign and Verify an Android Release APK

- Use `[3] Sign APK` to sign an APK.
- Use `[4] Verify APK Signature` to verify its signature.
- The original APK remains unchanged; the signed copy is saved in the Output Folder.
- Keep the Keystore and password secure; do not upload them to GitHub.

## Building Android Apps from the Termux Terminal

Close other apps while building. Large projects may require more RAM and storage. If a build fails, review the displayed error and log.

**Developer:** Al Amin  
**License:** Proprietary / All rights reserved (custom, resale prohibited license)

---

## Verified Build Result — PureNote Release APK

<mark>**BUILD SUCCESSFUL in 1m 38s**</mark>

**The Release APK was successfully signed:**

<mark>`$HOME/.ai-studio-app-builder/output/purenote-9-release.apk`</mark>

**Copied to the phone's Downloads folder:**

<mark>`Download/AI-Studio-App-Builder/purenote-9-release.apk`</mark>

**Status:** <mark>**RELEASE APK BUILD COMPLETE**</mark>

The supplied Gradle Task Output and Build Messages for this build are preserved below.

```text
> Task :app:compileReleaseArtProfile FROM-CACHE
> Task :app:generateReleaseAssets UP-TO-DATE
> Task :app:mergeReleaseAssets
> Task :app:compressReleaseAssets FROM-CACHE
> Task :app:extractReleaseVersionControlInfo
> Task :app:extractProguardFiles
> Task :app:generateReleaseLintVitalReportModel
> Task :app:lintVitalAnalyzeRelease FROM-CACHE
> Task :app:lintVitalReportRelease
> Task :app:lintVitalRelease
> Task :app:processReleaseJavaRes
> Task :app:mergeReleaseJavaResource
> Task :app:optimizeReleaseResources FROM-CACHE
> Task :app:validateSigningRelease
> Task :app:writeReleaseAppMetadata
> Task :app:writeReleaseSigningConfigVersions
> Task :app:packageRelease
> Task :app:createReleaseApkListingFileRedirect
> Task :app:assembleRelease

BUILD SUCCESSFUL in 1m 38s
50 actionable tasks: 22 executed, 28 from cache
Configuration cache entry stored.
[SECURITY] Using the keystore collected before build: /data/data/com.termux/files/home/.ai-studio-app-builder/keys/aiab-release.jks
Keystore password for signer #1:
Key "upload" password for signer #1:
[SUCCESS] Release-signed APK: /data/data/com.termux/files/home/.ai-studio-app-builder/output/purenote-9-release.apk
[SUCCESS] Download/AI-Studio-App-Builder/purenote-9-release.apk

RELEASE APK BUILD COMPLETE
Signed APK: /data/data/com.termux/files/home/.ai-studio-app-builder/output/purenote-9-release.apk
Saved in phone Downloads when shared storage is enabled.

[1] Install Release APK
[0] Return
```

## Who Is AIAB For?

AIAB is useful for Android and Termux users, app developers, students, and learners who want to experiment with supported Android or Web app projects directly on their phone. Basic familiarity with the Termux terminal and project build files is helpful.

## Contributing

Suggestions, bug reports, and improvements are welcome. Please open an issue or submit a pull request through this GitHub repository. Do not include private signing keys, passwords, API credentials, or personal data in issues or commits.

## Support the Project

If AIAB is useful to you, consider starring the repository and sharing it with other Termux and Android development users.

<div align="center">

**Made for Android app building with Termux**

</div>

