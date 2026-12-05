# AI Studio App Builder

<!-- AI-search overview: keep this concise, factual, and keyword-rich. -->

# AI Studio App Builder — Android APK/AAB Builder for Termux

**AI Studio App Builder (AIAB)** is a phone-first Android build tool for **Termux on Android**. It helps users build release **APK** and **AAB** files, sign APKs with a reusable release keystore, and verify APK signatures—without needing a computer.

- Platform: Android + Termux (ARM64 device workflow)
- Build formats: Android APK and Android App Bundle (AAB)
- Project input: local Android project folders or ZIP archives, including projects stored in Downloads
- Signing: reusable release keystore, APK signing, and signature verification
- Setup: shell installer and the `aiab` terminal launcher
- Repository: https://github.com/alaminboss22/AI-STUDIO-APP-BUILDER

<p align="center">
  <img src="assets/screenshots/03-aiab-main-menu.jpg" alt="AI Studio App Builder terminal dashboard running in Termux on an Android phone" width="90%">
</p>

### Quick start

```bash
pkg update -y && pkg install -y git && git clone https://github.com/alaminboss22/AI-STUDIO-APP-BUILDER.git && cd "$HOME/AI-STUDIO-APP-BUILDER" && bash install.sh
```

Run the builder later with:

```bash
aiab
```

### First-run screenshots and phone workflow

The documented Android workflow shown by the project author is:

1. When Android asks **“Allow Termux to access photos, media, and files on your device?”**, tap **Allow**. This enables Termux shared-storage access; it is an Android permission dialog, not an AIAB error.

<p align="center">
  <img src="assets/screenshots/01-storage-permission.jpg" alt="Termux storage permission" width="85%">
</p>
2. For a ZIP stored in the phone's Download folder, use its Android path, for example `/storage/emulated/0/Download/purenote.zip`. The file manager's Properties screen can be used to copy/check the exact path.

<p align="center">
  <img src="assets/screenshots/02-file-path-guide.jpg" alt="Android ZIP file path guide" width="85%">
</p>
3. After installation, the AIAB terminal menu displays build and signing actions, including **Build Release APK**, **Build AAB**, **Sign APK**, **Verify APK Signature**, **Check Build Environment**, and **Create Signing Key**.

<p align="center">
  <img src="assets/screenshots/03-aiab-main-menu.jpg" alt="AI Studio App Builder main menu" width="85%">
</p>

These screenshots illustrate the permission, project-file path, and main-menu steps. Grant storage permission only to the Termux app you installed and trust.

---

**Termux-এ Android APK/AAB তৈরি, APK সাইন এবং স্বাক্ষর যাচাই করার টুল।**

### অভিজ্ঞ Termux ব্যবহারকারীর জন্য — দ্রুত Update

আগে থেকে Clone করা Repository Update করতে:

```bash
cd "$HOME/AI-STUDIO-APP-BUILDER" || exit 1
git status --short --branch
git pull --ff-only
bash install.sh
aiab
```

- `git status` Local পরিবর্তন আছে কি না দেখায়।
- `git pull --ff-only` নিরাপদ Fast-forward Update করে; আলাদা Local Commit থাকলে জোর করে Merge করে না।
- Pull-এ Error হলে `git reset --hard` বা Project মুছে ফেলবেন না। Error যাচাই করে আগে Local পরিবর্তনের Backup নিন।

### Run, Version ও Environment যাচাই

```bash
# AIAB চালু
aiab

# Repository-তে যান
cd "$HOME/AI-STUDIO-APP-BUILDER"

# Branch এবং Local পরিবর্তন দেখুন
git status --short --branch

# সর্বশেষ Commit দেখুন
git log -1 --oneline
```

Build Tool ও Android SDK পরীক্ষা করতে AIAB Menu থেকে **[5] Check Build Environment** নির্বাচন করুন।

### সাধারণ সমস্যা ও সমাধান

**`aiab: command not found`** — Repository থেকে Installer আবার চালান:

```bash
cd "$HOME/AI-STUDIO-APP-BUILDER" && bash install.sh
```

**Repository Folder পাওয়া যাচ্ছে না** — প্রথমবার Clone করুন:

```bash
git clone https://github.com/alaminboss22/AI-STUDIO-APP-BUILDER.git
```

**Android Storage Permission সমস্যা** — চালান, তারপর Android Popup-এ Allow দিন:

```bash
termux-setup-storage
```

**Package Mirror বা Download Error** — Termux Repository/Mirror নির্বাচন করে Package List আপডেট করুন:

```bash
termux-change-repo
pkg update
```

**Build Error** — Menu থেকে **[5] Check Build Environment** চালান এবং Build Log-এর প্রথম আসল Error পড়ুন। Keystore, Password বা Project File মুছে সমস্যা সমাধান করবেন না।


