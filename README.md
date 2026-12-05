## এআই স্টুডিও অ্যাপ নির্মাতা

<!-- এআই অনুসন্ধানের সারসংক্ষেপ: সংক্ষিপ্ত, তথ্যভিত্তিক ও প্রাসঙ্গিক কীওয়ার্ডসমৃদ্ধ রাখুন। -->

## এআই স্টুডিও অ্যাপ নির্মাতা — Termux-এ Android APK/AAB তৈরির টুল

**AI Studio App Builder (AIAB)** হলো **Android-এর Termux**-এর জন্য ফোনকেন্দ্রিক অ্যাপ বিল্ড টুল। এটি কম্পিউটার ছাড়াই Release **APK** ও **AAB** তৈরি, পুনরায় ব্যবহারযোগ্য Release Keystore দিয়ে APK সাইন এবং APK-এর স্বাক্ষর যাচাই করতে সাহায্য করে।

- প্ল্যাটফর্ম: Android + Termux (ARM64 ডিভাইসের কার্যপ্রণালি)
- বিল্ডের ধরন: Android APK ও Android App Bundle (AAB)
- প্রজেক্ট ইনপুট: ফোনে থাকা Android প্রজেক্ট ফোল্ডার বা ZIP ফাইল, Downloads-এ থাকা প্রজেক্টসহ
- স্বাক্ষর: পুনর্ব্যবহারযোগ্য Release Keystore, APK সাইন এবং স্বাক্ষর যাচাই
- সেটআপ: Shell Installer এবং `aiab` টার্মিনাল লঞ্চার
- Repository: https://github.com/alaminboss22/AI-STUDIO-APP-BUILDER

<p align="center">
  <img src="assets/screenshots/03-aiab-main-menu.jpg" alt="Android ফোনের Termux-এ AI Studio App Builder টার্মিনাল মেনু" width="90%">
</p>

### Termux-এ Android APK Builder ইনস্টল করার দ্রুত পদ্ধতি

```bash
pkg update -y && pkg install -y git && git clone https://github.com/alaminboss22/AI-STUDIO-APP-BUILDER.git && cd "$HOME/AI-STUDIO-APP-BUILDER" && bash install.sh
```

পরে Builder চালু করতে ব্যবহার করুন:

```bash
aiab
```

### Android ফোনে Termux APK Builder সেটআপ ও ব্যবহারের নির্দেশিকা

প্রজেক্ট নির্মাতার দেখানো Android ব্যবহারের ধাপগুলো:

1. When Android asks **“Allow Termux to access photos, media, and files on your device?”**, tap **Allow**. এতে Termux-এর Shared Storage ব্যবহারের অনুমতি চালু হয়। এটি Android-এর অনুমতি চাওয়ার বার্তা, AIAB-এর কোনো ত্রুটি নয়।

<p align="center">
  <img src="assets/screenshots/01-storage-permission.jpg" alt="Termux-এর স্টোরেজ অনুমতি" width="85%">
</p>
2. ফোনের Download ফোল্ডারে থাকা ZIP-এর Android Path ব্যবহার করুন। উদাহরণ: `/storage/emulated/0/Download/purenote.zip`। File Manager-এর Properties পর্দা থেকে সঠিক Path কপি বা যাচাই করা যায়।

<p align="center">
  <img src="assets/screenshots/02-file-path-guide.jpg" alt="Android ZIP ফাইলের Path নির্দেশিকা" width="85%">
</p>
3. ইনস্টল শেষে AIAB টার্মিনাল মেনুতে বিল্ড ও স্বাক্ষর-সংক্রান্ত কাজগুলো দেখা যায়; যেমন **Build Release APK**, **Build AAB**, **Sign APK**, **Verify APK Signature**, **Check Build Environment** এবং **Create Signing Key**।

<p align="center">
  <img src="assets/screenshots/03-aiab-main-menu.jpg" alt="AI Studio App Builder-এর প্রধান মেনু" width="85%">
</p>

