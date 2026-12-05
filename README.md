# AI Studio App Builder

<p align="center">
  <img src="assets/branding/AI-Studio-App-Builder-Banner.png" alt="এআই স্টুডিও অ্যাপ নির্মাতা" width="100%">
</p>

**Termux-এ Android APK/AAB তৈরি, APK সাইন ও যাচাই করার টুল।**

## Required Termux Apps (Important)

Install **Termux** and the companion **Termux:API** app from F-Droid before using ZIP import with the Android file picker:

- [Termux — F-Droid](https://f-droid.org/packages/com.termux/)
- [Termux:API — F-Droid](https://f-droid.org/packages/com.termux.api/)

Install the Termux API command package inside Termux:

```bash
pkg install termux-api -y
```

The `termux-storage-get` command opens Android's file picker and copies the selected file into Termux's private home directory. This is useful if Android shared-storage access returns **Permission denied**.

## Termux Storage Permission (Important for ZIP Import)

Before importing a project ZIP from Android Downloads, run:

```bash
termux-setup-storage
```

When Android asks for permission, tap **Allow**. Your Downloads folder will then be accessible in Termux at:

```text
$HOME/storage/downloads/
```

For example, select a ZIP using this path:

```text
$HOME/storage/downloads/purenote.zip
```

If access is still denied, open Android **Settings → Apps → Termux → Permissions** and allow file/storage access, then try again.

## স্থাপন

Termux-এ নিচের কমান্ডগুলো চালাও:

```bash
pkg update
pkg install git bash nodejs-lts openjdk-21 unzip zip
git clone https://github.com/alaminboss22/AI-STUDIO-APP-BUILDER.git
cd AI-STUDIO-APP-BUILDER
bash install.sh
```

ইনস্টলেশন সফল হলে Builder স্বয়ংক্রিয়ভাবে চালু হবে। পরে চালাতে:

```bash
aiab
```

## আপডেট

Builder menu থেকে আগে `[0] Exit` দিয়ে Termux prompt-এ ফিরে আসো। তারপর চালাও:

```bash
cd "$HOME/AI-STUDIO-APP-BUILDER" &&
git pull --ff-only &&
bash install.sh
```

আপডেট শেষে:

```bash
aiab
```

## মেনু

- `[1] Build Release APK` — Release APK তৈরি, private key দিয়ে সাইন ও যাচাই
- `[2] Build AAB` — Gradle Release AAB তৈরি ও সিগনেচার যাচাই
- `[3] Sign APK` — APK সাইন
- `[4] Verify APK Signature` — সিগনেচার যাচাই
- `[5] Check Build Environment` — বিল্ড পরিবেশ পরীক্ষা
- `[0] Exit` — টুল বন্ধ

## প্রজেক্ট থেকে APK

Build APK বা Build AAB-তে প্রজেক্ট ফোল্ডার অথবা ZIP ফাইলের path দাও। ZIP হলে এটি workspace-এ extract করে বিল্ড করবে। একই নামে ফোল্ডার থাকলে নতুন নাম ব্যবহার করবে; পুরোনো ফাইল ও ZIP অক্ষত থাকবে।

সমর্থিত প্রজেক্ট:
- **Web app:** `package.json` এবং `scripts.build` থাকতে হবে।
- **Native Android:** `gradlew` এবং `build.gradle` অথবা `build.gradle.kts` থাকতে হবে।

AI Studio থেকে পাওয়া প্রতিটি ZIP সরাসরি APK নয়। প্রজেক্টে প্রয়োজনীয় web বা Android build structure থাকতে হবে।

## Android SDK

Web APK তৈরির জন্য Android SDK Platform API 35 প্রয়োজন। SDK না থাকলে টুল setup শুরু করবে। SDK path:

```text
$HOME/android-sdk/platforms/android-35/android.jar
```

Native Android build-এর জন্য Android SDK, Java এবং Gradle wrapper ঠিকভাবে সেট থাকতে হবে।

## APK কোথায় থাকবে

বিল্ড করা APK Builder-এর output folder-এ থাকবে:

```text
$HOME/.ai-studio-app-builder/output/
```

Storage permission থাকলে Downloads-এও কপি হবে:

```text
$HOME/storage/downloads/AI-Studio-App-Builder/
```

Permission দিতে:

```bash
termux-setup-storage
```

Build শেষে APK Install বা Downloads-এ Save করার অপশন দেখাবে।

## Release ও সাইন

- Build APK: Native Gradle project-এ `assembleRelease`; Web project-এ WebView APK, তারপর private release signing.
- Build AAB: Native Android Gradle project-এর `bundleRelease`; Gradle আগে সাইন করলে তা যাচাই করে, unsigned হলে AIAB private release key দিয়ে সাইন করে। যাচাই না হলে Downloads-এ কপি করবে না.
- Web-only ZIP থেকে AAB সরাসরি তৈরি হয় না; Android Gradle project দরকার.

## সাইন ও যাচাই

- `[3] Sign APK` দিয়ে APK সাইন করো।
- `[4] Verify APK Signature` দিয়ে সিগনেচার যাচাই করো।
- মূল APK অক্ষত থাকে; সাইন করা কপি output-এ সেভ হয়।
- Keystore ও password নিরাপদে রাখো; GitHub-এ আপলোড করো না।

## ফোনে বিল্ড

বিল্ডের সময় অন্য অ্যাপ বন্ধ রাখো। বড় প্রজেক্টে বেশি RAM ও storage লাগতে পারে। বিল্ড ব্যর্থ হলে দেখানো error/log পরীক্ষা করো।

**নির্মাতা:** আল আমিন  
**লাইসেন্স:** MIT
