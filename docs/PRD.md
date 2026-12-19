# INR Saathi — Product Requirements Document (v1.0 MVP)

| | |
|---|---|
| **Status** | Draft for review |
| **Version** | 0.2 |
| **Last updated** | 2026-12-18 |
| **Release target** | v1.0, Android, India (closed beta) |
| **Owner** | Product owner (TBD) |

> INR Saathi is a tracking tool. It does not give medical advice or recommend dose changes. Every screen that shows INR status points users to their doctor for decisions. Caregiver alerts tell the caregiver what happened; they never suggest what to do with the dose.

---

## Changelog

### v0.2 (2026-12-18)
- **Optional sign-in (guest mode).** The app works fully on the phone with no account and no backend. Signing in is only needed for cloud backup/sync and caregiver alerts. Added guest-to-account upgrade, merge prompt, wipe on logout and a backup nudge (FR-1, FR-11, §7.4).
- **Auth built in-house in FastAPI.** Email + password with Argon2 hashing, 15-minute JWT access tokens and 30-day revocable refresh tokens. Phone OTP and Firebase Auth removed (FR-1, §7.3).
- **Firebase is used only for FCM push notifications.** New `device_tokens` table (§7.5).
- **Caregiver alerts moved into v1.0** (new FR-12). Caregivers have their own linked, view-only account. New `caregiver_links` and `alerts_sent` tables and a 5-minute scheduled job.
- **Local data encrypted.** drift database uses SQLCipher; key kept in Android Keystore via flutter_secure_storage; Android auto-backup disabled for the database (§7.4, §8).
- **Build order:** Flutter first with a backend-ready data model, FastAPI in week 3. Appwrite stays until the drift layer works (new §7.7).
- **Milestones** replaced with a 3-week plan (§10).
- **TTR** moved from P1 to P0, since it is in the week 2 plan (FR-7).
- **Postponed to after v1.0:** phone OTP, Play Store public listing, regulatory opinion. Closed beta kept, starting with one real patient (§10.2).
- **Open questions** 2, 3 and 5 resolved (§11.2).

### v0.1 (2026-12-07)
- First draft.

---

## 1. Overview

### 1.1 Problem
Warfarin works only in a narrow range. Too little and clots can form; too much and bleeding becomes likely. Patients get INR (International Normalized Ratio) tests every few weeks, and their doctor adjusts the dose based on the result. Day to day, patients have to:

- take the right dose every day, and the dose often changes from one day to the next,
- remember their target range and how their last few readings compared to it,
- tell their doctor what happened between visits: missed doses, symptoms, diet changes, other illness.

Most patients track this on paper, in a notebook or from memory. Missed doses go unnoticed, past readings get lost, and doctor visits lack context. Family members who help often don't find out about a missed dose until much later.

### 1.2 Product
INR Saathi is an Android app that lets patients:
1. log INR readings and see them against their **own** target range,
2. confirm each day's warfarin dose and get **reminders**,
3. see their INR **trend** over time,
4. keep notes on symptoms and events,
5. **share a report** with their doctor,
6. optionally sign in to **back up** their data and let a **caregiver** get alerts about missed doses and out-of-range readings.

Everything in items 1–5 works on the phone without an account.

Tagline: *Track INR. Stay Safe. Stay Strong.*

---

## 2. Goals and non-goals

### 2.1 Goals for v1.0
- **G1** Patients never lose track of a dose: every scheduled dose is reminded, confirmed or marked missed.
- **G2** Patients always know their latest INR and whether it is in their target range.
- **G3** Patients can hand their doctor a clear report of readings and dose adherence.
- **G4** The app works on unreliable mobile connections, and fully without an account, without losing data.
- **G5** Health data is encrypted on the phone, stored securely in India when backed up, and can be deleted on request.
- **G6** A linked caregiver finds out within minutes when a dose is missed or an INR reading is out of range.