এই ছবিগুলো অনুমতি, প্রজেক্ট ফাইলের Path এবং প্রধান মেনুর ধাপ দেখায়। কেবল আপনার ইনস্টল করা ও বিশ্বাসযোগ্য Termux অ্যাপকেই স্টোরেজ অনুমতি দিন।

---

**Termux-এ Android APK/AAB তৈরি, APK সাইন এবং স্বাক্ষর যাচাই করার টুল।**

### অভিজ্ঞ Termux ব্যবহারকারীদের জন্য — দ্রুত হালনাগাদ

আগে থেকে Clone করা Repository হালনাগাদ করতে:

```bash
cd "$HOME/AI-STUDIO-APP-BUILDER" || exit 1
git status --short --branch
git pull --ff-only
bash install.sh
aiab
```

- `git status` স্থানীয় পরিবর্তন আছে কি না দেখায়।
- `git pull --ff-only` নিরাপদ Fast-forward হালনাগাদ করে; আলাদা Local Commit থাকলে জোর করে Merge করে না।
- Pull-এ ত্রুটি হলে `git reset --hard` চালাবেন না বা প্রজেক্ট মুছবেন না। ত্রুটি পরীক্ষা করে আগে স্থানীয় পরিবর্তনের Backup নিন।

### চালু করা, সংস্করণ ও পরিবেশ যাচাই

```bash
# AIAB চালু করুন
aiab

# Repository ফোল্ডারে যান
cd "$HOME/AI-STUDIO-APP-BUILDER"

# Branch ও স্থানীয় পরিবর্তন দেখুন
git status --short --branch

# সর্বশেষ Commit দেখুন
git log -1 --oneline
```

Build Tool ও Android SDK পরীক্ষা করতে AIAB মেনু থেকে **[5] Check Build Environment** নির্বাচন করুন।

### Termux Android APK Build-এর সাধারণ সমস্যা ও সমাধান

**`aiab: command not found`** — Repository থেকে Installer আবার চালান:

```bash
cd "$HOME/AI-STUDIO-APP-BUILDER" && bash install.sh
```

**Repository ফোল্ডার পাওয়া যাচ্ছে না** — প্রথমবার Clone করুন:

```bash
git clone https://github.com/alaminboss22/AI-STUDIO-APP-BUILDER.git
```

**Android স্টোরেজ অনুমতির সমস্যা** — কমান্ডটি চালিয়ে Android বার্তায় Allow দিন:

```bash
termux-setup-storage
```

**Package Mirror বা ডাউনলোডে ত্রুটি** — Termux Repository/Mirror নির্বাচন করে Package তালিকা হালনাগাদ করুন:

```bash
termux-change-repo
pkg update
```

**Build Error** — Menu থেকে **[5] Check Build Environment** চালান এবং Build Log-এর প্রথম আসল Error পড়ুন। Keystore, Password বা Project File মুছে সমস্যা সমাধান করবেন না।



## AI Studio App Builder সম্পর্কে সাধারণ প্রশ্ন (FAQ)

### AI Studio App Builder কী?
AI Studio App Builder (AIAB) হলো Android Termux-এ ব্যবহার করার জন্য একটি command-line Android APK/AAB build tool। এটি supported Android Gradle project এবং build-ready Web project থেকে release package তৈরি করার workflow দেয়।

### Termux দিয়ে ফোনে APK তৈরি করা যায় কি?
হ্যাঁ। উপযুক্ত Java, Android SDK, Build Tools, প্রয়োজনীয় package এবং পর্যাপ্ত storage/RAM থাকলে Termux-চালিত Android ফোনে supported project build করা যায়। বড় project-এর ক্ষেত্রে build সময় ও resource বেশি লাগতে পারে।

### Google AI Studio থেকে পাওয়া ZIP কি সরাসরি APK হবে?
না, ZIP-টি অবশ্যই build-ready project হতে হবে। Web project-এ প্রয়োজনীয় package.json ও build script, অথবা Native Android project-এ Gradle build files ও wrapper থাকতে হবে। শুধু HTML বা সাধারণ ZIP ফাইল নিজে থেকে Android APK নয়।