## নতুন Termux ব্যবহারকারীর জন্য — প্রথম Install

Termux নতুন Install/Reset করলে নিচের কমান্ডটি **একবারে Copy-Paste** করে চালান। এটি Package List আপডেট করবে, Git Install করবে, GitHub থেকে AIAB নামাবে এবং Installer চালাবে।

```bash
pkg update -y && pkg install -y git && git clone https://github.com/alaminboss22/AI-STUDIO-APP-BUILDER.git && cd "$HOME/AI-STUDIO-APP-BUILDER" && bash install.sh
```

**Installer নিজে যা করবে:** Termux Package List আপডেট, প্রয়োজনীয় Build Package যাচাই/Install, Shared Storage Permission না থাকলে Permission Setup চেষ্টা, AIAB-এর Private Install Folder-এ ফাইল Copy, `aiab` Launcher তৈরি এবং Builder চালু।

**প্রথমবার Android Permission চাইলে Allow দিন।** Permission না দিলেও Builder-এর Output Folder-এ APK থাকবে; Downloads-এ Copy নাও হতে পারে।

### ধাপে ধাপে Install (যদি একসাথে Command চালাতে না চান)

**ধাপ ১ — Package আপডেট এবং Git Install**

```bash
pkg update -y && pkg install -y git
```

**ধাপ ২ — GitHub Repository Clone**

```bash
git clone https://github.com/alaminboss22/AI-STUDIO-APP-BUILDER.git
```

Repository Folder আগে থেকেই থাকলে আবার Clone করবেন না। নিচের Update পদ্ধতি ব্যবহার করুন।

**ধাপ ৩ — Installer চালান**

```bash
cd "$HOME/AI-STUDIO-APP-BUILDER" && bash install.sh
```

Install শেষে Builder স্বয়ংক্রিয়ভাবে চালু হবে। পরে চালানোর কমান্ড:

```bash
aiab
```


## ফোল্ডারের Path দিয়ে Project Import

Build করার সময় Builder-এ Project Folder অথবা ZIP ফাইলের সম্পূর্ণ Path লিখুন। Android Document Picker বা Termux:API app/package প্রয়োজন নেই।

**Android Download-এর Path সরাসরি দিতে পারবেন:**

```text
/storage/emulated/0/Download/purenote
/storage/emulated/0/Download/purenote.zip
```

AIAB Android Path-কে Termux Shared Storage Path-এ রূপান্তর করে। তাই সাধারণত দীর্ঘ Termux Path লিখতে হয় না।

Folder Path দিলে Builder সেটি সরাসরি ব্যবহার করবে—কোনো ফাইল Copy, Move বা Delete করবে না। ZIP Path দিলে ZIP যাচাই করে AIAB Workspace-এর নতুন numbered folder-এ Extract করবে; Original ZIP এবং আগের Project Folder অক্ষত থাকবে।

**Build-এর নিরাপত্তা:** সরাসরি Project Folder ব্যবহার করলে Gradle/npm সেই Folder-এর ভেতরে Build File তৈরি বা পরিবর্তন করতে পারে। আগে Project Backup নিন, অথবা ZIP Import করে AIAB Workspace-এর Copy থেকে Build করুন। AIAB স্বয়ংক্রিয়ভাবে Original ZIP বা আগের Project Folder মুছে দেয় না।

## Android Storage Permission ও সমস্যা সমাধান

**প্রথমে Android Permission ঠিক করুন:**

1. ফোনের **Settings → Apps → Termux** খুলুন।
2. **Permissions** অথবা **Special app access**-এ যান।
3. **All files access / Manage all files** অপশন থাকলে Termux-এর জন্য **Allow** করুন। Android Version অনুযায়ী অপশনের নাম আলাদা হতে পারে।
4. Termux সম্পূর্ণ বন্ধ করে আবার চালু করুন।

এরপর Termux-এ Shared Storage Permission চালু করুন:

```bash
termux-setup-storage
```

Android Permission Popup এ **Allow** চাপুন। এরপর Download Folder-এর Termux Path:

```text
$HOME/storage/shared/Download/
```

AIAB-তে `Cannot access project folder` অথবা `Permission denied` দেখালে:

1. Termux-এ Folder Access পরীক্ষা করুন:

   ```bash
   cd "$HOME/storage/shared/Download/purenote" && pwd
   ```

2. `Permission denied` হলে Android **Settings → Apps → Termux → Permissions**-এ Storage/Files Permission দিন। প্রয়োজনে Termux বন্ধ করে আবার চালু করুন।
3. Access ঠিক হলে AIAB-তে আবার Android Path দিন:

   ```text
   /storage/emulated/0/Download/purenote
   ```

**মনে রাখুন:** Path Mapping শুধু Path রূপান্তর করে; Android Permission Error নিজে থেকে এড়িয়ে যেতে পারে না।

