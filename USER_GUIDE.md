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

1. On the Android device, open one of the relases, such as:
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

_To be completed by the group._

### Create an account and sign in

### Reset a password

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
Notes** (Appointments) or **Patient notes** (Medications) (Figure 10). The
app sends a notification titled **Activity status updated**, for example
"Appointment was marked Completed." (Figure 11). In this version, the doctor
notification appears on the same device. The status and comment are saved on
the device and are still there after you close and reopen the app.

<img src="docs/images/user-guide/fig10-after-saving.jpg" alt="Appointment card showing Completed and the comment Went well!" width="260"> <img src="docs/images/user-guide/fig11-status-notification.jpg" alt="Android notification Activity status updated: Appointment was marked Completed." width="260">

_Figure 10: The saved status and comment. Figure 11: The status notification._

If the app shows **Enable notifications to receive activity updates.**, your
update was saved, but notifications are turned off. See **Allow
notifications** in section 2 to turn them on.

### Add and view patients

### Add, view, edit, and delete activities

### Set, change, and cancel activity notifications

### Sign out

## 4. Saved data and notifications

_To be completed by the group._

### Saved data after closing and reopening

### When notifications appear and how to control them

### Troubleshooting missing notifications

## 5. Screenshots

_To be completed by the group._ Add labelled screenshots from the released
Android app alongside the relevant task instructions.