### AIAB কি APK Sign ও Signature Verify করতে পারে?
হ্যাঁ। AIAB release keystore দিয়ে APK sign এবং APK signature verify করার সুবিধা দেয়। Release keystore ও password নিরাপদে backup রাখুন; এগুলো GitHub-এ প্রকাশ করবেন না।

### AIAB কোথায় পাব এবং কীভাবে Install করব?
Source code ও installation নির্দেশনা এই GitHub repository-তে রয়েছে। Termux-এ Git দিয়ে repository clone করে bash install.sh চালান; সম্পূর্ণ command উপরের দ্রুত শুরু অংশে দেওয়া আছে।

---

## নতুন Termux ব্যবহারকারীদের জন্য — প্রথমবার ইনস্টল

Termux নতুন করে ইনস্টল বা Reset করলে নিচের কমান্ডটি **একবারে Copy-Paste** করে চালান। এটি Package তালিকা হালনাগাদ করবে, Git ইনস্টল করবে, GitHub থেকে AIAB নামাবে এবং Installer চালাবে।

```bash
pkg update -y && pkg install -y git && git clone https://github.com/alaminboss22/AI-STUDIO-APP-BUILDER.git && cd "$HOME/AI-STUDIO-APP-BUILDER" && bash install.sh
```

**Installer নিজে যা করবে:** Termux Package List আপডেট, প্রয়োজনীয় Build Package যাচাই/Install, Shared Storage Permission না থাকলে Permission Setup চেষ্টা, AIAB-এর Private Install Folder-এ ফাইল Copy, `aiab` Launcher তৈরি এবং Builder চালু।

**প্রথমবার Android Permission চাইলে Allow দিন।** Permission না দিলেও Builder-এর Output Folder-এ APK থাকবে; Downloads-এ Copy নাও হতে পারে।

### ধাপে ধাপে ইনস্টল (একসঙ্গে কমান্ড চালাতে না চাইলে)

**ধাপ ১ — Package তালিকা হালনাগাদ ও Git ইনস্টল**

```bash
pkg update -y && pkg install -y git
```

**ধাপ ২ — GitHub Repository Clone করুন**

```bash
git clone https://github.com/alaminboss22/AI-STUDIO-APP-BUILDER.git
```

Repository Folder আগে থেকেই থাকলে আবার Clone করবেন না। নিচের Update পদ্ধতি ব্যবহার করুন।

**ধাপ ৩ — Installer চালু করুন**

```bash
cd "$HOME/AI-STUDIO-APP-BUILDER" && bash install.sh
```

ইনস্টল শেষে Builder স্বয়ংক্রিয়ভাবে চালু হবে। পরে চালানোর কমান্ড:

```bash
aiab
```


## Android Project Folder বা ZIP থেকে APK Build: Path দিয়ে Project Import

Build করার সময় Builder-এ Project Folder অথবা ZIP ফাইলের সম্পূর্ণ Path লিখুন। Android Document Picker বা Termux:API app/package প্রয়োজন নেই।

**Android Download ফোল্ডারের Path সরাসরি দিতে পারবেন:**

```text
/storage/emulated/0/Download/purenote
/storage/emulated/0/Download/purenote.zip
```

AIAB Android Path-কে Termux Shared Storage Path-এ রূপান্তর করে। তাই সাধারণত দীর্ঘ Termux Path লিখতে হয় না।

Folder Path দিলে Builder সেটি সরাসরি ব্যবহার করবে—কোনো ফাইল Copy, Move বা Delete করবে না। ZIP Path দিলে ZIP যাচাই করে AIAB Workspace-এর নতুন numbered folder-এ Extract করবে; Original ZIP এবং আগের Project Folder অক্ষত থাকবে।

**Build-এর নিরাপত্তা:** সরাসরি Project Folder ব্যবহার করলে Gradle/npm সেই Folder-এর ভেতরে Build File তৈরি বা পরিবর্তন করতে পারে। আগে Project Backup নিন, অথবা ZIP Import করে AIAB Workspace-এর Copy থেকে Build করুন। AIAB স্বয়ংক্রিয়ভাবে Original ZIP বা আগের Project Folder মুছে দেয় না।