### 2.2 Non-goals for v1.0
- Dose-adjustment advice or any clinical decision support
- iOS app
- Clinician or clinic portal
- Caregivers editing the patient's data (caregivers are view-only in v1.0)
- Phone number + OTP sign-in (postponed: SMS cost)
- Public Play Store listing (closed beta only)
- Languages other than English (see open questions)
- Integration with labs or INR home-meter devices
- Medicines other than oral anticoagulants beyond simple tracking

---

## 3. Users

### 3.1 Primary persona: patient on warfarin
- Adult in India, often 50+, on long-term warfarin after valve replacement, atrial fibrillation, DVT/PE or similar
- Gets an INR test every 2–6 weeks at a pathology lab; a few use a home INR meter
- Warfarin dose may differ by weekday (e.g. 3 mg Mon/Wed/Fri, 2.5 mg other days)
- Uses a mid-range Android phone; mobile data can be patchy
- May have poor eyesight and limited comfort with apps
- May never create an account; the app must be fully useful in guest mode

### 3.2 Secondary persona: helper or caregiver
- Adult child or spouse who sets up the app and checks on doses
- In v1.0 they can either use the patient's phone, or install the app on their own phone, sign in with their own account and link to the patient by invite (FR-12)
- A linked caregiver can view the patient's readings, doses and notes and receives push alerts, but cannot edit anything

### 3.3 Tertiary: the doctor
- Does not use the app; receives the PDF report through WhatsApp, email or print

---

## 4. Current state (prototype v0.1.0)

### 4.1 What exists
Flutter app, about 3.9k lines of Dart. The flow is:

Splash → Welcome → email/password sign-in or sign-up (bottom sheet) → **forced profile completion** (name, phone, INR target range, doctor, medicine, medicine time) → **Home** → Profile.

Home shows:
- **INR status card**: latest reading, color-coded below / within / above range (`lib/widgets/inr_status.dart`)
- **Add INR** and **Add Note** buttons (`lib/widgets/action_bar.dart`)
- **Medication checklist**: pick today's dose, then confirm (`lib/widgets/med_checklist.dart`)
- **History**: combined timeline of readings, doses and notes (`lib/widgets/history.dart`)

The prototype talks directly to a hosted backend-as-a-service (Appwrite) from `lib/services/appwrite_service.dart`. **v1.0 replaces it** with a local encrypted drift database (week 1) and the FastAPI backend in section 7 (week 3). Appwrite stays in place until the drift layer works, so the app is never broken in between. Prototype data is test data and will not be migrated.

`lib/screens/new.dart` holds a separate, unused test UI with bottom tabs (INR / Notes / Medicines) that keeps data in memory only.

### 4.2 Gaps v1.0 must close
| # | Gap | Fixed by | Week |
|---|---|---|---|
| GAP-1 | Home reads `inr_min`/`inr_max`, but the profile saves `inrMin`/`inrMax`, so status always uses the 2.5–3.5 default | FR-3 | 1 |
| GAP-2 | Medications are one global list shared by all users; no screen to add one | FR-4 | 1 |
| GAP-3 | History shows the medication ID instead of its name | FR-9 | 1 |
| GAP-4 | "Taken for today" lives only in memory and resets on restart | FR-5 | 1 |
| GAP-5 | INR readings can't be back-dated; no edit or delete on any log | FR-2, FR-8 | 1 |
| GAP-6 | Health note body is never saved | FR-8 | 1 |
| GAP-7 | No reminders, although the profile collects a medicine time | FR-6 | 2 |
| GAP-8 | No trend chart, export or offline support | FR-7, FR-10, §7.4 | 1 (offline), 2 (chart, export) |
| GAP-9 | Two competing UIs (`home.dart` vs `new.dart`) | §6 | 1 |

---

## 5. Functional requirements

Priority: **P0** = required for v1.0; **P1** = ship if ready, otherwise next release.
**Requires sign-in** marks features that are not available in guest mode.

### FR-1 Onboarding, guest mode and sign-in — P0
**Guest mode (default)**
- On first launch the user can **Start without an account**. All features in FR-2 to FR-10 work fully on the phone. Nothing is sent to any server.
- Before reaching the dashboard, the user completes a profile, stored locally: name, phone (optional), INR target range, primary doctor's name (optional phone), at least one medication (FR-4).
- Onboarding shows the medical disclaimer and asks for notification permission, explaining why (FR-6).

