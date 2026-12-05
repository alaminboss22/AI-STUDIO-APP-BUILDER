# AI Studio App Builder

<p align="center">
  <img src="assets/branding/AI-Studio-App-Builder-Banner.png" alt="এআই স্টুডিও অ্যাপ নির্মাতা" width="100%">
</p>

**Termux-এ Android APK/AAB তৈরি, APK সাইন ও যাচাই করার টুল।**

## প্রয়োজনীয় Termux অ্যাপ (গুরুত্বপূর্ণ)

Android File Picker ব্যবহার করে ZIP ইমপোর্ট করার আগে F-Droid থেকে **Termux** এবং এর সহায়ক **Termux:API** অ্যাপ ইনস্টল করুন:

- [Termux APK — Direct Download](https://f-droid.org/repo/com.termux_1002.apk)
- [Termux:API APK — Direct Download](https://f-droid.org/repo/com.termux.api_1002.apk)

Termux-এর ভেতরে API কমান্ড প্যাকেজটি ইনস্টল করুন:

```bash
pkg install termux-api -y
```

`termux-storage-get` Android File Picker খুলে নির্বাচিত ZIP Termux-এর private storage-এ কপি করে। Companion app ইনস্টল না থাকলে command package থাকলেও picker কাজ করবে না—Android-এ Termux:API APK ইনস্টল করে Termux পুনরায় খুলুন।

## Termux Storage Permission (ZIP ইমপোর্টের জন্য গুরুত্বপূর্ণ)

Android Downloads থেকে প্রজেক্ট ZIP ইমপোর্ট করার আগে চালান:

```bash
termux-setup-storage
```

Android অনুমতি চাইলে **Allow** চাপুন। এরপর Termux-এ Downloads ফোল্ডারটি এখানে পাওয়া যাবে:

```text
$HOME/storage/downloads/
```

উদাহরণ হিসেবে ZIP ফাইলের path:

```text
$HOME/storage/downloads/purenote.zip
```

তারপরও access না পেলে Android-এর **Settings → Apps → Termux → Permissions**-এ গিয়ে ফাইল/স্টোরেজ অনুমতি দিন এবং আবার চেষ্টা করুন।

## Fresh Termux Setup (প্রথমবার)

নতুন/রিসেট Termux-এ নিচের পুরো command একবার paste করে চালান। প্রথমে Git install হবে, repository clone হবে, তারপর installer package list update করে প্রয়োজনীয় build/runtime packages install করবে, storage permission setup করবে, launcher বসাবে এবং Builder চালু করবে।

```bash
pkg update -y && pkg install -y git && git clone https://github.com/alaminboss22/AI-STUDIO-APP-BUILDER.git && cd AI-STUDIO-APP-BUILDER && bash install.sh
```

Installer স্বয়ংক্রিয়ভাবে Bash, Git, Node.js/npm, OpenJDK 21, unzip/zip, curl/wget, Termux:API command package, `aapt2`, `d8` এবং `apksigner` install/check করবে। `zipalign` Termux package list-এ নেই, তাই installer এটি `pkg install` দিয়ে install করার চেষ্টা করে না। আগে থেকে থাকা packages পুনরায় install করার চেষ্টা করে না।

**একবার Android-এ হাতে install করতে হবে:** Termux এবং Termux:API companion APK। Android app-টি `pkg` দিয়ে install করা যায় না; APK download করে Android installer-এ Install দিন।

- [Termux APK — Direct Download](https://f-droid.org/repo/com.termux_1002.apk)
- [Termux:API APK — Direct Download](https://f-droid.org/repo/com.termux.api_1002.apk)

Installer Termux-এর `termux-api` package install করবে। Android permission prompt এলে **Allow** দিন। Termux:API app install করার পর Termux বন্ধ করে আবার খুলুন।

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
- `[0] Exit` — টুল বন্ধ করা

## প্রজেক্ট থেকে APK তৈরি

`Build APK` অথবা `Build AAB` নির্বাচন করলে Android File Picker সরাসরি খুলবে। ZIP নির্বাচন করুন; ZIP AIAB-এর private workspace-এ copy ও extract হবে। একই নামে folder থাকলে নতুন numbered folder হবে। Original ZIP এবং আগের project folder অপরিবর্তিত থাকবে.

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
