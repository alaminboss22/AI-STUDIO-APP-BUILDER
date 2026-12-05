<div align="center">

<img src="assets/screenshots/03-aiab-main-menu.jpg" alt="AI Studio App Builder" width="150"/>

# AI Studio App Builder (AIAB)

### Build Android APK & AAB Directly on Termux

<p>
  <a href="https://github.com/alaminboss22/AI-STUDIO-APP-BUILDER"><strong>GitHub Repository</strong></a>
</p>

<p>
  <img src="https://img.shields.io/badge/Purpose-Android%20Development-blue.svg" alt="Purpose: Android Development">
  <img src="https://img.shields.io/badge/Platform-Termux%20%7C%20Android-brightgreen.svg" alt="Platform: Termux and Android">
  <img src="https://img.shields.io/badge/Build-APK%20%7C%20AAB-yellow.svg" alt="Build: APK and AAB">
  <img src="https://img.shields.io/badge/Interface-Terminal-lightgrey.svg" alt="Interface: Terminal">
</p>

**Build supported Android projects on your phone—no PC required.**

</div>

---

<a id="english-readme"></a>

## AI Studio App Builder

AI Studio App Builder (AIAB) is a Termux-based Android build utility. It brings an Android app build workflow to the Linux command-line environment on your phone.

AIAB helps you import supported project folders or ZIP files, build Release APKs or Android App Bundles, manage a reusable signing key, and verify APK signatures.

> **Important:** AIAB is a terminal tool for supported, build-ready projects. A plain HTML file or an arbitrary ZIP is not automatically an Android application.

<a id="table-of-contents"></a>

## Table of Contents

- What Is AIAB?
- Main Features
- Project Preview
- Termux & Android Requirements
- Install and Set Up AIAB
- Termux Storage & Project Import
- Menu Options
- Build APK / AAB
- Android SDK and Gradle Setup
- Signing Key & APK Verification
- Output Locations
- Troubleshooting
- Frequently Asked Questions
- Verified Build Result
- Contributing & Support

<a id="what-is-ai-studio-app-builder"></a>

## What Is AI Studio App Builder?

AIAB is designed for Android users who want to build apps on-device using Termux, Java, Android SDK, and Gradle. It supports Android Gradle projects and supported Web projects packaged as WebView APKs.

### How AIAB Helps

- Build supported Android APKs from a phone.
- Build Android App Bundles (AAB) from supported Gradle projects.
- Import project folders or ZIP archives from Android storage.
- Create or reuse a Release Keystore.
- Sign APKs and verify their signatures.
- Check the Android build environment from the terminal.

## Project Preview

<div align="center">

<img src="assets/screenshots/01-storage-permission.jpg" width="160" alt="Termux storage permission setup" />
<img src="assets/screenshots/02-file-path-guide.jpg" width="160" alt="Android project path guide" />
<img src="assets/screenshots/03-aiab-main-menu.jpg" width="160" alt="AIAB main menu" />

</div>

<a id="termux-android-requirements"></a>

## Termux & Android Requirements

| Component | Requirement |
| :--- | :--- |
| **Platform** | Android with a compatible Termux environment (ARM64 workflow) |
| **Terminal** | Termux installed from a trusted source |
| **Internet** | Required for initial packages and SDK downloads |
| **Storage** | Enough free space for project files, SDK packages, and build outputs |
| **Build tools** | Java, Android SDK, Gradle, and required Termux packages |
| **Permission** | Shared Storage access when importing from Downloads or exporting APKs |

Build compatibility depends on the project configuration and your phone's available RAM and storage. Large projects can take longer or may exceed device resources.

<a id="install-and-setup-aiab"></a>

## Install and Set Up AIAB

<details>
<summary><strong>Termux (Android) — Installation Steps</strong></summary>

### 1. Update Termux and install Git

```bash
pkg update -y && pkg install -y git
```

### 2. Clone AIAB from GitHub

```bash
git clone https://github.com/alaminboss22/AI-STUDIO-APP-BUILDER.git
```

### 3. Run the installer

```bash
cd "$HOME/AI-STUDIO-APP-BUILDER" && bash install.sh
```

The installer checks and installs required build packages, configures the AIAB launcher, and starts the Builder.

### 4. Launch AIAB later

```bash
aiab
```

</details>

<details>
<summary><strong>Quick Install — Run in One Go</strong></summary>

```bash
pkg update -y && pkg install -y git && git clone https://github.com/alaminboss22/AI-STUDIO-APP-BUILDER.git && cd "$HOME/AI-STUDIO-APP-BUILDER" && bash install.sh
```

</details>

<a id="termux-storage-project-import"></a>

## Termux Storage & Project Import

Before importing projects from the phone's Download folder, enable Termux shared storage:

```bash
termux-setup-storage
```

Tap **Allow** when Android displays the permission prompt.

Example project paths:

```text
/storage/emulated/0/Download/project-folder
/storage/emulated/0/Download/project.zip
```

AIAB accepts a project folder or ZIP path. A folder is used directly; a ZIP is extracted into a new workspace folder. The original ZIP is kept.

> **Build safety:** Gradle or npm may create build files inside a project folder used directly. Back up important projects first, or import a ZIP and build from the workspace copy.

## Menu Options

| Option | Function |
| :--- | :--- |
| `[1]` | Build Release APK |
| `[2]` | Build AAB |
| `[3]` | Sign APK |
| `[4]` | Verify APK Signature |
| `[5]` | Check Build Environment |
| `[6]` | Create Signing Key |
| `[0]` | Exit |

## Supported Project Types

- **Native Android:** Gradle project containing `gradlew` and `build.gradle` or `build.gradle.kts`.
- **Web App:** Build-ready web project containing `package.json` and a `scripts.build` entry; AIAB packages supported web builds as WebView APKs.

A Web project cannot directly produce an AAB through the WebView workflow. A Native Android Gradle project is required for AAB builds.

---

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