**Sign-in (optional; needed only for cloud backup/sync and caregiver alerts)**
- Sign up and sign in with **email + password**, handled by the INR Saathi FastAPI backend (§7.3). Password rules: at least 8 characters; checked against a common-password list.
- Login and sign-up errors are generic ("Email or password is incorrect"), so they don't reveal whether an account exists.
- **P1:** Password reset by emailed one-time link that expires after 30 minutes.
- Sign-in is offered from: the profile screen, the caregiver screen (FR-12), and the backup nudge.

**Guest to account upgrade**
- When a guest signs up, all existing local records are attached to the new account and uploaded through the outbox (§7.4). Nothing has to be re-entered.
- When a guest signs **in** to an account that already has data on the server, the app asks: **Merge this phone's data into my account** or **Use only my account's data** (the local guest data is then deleted after a second confirmation). The app never merges silently.

**Backup nudge**
- A guest sees a gentle, dismissible "Back up your data" card after 7 days of use and before generating their first doctor report. It explains that guest data is lost if the phone is lost or reset. Dismissing it hides it for 30 days.

**Acceptance criteria**
- A new guest can go from install to the dashboard in under 3 minutes with no network connection.
- An incomplete profile always routes back to onboarding, including after an app restart.
- Phone numbers, when entered, are validated as Indian mobile numbers (10 digits after +91) unless the user picks another country code.
- After a guest signs up, every record created in guest mode appears on the server and on a second phone signed into the same account.
- Signing into an account with existing data while guest data exists always shows the merge prompt.

### FR-2 INR readings — P0
- Add a reading with: **value**, **date and time measured** (defaults to now, can be in the past, never in the future), **source** (lab / home meter), optional notes.
- Edit and delete a reading. Delete asks for confirmation.
- Validation: value from **0.5 to 10.0**, one decimal place. Values above 4.5 or below 1.5 ask "Are you sure?" before saving.

**Acceptance criteria**
- A reading entered with a past date appears in the correct position in history and the chart.
- A deleted reading disappears from the dashboard, history, chart and future reports.

### FR-3 INR status — P0
- The dashboard shows the **latest reading by measured date**, the date, and status against the **user's own** target range: Below / Within / Above.
- Colors: below = amber, within = green, above = red. Status is also shown as text and an icon, never by color alone.
- Readings outside the range show: "Outside your target range — contact your doctor." No dose advice.
- If the last reading is older than the user's test interval (default 28 days), show "INR test due".

**Acceptance criteria**
- Changing the target range in the profile immediately changes the status shown (fixes GAP-1).
- With no readings, the card shows "No readings yet" and an "Add INR" action.

### FR-4 Medications (per user) — P0
- Each user manages their own medication list: add, edit, archive (archived medications stay in history).
- Fields: name (warfarin / acenocoumarol suggested, free text allowed), tablet strength(s) in mg, **schedule** (time(s) of day; dose per weekday, so dose can differ by day), start date, optional notes.
- The schedule decides which doses are due each day.

**Acceptance criteria**
- A user can set "3 mg Mon/Wed/Fri, 2.5 mg other days at 8:00 PM", and the dashboard shows the correct dose each day.
- One user's medications are never visible to another user, on the phone or on the server (fixes GAP-2). Linked caregivers can view but not edit (FR-12).

### FR-5 Daily dose check-off — P0
- The dashboard lists today's scheduled doses with their amount. Each can be marked **Taken** (records the time), **Skipped** (optional reason), or left alone.
- A dose not marked within 4 hours after its time (configurable) is shown to the patient as **Missed**. (The caregiver alert in FR-12 uses its own shorter grace period.)
- The user can correct the last 7 days' dose records.
- Status comes from saved records, never from in-memory state.

**Acceptance criteria**
- After marking a dose Taken and restarting the app, it is still Taken (fixes GAP-4).
- Marking a dose works with no internet and, when signed in, syncs later (§7.4).