## Android স্টোরেজ অনুমতি ও সমস্যা সমাধান

**প্রথমে Android অনুমতি ঠিক করুন:**

1. ফোনের **Settings → Apps → Termux** খুলুন।
2. **Permissions** অথবা **Special app access**-এ যান।
3. **All files access / Manage all files** অপশন থাকলে Termux-এর জন্য **Allow** করুন। Android Version অনুযায়ী অপশনের নাম আলাদা হতে পারে।
4. Termux সম্পূর্ণ বন্ধ করে আবার চালু করুন।

এরপর Termux-এ Shared Storage অনুমতি চালু করুন:

```bash
termux-setup-storage
```

Android অনুমতির বার্তায় **Allow** চাপুন। এরপর Download Folder-এর Termux Path হবে:

```text
$HOME/storage/shared/Download/
```

AIAB-তে `Cannot access project folder` অথবা `Permission denied` দেখালে:

1. Termux-এ ফোল্ডারে প্রবেশ করা যাচ্ছে কি না পরীক্ষা করুন:

   ```bash
   cd "$HOME/storage/shared/Download/purenote" && pwd
   ```

2. `Permission denied` হলে Android **Settings → Apps → Termux → Permissions**-এ Storage/Files Permission দিন। প্রয়োজনে Termux বন্ধ করে আবার চালু করুন।
3. প্রবেশাধিকার ঠিক হলে AIAB-তে আবার Android Path দিন:

   ```text
   /storage/emulated/0/Download/purenote
   ```

**মনে রাখুন:** Path Mapping শুধু Path রূপান্তর করে; Android Permission Error নিজে থেকে এড়িয়ে যেতে পারে না।

**Termux-এ Android APK/AAB তৈরি, APK সাইন এবং স্বাক্ষর যাচাই করার টুল।**

## মেনু বিকল্পসমূহ

- `[1] Build Release APK` — Release APK তৈরি, ব্যক্তিগত Signing Key দিয়ে সাইন ও যাচাই
- `[2] Build AAB` — Gradle Release AAB তৈরি ও স্বাক্ষর যাচাই
- `[3] Sign APK` — APK সাইন করা
- `[4] Verify APK Signature` — APK-এর স্বাক্ষর যাচাই
- `[5] Check Build Environment` — Build পরিবেশ পরীক্ষা
- `[6] Create Signing Key` — APK/AAB Build-এর আগে পুনর্ব্যবহারযোগ্য Release Signing Key তৈরি/যাচাই
- `[0] Exit` — টুল বন্ধ করা

## Android Project বা Web App থেকে Release APK তৈরি

`Build APK` অথবা `Build AAB` নির্বাচন করলে Project Folder অথবা ZIP File-এর Path লিখুন। Folder সরাসরি ব্যবহার হবে; ZIP AIAB Workspace-এ Extract হবে।

সমর্থিত প্রজেক্টের ধরন:

- **Web App:** `package.json` এবং `scripts.build` থাকতে হবে।
- **Native Android:** `gradlew` এবং `build.gradle` অথবা `build.gradle.kts` থাকতে হবে।

Google AI Studio থেকে পাওয়া প্রতিটি ZIP সরাসরি APK নয়। Project-এ প্রয়োজনীয় Web অথবা Android Build Structure থাকতে হবে।

## Android SDK Setup: Termux-এ APK ও AAB Build Environment

Web APK তৈরির জন্য Android SDK Platform API 35 প্রয়োজন। SDK না থাকলে Tool Setup শুরু করবে।

<mark>**📌 এই প্রশ্নটি দেখলে কী করবেন?**</mark>

<mark>`Download and install it now? [Y/n]:` দেখালে **Enter চাপুন** অথবা `Y` লিখে Enter দিন। Download শুরু হলে `[1/3] Downloading official Android SDK Platform 35...` এবং Progress চলা পর্যন্ত অপেক্ষা করুন। Termux বন্ধ করবেন না।</mark>

