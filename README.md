<p align="center">
  <img src="assets/branding/AI-Studio-App-Builder-Banner.png" alt="এআই স্টুডিও অ্যাপ নির্মাতা" width="100%">
</p>

## স্থাপন

টার্মাক্সে নিচের নির্দেশগুলো একে একে চালাও:

```bash
pkg update
pkg install git bash nodejs-lts openjdk-21 unzip zip
git clone https://github.com/alaminboss22/AI-STUDIO-APP-BUILDER.git
cd AI-STUDIO-APP-BUILDER
bash install.sh
```

স্থাপন শেষ হলে চালাও:

```bash
aiab
```

## নতুন সংস্করণ যুক্ত করা / Update

**Builder menu-তে থাকলে আগে [0] Return নির্বাচন করে menu থেকে সম্পূর্ণ বের হও।** Termux shell prompt (যেমন `~/<p align="center">
  <img src="assets/branding/AI-Studio-App-Builder-Banner.png" alt="এআই স্টুডিও অ্যাপ নির্মাতা" width="100%">
</p>

## স্থাপন

টার্মাক্সে নিচের নির্দেশগুলো একে একে চালাও:

```bash
pkg update
pkg install git bash nodejs-lts openjdk-21 unzip zip
git clone https://github.com/alaminboss22/AI-STUDIO-APP-BUILDER.git
cd AI-STUDIO-APP-BUILDER
bash install.sh
```

স্থাপন শেষ হলে চালাও:

```bash
aiab
```

) ফিরে আসার পরেই update command চালাবে। Menu-এর `Select an option:` prompt-এ Git command লিখবে না।

আগে থেকে project clone করা থাকলে Termux shell-এ এই command চালাও:

```bash
cd "$HOME/AI-STUDIO-APP-BUILDER" &&
git pull --ff-only &&
bash install.sh
```

Update/install শেষ হলে Builder চালাতে:

```bash
aiab
```

## প্রজেক্ট Import ও APK Build

Main menu-তে ছবির মতো compact toolkit options রাখা হয়েছে: [1] Build APK, [2] Build AAB, [3] Sign APK, [4] Verify APK Signature, [5] Check Build Environment, এবং [0] Exit।

[1] Build APK ও [2] Build AAB—দুটিতেই project folder path অথবা ZIP file path দিতে পারো। ZIP দিলে Builder স্বয়ংক্রিয়ভাবে workspace-এর projects folder-এ extract করে, তারপর selected build চালায়। আলাদা Import menu বেছে নিতে হয় না। ZIP-এর নাম থেকেই folder name তৈরি হয়; একই নাম থাকলে নতুন numbered folder নেওয়া হয় এবং পুরোনো project/original ZIP overwrite হয় না।

[2] Build APK অপশন এখন project type শনাক্ত করে:

| Project type | Required files | Build method |
|---|---|---|
| Web app (Vite/অন্যান্য npm web app) | `package.json` এবং `scripts.build` | npm build → Android WebView APK |
| Native Android app | `gradlew` এবং `build.gradle` অথবা `build.gradle.kts` | Gradle `assembleDebug` |

Project ZIP-এর ভিতরে আরেকটি project folder থাকলেও Builder সীমিত directory depth-এ project root খুঁজে দেখবে। যদি সঠিক root না পায়, import করার সময় ZIP-এর ভেতরের আসল project folder নির্বাচন করো।

**গুরুত্বপূর্ণ:** Google AI Studio থেকে export করা সব ZIP সরাসরি Android app নয়। ZIP-এ HTML/JavaScript source থাকলেও যদি `package.json` বা Android Gradle project না থাকে, তাহলে সেটি আগে উপযুক্ত web/Android project structure-এ রূপান্তর করতে হবে। Builder source files থেকে নিজে থেকেই যেকোনো app framework অনুমান বা convert করতে পারে না।

Native Android project-এ Gradle build-এর সময় project-এর নিজস্ব build output তৈরি হবে। Builder মূল source files বা database মুছে দেয় না। Debug APK output:

```text
$HOME/.ai-studio-app-builder/output/<project-name>-debug.apk
```

Web APK output:

```text
$HOME/.ai-studio-app-builder/output/AI-Studio-App-debug.apk
```

## অ্যান্ড্রয়েড এসডিকে স্থাপন

Web APK তৈরি করতে Android platform-এর `android.jar` দরকার। প্রথমবার Build APK নির্বাচন করলে Android SDK Platform না থাকলে setup স্বয়ংক্রিয়ভাবে শুরু হয়। এটি Google-এর official Android Platform API 35 ডাউনলোড করে:

```text
$HOME/android-sdk/platforms/android-35/android.jar
```

SDK না থাকলে [2] Build APK থেকেও setup শুরু হবে। ডাউনলোডের জন্য internet এবং অন্তত ২৫০ MB খালি জায়গা রাখো। Setup শেষে [4] Check Build Requirements চালাও।

Native Gradle project-এর জন্য Android SDK, Java এবং project-এর Gradle wrapper সঠিকভাবে configured থাকতে হবে।

## সুবিধাসমূহ

- Google AI Studio ZIP বা project folder import
- Web project-কে WebView APK-তে build
- Android Gradle project-কে debug APK-তে build
- মূল project file না বদলে workspace-এ import
- Low-memory build configuration ও build logs
- Android SDK Platform API 35 setup helper
- APK signing with a user-owned keystore and signature verification

## কম মেমরির ফোন

কম মেমরির ফোনে build চলাকালে অন্য অ্যাপ বন্ধ রাখো। বড় project, Gradle dependency বা npm package install করতে অতিরিক্ত RAM ও storage লাগতে পারে। Build fail হলে [6] Build History / Logs থেকে সম্পূর্ণ log দেখো।

## Native Android Build: Debug Signing Fix

Native Android Gradle projects may fail at `:app:validateSigningDebug` when the project's configured debug keystore does not exist:

```text
Keystore file '<project>/debug.keystore' not found for signing config 'debugConfig'.
```

The Builder now detects this specific missing-debug-keystore error, automatically generates a standard Android debug keystore inside the selected imported project, and retries `assembleDebug`. No user-supplied keystore is needed for a normal debug/test APK. Release builds still require proper release signing configuration.

A successful test on 2026-12-04 generated:

```text
$HOME/.ai-studio-app-builder/projects/purenote/debug.keystore
$HOME/.ai-studio-app-builder/output/purenote-debug.apk
```

The retry completed with `BUILD SUCCESSFUL`.

**Non-blocking SDK warning:** Some Android SDK tools may report that they understand SDK XML versions only up to 3 while encountering version 4 metadata. This warning did not prevent the tested APK from building. If the build succeeds and the APK is created, this message alone does not indicate a build failure.

## নিরাপত্তা

- Import করার সময় original project folder অক্ষত থাকে।
- Debug APK পরীক্ষা করার জন্য; Play Store release-এর আগে release signing ও app configuration সম্পন্ন করো।
- Password, API key বা signing keystore source code/repository-তে commit করো না।

**নির্মাতা: আল আমিন** · **লাইসেন্স: MIT**

## APK Save Location and Install Menu

After a successful Web APK or native Android debug build, the Builder keeps a copy in its private output folder and, when Termux shared-storage access is enabled, copies another APK to the phone's Downloads folder:

```text
Phone storage/Download/AI-Studio-App-Builder/<app-name>-debug.apk
```

In Termux, the shared folder is accessed through:

```text
$HOME/storage/downloads/AI-Studio-App-Builder/
```

When the build finishes, the Builder displays:

- `[1] Install APK` — opens Android's package installer for the generated APK.
- `[2] Save APK to Download Folder` — copies the generated APK into the phone's Downloads folder again and confirms the saved path.
- `[0] Return` — returns to the Builder menu.

If shared Downloads is not available, enable Termux storage permission once:

```bash
termux-setup-storage
```

Accept the Android permission prompt, then run the build again. The APK will still remain in the Builder's private output folder even if the shared-storage copy fails.

## APK Signing and Signature Verification

Use menu option [3] Sign APK to select an existing APK and a private keystore. If you do not have a keystore, the tool can create a private release keystore after confirmation. The source APK is preserved; the signed copy is saved under the Builder output folder and may also be copied to Downloads. Keep the keystore and its password in a safe private backup. Option [4] Verify APK Signature checks the signature and displays certificate information.