### FR-6 Dose reminders — P0
- A local notification at each scheduled dose time: "Time for warfarin 3 mg".
- Actions on the notification: **Taken** (records it without opening the app) and **Snooze 15 min**.
- If not taken, a follow-up reminder after 1 hour (on by default, can be turned off).
- INR test reminder on the date the user sets for their next test (P1).
- Handles Android 13+ notification permission, exact alarms, reboot, timezone change and battery optimization; shows in-app guidance if notifications are blocked.
- Reminders are local and work the same in guest mode and signed-in mode.
- The **Taken** action runs in a background isolate and must be able to open the encrypted database (it reads the key from flutter_secure_storage; §7.4).

**Acceptance criteria**
- Reminders fire within 1 minute of the scheduled time on a phone that is idle, offline or restarted.
- Changing a medication schedule updates its reminders immediately.
- Tapping **Taken** on a notification while the app is fully closed records the dose, and it shows as Taken when the app is next opened.

### FR-7 INR trend chart — P0
- Line chart of readings over time, with the target range shaded.
- Time range selector: 1M / 3M / 6M / 1Y / All.
- Tap a point to see value, date, source and notes.
- Time in therapeutic range (TTR) % for the selected period, using the Rosendaal method, labeled as an estimate. Shown only when the period has at least 2 readings.

**Acceptance criteria**
- Points outside the range use the same colors as FR-3.
- The chart shows correctly with 1 reading, 100+ readings, and readings on the same day.
- TTR matches a hand-calculated Rosendaal result for a fixed test data set.

### FR-8 Health notes — P0
- Add a note with title, body, date (defaults to now) and an optional tag: symptom, bleeding, diet change, other medicine, illness, other.
- Edit and delete notes.

**Acceptance criteria**
- The note body is saved and shown (fixes GAP-6).

### FR-9 History — P0
- One timeline of INR readings, doses (taken / skipped / missed) and notes, newest first.
- Filter by type and date range.
- Shows medication **names**, never IDs (fixes GAP-3).
- Tapping an item opens it for editing.

### FR-10 Doctor report (export / share) — P0 (CSV is P1)
- Generate a **PDF** for a chosen period (default: since the last doctor visit or 3 months) with:
  - patient name, doctor, target range, current medication schedule,
  - INR table and trend chart, with TTR,
  - dose adherence (taken / skipped / missed, %), and a list of missed doses,
  - notes in the period,
  - the generation date and a "patient-recorded data" disclaimer.
- Share through the Android share sheet (WhatsApp, email, print).
- Works the same in guest mode. A guest sees the backup nudge (FR-1) before their first report.
- **P1:** CSV export of all data.

**Acceptance criteria**
- The PDF is readable when printed in black and white on A4.
- The report can be generated offline from locally stored data.

### FR-11 Profile and account — P0
**All users**
- View and edit profile fields and the target range.
- Settings: reminder defaults, missed-dose window, INR test interval, caregiver alert grace period (signed-in only).
- **Delete all data on this phone** (guest mode): wipes the local database and its encryption key after confirmation.

**Requires sign-in**
- Log out: wipes the local database and the encryption key, so the next person on the phone does not see the old data. If there are unsynced changes in the outbox, the app warns first and tries to sync.
- Log out of all devices: revokes every refresh token for the account (§7.3).
- **Delete account**: permanently deletes all of the user's data from the server within 30 days, after confirmation, and removes all caregiver links (DPDP Act).

### FR-12 Caregiver alerts — P0 (requires sign-in for both patient and caregiver)
**Linking**
- The patient creates an invite from the **Caregiver** screen. The invite is a link and a 6-character code, valid for 48 hours, and can be shared through the Android share sheet.
- The caregiver installs the app, signs in with their own account and accepts the invite. The patient sees the caregiver's name and email and can remove them at any time.
- A patient can have up to 3 caregivers. A caregiver can be linked to more than one patient.
- In guest mode, the Caregiver screen is still shown, with an explanation and a **Sign in to turn on alerts** button. It is never hidden.