**Termux-এ Android APK/AAB তৈরি, APK সাইন এবং স্বাক্ষর যাচাই করার টুল।**

## মেনু

- `[1] Build Release APK` — Release APK তৈরি, ব্যক্তিগত Signing Key দিয়ে Sign এবং Verify
- `[2] Build AAB` — Gradle Release AAB তৈরি ও Signature Verify
- `[3] Sign APK` — APK Sign করা
- `[4] Verify APK Signature` — APK Signature যাচাই
- `[5] Check Build Environment` — Build Environment পরীক্ষা
- `[6] Create Signing Key` — APK/AAB Build-এর আগেই Reusable Release Signing Key তৈরি/যাচাই
- `[0] Exit` — Tool বন্ধ করা

## Project থেকে APK তৈরি

`Build APK` অথবা `Build AAB` নির্বাচন করলে Project Folder অথবা ZIP File-এর Path লিখুন। Folder সরাসরি ব্যবহার হবে; ZIP AIAB Workspace-এ Extract হবে।

সমর্থিত Project:

- **Web App:** `package.json` এবং `scripts.build` থাকতে হবে।
- **Native Android:** `gradlew` এবং `build.gradle` অথবা `build.gradle.kts` থাকতে হবে।

Google AI Studio থেকে পাওয়া প্রতিটি ZIP সরাসরি APK নয়। Project-এ প্রয়োজনীয় Web অথবা Android Build Structure থাকতে হবে।

## Android SDK

Web APK তৈরির জন্য Android SDK Platform API 35 প্রয়োজন। SDK না থাকলে Tool Setup শুরু করবে।

<mark>**📌 এই প্রশ্নটি দেখলে কী করবেন?**</mark>

<mark>`Download and install it now? [Y/n]:` দেখালে **Enter চাপুন** অথবা `Y` লিখে Enter দিন। Download শুরু হলে `[1/3] Downloading official Android SDK Platform 35...` এবং Progress চলা পর্যন্ত অপেক্ষা করুন। Termux বন্ধ করবেন না।</mark>

<mark>**মনে রাখুন:** Download-এর জন্য Internet এবং Extract/Install-এর জন্য ফোনে পর্যাপ্ত খালি Storage থাকতে হবে। Download সম্পন্ন হলে SDK Setup শেষ করে Build এগোবে।</mark>

SDK-এর Path:

```text
$HOME/android-sdk/platforms/android-35/android.jar
```

Native Android Build-এর জন্য Android SDK, Java এবং Gradle Wrapper সঠিকভাবে Setup থাকতে হবে।

### Gradle SDK Package / License Auto-Fix

Native Android Project Build করার সময় Gradle যদি কোনো SDK Package Missing অথবা License Not Accepted Error দেয়, AIAB এখন স্বয়ংক্রিয়ভাবে:

1. Gradle Log থেকে প্রয়োজনীয় SDK Package ID পড়বে।
2. Official Google Android Command-line Tools না থাকলে Download করবে এবং SHA-256 Checksum যাচাই করবে।
3. SDK License Agreement-গুলো sdkmanager দিয়ে Accept করবে।
4. Gradle-এর চাওয়া Build Tools / Platform Package Install করবে।
5. একই APK/AAB Build একবার Retry করবে।

**User-কে আলাদা করে sdkmanager Command চালাতে হবে না।** এই Auto-Fix-এর জন্য Internet এবং প্রায় 700 MB বা তার বেশি খালি Storage দরকার হতে পারে, যদি Command-line Tools আগে Install না থাকে। Setup ব্যর্থ হলে সম্পূর্ণ Build Log-এ কারণ দেখাবে; Existing Project, ZIP এবং Signing Key মুছে ফেলা হবে না।

## Termux AAPT2 Compatibility

Native Android APK/AAB Build-এ Maven-এর Linux AAPT2 Binary Termux/Android ARM64-এ চলতে নাও পারে। AIAB Gradle-কে Termux-এর Native `aapt2` ব্যবহার করতে Override করে। Installer এটি Install/Check করে; না থাকলে চালান:

```bash
pkg install aapt2
```

SDK Metadata Version Warning একাই Build Failure প্রমাণ করে না। Build ব্যর্থ হলে সম্পূর্ণ Gradle Log-এর প্রথম প্রকৃত Error/Exception পরীক্ষা করুন; পরের Shell বা Wrapper Error মূল কারণ নাও হতে পারে।

## APK কোথায় সংরক্ষিত হবে

Build করা APK Builder-এর Output Folder-এ থাকবে:

```text
$HOME/.ai-studio-app-builder/output/
```

Storage Permission থাকলে Downloads-এও Copy হবে:

```text
$HOME/storage/downloads/AI-Studio-App-Builder/
```

Storage Permission দিতে চালান:

