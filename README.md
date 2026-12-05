# Care Scheduler

A Flutter mobile app for coordinating daily care activities between patients
and doctors.

## Work distribution

| Member | GitHub handle | Responsibilities |
| --- | --- | --- |
| Justin Bouffard | @JustinBouffard | Doctor screen. |
| Serena Shushack | @Hamington2021 | Main page. |
| Emmanuelle Isis Mbeugmo Manekeu | @EmmanuelleIsis | Login screen. |

## Doctor workflow

Select **Doctor** on the sign-in screen to open the patient list. Choose a
patient to view their calendar, add or edit appointments, medications, and
other activities, and review past patient-reported statuses and comments.
Appointment activities include a location and instructions; medication
activities include dosage and administration instructions.

Activities are stored locally in SQLite and are separated by patient. The
included demo activities are inserted when the database is first created.
Doctors can add, edit, and delete activities; patients can report completed,
missed, or issue statuses. New activities generate a patient notification and
future reminders, while status changes generate a doctor notification. These
are Android local notifications on the shared demo device, not cross-device
messages.

## Demo accounts

Choose the matching role on the sign-in screen and use one of these accounts:

| Role | Username | Password |
| --- | --- | --- |
| Patient | `patient.demo` | `Patient123!` |
| Doctor | `doctor.demo` | `Doctor123!` |

## Run and test

```sh
flutter run
flutter analyze
flutter test
```

## Automated tests

| Test | Behavior verified |
| --- | --- |
| SQLite seeds and persists activities per patient | Seeds demo rows and keeps one patient's new activity isolated from other patients. |
| SQLite edits and deletes activities persist by patient | Persists edits and removes only the selected patient's activity. |
| SQLite activity changes survive closing and reopening the database | Reopens a file-backed database and confirms insert, edit, and delete results survive. |
| New activities cannot be scheduled at or before the current time | Rejects both past and equal-to-now creation times while accepting a future time. |
| Patient account opens the main dashboard | Authenticates the patient demo account, submits a status update, persists its comment, and verifies the doctor notification event. |
| Doctor opens a patient dashboard with the shared calendar | Authenticates the doctor account, creates/edits/deletes an activity, and verifies the patient notification event. |

## Android release

Workflow: `.github/workflows/justin-android-release.yml`. It tests manually and
publishes a signed APK from `justin-v*` tags. Configure its four `JUSTIN_ANDROID_*`
GitHub secrets before release.
