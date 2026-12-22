# Architecture

## Tech stack

| Concern | Choice |
| --- | --- |
| UI | Flutter, Material 3 |
| State management | `flutter_bloc` (Cubit) |
| Navigation | `go_router` |
| Dependency injection | `get_it` |
| Localization | `flutter_localizations` + gen-l10n (ARB), English and Croatian |
| Local settings | `shared_preferences` |
| Network changes | `connectivity_plus` |
| Backend | Firebase Auth, Cloud Firestore (Cloud Functions and Messaging planned) |
| Tests | `flutter_test`, `mocktail`, `bloc_test` |

## Structure

```
lib/
├── main.dart, app.dart
├── core/          # Shared code, never imports a feature
│   ├── di/        # get_it registrations (composition root)
│   ├── router/    # GoRouter, AppRoutes, role-based redirect
│   ├── session/   # AppSession, UserRole, RoleAccessPolicy
│   ├── result/    # Result<T>: Success / Failure
│   ├── error/     # AppFailure
│   ├── network/   # ConnectivityMonitor: the network is back
│   ├── l10n/      # Language choice (LocaleController), context.l10n, failure messages
│   ├── usecase/   # UseCase<T, Params>
│   ├── theme/     # Design system (colours, typography, spacing)
│   ├── widgets/   # Shared widgets (AppButton, AppCard, ...)
│   └── dev/       # Debug-only UI gallery
├── l10n/          # app_en.arb, app_hr.arb + generated AppLocalizations
└── features/<feature>/
    ├── domain/        # Pure Dart: entities, repository interfaces, use cases
    ├── data/          # Repository implementations, data sources, models
    └── presentation/  # Pages, widgets, cubits
packages/              # Timetable views (see "Timetable views")
test/                  # Mirrors lib/, plus test/packages/ for packages/
```

Features: `auth` (sign in, sign out), `profile` (user profile, session),
`home` (reference feature, copy its structure), `courses` (course
management), `settings` (language), `timetable` (student timetable,
lecture details).

## Layer rules

1. **domain** is pure Dart: no Flutter, Firebase, `data` or `presentation`.
2. **data** implements the domain repositories and depends only on `domain`
   and `core`.
3. **presentation** depends on `domain` only, never on `data`.
4. Only `core/di` and `core/router` wire features together.
5. Errors are values: repositories catch every exception and return a
   `Failure` holding an `AppFailure`. No exception reaches the UI. Cubit
   states keep the `AppFailure`; the view translates its type (see
   "Languages"). `AppFailure.message` is an English description for
   developers, never shown.
6. Navigation uses the `AppRoutes` constants. Screens not built yet show
   `PlaceholderPage`.

Rules 1 to 3 are checked by `test/architecture/layer_dependencies_test.dart`.

## Roles and navigation

The router sends the app to `/splash` while the session loads, signed-out
users to `/login`, and each role to its home (`/student`, `/professor`,
`/admin`). A user who opens a screen of another role goes back to their home.

| Feature | Routes | Student | Professor | Admin |
| --- | --- | :-: | :-: | :-: |
| `timetable` | `/timetable/**` | ✓ | ✓ | ✓ |
| `attendanceCheckIn` | `/attendance/scan` | ✓ | | |
| `myAttendance` | `/attendance/me` | ✓ | | |
| `attendanceSession` | `/attendance/session` | | ✓ | |
| `attendanceDashboard` | `/attendance/dashboard` | | ✓ | ✓ |
| `courseManagement` | `/courses/**` | | | ✓ |
| `settings` | `/settings` | ✓ | ✓ | ✓ |

Defined in `core/session/role_access_policy.dart` and `AppRoutes.featureFor`.

## Session

```
Firebase Auth ──▶ SessionController ──▶ GetUserProfile (users/{uid})
                         │
                         ▼
                    AppSession ──▶ GoRouter redirect
```

`SessionController` listens to Firebase Auth and sets `AppSession` to
`loading`, `signedIn` (id, role, name) or `signedOut` (with an optional
error message).

- **Restored at startup:** Firebase Auth keeps the user signed in; the app
  loads the profile and opens the home of the role.
- **Log out:** the button of the home asks for confirmation and signs out of
  Firebase; the router then redirects to `/login`.
- **Forced sign-out:** if the profile is missing or invalid, the user is
  signed out and the login screen shows why.

## Languages

The app is in English and Croatian. All texts come from
`lib/l10n/app_<locale>.arb` (see "Translations" in CONTRIBUTING.md).

The language is, in this order: the one picked in Settings (saved with
`shared_preferences`), the device language if it is `hr` or `en`, then
English (`resolveAppLocale` in `core/l10n/locale_resolution.dart`).
`LocaleController` holds the choice; `MaterialApp` listens to it, so the
whole app switches at once, without a restart. "System default" clears the
saved choice.

## Student timetable

```
TimetablePage (day / week)
      │
      ▼
TimetableCubit ──▶ GetStudentTimetable(studentId, DateRange)
                            │
                            ▼
                  TimetableRepository ──▶ FirestoreTimetableDataSource
                                           1. enrolments where studentId == uid
                                           2. lectures where courseId in [≤ 10 ids]
                                              and start ≤ startTime < end,
                                              ordered by startTime
                                              (one query per 10 courses,
                                              in parallel, then merged)
```

