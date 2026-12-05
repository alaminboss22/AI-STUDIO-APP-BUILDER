# AI Studio App Builder

<p align="center">
  <img src="assets/branding/AI-Studio-App-Builder-Dashboard.webp" alt="এআই স্টুডিও অ্যাপ নির্মাতা" width="100%">
</p>

**Termux-এ Android APK/AAB তৈরি, APK সাইন এবং স্বাক্ষর যাচাই করার টুল।**

## মালিকানা ও কঠোর ব্যবহারের নিষেধাজ্ঞা

<mark>**AI Studio App Builder-এর মূল Source Code-এর Copyright Owner: Al Amin।**</mark>

**এই Repository MIT License বা Open-Source License-এর অধীনে নয়।** Repository-তে Source Code প্রকাশ্যে দেখা গেলেও তা বিক্রি, পুনঃপ্রকাশ বা নিজের Product হিসেবে ব্যবহারের অনুমতি নয়।

**Al Amin-এর পূর্বলিখিত অনুমতি ছাড়া কেউ এই Project-এর মূল Source Code বা তার Modified/Rebranded Version:**
- **বিক্রি, Resell বা Paid Product-এ অন্তর্ভুক্ত করতে পারবে না।**
- **Commercial বা Non-commercial ভাবে Redistribute/Publish করতে পারবে না।**
- **কপি, পরিবর্তন, Derivative App/Builder তৈরি বা নিজের নামে মালিকানা দাবি করতে পারবে না।**
- **এই Source Code ব্যবহার করে নিজের নামে Commercial App Builder বাজারজাত করতে পারবে না।**

**ব্যতিক্রম কেবল Copyright Owner-এর স্পষ্ট লিখিত অনুমতিতে।** এই শর্তের বিস্তারিত Repository-র `LICENSE` ফাইলে রয়েছে। Third-party Library/Dependency তাদের নিজস্ব License-এর অধীন থাকবে।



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

## নতুন Termux-এ প্রথমবার Setup

নতুন অথবা Reset করা Termux-এ নিচের সম্পূর্ণ Command একবার Paste করে চালান। প্রথমে Git Install হবে, Repository Clone হবে, তারপর Installer Package List Update করে প্রয়োজনীয় Build/Runtime Package Install করবে, Storage Permission Setup করবে, Launcher তৈরি করবে এবং Builder চালু করবে।

```bash
pkg update -y && pkg install -y git && git clone https://github.com/alaminboss22/AI-STUDIO-APP-BUILDER.git && cd AI-STUDIO-APP-BUILDER && bash install.sh
```

Installer স্বয়ংক্রিয়ভাবে Bash, Git, Node.js/npm, OpenJDK 21, unzip/zip, curl/wget, `aapt2`, `d8` এবং `apksigner` Install/Check করবে। `zipalign` বর্তমান AIAB Signing Flow-এর ঐচ্ছিক Dependency; Environment Check-এ এটি Optional হিসেবে দেখানো হয়। আগে থেকেই থাকা Package অকারণে পুনরায় Install করা হয় না।

Install সফল হলে Builder স্বয়ংক্রিয়ভাবে চালু হবে। পরে চালাতে:

```bash
aiab
```

## নতুন ও অভিজ্ঞ Termux ব্যবহারকারীদের কমান্ড

### নতুন ব্যবহারকারী (প্রথমবার Install)

নতুন Termux হলে একবারে নিচের কমান্ডগুলো ক্রমানুসারে চালান। প্রতিটি ধাপ সফল হলে পরের ধাপে যান।

**ধাপ ১ — Package আপডেট ও Git Install**

```bash
pkg update -y && pkg upgrade -y && pkg install -y git
```

**ধাপ ২ — AI Studio App Builder Download**

```bash
git clone https://github.com/alaminboss22/AI-STUDIO-APP-BUILDER.git
```

Repository আগে থেকেই থাকলে আবার Clone করবেন না; নিচের Update অংশ ব্যবহার করুন।

**ধাপ ৩ — Project Folder-এ যান ও Installer চালান**

```bash
cd "$HOME/AI-STUDIO-APP-BUILDER" && bash install.sh
```

Installer-এর নির্দেশনা অনুসরণ করুন। Android Storage Permission চাইলে Allow দিন। Install শেষে চালু করুন:

```bash
aiab
```

### অভিজ্ঞ ব্যবহারকারী (দ্রুত Install / Update)

Repository আগে Clone করা থাকলে:

```bash
cd "$HOME/AI-STUDIO-APP-BUILDER" || exit 1
git pull --ff-only
bash install.sh
aiab
```

**কমান্ডের কাজ:** `git pull --ff-only` শুধু Fast-forward Update করবে; Local পরিবর্তনের সঙ্গে সংঘর্ষ হলে জোর করে Merge করবে না।

### দ্রুত Run ও Environment Check

```bash
# Builder চালু
aiab

# Project Repository-তে প্রবেশ
cd "$HOME/AI-STUDIO-APP-BUILDER"

# Git-এর বর্তমান অবস্থা দেখুন
git status --short --branch

# Installed AIAB Version/Files আপডেটের আগে Repository যাচাই
git log -1 --oneline

# Build Environment পরীক্ষা
# AIAB Menu থেকে [5] Check Build Environment নির্বাচন করুন
```

### সাধারণ সমস্যা হলে

**`aiab: command not found`** — Installer পুনরায় চালান:

```bash
cd "$HOME/AI-STUDIO-APP-BUILDER" && bash install.sh
```

**Repository Folder নেই** — Clone করুন:

```bash
git clone https://github.com/alaminboss22/AI-STUDIO-APP-BUILDER.git
```

**Storage Permission সমস্যা** — চালান এবং Android Popup-এ Allow দিন:

```bash
termux-setup-storage
```

**Package Mirror/Download সমস্যা** — Termux-এর Repository নির্বাচন করে আবার Update দিন:

```bash
termux-change-repo
pkg update
```

**Build Error** — AIAB Menu থেকে `[5] Check Build Environment` চালান, তারপর Build Log-এর প্রথম প্রকৃত Error পরীক্ষা করুন। Keystore/Password বা Project File মুছে সমস্যা সমাধানের চেষ্টা করবেন না।

## আপডেট

Builder Menu থেকে আগে `[0] Exit` নির্বাচন করে Termux Prompt-এ ফিরে আসুন। তারপর চালান:

```bash
cd "$HOME/AI-STUDIO-APP-BUILDER" &&
git pull --ff-only &&
bash install.sh
```

আপডেট শেষে চালান:

```bash
aiab
```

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

Web APK তৈরির জন্য Android SDK Platform API 35 প্রয়োজন। SDK না থাকলে Tool Setup শুরু করবে। SDK-এর Path:

```text
$HOME/android-sdk/platforms/android-35/android.jar
```

Native Android Build-এর জন্য Android SDK, Java এবং Gradle Wrapper সঠিকভাবে Setup থাকতে হবে।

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