<mark>**মনে রাখুন:** Download-এর জন্য Internet এবং Extract/Install-এর জন্য ফোনে পর্যাপ্ত খালি Storage থাকতে হবে। Download সম্পন্ন হলে SDK Setup শেষ করে Build এগোবে।</mark>

SDK-এর Path:

```text
$HOME/android-sdk/platforms/android-35/android.jar
```

Native Android Build-এর জন্য Android SDK, Java এবং Gradle Wrapper সঠিকভাবে Setup থাকতে হবে।

### Gradle SDK Package / License স্বয়ংক্রিয় সমাধান

Native Android Project Build করার সময় Gradle কোনো SDK Package না পাওয়া বা License গ্রহণ না করার ত্রুটি দিলে AIAB স্বয়ংক্রিয়ভাবে:

1. Gradle Log থেকে প্রয়োজনীয় SDK Package ID পড়বে।
2. Official Google Android Command-line Tools না থাকলে Download করবে এবং SHA-256 Checksum যাচাই করবে।
3. SDK License Agreement-গুলো sdkmanager দিয়ে Accept করবে।
4. Gradle-এর চাওয়া Build Tools / Platform Package Install করবে।
5. একই APK/AAB Build একবার Retry করবে।

**User-কে আলাদা করে sdkmanager Command চালাতে হবে না।** এই Auto-Fix-এর জন্য Internet এবং প্রায় 700 MB বা তার বেশি খালি Storage দরকার হতে পারে, যদি Command-line Tools আগে Install না থাকে। Setup ব্যর্থ হলে সম্পূর্ণ Build Log-এ কারণ দেখাবে; Existing Project, ZIP এবং Signing Key মুছে ফেলা হবে না।

## Termux-এ AAPT2 সামঞ্জস্য

Native Android APK/AAB Build-এ Maven-এর Linux AAPT2 Binary Termux/Android ARM64-এ নাও চলতে পারে। AIAB Gradle-কে Termux-এর Native `aapt2` ব্যবহার করতে নির্দেশ দেয়। Installer এটি ইনস্টল ও পরীক্ষা করে; না থাকলে চালান:

```bash
pkg install aapt2
```

SDK Metadata Version Warning একাই Build Failure প্রমাণ করে না। Build ব্যর্থ হলে সম্পূর্ণ Gradle Log-এর প্রথম প্রকৃত Error/Exception পরীক্ষা করুন; পরের Shell বা Wrapper Error মূল কারণ নাও হতে পারে।

## Build করা Android APK কোথায় Save হবে

তৈরি করা APK Builder-এর Output Folder-এ থাকবে:

```text
$HOME/.ai-studio-app-builder/output/
```

স্টোরেজ অনুমতি থাকলে Downloads-এও কপি হবে:

```text
$HOME/storage/downloads/AI-Studio-App-Builder/
```

স্টোরেজ অনুমতি চালু করতে চালান:

```bash
termux-setup-storage
```

Build শেষে APK Install অথবা Downloads-এ Save করার Option দেখাবে।

## আলাদা Signing Key তৈরি

প্রধান মেনু থেকে `[6] Create Signing Key` নির্বাচন করুন। Project Build না করেই Release Keystore তৈরি বা আগে থেকে থাকা Keystore যাচাই করতে পারবেন। AIAB-এর পুনর্ব্যবহারযোগ্য Key রাখা হয়:

```text
$HOME/.ai-studio-app-builder/keys/aiab-release.jks
```

পরবর্তী APK/AAB Build-এ এই Key Default হিসেবে ব্যবহার হবে। নিজের Keystore থাকলে তার Path দিয়ে নির্বাচন করুন। Key ও Password নিরাপদে Backup রাখুন; GitHub অথবা Project Source-এ Commit করবেন না।

## Build শুরুর আগে Release Signing Key

