# Source-Code/

The Flutter application lives here. All `flutter` commands run from this folder.

```powershell
cd Source-Code
flutter pub get
flutter run -d chrome --web-port=8080
flutter run            # Android device / emulator
flutter build apk --release
```

## Profiles and dashboards

The parent dashboard can create, select, and edit multiple child profiles, then
build customized morning, afternoon, evening, and night routines for a selected
child. A grown-up control returns to the parent dashboard. Teacher view can mark
those local profiles as assigned and edit each assigned child's routines; it
is a single-device workspace, not a shared classroom roster.

The daily schedule uses large, pastel picture cards for brushing teeth, bathing,
dressing, eating, studying, and getting ready for bed. Children can tap a card
to follow its illustrated instructions one small step at a time; the final
instruction completes the activity. The checkbox remains available as a
shortcut, and routine editors require simple instructions for new activities.
Each step-by-step activity also offers a three-minute visual countdown that can
be started, paused, or reset. A gentle system alert is optional and off by
default; unsupported platforms show an in-app notice if an alert is requested.

Routine reminders can be set for a child, activity, and time of day. Reminder
settings are saved locally; Android schedules daily device notifications and
asks for permission when a reminder is enabled. Laptop and browser reminders
appear only while the app is open.

Child nicknames and avatar choices are stored locally on the device and are not
synced to an account. Routine completion, stars, and the dashboard's activity
updates are kept in memory for the current app session; they reset when the app
closes. Activity updates are in-app summaries, not operating-system push
notifications.

## Starting a new project here

If this folder is empty, scaffold the app in place:

```powershell
flutter create . --project-name <your_app> --org com.example --platforms=android,web
```