**What caregivers see**
- A read-only view of each linked patient: latest INR and status, today's doses, history and the trend chart. They cannot add, edit or delete anything.
- Data is as fresh as the patient's last sync.

**Alerts**
- A FastAPI scheduled job runs every 5 minutes and sends an FCM push to linked caregivers for:
  - **Dose not marked**: a scheduled dose not marked Taken or Skipped within the grace period (default 30 minutes, set by the patient). Text: "Papa hasn't marked his 8:00 PM warfarin dose yet."
  - **Out-of-range INR**: a newly synced reading outside the patient's target range. Text: "New INR 4.2 for Papa is above the target range (2.5–3.5)."
- Alerts state facts only. They never suggest a dose change.
- Each alert is sent once per dose or reading (`alerts_sent` table).
- Caregivers can mute each alert type per patient.

**Acceptance criteria**
- A caregiver receives a missed-dose alert within 10 minutes after the grace period ends, when the patient's phone was online at the dose time.
- A caregiver never receives the same alert twice.
- A caregiver cannot change any of the patient's data through the app or the API (tests cover this).
- Removing a caregiver stops their alerts and access immediately.

**Known limit:** if the patient's phone is offline, the server cannot know whether a dose was taken. The job only alerts for doses whose scheduled time falls after the patient's last successful sync, and the Caregiver screen shows "Last synced 3 hours ago" so the caregiver can judge.

---

## 6. UI and navigation

### 6.1 Options compared
| | A: Single-scroll Home (current `home.dart`) | B: Bottom tabs (`new.dart` test UI) |
|---|---|---|
| Strengths | Everything at a glance; already built and wired to data | Room for each feature; familiar pattern |
| Weaknesses | Gets long with chart, meds and reports; hard to find things | Separate lists with no overview; prototype keeps data in memory only |

### 6.2 Recommendation
Use a **bottom-navigation shell with four tabs** that reuses today's Home widgets as the first tab:

1. **Today**: INR status card, today's doses with Taken/Skip buttons, quick "Add INR" / "Add note" (the current Home, slimmed down); the backup nudge appears here for guests
2. **INR**: trend chart, TTR and list of readings
3. **Meds**: medication list and schedules
4. **History**: combined timeline, filters, and "Create doctor report"

Profile, settings, sign-in and the **Caregiver** screen open from the app bar. A signed-in caregiver with linked patients gets a patient switcher at the top of the app.

`lib/screens/new.dart` is removed once useful pieces (date picker in Add INR, note body field, dosage/frequency fields) are folded in.

### 6.3 Design rules
- Minimum text size 16 sp; support system font scaling up to 200% without clipping.
- Touch targets at least 48 dp.
- Status never shown by color alone.
- Contrast at least WCAG AA.

---

## 7. Technical architecture

### 7.1 Overview
```
Flutter app
 ├─ UI ──► repositories ──► local DB (drift + SQLCipher, key in Android Keystore)
 │                              │
 │                              └─ outbox (used only when signed in)
 │                                     │
 │                         HTTPS + JWT access token
 │                                     ▼
 │                         FastAPI (Mumbai) ──► PostgreSQL (Mumbai)
 │                            │  auth (email + password, JWT)
 │                            │  sync API
 │                            └─ scheduled job (every 5 min) ──► FCM ──► caregiver phones
 └─ local notifications (dose reminders, no server needed)
```
Guest mode uses only the top line. The backend is needed only for sign-in, sync and caregiver alerts.

### 7.2 Backend
- **API:** FastAPI (Python), REST under `/v1`, Pydantic models for validation.
- **Database:** PostgreSQL with SQLAlchemy/SQLModel and **Alembic** migrations.
- **Scheduled job:** runs every 5 minutes (APScheduler in the API process for the beta; a separate worker or cron later) for caregiver alerts (FR-12).
- **Push:** Firebase Cloud Messaging (FCM) through the Firebase Admin SDK. Firebase is used **only** for push; it is not used for auth or data.
- **Hosting:** Mumbai region (e.g. AWS `ap-south-1`), separate **staging** and **production**.
- **API client:** the OpenAPI spec FastAPI generates is used to generate the Dart client, so app and server stay in sync.
- **Code location:** `backend/` folder in this repository.