APK অথবা AAB Build নির্বাচন করে Project Folder/ZIP Path দেওয়ার পর AIAB **Build শুরু হওয়ার আগেই** Signing Setup দেখাবে।

1. আগে থেকে Release Keystore থাকলে তার `.jks` / `.keystore` Path দিন।
2. Key না থাকলে Keystore Path Prompt-এ Enter চাপুন; AIAB তার Private Workspace-এ Reusable `aiab-release.jks` তৈরি/ব্যবহার করবে।
3. Keystore Alias এবং Password দিন। নতুন Key তৈরি হলে Alias ও Password Build-এর আগেই নেওয়া হবে।
4. Key যাচাই/তৈরি সফল হলেই Gradle/Web Build শুরু হবে। Signing Setup ব্যর্থ হলে Build শুরু হবে না।

AIAB-এর ডিফল্ট পুনর্ব্যবহারযোগ্য Key এখানে থাকে:

```text
$HOME/.ai-studio-app-builder/keys/aiab-release.jks
```

এই একই Default Key একাধিক Project-এ Reuse করা যায়। Key/Password Project Source Folder-এ লেখা হয় না; GitHub-এ কখনো Commit করবেন না। Keystore এবং Password নিরাপদে Backup রাখুন—একই App-এর ভবিষ্যৎ Update-এ একই Signing Identity প্রয়োজন। Native Gradle Release Config-এ Alias (যেমন `upload`) নির্দিষ্ট থাকলে Prompt-এ সেই Alias ব্যবহার করুন। AIAB Build Process-এ `KEYSTORE_PATH`, `STORE_PASSWORD` এবং `KEY_PASSWORD` দেয়; Project-এর Signing Configuration-এ এগুলো ব্যবহার করার ব্যবস্থা থাকতে হবে।

## Release Build ও স্বাক্ষর

- **Build APK:** Native Gradle Project-এ `assembleRelease` চালায়। Web Project-এ WebView APK তৈরি করে, তারপর ব্যক্তিগত Release Key দিয়ে Sign করে।
- **Build AAB:** Native Android Gradle Project-এ `bundleRelease` চালায়। Gradle আগে Sign করলে Signature Verify করে; Unsigned হলে AIAB-এর ব্যক্তিগত Release Key দিয়ে Sign করে। Verify ব্যর্থ হলে Downloads-এ Copy করবে না।
- শুধু Web ZIP থেকে সরাসরি AAB তৈরি হয় না; Android Gradle Project প্রয়োজন।

## Android Release APK Sign ও Signature Verify

- `[3] Sign APK` দিয়ে APK Sign করুন।
- `[4] Verify APK Signature` দিয়ে Signature যাচাই করুন।
- Original APK অপরিবর্তিত থাকে; Signed Copy Output Folder-এ সংরক্ষিত হয়।
- Keystore ও Password নিরাপদে রাখুন; GitHub-এ Upload করবেন না।

## ফোনে Build তৈরি

Build চলাকালে অন্য App বন্ধ রাখুন। বড় Project-এ বেশি RAM ও Storage লাগতে পারে। Build ব্যর্থ হলে দেখানো Error এবং Log পরীক্ষা করুন।

**নির্মাতা:** আল আমিন  
**লাইসেন্স:** মালিকানাধীন / সর্বস্বত্ব সংরক্ষিত (কাস্টম, পুনর্বিক্রয় নিষিদ্ধ লাইসেন্স)

---

## যাচাইকৃত Build ফলাফল — PureNote Release APK

<mark>**BUILD SUCCESSFUL in 1m 38s**</mark>

**Release APK সফলভাবে সাইন করা হয়েছে:**

<mark>`$HOME/.ai-studio-app-builder/output/purenote-9-release.apk`</mark>

**ফোনের Downloads ফোল্ডারে কপি হয়েছে:**

<mark>`Download/AI-Studio-App-Builder/purenote-9-release.apk`</mark>

**অবস্থা:** <mark>**RELEASE APK BUILD COMPLETE — Release APK তৈরি সম্পন্ন**</mark>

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
