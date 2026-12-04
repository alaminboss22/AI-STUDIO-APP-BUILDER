#!/data/data/com.termux/files/usr/bin/bash
source "$(dirname "$0")/common.sh"
echo "AAB build requires a complete Android Gradle project or a configured bundletool workflow."
echo "This starter does not create a fake/invalid AAB and will never report success without verification."
select_project || { pause; exit 1; }
if ! { [ -f "$PROJECT/gradlew" ] && { [ -f "$PROJECT/build.gradle" ] || [ -f "$PROJECT/build.gradle.kts" ]; }; }; then
  while IFS= read -r wrapper; do
    candidate="$(dirname "$wrapper")"
    if { [ -f "$candidate/build.gradle" ] || [ -f "$candidate/build.gradle.kts" ]; }; then PROJECT="$candidate"; break; fi
  done < <(find "$PROJECT" -mindepth 2 -maxdepth 5 -type f -name gradlew -print 2>/dev/null | head -30)
fi
if [ -f "$PROJECT/gradlew" ] && { [ -f "$PROJECT/build.gradle" ] || [ -f "$PROJECT/build.gradle.kts" ]; }; then
  echo "Gradle project detected: $PROJECT"
  echo "Running Gradle bundle task with conservative memory settings."
  export GRADLE_OPTS="-Xmx768m -XX:MaxMetaspaceSize=256m -Dorg.gradle.workers.max=1 -Dorg.gradle.parallel=false"
  cd "$PROJECT"
  bash ./gradlew --no-daemon --max-workers=1 bundleRelease
  echo "Check the project bundle output directory and release signing configuration."
else
  echo "[NOT READY] A web ZIP alone is not a valid Android App Bundle project."
  echo "First generate/configure an Android Gradle project, release signing and Play requirements."
fi
pause
