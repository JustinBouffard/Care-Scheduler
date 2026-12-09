# Care Scheduler

A Flutter mobile app for coordinating daily care activities between patients and
doctors.

Click here for the user guide: [User guide](USER_GUIDE.md)

## Work distribution

| Member                          | GitHub handle   | Responsibilities |
| ------------------------------- | --------------- | ---------------- |
| Justin Bouffard                 | @JustinBouffard | Doctor screen;   |
| Serena Shushack                 | @Hamington2021  | Main page; Appointments and Medications pages and their tests; Serena's release workflow; user guide sections "Navigate the patient schedule" and "Report an activity update" |
| Emmanuelle Isis Mbeugmo Manekeu | @EmmanuelleIsis | Login screen.    |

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

Select **Reset password** on the sign-in screen to change a demo account's
password. Enter its username and current password, then a new password twice.
The new password is stored in SQLite as a salted PBKDF2 hash and remains active
after restarting the app. This is local demo-account management, not a remote
password-recovery service.

Select **Create account** to register a patient or doctor on this device. A
patient provides a name and age and receives a separate, initially empty
schedule that doctors can access from the patient list. Accounts and password
hashes are stored locally in SQLite and are not shared across devices. Doctor
self-registration is for the demo only and does not verify medical credentials.

## Run and test

```sh
flutter run
flutter analyze
flutter test
```

## Automated tests

| Test                                                               | Behavior verified                                                                                                                      |
| ------------------------------------------------------------------ | -------------------------------------------------------------------------------------------------------------------------------------- |
| SQLite seeds and persists activities per patient                   | Seeds demo rows and keeps one patient's new activity isolated from other patients.                                                     |
| SQLite edits and deletes activities persist by patient             | Persists edits and removes only the selected patient's activity.                                                                       |
| SQLite activity changes survive closing and reopening the database | Reopens a file-backed database and confirms insert, edit, and delete results survive.                                                  |
| New activities cannot be scheduled at or before the current time   | Rejects both past and equal-to-now creation times while accepting a future time.                                                       |
| Patient account opens the main dashboard                           | Authenticates the patient demo account, submits a status update, persists its comment, and verifies the doctor notification event.     |
| Doctor opens a patient dashboard with the shared calendar          | Authenticates the doctor account, creates/edits/deletes an activity, and verifies the patient notification event.                      |
| Appointments page groups this week, upcoming and earlier           | Shows this week's appointments as detail cards, later ones under Upcoming and past ones under Earlier, and opens the tapped one.       |
| Medications page opens and collapses a dose detail card            | Lists only medications, opens a detail card with dosage and instructions, switches doses, and closes it with Collapse details.         |
| Sidebar opens the appointments and medications pages               | Goes Home → Medications → Back to home → Appointments on a phone-sized screen; each page shows its own layout.                         |
| Sign-in requires both credentials                                  | Submitting the login form without a username or password displays the corresponding required-field messages.                           |
| Sign-in rejects credentials for the wrong role                     | Entering valid patient credentials while Doctor is selected shows an error and does not invoke the login callback.                     |
| Password reset validates and updates the account                   | Checks the current password and confirmation, then verifies that the new password signs in.                                            |
| Password changes verify the current password and persist in SQLite | Rejects an incorrect current password and confirms the changed password authenticates after closing and reopening the database.        |
| Registered accounts persist and patients have separate profiles    | Creates patient and doctor accounts, rejects duplicate usernames, and verifies the patient profile and empty schedule after reopening. |
| Patient creates an account and signs in to their own profile       | Checks confirmation validation and signs in with the newly registered patient account.                                                 |

## Android release

### Justin's release (Justin Bouffard, @JustinBouffard)

Workflow: `.github/workflows/justin-android-release.yml`.

- **Triggers:** pushing a `justin-v*` tag runs checks and publishes from that
  matching tag. **Run workflow** runs checks without publishing.
- **Checks:** runs `flutter analyze` and `flutter test`; failed tests block the
  release. The complete test output is uploaded as
  `justin-test-output-<run number>`.
- **Version:** the first release tag is `justin-v1.0.0`, matching app version
  `1.0.0+1` in `pubspec.yaml`.
- **Signing:** uses Justin's release key from four repository secrets:
  `JUSTIN_ANDROID_KEYSTORE_BASE64`, `JUSTIN_ANDROID_STORE_PASSWORD`,
  `JUSTIN_ANDROID_KEY_ALIAS` and `JUSTIN_ANDROID_KEY_PASSWORD`. The workflow
  verifies the APK signature with `apksigner`.
- **Unique identifier:** uses Android application ID
  `com.justinbouffard.carescheduler`.
- **Output:** the successful `justin-v1.0.0` run produced the signed APK
  `care-scheduler-justin-v1.0.0.apk`, uploaded its artifact, and published the
  GitHub Release:
  <https://github.com/JustinBouffard/Care-Scheduler/actions/runs/47582670523>.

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
