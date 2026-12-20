# INR Saathi — Product Requirements Document (v1.0 MVP)

| | |
|---|---|
| **Status** | Draft for discussion |
| **Version** | 0.3 |
| **Last updated** | 2026-12-20 |
| **Release target** | v1.0, Android, India (Play closed testing) |
| **App** | INR Saathi · Hindi: INR साथी · package `dev.s2sharpit.inrsaathi` |
| **Current build** | 0.2.0 on Play testing; 0.3.0 (reminders) waiting in the release PR |
| **Owner** | Product owner (TBD) |

> INR Saathi is a tracking tool. It does not give medical advice or recommend dose changes. Every screen that shows INR status points users to their doctor for decisions.

**Status markers used in this document:** ✅ Done · 🟡 Partly done · ⬜ Not started · 🔜 Next · 🕓 Later

<a id="contents"></a>
## Contents

1. [Changelog](#changelog)
2. [Overview](#overview)
3. [Goals and non-goals](#goals)
4. [Users](#users)
5. [Current state](#current-state)
6. [Functional requirements](#requirements)
   - [FR-1 Onboarding and local profile](#fr-1) — ✅ Done
   - [FR-2 INR readings](#fr-2) — 🟡 Partly done
   - [FR-3 INR status](#fr-3) — ✅ Done
   - [FR-4 Medications and dose options](#fr-4) — 🟡 Partly done
   - [FR-5 Daily dose check-off](#fr-5) — 🟡 Partly done
   - [FR-6 Dose reminders](#fr-6) — ✅ Done (INR test reminder 🔜)
   - [FR-7 INR trend chart and TTR](#fr-7) — ✅ Done
   - [FR-8 Health notes](#fr-8) — 🟡 Partly done
   - [FR-9 History](#fr-9) — 🟡 Partly done
   - [FR-10 Doctor report (PDF)](#fr-10) — ⬜ Not started
   - [FR-11 Profile and settings](#fr-11) — ✅ Done
   - [FR-12 Caregiver alerts](#fr-12) — 🕓 Later
   - [FR-13 Record integrity (24-hour edit window)](#fr-13) — ✅ Done
   - [FR-14 Languages](#fr-14) — ✅ Done
7. [UI and navigation](#ui)
8. [Technical architecture (v1.0, on the phone)](#architecture)
9. [Release and versioning](#release)
10. [Non-functional requirements](#nfr)
11. [Roadmap](#roadmap)
12. [Later: optional cloud backup and caregivers](#later-cloud)
13. [Risks and open questions](#risks)

---

<a id="changelog"></a>
## 1. Changelog

### v0.3 (2026-12-20)
- **Local-only v1.0.** No login and no server in v1.0. Everything is stored on the phone. Sign-in, the FastAPI backend, sync and caregiver alerts moved to [Later](#later-cloud). The cloud will be opt-in, and the provider is still undecided.
- **Renamed to INR Saathi** (from HeartSafe INR). "HeartSafe" sounded like a safety claim, and it left out warfarin users without a heart condition.
- **Hindi supported** alongside English, with an in-app language picker (new [FR-14](#fr-14)). Open question 4 is resolved.
- **Redesign:** calm glass teal look, Material top bar and docked bottom bar, profile avatar on every tab, Back always goes to Today ([§7](#ui)). The strict accessibility rules are now guidelines.
- **Any warfarin dose:** editable dose options, plus "Other dose" from 0.25 to 20 mg in 0.25 mg steps ([FR-4](#fr-4)).
- **Dose reminders built** with Taken and Snooze buttons and a 1-hour follow-up ([FR-6](#fr-6)).
- **24-hour edit window:** readings, doses and notes become view-only 24 hours after saving (new [FR-13](#fr-13)).
- **Release pipeline:** GitHub Actions to Play Internal and Closed testing, with release-please versioning (new [§9](#release)).
- **3-week plan replaced** by a Done / Next / Later [roadmap](#roadmap).
- Every requirement now has a status marker. The table of contents is clickable.

### v0.2 (2026-12-18)
- Optional sign-in (guest mode); auth built in-house in FastAPI; Firebase used only for FCM; caregiver alerts moved into v1.0; local database encrypted with SQLCipher; Flutter-first build order; 3-week plan; TTR moved to P0; phone OTP and public listing postponed. *(The cloud and caregiver parts were moved to Later in v0.3.)*

### v0.1 (2026-12-07)
- First draft.

[↑ Back to contents](#contents)

---

<a id="overview"></a>
## 2. Overview

### 2.1 Problem
Warfarin works only in a narrow range. Too little and clots can form; too much and bleeding becomes likely. Patients get INR (International Normalized Ratio) tests every few weeks, and their doctor adjusts the dose based on the result. Day to day, patients have to:

- take the right dose every day, and the dose often changes,
- remember their target range and how their last few readings compared to it,
- tell their doctor what happened between visits: missed doses, symptoms, diet changes, other illness.

Most patients track this on paper, in a notebook or from memory. Missed doses go unnoticed, past readings get lost, and doctor visits lack context.

### 2.2 Product
INR Saathi ("saathi" means companion) is an Android app, in English and Hindi, that lets patients:
1. log INR readings and see them against their **own** target range,
2. confirm each day's warfarin dose and get **reminders**,
3. see their INR **trend** and time in range,
4. keep notes on symptoms and events,
5. **share a report** with their doctor (🔜 Next).

In v1.0 everything works on the phone with no account and no internet. Cloud backup and caregiver alerts are planned as an opt-in [later](#later-cloud).

Tagline: *Track INR. Stay Safe. Stay Strong.*
Play Store title idea: *INR Saathi – Warfarin & INR Tracker*.

[↑ Back to contents](#contents)

---

<a id="goals"></a>
## 3. Goals and non-goals

### 3.1 Goals for v1.0
- **G1** Patients never lose track of a dose: every dose is reminded, then confirmed or shown as missed.
- **G2** Patients always know their latest INR and whether it is in their target range.
- **G3** Patients can hand their doctor a clear report of readings and dose adherence.
- **G4** The app works fully offline, with no account.
- **G5** Health data stays on the phone. Nothing is sent to any server.
- **G6** Records stay reliable: past entries can't be silently changed ([FR-13](#fr-13)).

### 3.2 Non-goals for v1.0
- Login, cloud backup, sync and caregiver alerts (planned [later](#later-cloud))
- Dose-adjustment advice or any clinical decision support
- iOS app
- Clinician or clinic portal
- Languages other than English and Hindi
- Integration with labs or INR home-meter devices
- Medicines other than oral anticoagulants beyond simple tracking
- Production (public) Play Store listing: closed testing only

[↑ Back to contents](#contents)

---

<a id="users"></a>
## 4. Users

### 4.1 Primary persona: patient on warfarin
- Adult in India, often 50+, on long-term warfarin after valve replacement, atrial fibrillation, DVT/PE or similar
- Gets an INR test every 2–6 weeks at a pathology lab; a few use a home INR meter
- Warfarin dose may differ by weekday (e.g. 3 mg Mon/Wed/Fri, 2.5 mg other days)
- Uses a mid-range Android phone (often Xiaomi, Samsung, Vivo or Oppo); mobile data can be patchy
- May prefer Hindi; may have poor eyesight and limited comfort with apps

### 4.2 Secondary persona: helper or caregiver
- Adult child or spouse who sets up the app and checks on doses
- In v1.0 they use the **patient's phone**. A linked caregiver account with alerts is planned [later](#fr-12).

### 4.3 Tertiary: the doctor
- Does not use the app; receives the PDF report (🔜) through WhatsApp, email or print

[↑ Back to contents](#contents)

---

<a id="current-state"></a>
## 5. Current state

### 5.1 What exists (build 0.2.0, plus reminders and the edit lock on main)
- **Flutter app, local only.** A drift (SQLite) database on the phone, accessed only through repository classes. No server, no login. Appwrite has been removed.
- **Flow:** Splash → Welcome → profile (name, phone, INR target range, doctor, medicine, daily dose time) → tab shell.
- **Tabs:** Today · INR · Meds · History. Profile opens from the avatar in the top bar ([§7](#ui)).
- **Languages:** English and Hindi.
- **Release:** automatic builds to Play Internal and Closed testing ([§9](#release)).

All the gaps listed for the old prototype in v0.2 (GAP-1 to GAP-9: wrong range keys, global medication list, IDs in history, in-memory "taken" state, no back-dating or editing, note body not saved, no reminders, no chart, two competing UIs) are **closed**.

### 5.2 Still missing for v1.0
| Gap | Requirement |
|---|---|
| No doctor report (PDF) | [FR-10](#fr-10) |
| One dose time a day; no per-weekday dose schedule | [FR-4](#fr-4) |
| No "Skipped" dose status with a reason | [FR-5](#fr-5) |
| No INR source (lab / home meter) | [FR-2](#fr-2) |
| No note tags or note date | [FR-8](#fr-8) |
| No date-range filter in History | [FR-9](#fr-9) |
| No INR test reminder | [FR-6](#fr-6) |
| Local database not encrypted; Android auto-backup not configured | [§8.4](#local-security) |
| Notification icon is the launcher icon (should be a white outline icon) | [FR-6](#fr-6) |

[↑ Back to contents](#contents)

---

<a id="requirements"></a>
## 6. Functional requirements

Priority: **P0** = required for v1.0; **P1** = ship if ready, otherwise next release.

<a id="fr-1"></a>
### FR-1 Onboarding and local profile — P0
**Status:** ✅ Done

- First launch shows a welcome screen, then a profile form: name, phone (optional), INR target range, doctor's name, medicine name and daily dose time. Everything is saved on the phone; nothing is sent anywhere.
- An incomplete profile always routes back to the profile form, including after a restart.
- The medicine from the profile is added to the medicine list automatically ([FR-4](#fr-4)).
- When the main screen first opens, the app asks once for notification permission ([FR-6](#fr-6)).
- **Backup nudge:** after 14 days of use, Today shows a "Your data is only on this phone" card. "Got it" hides it for 30 days. (When cloud backup exists, the card will offer it.)
- A first-use guide card on Today points to adding the first reading and the first dose.

**Acceptance criteria**
- A new user can go from install to Today in under 3 minutes with no network connection.
- Phone numbers, when entered, are validated as Indian mobile numbers.

<a id="fr-2"></a>
### FR-2 INR readings — P0
**Status:** 🟡 Partly done (source field 🔜)

- Add a reading with **value**, **date and time tested** (defaults to now, can be in the past, never in the future) and an optional note. ✅
- **Source** (lab / home meter). 🔜
- Validation: 0.5 to 10.0, one decimal place. Values below 1.5 or above 4.5 ask "Are you sure?" before saving. ✅
- While typing, the sheet shows the live status pill and a gauge against the target range. ✅
- Edit and delete (with confirmation) are allowed for **24 hours after saving**, then the reading is view-only ([FR-13](#fr-13)). ✅
- **Add INR** is the button at the bottom right of the INR tab. Today also has a quick action. ✅

**Acceptance criteria**
- A reading entered with a past date appears in the correct position in history and the chart.
- A deleted reading disappears from Today, history, the chart and future reports.

<a id="fr-3"></a>
### FR-3 INR status — P0
**Status:** ✅ Done

- Today shows the **latest reading by test date** in a ring. The number is coloured by status against the user's own range: below = amber `#D97706`, within = green `#16A34A`, above = red `#DC2626`. Status is also shown as text and an icon.
- Outside the range: "Outside your target range — contact your doctor." No dose advice.
- If the last test was more than 28 days ago: "Your last INR test was N days ago. It may be time for a new test."
- With no readings, the card shows "No readings yet" and an Add INR action.

**Acceptance criteria**
- Changing the target range in the profile changes the status at once.

<a id="fr-4"></a>
### FR-4 Medications and dose options — P0
**Status:** 🟡 Partly done (weekday schedule and archive 🔜)

- The medicine named in the profile is created automatically. The Meds tab shows it with its dose history, a monthly calendar and adherence. ✅
- **Dose options:** each medicine has a list of usual doses (default 3, 3.5, 4 and 5 mg) shown as chips. The user can add or remove options (at least one must stay) from **Meds → Dose options → Edit**. ✅
- **Other dose:** any dose from **0.25 to 20 mg in 0.25 mg steps**, entered by hand (comma or dot accepted). The user can tick "Add to my dose options" to keep it. ✅
- **Per-weekday schedule** (e.g. 3 mg Mon/Wed/Fri, 2.5 mg other days) with the dose shown on Today. 🔜
- More than one dose time a day; archive a medicine. 🔜

**Acceptance criteria**
- Dose options stay sorted and free of duplicates.
- A user can set "3 mg Mon/Wed/Fri, 2.5 mg other days at 8:00 PM", and Today shows the right dose each day. (🔜)

<a id="fr-5"></a>
### FR-5 Daily dose check-off — P0
**Status:** 🟡 Partly done (Skip 🔜)

- Today lists today's dose with its time. **Taken** uses the usual dose (the last one taken, or the only option). "Different dose?" lets the user pick another option or an Other dose. ✅
- After Taken, a message with **Undo** stays for 6 seconds. ✅
- States: **Due** → **Overdue** (after the dose time) → **Missed** (4 hours after the dose time, if not marked). ✅
- Today shows a **week strip**. The Meds tab shows a **monthly calendar** with this month's adherence %, taken and missed counts, and the current streak. ✅
- A taken dose can be corrected (dose and time) for 24 hours after it was marked ([FR-13](#fr-13)). ✅
- Status comes from saved records, never from memory. ✅
- **Skipped**, with an optional reason. 🔜

**Acceptance criteria**
- After marking a dose Taken and restarting the app, it is still Taken.
- Marking a dose works with no internet.

<a id="fr-6"></a>
### FR-6 Dose reminders — P0
**Status:** ✅ Done (INR test reminder and notification icon 🔜). Needs on-device testing across phone brands.

- A local notification at the daily dose time: "Time for your Warfarin — Take 5 mg and tap Taken."
- Notification buttons:
  - **Taken: 5 mg** records the usual dose without opening the app, even when the app is closed. If there is no usual dose yet, the button is hidden and tapping the notification opens the app.
  - **Snooze 15 min** shows the reminder again 15 minutes later.
- **Follow-up** one hour after the dose time if the dose isn't marked: "Did you take your Warfarin? It was due at 8:00 PM."
- No reminder or follow-up on a day the dose is already taken. Marking the dose clears today's reminders.
- Reminders are rescheduled automatically when doses, the dose time, the language or the reminder settings change. 30 days are scheduled ahead and refreshed each time the app opens. They survive a phone restart and app update.
- Exact timing when "Alarms & reminders" is allowed; otherwise Android may deliver them a few minutes late.
- **Permissions:** notification permission is asked once (Android 13+). If notifications or exact alarms are blocked, Today shows a card with an **Allow** button.
- **Settings (Profile → Reminders):** daily reminder on/off, follow-up on/off, and a tip to set battery usage to "Unrestricted".
- Text in the app's language (English or Hindi).
- **INR test reminder** on a date the user sets for the next test. P1, 🔜. Needs a next-test-date field.
- **Notification icon:** a white outline icon instead of the launcher icon. 🔜

**Acceptance criteria**
- Reminders fire within 1 minute of the scheduled time on a phone that is idle, offline or restarted.
- Changing the dose time updates the reminders at once.
- Tapping **Taken** on a notification while the app is fully closed records the dose, and it shows as Taken when the app is next opened.

<a id="fr-7"></a>
### FR-7 INR trend chart and TTR — P0
**Status:** ✅ Done

- Line chart of readings over time on the INR tab, with the target range shaded and points coloured by status.
- Time range selector: 1M / 3M / 6M / 1Y / All.
- Tap a point to see its value and date.
- **Time in therapeutic range (TTR)** for the selected period using the Rosendaal method, labelled as an estimate. Shown only with at least 2 readings.
- A list of readings below the chart; tapping one opens it ([FR-13](#fr-13) applies).

**Acceptance criteria**
- The chart works with 1 reading, 100+ readings and readings on the same day.
- TTR matches a hand-calculated Rosendaal result for a fixed test data set.

<a id="fr-8"></a>
### FR-8 Health notes — P0
**Status:** 🟡 Partly done (tags and note date 🔜)

- Add a note with a title and optional details. ✅
- Edit and delete for 24 hours after saving, then view-only ([FR-13](#fr-13)). ✅
- Optional tag (symptom, bleeding, diet change, other medicine, illness, other) and a note date other than today. 🔜

<a id="fr-9"></a>
### FR-9 History — P0
**Status:** 🟡 Partly done (date filter 🔜)

- One timeline of INR readings, doses and notes, newest first, grouped by day. ✅
- Filter chips: All / INR / Doses / Notes. ✅
- Shows medicine **names**, never IDs. ✅
- Tapping an item opens it: editable for 24 hours, then view-only ([FR-13](#fr-13)). ✅
- Missed days shown in the timeline; filter by date range. 🔜

<a id="fr-10"></a>
### FR-10 Doctor report (PDF) — P0 (CSV is P1)
**Status:** ⬜ Not started · 🔜 Next

- Generate a **PDF** for a chosen period (default: last 3 months) with:
  - patient name, doctor, target range, medicine and usual dose,
  - INR table and trend chart, with TTR,
  - dose adherence (taken / missed, %), and a list of missed doses,
  - notes in the period,
  - the generation date and a "patient-recorded data" disclaimer.
- In the language the app is set to.
- Share through the Android share sheet (WhatsApp, email, print). Opened from History.
- **P1:** CSV export of all data.

**Acceptance criteria**
- The PDF is readable when printed in black and white on A4.
- The report can be generated offline.

<a id="fr-11"></a>
### FR-11 Profile and settings — P0
**Status:** ✅ Done

- Opened from the avatar in the top bar on every tab.
- View and edit: name, phone, INR target range, medicine, daily dose time, doctor.
- **Reminders:** daily reminder and 1-hour follow-up switches ([FR-6](#fr-6)).
- **Language:** System / English / हिन्दी ([FR-14](#fr-14)).
- **Your data:** "Your data is only on this phone" notice and **Delete all data** (with confirmation), which returns to the welcome screen.
- **About & licences.** Adding the app version and icon there is 🔜.
- Account actions (log out, delete account) come with cloud backup [later](#later-cloud).

<a id="fr-12"></a>
### FR-12 Caregiver alerts
**Status:** 🕓 Later. Needs sign-in and a server. The full design is in [Later: optional cloud backup and caregivers](#later-caregivers).

<a id="fr-13"></a>
### FR-13 Record integrity (24-hour edit window) — P0
**Status:** ✅ Done

- INR readings, dose records and health notes can be edited or deleted for **24 hours after they are saved**. The clock starts when the entry is saved (`createdAt`), not at the test or dose time, so a late entry for yesterday can still be fixed right after adding it. Editing does not restart the clock.
- While editable, the sheet shows "You can change this until 21 Dec 2026, 10:30 AM".
- After 24 hours, tapping the entry opens a **view-only** sheet: the details, a lock notice ("Entries can be changed for 24 hours after saving. This one is locked to keep your history reliable.") and a Close button. There is no Save and no Delete.
- Enforced in the data layer as well as the screens: changing a locked entry fails (`EntryLockedException`). If a sheet was left open past the window, saving shows "This entry is now locked".
- The Undo right after marking a dose is unaffected.

**Acceptance criteria**
- An entry saved 23 h 59 m ago can be edited; one saved 24 h ago cannot.
- No code path can change or delete a locked INR reading, dose record or note (tested in the repository tests).

<a id="fr-14"></a>
### FR-14 Languages — P0
**Status:** ✅ Done

- English and Hindi for all screens, messages, notifications and dose reminders.
- The language follows the phone by default and can be set in Profile. The choice is saved on the phone.
- Dates and month names follow the chosen language.
- Hindi text uses plain, everyday words. The clinical wording is reviewed with the rest of the outside-range text (open question 7).

[↑ Back to contents](#contents)

---

<a id="ui"></a>
## 7. UI and navigation

### 7.1 App shell
- **Four tabs** in a docked Material bottom bar with labels always shown:
  1. **Today:** greeting and date in the top bar, the dose card, the INR ring, the week strip, quick actions (Add INR, Add note), the reminder-blocked card and the backup nudge, and a short disclaimer.
  2. **INR:** chart, time range, TTR and the readings list. **Add INR** sits at the bottom right.
  3. **Meds:** medicine, dose options, monthly calendar and adherence.
  4. **History:** combined timeline with filters (and later, Create doctor report).
- **Top bar:** standard Material app bar with the tab's title and the **profile avatar on every tab**.
- **Back** on any tab other than Today goes to Today; on Today it leaves the app.
- Entry, edit and view sheets open as bottom sheets.

### 7.2 Design system: calm glass, teal
- Background `#EDF6F6` with faint `#7FD4D1` / `#A9D9EE` glows. Cards are white at 70% with a white border and radius 26. Accent gradient `#0F8B8D` → `#0A6466`. Font: Plus Jakarta Sans.
- Status colours: in range `#16A34A`, high `#DC2626`, low `#D97706`.
- App chrome (top bar, bottom bar, dialogs) uses Material defaults with the glass tint. Custom glass styling is for cards.
- Light and dark themes follow the phone.
- Mockups: the "Final · Calm teal" page on the [design canvas](https://claude.ai/artifact/VWDfi19x82odJ3B6eftkhD).

### 7.3 Accessibility guidelines
These are guidelines, not hard requirements; visual quality comes first.
- Status is shown with text or an icon next to its colour.
- Large text is supported. The bottom bar caps text scaling at 1.3× so labels don't clip.
- Comfortable touch targets for older users.

[↑ Back to contents](#contents)

---

<a id="architecture"></a>
## 8. Technical architecture (v1.0, on the phone)

### 8.1 Overview
```
Flutter app (Android)
 ├─ UI (tabs, sheets) ──► repositories ──► drift (SQLite) database on the phone
 │                                            ▲
 ├─ reminder service ──► Android alarms ──► notification
 │                                            │ Taken / Snooze
 │                                 background isolate ─┘  (same database, shared across isolates)
 └─ l10n (English, Hindi)
```
There is no server in v1.0. The [Later](#later-cloud) part describes the optional backend.

### 8.2 Stack
- **Flutter 3.47**, Dart 3.9, Material 3.
- **drift** with `drift_flutter`. The database is shared across isolates so a dose marked from a notification shows up at once in the open app.
- **flutter_local_notifications** for reminders. Android core library desugaring is on, and the compile SDK is 37.
- **Localization:** ARB files (`lib/l10n/app_en.arb`, `app_hi.arb`) with `flutter gen-l10n`.

### 8.3 Data model (on the phone)
Synced-ready tables have `id` (UUID), `created_at`, `updated_at` and `deleted_at` (soft delete), so they can be uploaded later without changes.

| Table | Key fields | Notes |
|---|---|---|
| `user_profiles` | name, phone, doctor_name, medicine_name, medicine_time ("HH:mm"), inr_min, inr_max | one row |
| `inr_logs` | value, measured_at, notes | source 🔜 |
| `medications` | name, description, dosages ("3,3.5,4,5") | weekday schedule 🔜 |
| `medication_logs` | medication_id, dosage, intake_date, taken | skipped + reason 🔜 |
| `health_notes` | title, content | tag and note date 🔜 |
| `reminders` | type, medication_id, reminder_time, repeat_pattern, is_active | reserved, not used yet |
| `app_settings` | key, value | device-only preferences (language, reminders on/off, follow-up, dismissed cards); never synced |

**Rules:**
- All data access goes through repository classes (`ProfileRepository`, `InrRepository`, `MedicationRepository`, `NoteRepository`, `SettingsRepository`). Screens never talk to the database directly.
- The 24-hour edit lock is checked in the repositories ([FR-13](#fr-13)).
- **Delete all data** wipes every table.

<a id="local-security"></a>
### 8.4 Local data security
- **Planned (🔜):** encrypt the database with SQLCipher, with a random key in the Android Keystore through flutter_secure_storage. The notification action isolate must then read the key the same way.
- **Planned (🔜):** decide Android auto-backup. Either keep it on, which gives some protection against losing the phone while there's no cloud backup, or exclude the database once it's encrypted, because a copy without its key can't be read.

[↑ Back to contents](#contents)

---

<a id="release"></a>
## 9. Release and versioning

- **Play tracks available:** Internal testing and Closed testing (`alpha`). There is no Production access yet.
- **Pipeline (GitHub Actions):**
  - **Pull request:** format check, analyze, tests and a release build. Nothing is uploaded.
  - **Push to main:** tests, a signed build, then upload to **Internal testing**.
  - **release-please** keeps a release PR open. Merging it tags `vX.Y.Z`, writes the changelog and uploads to **Closed testing**.
  - **Manual:** Actions → Release → Run workflow, choosing alpha or internal.
- **Versions** stay `0.y.z` until there's a Production listing. A `feat:` commit bumps the minor number and a `fix:` commit bumps the patch number. Commit messages follow Conventional Commits.
- **versionCode** = `VERSION_CODE_OFFSET` (100) + the workflow run number, so every upload is unique.
- Signing uses the upload key from repository secrets. Step-by-step: [`docs/RELEASING.md`](RELEASING.md).

[↑ Back to contents](#contents)

---

<a id="nfr"></a>
## 10. Non-functional requirements

| Area | Requirement |
|---|---|
| **Privacy (DPDP Act 2023)** | All data stays on the phone; nothing is sent to any server; no analytics on health data; the user can delete everything from Profile |
| **Security** | Local database encryption planned ([§8.4](#local-security)); no secrets in the app; release signing keys kept out of the repository |
| **Reliability** | No data loss on restart; reminders work offline and after a reboot; marking doses works with the app closed |
| **Performance** | Today shows in under 2 s on a mid-range Android phone |
| **Compatibility** | Android 8.0 (API 26) and above; tested on Xiaomi, Samsung, Vivo and Oppo before the beta grows |
| **Accessibility** | See [§7.3](#ui) |
| **Medical safety** | Disclaimer on Today and on reports; no dose advice anywhere; out-of-range wording reviewed by a clinician before the beta grows beyond the first patient |

[↑ Back to contents](#contents)

---

<a id="roadmap"></a>
## 11. Roadmap

### 11.1 Done ✅
- Local-only app on drift with repositories; Appwrite removed
- Onboarding and local profile; delete all data; backup nudge
- INR readings with back-dating, validation and live status
- INR status ring with range colours; test-due notice
- Daily dose check-off with Undo; due / overdue / missed; week strip, monthly calendar, adherence and streak
- Editable dose options and Other dose (0.25–20 mg)
- Dose reminders with Taken and Snooze, follow-up, permission cards and settings
- INR chart with time ranges and TTR
- Health notes; History with type filters
- 24-hour edit window
- English and Hindi
- Calm glass teal redesign; Material shell
- CI/CD to Play Internal and Closed testing with release-please

### 11.2 Next 🔜
| Item | Requirement |
|---|---|
| Doctor report (PDF) and share | [FR-10](#fr-10) |
| Per-weekday dose schedule | [FR-4](#fr-4) |
| Skipped dose with reason | [FR-5](#fr-5) |
| INR source (lab / home meter) | [FR-2](#fr-2) |
| Note tags and note date | [FR-8](#fr-8) |
| INR test reminder (next-test date) | [FR-6](#fr-6) |
| White outline notification icon | [FR-6](#fr-6) |
| App version and icon on About | [FR-11](#fr-11) |
| Database encryption and the auto-backup decision | [§8.4](#local-security) |
| On-device reminder tests on common brands | [§10](#nfr) |
| History date-range filter | [FR-9](#fr-9) |

### 11.3 Later 🕓
- Optional cloud backup with sign-in, sync across phones, and caregiver alerts: see [§12](#later-cloud)
- CSV export
- Production Play Store listing (after a regulatory opinion)

### 11.4 Closed beta
- Starts with **one real patient** (the developer's father) on the Closed testing track.
- Grows to a small group (around 5–10 patients) only after 2 weeks with no P0 bugs.
- Main measure: does the patient use the app every day for 2 weeks without help, and are the reminders helpful rather than noisy?

### 11.5 Success metrics (first 3 months after a public launch)
| Metric | Target |
|---|---|
| Users who confirm at least 80% of doses in a week | ≥ 60% of weekly active users |
| Reminder → dose marked Taken within 1 hour | ≥ 70% |
| INR readings logged per active user per month | ≥ 1 |
| Users who create at least one doctor report | ≥ 30% of users active for 30+ days |
| 30-day retention | ≥ 40% |
| Crash-free sessions | ≥ 99.5% |

[↑ Back to contents](#contents)

---

<a id="later-cloud"></a>
## 12. Later: optional cloud backup and caregivers

> **Not part of v1.0.** This design was written for v0.2 and is kept for when the cloud is built. The app will **ask** users whether they want their data saved online; only then is sign-in needed. The provider and backend (FastAPI + PostgreSQL in Mumbai, or a managed service) are **still undecided**. The local data model is already sync-ready (UUIDs, `updated_at`, soft deletes), so screens won't change.

### 12.1 Sign-in and upgrade
- Sign up and sign in with **email + password** (provider undecided). Password rules: at least 8 characters, checked against a common-password list. Errors are generic ("Email or password is incorrect").
- **P1:** password reset by an emailed one-time link that expires after 30 minutes.
- Offered from: Profile, the Caregiver screen and the backup nudge.
- **Upgrade:** when a local user signs up, all existing records are attached to the new account and uploaded. Nothing is re-entered.
- **Merge:** signing in to an account that already has data asks **Merge this phone's data into my account** or **Use only my account's data** (local data is then deleted after a second confirmation). Never merged silently.
- **Account actions:** log out (wipes local data after warning about unsynced changes), log out of all devices, delete account (server data deleted within 30 days; DPDP Act).

<a id="later-caregivers"></a>
### 12.2 Caregiver alerts (FR-12)
**Linking**
- The patient creates an invite from the **Caregiver** screen: a link and a 6-character code, valid for 48 hours, shared through the share sheet.
- The caregiver installs the app, signs in with their own account and accepts. The patient sees the caregiver's name and email and can remove them at any time.
- Up to 3 caregivers per patient; a caregiver can follow more than one patient.

**What caregivers see**
- A read-only view of each linked patient: latest INR and status, today's doses, history and the trend chart. They cannot add, edit or delete anything. Data is as fresh as the patient's last sync.

**Alerts**
- A server job runs every 5 minutes and sends an FCM push to linked caregivers for:
  - **Dose not marked** within the patient's grace period (default 30 minutes): "Papa hasn't marked his 8:00 PM warfarin dose yet."
  - **Out-of-range INR:** "New INR 4.2 for Papa is above the target range (2.5–3.5)."
- Facts only, never dose suggestions. Each alert is sent once per dose or reading. Caregivers can mute each type per patient.
- **Known limit:** if the patient's phone is offline, the server can't know whether a dose was taken. It only alerts for doses after the last successful sync, and shows "Last synced 3 hours ago".

**Acceptance criteria**
- A missed-dose alert arrives within 10 minutes after the grace period ends, when the patient's phone was online.
- No duplicate alerts; caregivers can never change patient data (tested); removing a caregiver stops alerts and access at once.

### 12.3 Backend (if built in-house)
- **API:** FastAPI (Python), REST under `/v1`, Pydantic validation; PostgreSQL with SQLAlchemy/SQLModel and Alembic; code in `backend/` in this repository.
- **Scheduled job** every 5 minutes for caregiver alerts. **Push** through Firebase Cloud Messaging only.
- **Hosting:** Mumbai region, separate staging and production. The OpenAPI spec generates the Dart client.
- **Auth:** Argon2id password hashing; 15-minute JWT access tokens; 30-day opaque refresh tokens stored hashed, rotated on every use, with reuse revoking the token family; tokens on the phone in flutter_secure_storage; rate limiting; every query scoped to the user; caregiver reads check an active link and are read-only.
- **Operations:** HTTPS only; daily backups with 30-day retention; Sentry with health data stripped; logs never contain INR values, notes, doses, passwords or tokens; alert if the caregiver job stops.

### 12.4 Sync
- Every write goes to the local database. When signed in, it is also queued in an **outbox** and sent when online.
- Client-generated UUIDs mean no clashes. Last write wins by `updated_at`. Soft deletes sync.
- The app pulls changes since its last sync (`GET /v1/sync?since=`).

### 12.5 Server tables
| Table | Key fields |
|---|---|
| `users` | email, password_hash, profile fields, test_interval_days, timezone, last_synced_at |
| `outbox` (phone only) | entity, entity_id, operation, payload, created_at, attempts |
| `refresh_tokens` | user_id, token_hash, family_id, expires_at, revoked_at, device_label |
| `device_tokens` | user_id, fcm_token, platform, last_seen_at |
| `caregiver_links` | patient_user_id, caregiver_user_id, invite_code_hash, invite_expires_at, status, mute_missed_dose, mute_out_of_range |
| `alerts_sent` | link_id, alert_type, source_id, sent_at; unique on (link_id, alert_type, source_id) |

The other tables mirror the phone's tables ([§8.3](#architecture)) with a `user_id`.

[↑ Back to contents](#contents)

---

<a id="risks"></a>
## 13. Risks and open questions

### 13.1 Risks
| Risk | Mitigation |
|---|---|
| App could count as a medical device under Indian rules (CDSCO) | Tracking only, no dose advice; closed testing only; regulatory opinion before any public listing |
| Reminders unreliable on some Android brands (aggressive battery saving) | Exact alarms when allowed; battery tip in Profile; Today card when blocked; test on Xiaomi, Samsung, Vivo and Oppo |
| Data lost if the phone is lost or reset (no cloud yet) | Backup nudge; decide Android auto-backup ([§8.4](#local-security)); optional cloud backup later |
| Unencrypted health data if someone gets the phone | SQLCipher planned ([§8.4](#local-security)); the phone's own lock screen |
| A wrong entry can't be fixed after 24 hours | The window starts when the entry is saved; the patient can add a note explaining a mistake; revisit if testers find it too strict |
| Users misread out-of-range status as a reason to change the dose themselves | Clinician-reviewed wording; always direct users to their doctor |
| Hindi wording unclear or too formal | Review with the first patient and family; keep plain everyday words |

### 13.2 Open questions
1. ~~Hosting provider and monthly budget?~~ **Deferred** with the cloud ([§12](#later-cloud)).
2. ~~Firebase Auth or Supabase Auth?~~ **Deferred:** the v0.2 answer (in-house FastAPI auth) stands until the cloud is planned.
3. ~~Backend in this repository or a separate one?~~ **Resolved:** `backend/` in this repository, if built.
4. ~~Is Hindi needed for v1.0?~~ **Resolved:** yes, built ([FR-14](#fr-14)).
5. ~~Caregivers with their own accounts?~~ **Resolved:** yes, but [later](#later-caregivers), with the cloud.
6. Should acenocoumarol and the newer anticoagulants (apixaban, rivaroxaban, dabigatran), which don't need INR monitoring, be supported?
7. Who reviews the clinical wording (English and Hindi) before the beta grows beyond the first patient?
8. When should optional cloud backup be built, and with which provider?
9. Does the first patient need a per-weekday dose schedule before the beta starts?
10. Is 24 hours the right edit window, or should doses use a shorter or longer one?
11. When will Production access on Play be needed, and what is required before it (regulatory opinion, privacy policy, store listing)?
12. Should Android auto-backup stay on while there is no cloud backup?

[↑ Back to contents](#contents)
