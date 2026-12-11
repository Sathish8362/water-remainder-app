# Water Reminder (offline, English + Tamil)

An Android app that:

- works out your **daily water goal from your body weight** (30 / 35 / 40 ml per kg for low / normal / high activity, limited to 1.5 - 4.5 litres),
- shows the goal in **bottles of your size** (default 750 ml), e.g. 70 kg = 2450 ml = 3.3 bottles,
- **reminds you through the day** between your wake-up and sleep time,
- lets you tap **full bottle / half bottle / glass / other** to log what you drank, with undo and a 7-day history,
- works **completely offline**. No account, no internet permission, all data stays on your phone.

General guide only, not medical advice.

## Get the APK (no installation on your computer needed)

1. Create a free account at github.com and make a **new repository** (name: `water-reminder`).
2. Upload **everything in this folder** (including the hidden `.github` folder) to the repository. On the repository page choose *Add file > Upload files* and drag the folders in. Commit to the `main` branch.
3. Open the **Actions** tab. The workflow **Build APK** starts by itself (about 5-8 minutes). If it does not, open it and press **Run workflow**.
4. When it shows a green tick, open the run and download **water-reminder-apk** under *Artifacts*. Unzip it to get `app-release.apk`.
5. Copy the APK to your phone, tap it, and allow *Install unknown apps* when asked.
6. Open the app, enter your weight, press **Save**, and allow notifications.

If the run shows a red cross, open the failed step and send me the red error text. I will fix it.

## Build on your own computer instead

Install Flutter (stable), Android Studio and Python 3, then in this folder:

```
flutter create --platforms=android --org com.waterreminder --project-name water_reminder .
python3 tool/patch_android.py
flutter pub get
flutter test
flutter run                    # phone connected with USB debugging
flutter build apk --release    # APK: build/app/outputs/flutter-apk/app-release.apk
```

(Delete the `test/widget_test.dart` file that `flutter create` adds.)

## Good to know

- Reminders are scheduled on the phone and survive a restart. They are "inexact", so Android may deliver them a few minutes late. On Xiaomi, Oppo, Vivo and Realme phones, set the app's battery option to *No restrictions* if they come very late.
- Reminders use Indian Standard Time.
- The APK is signed with a debug key. That is fine for your own phone and for sharing the file, but not for uploading to Play Store (that needs your own signing key).

## Files

| File | What it does |
|---|---|
| `lib/calc.dart` | Goal formula, bottle count, reminder times (no Flutter, unit tested) |
| `lib/strings.dart` | English and Tamil text |
| `lib/store.dart` | Saves settings and drink log on the phone |
| `lib/reminders.dart` | Schedules the daily notifications |
| `lib/home_page.dart`, `lib/settings_page.dart` | The two screens |
| `tool/patch_android.py` | Adds permissions, icons and notification setup to the generated Android project |
| `.github/workflows/build-apk.yml` | Builds the APK in the cloud |