### 7.3 Authentication (built in-house)
- **Sign-up / sign-in:** email + password. Passwords hashed with **Argon2id** (bcrypt acceptable as fallback). Plain passwords are never stored or logged.
- **Tokens:**
  - **Access token:** JWT, 15-minute lifetime, signed by the server, holds `user_id` and expiry.
  - **Refresh token:** random opaque token, 30-day lifetime, stored **hashed** in `refresh_tokens`. Rotated on every use; reuse of an old refresh token revokes that whole token family.
  - **Log out** revokes the current refresh token; **log out of all devices** revokes all of the user's refresh tokens.
- **App side:** tokens stored in **flutter_secure_storage**. On a 401, the app refreshes once and retries; if refresh fails, it asks the user to sign in again without touching local data.
- **Protection:** rate limiting on login, sign-up, refresh and password reset (per IP and per email); generic error messages; JWT signing secret kept in the server's secret store, never in the app.
- **Password reset (P1):** one-time token sent by email, stored hashed, expires after 30 minutes, single use; using it revokes all refresh tokens.
- **Authorization:** **every** query is scoped to the authenticated `user_id`. Caregiver reads check an active `caregiver_links` row and are read-only. Tests cover cross-user and caregiver-write attempts.

### 7.4 Offline, guest mode, local security and sync
**Local database**
- The app keeps a local database (**drift**). All reads come from it, so every screen works offline and in guest mode.
- The database is encrypted with **SQLCipher**. A random 256-bit key is generated on first launch and stored in **flutter_secure_storage** (backed by Android Keystore).
- Android auto-backup is **disabled** for the database file and the secure storage (`android:allowBackup="false"` or backup rules excluding them), so an encrypted copy without its key is never restored to another phone.
- Background code (notification actions, WorkManager tasks) opens the database the same way, by reading the key from secure storage.
- Logging out, or "Delete all data on this phone", deletes both the database and the key.

**Data access**
- All data access goes through **repository classes** (e.g. `InrRepository`, `DoseRepository`). The UI never talks to drift, Appwrite or the API directly, so adding sync later does not change any screen.

**Sync (signed-in users only)**
- Every write goes to the local DB. In guest mode that is all. When signed in, each write is also added to an **outbox** table, which is sent to the API when online.
- Records use client-generated UUIDs, so offline-created records don't clash, and guest records can be uploaded as-is on sign-up.
- Conflicts: last write wins by `updated_at`; deletes are soft (`deleted_at`) so they sync.
- The app pulls changes since its last sync (`GET /v1/sync?since=`).
- On guest to account upgrade, every local record gets the new `user_id` and is put in the outbox. On merge, the server keeps both sets; records with the same UUID cannot occur.

### 7.5 Data model
All synced tables have `id` (UUID), `user_id`, `created_at`, `updated_at`, `deleted_at`. In guest mode, `user_id` is empty on the phone and is filled in on sign-up. The local and server tables have the same shapes.

| Table | Where | Key fields |
|---|---|---|
| `users` | server (profile fields also local) | email, password_hash, name, phone, doctor_name, doctor_phone, inr_min, inr_max, test_interval_days, timezone, last_synced_at |
| `medications` | both | name, strengths_mg[], notes, start_date, archived |
| `medication_schedules` | both | medication_id, time_of_day, weekday, dose_mg |
| `dose_logs` | both | medication_id, scheduled_for, dose_mg, status (taken / skipped / missed), taken_at, reason |
| `inr_readings` | both | value, measured_at, source (lab / home), notes |
| `health_notes` | both | title, body, tag, noted_at |
| `reminder_settings` | both | follow_up_enabled, follow_up_minutes, missed_window_hours, next_inr_test_date, caregiver_grace_minutes |
| `outbox` | phone only | entity, entity_id, operation, payload, created_at, attempts |
| `refresh_tokens` | server | user_id, token_hash, family_id, expires_at, revoked_at, created_at, device_label |
| `device_tokens` | server | user_id, fcm_token, platform, last_seen_at |
| `caregiver_links` | server | patient_user_id, caregiver_user_id, invite_code_hash, invite_expires_at, status (pending / active / removed), mute_missed_dose, mute_out_of_range |
| `alerts_sent` | server | link_id, alert_type (missed_dose / out_of_range), source_id (dose schedule slot or reading id), sent_at; unique on (link_id, alert_type, source_id) |