The router opens `TimetablePage` for students only, with the id of the
signed-in user; professors and admins still see a placeholder. The cubit
loads the visible `DateRange` (a day, or a week from Monday, end excluded)
on each change of period and keeps only the result of the last request.
Each query carries the constraint the security rules check (`studentId ==
uid`, `courseId`); the second one uses the composite index `lectures
(courseId, startTime)`. It takes 10 courses at most, not the 30 Firestore
allows: the rules check each course with an `exists()` on the enrolment,
and allow 10 such calls per query. Lectures copy the course code and name, the
professor name and the room, so no other read is needed. Moved and cancelled
lectures are kept and shown with a badge.

Offline (UC7), the timetable is read from the Firestore cache, whose
persistence is enabled in `core/di/injection.dart`:

- `FirestoreTimetableDataSource` asks the server first; on `unavailable` it
  runs the same queries on the cache.
- `TimetableSyncStore` (`shared_preferences`) keeps, per student and day,
  the date of the last read from the server, for 60 days. The cache is only
  shown, even without lecture, if every day of the period has a date;
  otherwise the failure is kept (error screen with Retry).
- `GetStudentTimetable` returns a `StudentTimetable`: the lectures,
  `isOffline` and `lastSyncedAt`, the oldest date among the days.
- `OfflineBanner` tells that the lectures may be outdated.
- `TimetableCubit` listens to `ConnectivityMonitor.onReconnected` and
  refreshes, without loader, what was shown without network.

Only the student timetable works this way; the professor one is unchanged.

Tapping a lecture opens `/timetable/lectures/:lectureId`, which reads
`lectures/{id}` again (deep links work). A lecture that does not exist and
one of another course both read as "not found": Firestore answers
`permission-denied` to a student in both cases.

The `Lecture` entity (`features/timetable/domain`) mirrors the `lectures`
documents and is meant to be reused to schedule, move and cancel lectures.

## Check-in location

`CheckInLocationGate` (`features/attendance/presentation/widgets`) wraps the
`/attendance/scan` screen (UC11, SCRUM-40). It explains why the location is
needed, requests the permission (only while the app is in use), reads a recent
position and builds the check-in screen with it only if the student is in the
faculty area. `VerifyCheckInLocation` compares the position with the area;
`LocationRepository` hides geolocator.

- The area (latitude, longitude, radius in meters) is set in
  `core/config/attendance_config.dart` and can be changed for a build with
  `--dart-define`: `FACULTY_LATITUDE`, `FACULTY_LONGITUDE` and
  `CHECK_IN_RADIUS_METERS`. New attendance sessions store the same area.
- A position is refused when its margin of error exceeds the radius.
- This check runs on the device and can be bypassed. The `verifyCheckIn`
  Cloud Function (SCRUM-39) must repeat it with the area of the session
  before it writes the attendance record.

## Timetable views

The timetable screen can show its lectures in several views (list, grid),
picked with the button of its app bar. It depends only on an interface, and
each view lives in its own package of the pub workspace (`workspace:` in the
root `pubspec.yaml`, one shared `pubspec.lock`):

```
packages/timetable_view_core   TimetableLayout (id, icon, en/hr label, build),
        ▲         ▲            TimetableLayoutData, TimetableEntry,
        │         │            TimetableLayoutDelegate, TimetableLayouts
        │         │
timetable_list_view   timetable_grid_view      (each knows only the core)
        ▲         ▲
        └── lib/core/di/injection.dart ──▶ TimetableLayouts([list, grid])
                                │
                                ▼
                TimetablePage / TimetableView  (knows only the core)
```

- `timetable_view_core` knows nothing of the app or Firebase. A view gets a
  `TimetableLayoutData` (the period and its `TimetableEntry`s) and a
  `TimetableLayoutDelegate`, through which the app gives what belongs to it:
  the `LectureCard` with the professor actions, the error banner, the
  translated labels, and opening a lecture.
- The first registered view is the default one (the list).
- `test/architecture/timetable_views_test.dart` fails if a package imports
  the app, Firebase or another view, or if a file of `lib/` other than
  `core/di/injection.dart` imports a view package.

To add a view:

1. Create `packages/timetable_<name>_view` with a `pubspec.yaml` holding
   `resolution: workspace`, `environment: sdk: ^3.9.2` and a dependency on
   `timetable_view_core: ^0.1.0` (plus Flutter packages if needed).
2. Implement `TimetableLayout`: a unique `id`, an `icon`, a
   `TimetableLayoutLabel(en: ..., hr: ...)` and `build`. Use the colours and
   text styles of `Theme.of(context)` and `TimetableSpacing`; make its main
   vertical scroll view `AlwaysScrollableScrollPhysics` (pull to refresh).
3. Add the package to `workspace:` and `dependencies:` of the root
   `pubspec.yaml`, run `flutter pub get`.
4. Add the layout to the list of `_registerTimetableViews` in
   `lib/core/di/injection.dart`.
5. Add its tests to `test/packages/timetable_<name>_view/`
   (`test/packages/helpers/fake_layout_delegate.dart` replaces the app).

The screen and the other views do not change.

## Design system

`core/theme` is the single source for colours (`context.colors`,
`context.semanticColors`), text styles (`context.textStyles`) and spacing
(`AppSpacing`, `AppRadius`, `AppSizes`). The app follows the system
light/dark setting. In debug builds, the palette button of the home opens a
gallery of every token and widget.
