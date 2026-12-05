# AI Studio App Builder

<p align="center">
  <img src="assets/branding/AI-Studio-App-Builder-Dashboard.webp" alt="এআই স্টুডিও অ্যাপ নির্মাতা" width="100%">
</p>

**Termux-এ Android APK/AAB তৈরি, APK সাইন ও যাচাই করার টুল।**

## Folder Path দিয়ে Project Import

Build করার সময় Builder-এ project folder অথবা ZIP file-এর full path লিখুন। Android document picker বা Termux:API app/package দরকার নেই।

**Android Download path সরাসরি লিখতে পারবেন:**

```text
/storage/emulated/0/Download/purenote
/storage/emulated/0/Download/purenote.zip
```

AIAB এই Android path-কে Termux shared-storage path-এ map করে। তাই সাধারণত লম্বা Termux path লিখতে হবে না।

Folder path দিলে Builder সেটি সরাসরি ব্যবহার করবে—কোনো ফাইল copy, move বা delete করবে না। ZIP path দিলে ZIP যাচাই করে AIAB workspace-এর নতুন numbered folder-এ extract করবে; original ZIP ও আগের project folder থাকবে।

**Build safety:** A direct project folder is used in place, and Gradle/npm may create or update build files inside it. Back up the project first, or import a ZIP to build from an AIAB workspace copy. AIAB does not automatically delete your original ZIP or existing project folders.

## Android Storage Permission ও Troubleshooting

**প্রথমে Android permission ঠিক করুন:**

1. ফোনের **Settings → Apps → Termux** খুলুন।
2. **Permissions** অথবা **Special app access**-এ যান।
3. **All files access / Manage all files** অপশন থাকলে Termux-এর জন্য **Allow** করুন। Android-এর সংস্করণ অনুযায়ী এই অপশন/নাম ভিন্ন হতে পারে।
4. Termux সম্পূর্ণ বন্ধ করে আবার চালু করুন।

এরপর Termux-এ shared storage permission setup করুন:

```bash
termux-setup-storage
```

Android permission popup এ **Allow** চাপুন। এরপর Download folder-এর Termux path:

```text
$HOME/storage/shared/Download/
```

যদি AIAB-তে `Cannot access project folder` বা `Permission denied` আসে:

1. Termux-এ folder access পরীক্ষা করুন:

   ```bash
   cd "$HOME/storage/shared/Download/purenote" && pwd
   ```

2. যদি `Permission denied` হয়, Android **Settings → Apps → Termux → Permissions**-এ storage/files permission অনুমতি দিন। প্রয়োজনে Termux বন্ধ করে আবার চালু করুন।
3. Access ঠিক হলে AIAB-তে আবার Android path দিন:

   ```text
   /storage/emulated/0/Download/purenote
   ```

**মনে রাখুন:** path mapping কেবল path-কে রূপান্তর করে; Android permission error নিজে থেকে bypass করে না.
## Fresh Termux Setup (প্রথমবার)

নতুন/রিসেট Termux-এ নিচের পুরো command একবার paste করে চালান। প্রথমে Git install হবে, repository clone হবে, তারপর installer package list update করে প্রয়োজনীয় build/runtime packages install করবে, storage permission setup করবে, launcher বসাবে এবং Builder চালু করবে।

```bash
pkg update -y && pkg install -y git && git clone https://github.com/alaminboss22/AI-STUDIO-APP-BUILDER.git && cd AI-STUDIO-APP-BUILDER && bash install.sh
```

Installer স্বয়ংক্রিয়ভাবে Bash, Git, Node.js/npm, OpenJDK 21, unzip/zip, curl/wget, `aapt2`, `d8` এবং `apksigner` install/check করবে। `zipalign` বর্তমান AIAB signing flow-এর optional dependency; Environment Check-এ এটি optional হিসেবে দেখানো হয়। আগে থেকে থাকা packages অকারণে পুনরায় install করা হয় না।

ইনস্টলেশন সফল হলে Builder স্বয়ংক্রিয়ভাবে চালু হবে। পরে চালাতে:

```bash
aiab
```

## আপডেট

Builder মেনু থেকে আগে `[0] Exit` নির্বাচন করে Termux prompt-এ ফিরে আসুন। তারপর চালান:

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

- `[1] Build Release APK` — Release APK তৈরি, ব্যক্তিগত signing key দিয়ে সাইন ও যাচাই
- `[2] Build AAB` — Gradle Release AAB তৈরি ও স্বাক্ষর যাচাই
- `[3] Sign APK` — APK সাইন করা
- `[4] Verify APK Signature` — APK-এর স্বাক্ষর যাচাই
- `[5] Check Build Environment` — বিল্ড পরিবেশ পরীক্ষা
- `[6] Create Signing Key` — APK/AAB build-এর আগেই reusable release signing key তৈরি/যাচাই
- `[0] Exit` — টুল বন্ধ করা

## প্রজেক্ট থেকে APK তৈরি

`Build APK` অথবা `Build AAB` নির্বাচন করলে project folder অথবা ZIP file-এর path লিখুন। Folder সরাসরি ব্যবহৃত হবে; ZIP AIAB workspace-এ extract হবে।

সমর্থিত প্রজেক্ট:

- **Web app:** `package.json` এবং `scripts.build` থাকতে হবে।
- **Native Android:** `gradlew` এবং `build.gradle` অথবা `build.gradle.kts` থাকতে হবে।

AI Studio থেকে পাওয়া প্রতিটি ZIP সরাসরি APK নয়। প্রজেক্টে প্রয়োজনীয় Web বা Android build structure থাকতে হবে।

## Android SDK