Changes from v0.1: `auth_uid` replaced by `password_hash` in `users`; added `outbox`, `refresh_tokens`, `device_tokens`, `caregiver_links`, `alerts_sent`; added `caregiver_grace_minutes` and `last_synced_at`.

### 7.6 Operations
- HTTPS only; HSTS.
- Automated daily database backups, 30-day retention, restore tested before launch.
- Error tracking with Sentry (app and API), with health data stripped from events.
- Structured logs that never contain INR values, notes, doses, passwords or tokens.
- Rate limiting on auth-related and write endpoints.
- Alert if the caregiver scheduled job has not completed a run in 15 minutes.

### 7.7 Build order
1. **Flutter first, backend-ready from day one.** Build the drift schema with UUID ids, `updated_at`, `deleted_at` and an (initially unused) outbox table, and put all data access behind repositories. Guest mode is the default path.
2. **Keep Appwrite until the drift layer works.** Switch screens to the repositories one by one; remove `appwrite_service.dart` only when every screen reads from drift.
3. **Give the app to the first beta patient in guest mode** once reminders work (end of week 2) and collect feedback while the server is built.
4. **FastAPI in week 3,** using the same table shapes: auth, sync, then caregiver alerts.

---

## 8. Non-functional requirements

| Area | Requirement |
|---|---|
| **Privacy (DPDP Act 2023)** | Guest mode keeps all data on the phone; nothing leaves it unless the user signs in. Clear consent at sign-up; a privacy policy describing what is collected and why; data used only for the user's own tracking and for caregivers the user links; account deletion (FR-11); no selling or sharing of data |
| **Data location** | All production data and backups stored in India |
| **Security** | TLS in transit; encryption at rest on the server; local database encrypted with SQLCipher, key in Android Keystore; Android auto-backup off for health data; Argon2id password hashing; revocable refresh tokens; per-user scoping on every query; caregiver access read-only; dependency scanning; no secrets in the app |
| **Reliability** | API availability ≥ 99.5% monthly; no data loss for actions taken offline; reminders and all tracking work with the backend down |
| **Performance** | Today tab shows in under 2 s on a mid-range Android phone (from local data, including database decryption); API p95 under 500 ms |
| **Compatibility** | Android 8.0 (API 26) and above |
| **Accessibility** | See §6.3 |
| **Medical safety** | Disclaimer at onboarding and on reports; no dose advice in the app, reports or caregiver alerts; out-of-range wording reviewed by a clinician before the beta grows beyond the first patient |

---

## 9. Success metrics (first 3 months after launch)

| Metric | Target |
|---|---|
| Users who confirm at least 80% of scheduled doses in a week | ≥ 60% of weekly active users |
| Reminder → dose marked Taken within 1 hour | ≥ 70% |
| INR readings logged per active user per month | ≥ 1 |
| Users who create at least one doctor report | ≥ 30% of users active for 30+ days |
| Signed-in users with at least one linked caregiver | ≥ 30% |
| Caregiver alerts delivered within 10 minutes of the trigger | ≥ 95% |
| 30-day retention | ≥ 40% |
| Crash-free sessions | ≥ 99.5% |

For the closed beta, the main measure is qualitative: does the first patient use the app every day for 2 weeks without help, and does the caregiver find the alerts useful rather than noisy?

---

## 10. Milestones

