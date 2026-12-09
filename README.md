# Care Scheduler

A Flutter mobile app for coordinating daily care activities between patients and
doctors.

## Work distribution

| Member                          | GitHub handle   | Responsibilities                                                                   |
| ------------------------------- | --------------- | ---------------------------------------------------------------------------------- |
| Justin Bouffard                 | @JustinBouffard | Doctor screen.                                                                     |
| Serena Shushack                 | @Hamington2021  | Main page; Serena's Android release workflow, signing and `serena-v1.0.0` release. |
| Emmanuelle Isis Mbeugmo Manekeu | @EmmanuelleIsis | Login screen.                                                                      |

## Doctor workflow

Select **Doctor** on the sign-in screen to open the patient list. Choose a
patient to view their calendar, add or edit appointments, medications, and other
activities, and review past patient-reported statuses and comments. Appointment
activities include a location and instructions; medication activities include
dosage and administration instructions.

Activities are stored locally in SQLite and are separated by patient. The
included demo activities are inserted when the database is first created.
Doctors can add, edit, and delete activities; patients can report completed,
missed, or issue statuses. New activities generate a patient notification and
future reminders, while status changes generate a doctor notification. These are
Android local notifications on the shared demo device, not cross-device
messages.

## Demo accounts

Choose the matching role on the sign-in screen and use one of these accounts:

| Role    | Username       | Password      |
| ------- | -------------- | ------------- |
| Patient | `patient.demo` | `Patient123!` |
| Doctor  | `doctor.demo`  | `Doctor123!`  |

## Run and test

```sh
flutter run
flutter analyze
flutter test
```

## Automated tests

| Test                                                               | Behavior verified                                                                                                                  |
| ------------------------------------------------------------------ | ---------------------------------------------------------------------------------------------------------------------------------- |
| SQLite seeds and persists activities per patient                   | Seeds demo rows and keeps one patient's new activity isolated from other patients.                                                 |
| SQLite edits and deletes activities persist by patient             | Persists edits and removes only the selected patient's activity.                                                                   |
| SQLite activity changes survive closing and reopening the database | Reopens a file-backed database and confirms insert, edit, and delete results survive.                                              |
| New activities cannot be scheduled at or before the current time   | Rejects both past and equal-to-now creation times while accepting a future time.                                                   |
| Patient account opens the main dashboard                           | Authenticates the patient demo account, submits a status update, persists its comment, and verifies the doctor notification event. |
| Doctor opens a patient dashboard with the shared calendar          | Authenticates the doctor account, creates/edits/deletes an activity, and verifies the patient notification event.                  |
| Appointments page groups this week, upcoming and earlier | Shows this week's appointments as detail cards, later ones under Upcoming and past ones under Earlier, and opens the tapped one. |
| Medications page opens and collapses a dose detail card | Lists only medications, opens a detail card with dosage and instructions, switches doses, and closes it with Collapse details. |
| Sidebar opens the appointments and medications pages | Goes Home → Medications → Back to home → Appointments on a phone-sized screen; each page shows its own layout. |
| Sign-in requires both credentials | Submitting the login form without a username or password displays the corresponding required-field messages. |
| Sign-in rejects credentials for the wrong role | Entering valid patient credentials while Doctor is selected shows an error and does not invoke the login callback. |
| Password recovery validates and accepts a username | The recovery form rejects an empty username and shows its organization-handled confirmation after a username is entered. |

## Android release

Workflow: `.github/workflows/justin-android-release.yml`. It tests manually and
publishes a signed APK from `justin-v*` tags. Configure its four
`JUSTIN_ANDROID_*` GitHub secrets before release.

### Emmanuelle's release (Emmanuelle Isis Mbeugmo Manekeu, @EmmanuelleIsis)

Workflow: `.github/workflows/emmanuelle-android-release.yml`.

- **Triggers:** pushing an `emmanuelle-v*` tag (first release:
  `emmanuelle-v1.0.0`) runs the full workflow; **Run workflow** runs checks but
  cannot publish unless it is started from a matching tag.
- **Checks:** runs `flutter analyze` and `flutter test`. The test step preserves
  failure status, summarizes the output in the workflow run, and uploads the
  full log as an artifact.
- **Signing:** configure `EMMANUELLE_ANDROID_KEYSTORE_BASE64`,
  `EMMANUELLE_ANDROID_STORE_PASSWORD`, `EMMANUELLE_ANDROID_KEY_ALIAS`, and
  `EMMANUELLE_ANDROID_KEY_PASSWORD` as repository secrets.
- **Unique identifier:** uses package
  `com.justinbouffard.carescheduler.emmanuelle`.
- **Output:** creates a signed release APK named
  `care-scheduler-emmanuelle-1.0.0.apk`, a checksum, and a GitHub Release with
  feature notes. The pubspec version is `1.0.0+1`.

### Serena's release (Serena Shushack, @Hamington2021)

Workflow: `.github/workflows/serena-android-release.yml`

- **Triggers:** pushing a `serena-v*` tag (for example `serena-v1.0.0`) runs the
  full workflow; **Run workflow** in the Actions tab runs the tests only and
  publishes nothing.
- **Tests:** runs `flutter analyze` and the full test suite. A failing test
  fails the job and stops the release. The last lines of the results appear on
  the run's summary page, and the full log is kept as the
  `serena-test-output-<run number>` artifact.
- **Version check:** the release stops if the tag version doesn't match
  `pubspec.yaml` (`serena-v1.0.0` ↔ `1.0.0+1`).
- **Signing:** uses Serena's own release key from four repository secrets:
  `SERENA_ANDROID_KEYSTORE_BASE64`, `SERENA_ANDROID_STORE_PASSWORD`,
  `SERENA_ANDROID_KEY_ALIAS` and `SERENA_ANDROID_KEY_PASSWORD`. The key file is
  deleted from the runner after the build, and `apksigner` verifies the
  signature.
- **Unique identifier:** sets `ANDROID_APP_ID_SUFFIX=.serena`, so the APK
  installs as `com.justinbouffard.carescheduler.serena`, next to the other
  members' builds (the 7-line optional suffix in
  `android/app/build.gradle.kts`).
- **Output:** publishes the GitHub Release "Care Scheduler serena-v1.0.0" with
  `care-scheduler-serena-v1.0.0.apk`, a `.sha256` checksum and release notes
  listing the features.

First release: `serena-v1.0.0`, installed and checked on Android.