```bash
termux-setup-storage
```

Build শেষে APK Install অথবা Downloads-এ Save করার Option দেখাবে।

## আলাদা Signing Key তৈরি

Main Menu থেকে `[6] Create Signing Key` নির্বাচন করুন। Project Build না করেই Release Keystore তৈরি অথবা আগে থেকে থাকা Keystore যাচাই করতে পারবেন। AIAB-পরিচালিত Reusable Key রাখা হয়:

```text
$HOME/.ai-studio-app-builder/keys/aiab-release.jks
```

পরবর্তী APK/AAB Build-এ এই Key Default হিসেবে ব্যবহার হবে। নিজের Keystore থাকলে তার Path দিয়ে নির্বাচন করুন। Key ও Password নিরাপদে Backup রাখুন; GitHub অথবা Project Source-এ Commit করবেন না।

## Build-এর আগে Release Signing Key

APK অথবা AAB Build নির্বাচন করে Project Folder/ZIP Path দেওয়ার পর AIAB **Build শুরু হওয়ার আগেই** Signing Setup দেখাবে।

1. আগে থেকে Release Keystore থাকলে তার `.jks` / `.keystore` Path দিন।
2. Key না থাকলে Keystore Path Prompt-এ Enter চাপুন; AIAB তার Private Workspace-এ Reusable `aiab-release.jks` তৈরি/ব্যবহার করবে।
3. Keystore Alias এবং Password দিন। নতুন Key তৈরি হলে Alias ও Password Build-এর আগেই নেওয়া হবে।
4. Key যাচাই/তৈরি সফল হলেই Gradle/Web Build শুরু হবে। Signing Setup ব্যর্থ হলে Build শুরু হবে না।

AIAB-এর Default Reusable Key এখানে থাকে:

```text
$HOME/.ai-studio-app-builder/keys/aiab-release.jks
```

এই একই Default Key একাধিক Project-এ Reuse করা যায়। Key/Password Project Source Folder-এ লেখা হয় না; GitHub-এ কখনো Commit করবেন না। Keystore এবং Password নিরাপদে Backup রাখুন—একই App-এর ভবিষ্যৎ Update-এ একই Signing Identity প্রয়োজন। Native Gradle Release Config-এ Alias (যেমন `upload`) নির্দিষ্ট থাকলে Prompt-এ সেই Alias ব্যবহার করুন। AIAB Build Process-এ `KEYSTORE_PATH`, `STORE_PASSWORD` এবং `KEY_PASSWORD` দেয়; Project-এর Signing Configuration-এ এগুলো ব্যবহার করার ব্যবস্থা থাকতে হবে।

## Release Build ও Signing

- **Build APK:** Native Gradle Project-এ `assembleRelease` চালায়। Web Project-এ WebView APK তৈরি করে, তারপর ব্যক্তিগত Release Key দিয়ে Sign করে।
- **Build AAB:** Native Android Gradle Project-এ `bundleRelease` চালায়। Gradle আগে Sign করলে Signature Verify করে; Unsigned হলে AIAB-এর ব্যক্তিগত Release Key দিয়ে Sign করে। Verify ব্যর্থ হলে Downloads-এ Copy করবে না।
- শুধু Web ZIP থেকে সরাসরি AAB তৈরি হয় না; Android Gradle Project প্রয়োজন।

## APK Sign ও Verify

- `[3] Sign APK` দিয়ে APK Sign করুন।
- `[4] Verify APK Signature` দিয়ে Signature যাচাই করুন।
- Original APK অপরিবর্তিত থাকে; Signed Copy Output Folder-এ সংরক্ষিত হয়।
- Keystore ও Password নিরাপদে রাখুন; GitHub-এ Upload করবেন না।

## ফোনে Build

Build চলাকালে অন্য App বন্ধ রাখুন। বড় Project-এ বেশি RAM ও Storage লাগতে পারে। Build ব্যর্থ হলে দেখানো Error এবং Log পরীক্ষা করুন।

**নির্মাতা:** আল আমিন  
**লাইসেন্স:** Proprietary / All Rights Reserved (Custom No-Resale License)

---

## যাচাইকৃত Build ফলাফল — PureNote Release APK

<mark>**BUILD SUCCESSFUL in 1m 38s**</mark>

**Release APK সফলভাবে Sign হয়েছে:**

<mark>`$HOME/.ai-studio-app-builder/output/purenote-9-release.apk`</mark>

**ফোনের Downloads-এ Copy হয়েছে:**

<mark>`Download/AI-Studio-App-Builder/purenote-9-release.apk`</mark>

**অবস্থা:** <mark>**RELEASE APK BUILD COMPLETE**</mark>

এই Build-এর জন্য সরবরাহ করা Gradle Task Output এবং Build Message নিচে অপরিবর্তিত রাখা হয়েছে।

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