### 10.1 Three-week plan
| Week | Scope | Exit criteria |
|---|---|---|
| **Week 1: Local foundation** | Encrypted drift database (SQLCipher, key in Keystore, auto-backup off); backend-ready schema (UUIDs, `updated_at`, `deleted_at`, outbox table); repositories; guest mode onboarding; fix GAP-1 to GAP-6 (FR-2, FR-3, FR-4, FR-5, FR-8, FR-9); bottom-tab shell (§6.2); Appwrite removed once every screen reads from drift | All P0 criteria for these FRs pass in airplane mode with no account; data survives restart; database file is unreadable without the key |
| **Week 2: Reminders, trends, report** | FR-6 reminders (including background Taken action on the encrypted DB); FR-7 chart with TTR; FR-10 PDF report; backup nudge; first beta patient starts using the guest build | Reminders pass reboot / offline / timezone / app-closed tests; chart passes edge cases; PDF prints clearly on A4 |
| **Week 3: Backend, sync, caregivers** | FastAPI in `backend/`: email + password auth with JWT and refresh tokens, sync API, outbox sync in the app, guest to account upgrade and merge prompt, logout wipe, log out of all devices, account deletion; FCM device tokens; caregiver invites, read-only view and scheduled alerts (FR-12); staging deploy in Mumbai | Sign up → data synced → second phone sees it; cross-user and caregiver-write tests pass; caregiver gets a missed-dose alert on a real phone; no duplicate alerts |

### 10.2 Closed beta
- Starts with **one real patient** (the developer's father) in guest mode at the end of week 2, moving to a signed-in account with a caregiver linked after week 3.
- Grows to a small group (around 5–10 patients) only after 2 weeks with no P0 bugs.

### 10.3 Postponed to after v1.0
- Phone number + OTP sign-in
- Public Play Store listing
- Regulatory opinion (CDSCO), required before the public listing
- Password reset by email if not done in week 3 (P1)
- CSV export (P1), INR test reminder (P1)

---

## 11. Risks and open questions

### 11.1 Risks
| Risk | Mitigation |
|---|---|
| App could count as a medical device under Indian rules (CDSCO) | Keep v1.0 to tracking only, with no dose advice; closed beta only; get a regulatory opinion before any public listing |
| Reminders unreliable on some Android brands (aggressive battery saving) | Test on Xiaomi, Samsung, Vivo, Oppo; in-app guide to disable battery optimization |
| Running a custom backend is a lot for a small team | Guest mode means the core app works without it; managed Postgres; keep the API small; alerts for errors and downtime |
| Security mistakes in home-built auth | Use well-known libraries (argon2-cffi, PyJWT); short-lived access tokens; hashed, rotating refresh tokens; rate limiting; tests for token reuse, expiry and cross-user access; review against the OWASP authentication checklist |
| Guests lose all data if the phone is lost or reset | Backup nudge after 7 days and before the first report; clear explanation in onboarding |
| Encryption key lost (e.g. Keystore cleared after a factory reset or OS bug) makes local data unreadable | Signed-in users restore from the server; guests are told about this in the backup nudge; app detects an unreadable database and offers a fresh start instead of crashing |
| Caregiver alerts are wrong or noisy (patient took the dose but forgot to tap, or was offline) | Grace period the patient can set; only alert for dose times after the last sync; show "last synced" time; per-type mute; one alert per event |
| Users misread out-of-range status as a reason to change the dose themselves | Clinician-reviewed wording; always direct users to their doctor; caregiver alerts state facts only |

### 11.2 Open questions
1. Hosting provider and monthly budget (AWS, GCP, DigitalOcean/Render with Mumbai region, etc.)
2. ~~Firebase Auth or Supabase Auth?~~ **Resolved:** neither. Auth is built in-house in FastAPI (§7.3). Firebase is used only for FCM push.
3. ~~Backend in this repo (`backend/`) or a separate repository?~~ **Resolved:** `backend/` in the same repository.
4. Is Hindi (or another language) needed for v1.0?
5. ~~Should caregivers get their own linked accounts in a later release?~~ **Resolved:** yes, in v1.0, view-only with alerts (FR-12).
6. Should acenocoumarol and the newer anticoagulants (apixaban, rivaroxaban, dabigatran), which don't need INR monitoring, be supported?
7. Who reviews the clinical wording before the beta grows beyond the first patient?
8. Which email service sends password reset emails (P1), and at what cost?