Web APK তৈরির জন্য Android SDK Platform API 35 প্রয়োজন। SDK না থাকলে টুল সেটআপ শুরু করবে। SDK-এর path:

```text
$HOME/android-sdk/platforms/android-35/android.jar
```

Native Android বিল্ডের জন্য Android SDK, Java এবং Gradle wrapper সঠিকভাবে সেট থাকতে হবে।

## Termux AAPT2 Compatibility

Native Android APK/AAB build-এ Maven-এর Linux AAPT2 binary Termux/Android ARM64-এ চালু নাও হতে পারে। AIAB Gradle-কে Termux-এর native `aapt2` ব্যবহার করতে override করে। Installer এটি install/check করে; অনুপস্থিত থাকলে চালান:

```bash
pkg install aapt2
```

SDK metadata-version warning একাই build failure প্রমাণ করে না। Build ব্যর্থ হলে full Gradle log-এর প্রথম প্রকৃত error/exception পরীক্ষা করুন; পরের shell বা wrapper error মূল কারণ নাও হতে পারে।

## APK কোথায় সংরক্ষিত হবে

বিল্ড করা APK Builder-এর output ফোল্ডারে থাকবে:

```text
$HOME/.ai-studio-app-builder/output/
```

Storage permission থাকলে Downloads-এও কপি হবে:

```text
$HOME/storage/downloads/AI-Studio-App-Builder/
```

Storage অনুমতি দিতে চালান:

```bash
termux-setup-storage
```

বিল্ড শেষে APK Install অথবা Downloads-এ Save করার অপশন দেখাবে।

## আলাদা Signing Key তৈরি

Main menu থেকে `[6] Create Signing Key` নির্বাচন করুন। Project build না করেই release keystore তৈরি বা আগে থেকে থাকা keystore যাচাই করতে পারবেন। AIAB-managed reusable key রাখা হয়:

```text
$HOME/.ai-studio-app-builder/keys/aiab-release.jks
```

পরবর্তী APK/AAB build-এ এই key default হিসেবে ব্যবহার হবে। নিজের keystore থাকলে path দিয়ে নির্বাচন করুন। Key ও password-এর নিরাপদ backup রাখুন; এগুলো GitHub বা project source-এ commit করবেন না।

## Build-এর আগে Release Signing Key

APK অথবা AAB build নির্বাচন করে project folder/ZIP path দেওয়ার পর AIAB **build শুরু হওয়ার আগেই** signing setup দেখাবে।

1. আগে থেকে release keystore থাকলে তার `.jks` / `.keystore` path দিন।
2. If no key exists, press Enter at the keystore-path prompt; AIAB creates/uses the shared reusable `aiab-release.jks` in its private workspace.
3. Keystore alias ও password দিন। নতুন key তৈরি করলে alias এবং password build-এর আগে নেওয়া হবে।
4. Key যাচাই/তৈরি সফল হলেই Gradle/Web build শুরু হবে। Signing setup ব্যর্থ হলে build চালু হবে না।

AIAB's default reusable key is stored at:

```text
$HOME/.ai-studio-app-builder/keys/aiab-release.jks
```

This same default key is reusable across projects. The key/password are not written into the project source folder; never commit them to GitHub. Back up the keystore and password securely—future updates to the same app need the same signing identity. If a native Gradle release config specifies an alias (such as `upload`), use that alias at the prompt. AIAB provides `KEYSTORE_PATH`, `STORE_PASSWORD`, and `KEY_PASSWORD` to the build process; the project's signing configuration must be set up to use them.
## Release ও সাইনিং

- **Build APK:** Native Gradle প্রজেক্টে `assembleRelease` চালায়। Web প্রজেক্টে WebView APK তৈরি করে, এরপর ব্যক্তিগত release key দিয়ে সাইন করে।
- **Build AAB:** Native Android Gradle প্রজেক্টে `bundleRelease` চালায়। Gradle আগে সাইন করলে স্বাক্ষর যাচাই করে; unsigned হলে AIAB-এর ব্যক্তিগত release key দিয়ে সাইন করে। যাচাই ব্যর্থ হলে Downloads-এ কপি করবে না।
- শুধু Web ZIP থেকে সরাসরি AAB তৈরি হয় না; Android Gradle প্রজেক্ট প্রয়োজন।

## APK সাইন ও যাচাই

- `[3] Sign APK` দিয়ে APK সাইন করুন।
- `[4] Verify APK Signature` দিয়ে স্বাক্ষর যাচাই করুন।
- মূল APK অপরিবর্তিত থাকে; সাইন করা কপি output ফোল্ডারে সংরক্ষিত হয়।
- Keystore ও password নিরাপদে রাখুন; GitHub-এ আপলোড করবেন না।

## ফোনে বিল্ড

বিল্ড চলাকালে অন্য অ্যাপ বন্ধ রাখুন। বড় প্রজেক্টে বেশি RAM ও storage লাগতে পারে। বিল্ড ব্যর্থ হলে দেখানো error এবং log পরীক্ষা করুন।

**নির্মাতা:** আল আমিন  
**লাইসেন্স:** MIT

---

## Verified Build Output — PureNote Release APK

<mark>**BUILD SUCCESSFUL in 1m 38s**</mark>

**Release APK signed successfully:**

<mark>`$HOME/.ai-studio-app-builder/output/purenote-9-release.apk`</mark>

**Copied to phone Downloads:**

<mark>`Download/AI-Studio-App-Builder/purenote-9-release.apk`</mark>

**Status:** <mark>**RELEASE APK BUILD COMPLETE**</mark>

The complete Gradle task output and build messages supplied for this run are preserved below.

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
