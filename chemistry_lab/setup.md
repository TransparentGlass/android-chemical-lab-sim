# Setup Guide (Windows, Android only)
 
Do this once per computer. **Use Wi-Fi**: the first-time downloads are several GB in total. After that, builds use almost no data.
 
## 1. Install
 
1. **Flutter SDK** (stable channel). Put it in a short path with no spaces, e.g. `C:\src\flutter`, and add `C:\src\flutter\bin` to PATH.
2. **Android Studio**. Open it once and finish the setup wizard so it downloads the Android SDK.
3. **Git**.
4. **VS Code** with the *Flutter* and *Dart* extensions (optional but recommended).
 
Check the version everyone uses: run `flutter --version` and make sure it matches the team lead's.
 
## 2. Android SDK tools
 
In Android Studio: **SDK Manager → SDK Tools** tab. Tick and apply:
- Android SDK Command-line Tools (latest)
- Android SDK Platform-Tools
 
(Untick "Hide Obsolete Packages" if you can't see the command-line tools.)
 
Note the **Android SDK Location** shown at the top of that screen. Tell Flutter about it (use YOUR path):
 
```powershell
flutter config --android-sdk "C:\Users\<you>\AppData\Local\Android\Sdk"
flutter doctor --android-licenses
```
 
Type `y` at every prompt.
 
## 3. Turn off platforms we don't use (saves data and disk)
 
```powershell
flutter config --no-enable-web --no-enable-windows-desktop --no-enable-linux-desktop --no-enable-macos-desktop
flutter precache --android
```
 
## 4. Check it
 
```powershell
flutter doctor
```
 
Only the **Android toolchain** needs a green check. Ignore Chrome and Visual Studio errors.
 
## 5. Get the project
 
```powershell
git clone <repo url>
cd chemistry_lab
flutter pub get
```
 
Keep the project folder path short and free of spaces if possible.
 
## 6. A device to run on
 
**Real phone (recommended):**
1. Settings → About phone → tap Build number 7 times.
2. Settings → System & updates → Developer options → turn on USB debugging.
3. Plug in, choose "Transfer files", accept the prompt on the phone.
4. `flutter devices` should list it.
 
Huawei note: this works on Android-based EMUI and older HarmonyOS. It does NOT work on HarmonyOS NEXT. If the phone doesn't show up, install Huawei HiSuite for the USB driver.
 
**Emulator:** Android Studio → Device Manager → create a device. Needs virtualization enabled in BIOS. Each system image is 1 to 2 GB.
 
## 7. Run
 
```powershell
flutter run
```
 
The first build downloads Gradle and takes several minutes. A black screen on the phone is correct for the starter game.
 
## Engine tests (no phone needed)
 
```powershell
cd packages\chem_engine
dart pub get
dart test
```
 
## Common errors
 
| Error | Fix |
|---|---|
| `cmdline-tools component is missing` | Install Command-line Tools in SDK Manager (step 2), then rerun `flutter doctor`. |
| `SDK location not found` | Run the `flutter config --android-sdk` command in step 2, then `flutter pub get`. Check `android/local.properties` has an `sdk.dir=` line. Do not commit that file. |
| `Android sdkmanager did not install NDK ...` | SDK Manager → SDK Tools → tick "Show Package Details" → NDK (Side by side) → tick the exact version named in the error → Apply. Make sure the SDK Location in Android Studio is the same one Flutter uses. |
| `Couldn't resolve the package 'flame'` or `'flutter'` | Run `flutter pub get` in the folder containing `pubspec.yaml`. Entry file must be `lib/main.dart`. |
| `Waiting for another flutter command to release the startup lock` | Another flutter/dart command is still running. Wait, or close other terminals. |
| Phone not listed in `flutter devices` | Check cable (data, not charge-only), USB debugging on, accept the prompt on the phone. |
 
## Rules for the repo
 
- Commit `pubspec.yaml` AND `pubspec.lock` so everyone has the same package versions.
- Never commit `android/local.properties` (it holds your personal paths). It should already be in `.gitignore`.
- Adding chemicals or reactions only means editing the JSON files in `assets/data/`. Run `dart test` before committing.
 
