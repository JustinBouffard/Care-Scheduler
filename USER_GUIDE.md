# Care Scheduler User Guide

## 1. Introduce the app

_Written by Justin Bouffard_

Care Scheduler is an Android app for organizing daily care activities. It is designed for doctors to easily manage a patient and modify their schedule based on their needs.

Doctors can view patients, add patients, and manage appointments, medications, and other activities on a patient's calendar.

Patients can view their schedule and report whether an activity was completed, missed, or had an issue.

It allows patients to easily view what they need to do and doctors to see if their planning is followed by the patient. The goal is to improve communication between the two parties and save time on conversations that could just be adding an activity to the shared calendar.

## 2. Install and open the app

_Written by Justin Bouffard_

### Download and install on Android

**Starting point:** An Android device with an internet connection and a web
browser.

1. On the Android device, open one of the releases, such as:
   [Care Scheduler justin-v1.0.0 release](https://github.com/JustinBouffard/Care-Scheduler/releases/tag/justin-v1.0.0).
2. Under **Assets**, tap
   **care-scheduler-justin-v1.0.0.apk** to download the app.
3. Open the downloaded APK from the browser's downloads or the device's
   Downloads folder.
4. If Android blocks the installation, follow its prompt to allow your browser
   or file manager to install apps from that source. Return to the downloaded
   APK and open it again. The exact wording varies by Android version.
5. Tap **Install**, then tap **Open** when installation finishes. You can also
   open **Care Scheduler** from your device's app list.

The app should open to the **Welcome back!** sign-in screen,
where you can choose **Patient** or **Doctor**.

### Allow notifications

If Android asks for notification permission while you use the app, choose
**Allow** to receive activity notifications and reminders. If you previously
denied permission, you can open your device's Settings, find **Care Scheduler** under
Apps, and enable its notifications. Android settings names can vary by device.

The app should show local notifications on this device when
an activity is added, its status changes, or a scheduled reminder is due.

## 3. Main tasks

### Create an account and sign in

_Written by Justin Bouffard and Emmanuelle Isis_

1. On **Welcome back!**, tap **Create account**.
2. Choose **Patient** or **Doctor** in the **Role** list.
3. If you chose **Patient**, enter a **Full name** and an **Age** from 1 to
   120. Doctor accounts do not ask for patient details.
4. Enter a username using 3-40 letters, numbers, periods, underscores, or
   hyphens.
5. Enter a password with at least 8 characters, then enter it again under
   **Confirm password**.
6. Tap **Create account**. If the username is already in use, choose a
   different one. On success, the app returns to the sign-in screen.

Doctor registration is only a demo role and does not verify medical
credentials. A patient account gets its own profile and initially empty
schedule.

<img src="docs/images/user-guide/img_login_screen.png" alt="Care Scheduler sign-in page with Doctor and Patient role choices, username and password fields, and a Reset password link" width="260">

_Care Scheduler sign-in page._

Choose the same role that was selected during registration. A patient opens
their schedule; a doctor opens the **Patients** list. The app includes these
demo accounts:

| Role | Username | Password |
| --- | --- | --- |
| Patient | `patient.demo` | `Patient123!` |
| Doctor | `doctor.demo` | `Doctor123!` |

If the username, password, or selected role does not match, the app displays an
error and keeps you on the sign-in page.

<img src="docs/images/user-guide/incorrect-credentials.png" alt="Sign-in page showing the message Incorrect username, password, or role after an unsuccessful sign-in attempt" width="260">

_Sign-in error after entering incorrect credentials._

### Reset a password

_Written by Justin Bouffard and Emmanuelle Isis_ 

1. On **Welcome back!**, tap **Reset password**.
2. Enter your username and current password.
3. Enter a new password with at least 8 characters, then confirm it. The new
   password must differ from the current password.
4. Tap **Change password**. If the username or current password is incorrect,
   check the entries and try again.
5. After the app confirms the change, return to **Welcome back!** and sign in
   with the new password.

<img src="docs/images/user-guide/reset_password_page.png" alt="Reset your password page with username, current password, new password, and confirmation fields" width="260">

_Reset password page._

This is a local password change, not email-based recovery. You must know the
account's current password, and the change applies only to this device.

<img src="docs/images/user-guide/password_resetted.png" alt="Sign-in page showing the confirmation Password changed. Sign in with your new password." width="260">

_Confirmation displayed after a successful password change._

### Navigate the patient schedule

_Written by Serena Shushack_

**Goal:** See what you have scheduled on any day, and review all your
appointments and medications in one place.

**Start from:** the **Home** page, which opens after you sign in as a patient.

#### See a day's activities on Home

1. Look at the month calendar at the top of **Home**. Today is selected when
   the page opens, and days that have activities have a small dot under the
   date.
2. Tap the left or right arrow beside the date at the top of the calendar to
   move to the previous or next month.
3. Tap a day to select it.

**Expected result:** the activities for that day appear under the calendar,
in time order (Figure 1). Each card shows the activity's name, its time and
its status: **Awaiting update**, **Completed**, **Missed** or **Issue
reported**. If the day has no activities, the app shows **Nothing scheduled
for this day.** (Figure 2).

<img src="docs/images/user-guide/fig01-home-calendar.jpg" alt="Home page with December 9 selected and five activities listed" width="260"> <img src="docs/images/user-guide/fig02-home-empty-day.jpg" alt="Home page with an empty day selected" width="260">

_Figure 1: A selected day with its activities and status badges. Figure 2: A day with nothing scheduled._

#### Move between pages

1. Tap the menu icon (☰) at the top left.
2. In the side menu, tap **Home**, **Appointments** or **Medications**
   (Figure 3).

**Expected result:** the menu closes and the page title at the top changes to
the page you chose. To go to another page, open the menu again and tap its
name.

<img src="docs/images/user-guide/fig03-side-menu.jpg" alt="Side menu open with Home, Appointments and Medications" width="260">

_Figure 3: The side menu._

#### Review your appointments

1. Open the menu and tap **Appointments**.
2. Read the **This Week** section (Figure 4). Each appointment this week shows
   as a card with its date and time, **Important information**, location,
   **Personal Notes** and a status badge.
3. Scroll down to **Upcoming** for appointments after this week, and to
   **Earlier** for past appointments. Each row shows the name, the location
   and the date.
4. Tap any appointment to open its details.

**Expected result:** a details window shows the appointment's **Type**,
**When**, **Location**, **Instructions** and any **Patient comment**
(Figure 5). Tap **Close** to return, or **Report update** to report on it
(see the next task). If there are none, the page shows **No appointments this
week.** or **No upcoming appointments.**

<img src="docs/images/user-guide/fig04-appointments.jpg" alt="Appointments page with This Week cards and the Upcoming list" width="260"> <img src="docs/images/user-guide/fig05-appointment-details.jpg" alt="Appointment details window with Close and Report update buttons" width="260">

_Figure 4: The Appointments page. Figure 5: An appointment's details window._

#### Review your medications

1. Open the menu and tap **Medications**.
2. Doses are listed under **Today and upcoming**, with past doses under
   **Earlier** (Figure 6). A coloured dot next to **Detail** shows that a
   dose's status has been reported.
3. Tap a dose to open its detail card at the bottom of the screen.

**Expected result:** the card shows the medication name and dosage, then
**When**, **Status**, **Instructions** and **Patient notes** (Figure 7). Tap
another dose to switch the card to it, or tap the **Collapse details** button
(the inward-arrows icon at the card's top right) to close it. If no
medications are scheduled, the page shows **No medications scheduled.**

<img src="docs/images/user-guide/fig06-medications.jpg" alt="Medications page listing doses under Today and upcoming" width="260"> <img src="docs/images/user-guide/fig07-medication-detail-card.jpg" alt="Medication detail card with When, Status, Instructions, Patient notes and Report update" width="260">

_Figure 6: The Medications page. Figure 7: A dose's detail card._

### Report an activity update

_Written by Serena Shushack_

**Goal:** Tell your doctor whether you completed an activity, missed it, or
had a problem with it.

**Start from:** an activity on **Home**, an appointment on **Appointments**,
or a dose's detail card on **Medications**.

1. Open the activity:
    - On **Home** or **Appointments**, tap the activity, then tap
      **Report update** in the details window (Figure 5).
    - On **Medications**, tap the dose, then tap **Report update** at the
      bottom of its detail card (Figure 7).
2. In the **Update activity status** window, tap the **Status** list and
   choose **Completed**, **Missed** or **Issue reported** (Figure 8).
3. Optionally, type a note in **Comment (optional)**, for example why you
   missed a dose (Figure 9).
4. Tap **Save update**. To leave without saving, tap **Cancel**.

<img src="docs/images/user-guide/fig08-status-options.jpg" alt="Status list open showing Completed, Missed and Issue reported" width="260"> <img src="docs/images/user-guide/fig09-update-status-filled.jpg" alt="Update activity status window with Completed selected and a comment typed" width="260">

_Figure 8: Choosing a status. Figure 9: A status and comment ready to save._

**Expected result:** the window closes and the activity's status badge
changes to the status you chose. Your comment appears under **Personal
Notes** (Appointments) or **Patient notes** (Medications) (Figure 10). If
notifications are allowed, a notification titled **Activity status updated**
appears on the Android device, for example "Appointment was marked
Completed." (Figure 11). Because notifications are local, this does not send
an update to a different device. The status and comment are saved on the
device and are still there after you close and reopen the app.

<img src="docs/images/user-guide/fig10-after-saving.jpg" alt="Appointment card showing Completed and the comment Went well!" width="260"> <img src="docs/images/user-guide/fig11-status-notification.jpg" alt="Android notification Activity status updated: Appointment was marked Completed." width="260">

_Figure 10: The saved status and comment. Figure 11: The status notification._

If the app shows **Enable notifications to receive activity updates.**, your
update was saved, but notifications are turned off. See **Allow
notifications** in section 2 to turn them on.

### Add and view patients

_Written by Justin Bouffard_

1. Sign in with the **Doctor** role. The **Patients** screen lists patients
   available on this device.
2. Tap the person-add button in the upper-right corner.
3. Enter the patient's name and age. Add **Care details** if useful; this field
   is optional.
4. Tap **Add patient**. Tap **Cancel** to leave without saving.
5. Tap the patient's row to open their schedule. Use the back arrow labelled
   **Back to patients** to return to the list.

The new patient's schedule starts empty. A patient account registered from
**Create account** also creates a patient profile that appears in this list.

### Add, view, edit, and delete activities

_Written by Justin Bouffard_

Only a doctor can add, edit, or delete activities.

#### Add an activity

1. Open a patient from the doctor **Patients** list.
2. On the patient's **Home** schedule, tap **Add activity** in the upper-right.
3. Choose **Appointment**, **Medication**, or **Other**.
4. Enter the activity name, choose its date and time, and fill in the required
   type-specific details:
   - **Appointment:** location and instructions.
   - **Medication:** dosage and administration instructions.
   - **Other:** description.
5. Tap **Save**. Choose a future date and time; an activity cannot be added
   for a time that has already passed or is now.

#### View or edit an activity

1. Tap an activity on **Home**, **Appointments**, or **Medications** to open
   its details.
2. On **Home** or **Appointments**, tap **Edit activity**. On **Medications**,
   expand the dose details and tap **Edit or delete**.
3. Change the name, date, time, or details, then tap **Save**. Depending on
   the activity's date and status, the editor may also show its
   **Patient-reported status** and comment.
4. Tap **Cancel** in the editor to discard changes.

#### Delete an activity

1. Open the activity details as a doctor.
2. Tap **Delete**, then confirm by tapping **Delete** in the confirmation
   prompt. Tap **Cancel** in the prompt to keep the activity.

Deleting an activity removes it from that patient's schedule and cancels its
scheduled reminder.

### Set, change, and cancel activity notifications

_Written by Justin Bouffard_

On Android, Care Scheduler can show a local notification when a doctor adds an
activity or when its status changes. It also schedules a reminder for a future
activity that is still marked **Awaiting update**.

- To set a reminder, add an activity with a future date and time.
- To change a reminder, edit the activity's date or time and save it.
- To cancel a reminder, delete the activity or change its status from
  **Awaiting update** by reporting an update as a patient.
- Android may deliver scheduled reminders inexactly, depending on device
  settings and system power management.
- Allow Care Scheduler notifications in Android when prompted. If permission
  is denied, the app may save the activity or status without showing a
  notification.

Notifications are local to the Android device running Care Scheduler. They do
not send activity changes to a doctor or patient using a different device.

### Sign out

_Written by Justin Bouffard_

For a patient, tap the account circle in the upper-right of the schedule and
choose **Sign out**.

For a doctor on the **Patients** screen, open the account menu in the
upper-right and choose **Sign out**.

The app returns to the sign-in screen. Signing out does not delete the local
account or schedule.

## 4. Saved data and notifications

### Saved data after closing and reopening

_Written by Justin Bouffard_

Care Scheduler saves account usernames and password hashes, patient profiles,
schedules, activity statuses, and patient comments in a local database on the
device. They remain available after closing and reopening the app. Each
patient's activities are stored separately.

This is a local demo app: data is not synchronized or backed up to other
devices. Clearing the app's storage or uninstalling it may erase the local
accounts and schedules. The app also includes sample patients and activities
when its database is first created.

### When notifications appear and how to control them

_Written by Justin Bouffard_

On Android, notifications may appear when an activity is added, when its status
changes, and around the scheduled time of a future activity that is still
awaiting an update. These notifications are shown on the device where the app
is running; they are not messages delivered to another user's device.

To allow or block notifications, open Android **Settings**, find **Care
Scheduler** under **Apps**, and change its notification permission. Android
settings labels may differ by device. To change or cancel one activity's
reminder, edit or delete the activity, or report its status as a patient.

### Troubleshooting missing notifications

_Written by Justin Bouffard_

1. In Android **Settings**, open **Apps**, choose **Care Scheduler**, then
   check that its notifications are allowed. Also check the **Activity
   reminders** notification channel if Android shows it.
2. If the app displayed a notification-permission prompt, allow notifications.
   If permission was denied, enable it in Settings and reopen the app.
3. Confirm the activity is still in the schedule, has a future date and time,
   and is marked **Awaiting update**. Past, completed, missed, or issue-reported
   activities do not have a future reminder.
4. Android may delay or suppress notifications because of Do Not Disturb,
   battery-saving, or device-specific background restrictions. Check those
   settings if permission is enabled but notifications still do not appear.
5. Edit and save the activity if you changed its notification permission or
   reminder time, so the app can refresh its scheduled reminder.

Notification timing can vary by Android version and device settings.
