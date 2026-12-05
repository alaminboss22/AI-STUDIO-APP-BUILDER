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

## Quick Install

**Copy and run in Termux:**

```bash
pkg update -y && pkg install -y git
git clone https://github.com/alaminboss22/AI-STUDIO-APP-BUILDER.git
cd "$HOME/AI-STUDIO-APP-BUILDER"
bash install.sh
```

Launch AIAB anytime:

```bash
aiab
```

---

## About AIAB

AI Studio App Builder (AIAB) is a Termux command-line tool for building supported Android and Web projects.

**Features:** Release APK/AAB builds, project folder/ZIP import, reusable signing key, APK signing and verification, and build-environment checks.

> Projects must be build-ready. A plain HTML file or arbitrary ZIP cannot automatically become an APK.

## Preview

<div align="center">
<img src="assets/screenshots/01-storage-permission.jpg" width="150" alt="Storage permission"/>
<img src="assets/screenshots/02-file-path-guide.jpg" width="150" alt="Project path"/>
<img src="assets/screenshots/03-aiab-main-menu.jpg" width="150" alt="AIAB menu"/>
</div>

## Requirements

- Android phone with Termux (ARM64 recommended)
- Internet and sufficient free storage
- Java, Android SDK, Gradle and required packages
- Storage permission to access Downloads

## Project Import

Enable storage access:

```bash
termux-setup-storage
```

Enter a project folder or ZIP path in AIAB, such as:

```text
/storage/emulated/0/Download/my-project
/storage/emulated/0/Download/my-project.zip
```

## Supported Projects

- **Android:** Gradle project with `gradlew` and Gradle build files
- **Web:** Build-ready project with `package.json` and `scripts.build`; packaged as a WebView APK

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

<details>
<summary><strong>📦 Output Locations & Signing Key</strong></summary>

APK output:

```text
$HOME/.ai-studio-app-builder/output/
```

With storage permission, APKs are copied to:

```text
$HOME/storage/downloads/AI-Studio-App-Builder/
```

Reusable signing key:

```text
$HOME/.ai-studio-app-builder/keys/aiab-release.jks
```

**Keep your Keystore and passwords private. Never commit them to GitHub.**

</details>

<details>
<summary><strong>🔄 Update AIAB</strong></summary>

```bash
cd "$HOME/AI-STUDIO-APP-BUILDER"
git pull --ff-only
bash install.sh
```

If updating fails, review local changes and back them up. Avoid destructive reset commands.

</details>

<details>
<summary><strong>🛠 Troubleshooting</strong></summary>

- **`aiab: command not found`:** Run `bash install.sh` inside the repository.
- **Storage denied:** Run `termux-setup-storage` and allow Android permission.
- **Build error:** Select **5 — Check Build Environment** and inspect the first actual error in the build log.
- **Missing SDK package/license:** AIAB reads the Gradle-specific log, extracts reported package IDs, accepts SDK licenses, installs the components through `sdkmanager`, and retries the build once. If automatic setup cannot resolve it, inspect the printed full log path.

</details>

<details>
<summary><strong>❓ Frequently Asked Questions</strong></summary>

**Can I build APKs without a PC?**  
Yes, supported projects can be built on a compatible Termux phone.

**Can any AI Studio ZIP become an APK?**  
No. It must contain a supported, build-ready Web or Android project.

**Can I build an AAB from a Web project?**  
No. AAB requires a Native Android Gradle project.

</details>

<details>
<summary><strong>✅ Verified Build Result</strong></summary>

A PureNote Release APK was successfully built, signed, and copied to Downloads during project testing.

</details>

<details>
<summary><strong>🤝 Contributing & Support</strong></summary>

Report issues or suggest improvements through the [GitHub repository](https://github.com/alaminboss22/AI-STUDIO-APP-BUILDER).

Never include credentials, passwords, or signing keys in issues or commits.

</details>

---

**Developer:** Al Amin  
**License:** PolyForm Noncommercial License 1.0.0. See [LICENSE](LICENSE) for terms and required notices.
