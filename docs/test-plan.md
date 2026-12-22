# UniConnect test plan (SCRUM-48)

| | |
| --- | --- |
| Status | Draft, to be reviewed by the team |
| Last update | 2 December 2026 |
| Baseline | 365 Flutter tests passing, 32 Firestore rules tests, domain line coverage 100% (93/93 lines) |

## 1. Introduction

### Purpose

This page describes how UniConnect is tested: which test levels we use and
what each one covers, which scenarios matter most, and the coverage we
require. It is a working document: update the scenario table when a test
lands or a feature is added.

### The app

UniConnect is a Flutter app (Android and iOS) for students, professors and
administrators of a university: **timetable** (courses, lectures, change
notifications) and **attendance** (QR code and location check-in,
statistics). Backend: Firebase Auth and Cloud Firestore.

Architecture (see [architecture.md](architecture.md)): feature-first clean
architecture with three layers per feature, checked by
`test/architecture/layer_dependencies_test.dart`.

| Layer | Path | Content |
| --- | --- | --- |
| Domain | `lib/features/<feature>/domain/` | Entities (`Equatable`), failures, repository interfaces, use cases (`UseCase<T, Params>` returning `Result<T>`). Pure Dart. |
| Data | `lib/features/<feature>/data/` | Models (`fromMap`), data sources (Firebase), repository implementations that convert every exception to a `Failure`. |
| Presentation | `lib/features/<feature>/presentation/` | Cubits with sealed states, pages, widgets, failure messages. |
| Core | `lib/core/` | DI (`get_it`), router (`go_router`, role redirect), session, `Result`, `AppFailure`, l10n, theme, shared widgets. |

State management: `flutter_bloc` (Cubit). Language: gen-l10n with
`lib/l10n/app_en.arb` and `app_hr.arb`, saved choice in `shared_preferences`.

### Scope

**In scope (built):**

| Feature | Folder | Jira |
| --- | --- | --- |
| Sign in, sign out, session restore, forced sign-out | `features/auth`, `features/profile` | SCRUM-25 to 28 |
| Role-based navigation (student, professor, admin) | `core/router`, `core/session` | SCRUM-28 |
| Home per role (in-memory content for now) | `features/home` | n/a |
| Course management, UC1 | `features/courses` | SCRUM-30 |
| Language: English / Croatian, Settings screen | `core/l10n`, `features/settings` | SCRUM-45 |
| Firestore security rules | `firestore.rules` | SCRUM-29 |

**Planned (routes exist with a placeholder screen, scenarios listed as To do):**
course members (UC2), lectures and timetable (UC3 to UC7), attendance
(UC8 to UC14). See [use-cases.md](specs/use-cases.md).

**Out of scope:** Firebase itself (Auth, Firestore, FCM), performance and
load testing, penetration testing, accessibility audits beyond the
semantics labels checked in widget tests, iOS builds in CI.

## 2. Testing strategy

### Test pyramid

```
            ▲   Integration (few)     full user flows on an emulator
           ▲▲▲  Widget (some)         screens with a mocked cubit, app-level flows with fakes
        ▲▲▲▲▲▲▲ Unit (many)           use cases, entities, repositories, cubits, router, l10n
   + Firestore rules tests (Node, emulator)  +  architecture / ARB consistency tests
```

Most of the logic sits in the domain and data layers and in cubits, which
are cheap to test and fast to run. Widget tests check what the user sees for
each state. Integration tests are slow and need a device and a backend, so
they are kept for a handful of critical flows.

### Unit tests

| | |
| --- | --- |
| What | **Domain:** every use case (validation, normalisation, forwarding the repository result), entities and value objects (e.g. `Semesters`). **Data:** models (`fromMap`, invalid input throws), repository implementations with a mocked data source (success and **every** error mapping: `unavailable` → `NetworkFailure`, `permission-denied` → `PermissionFailure`, unknown → `UnexpectedFailure`, never throws), Firebase data sources with mocked Firebase. **Presentation logic:** cubits and controllers (`SessionController`, `LocaleController`). **Core:** `redirectForSession`, `RoleAccessPolicy`, `Result`, locale resolution, failure messages. |
| Tools | `flutter_test`, `mocktail` (`class MockX extends Mock implements X {}`), `bloc_test` (`blocTest<Cubit, State>`) |
| Backend | Never real Firebase. Repositories get a mocked data source; data sources get a mocked `FirebaseAuth` / `FirebaseFirestore`. |

### Widget tests

| | |
| --- | --- |
| What | Every page with a **mocked cubit** (`MockCubit` from `bloc_test`): loading, empty, loaded, error + retry, form validation, dialogs (confirm delete / log out), translated messages. Shared widgets of `core/widgets`. The page gets its cubit from `get_it` (one test per page). |
| App-level | `test/app_test.dart` pumps the whole app with the real router, the real `SessionController` and a fake Firebase. It covers startup, session restore, log out, forced sign-out and the language flows (device language, Settings, restart). |
| Tools | `flutter_test`, `bloc_test` (`MockCubit`, `whenListen`), helpers in `test/helpers/` (`pump_themed.dart`, `in_memory_locale_preference_store.dart`) |
| Golden tests | Not used. The design tokens are checked by `test/core/theme/app_theme_test.dart`. Could be reconsidered once the timetable screens exist. |

### Integration tests (to set up)

| | |
| --- | --- |
| What | A few end-to-end flows on an Android emulator against real Firebase services running in the **Firebase Emulator Suite**: sign in per role, course CRUD, role restrictions, language persisted across a real restart. Later: lecture scheduling and QR check-in. |
| Tools | `integration_test` (Flutter SDK, to add to `dev_dependencies`), Firebase Auth + Firestore emulators (project `demo-uniconnect`, as the rules tests), demo users seeded into the emulator. |
| Where | `integration_test/<flow>_test.dart`, run with `flutter test integration_test -d <emulator-id>` |
| Status | **Not set up yet.** Not in CI at first (it needs an Android emulator in the runner); run locally before each sprint demo. |

### Backend rules and repository checks (already in CI)

| Test | What | Command |
| --- | --- | --- |
| Firestore rules | 37 tests on `firestore.rules`: users, courses, enrolments, lectures, attendance sessions (QR secret never readable by students), attendance records (no self check-in, manual corrections flagged) | `npm run test:rules` |
| Architecture | Domain imports no Flutter / Firebase / data / presentation; presentation never imports data | part of `flutter test` |
| ARB consistency | `app_en.arb` and `app_hr.arb` have the same keys and placeholders | part of `flutter test` |
| Conventions | Branch names, commit subjects | `conventions.yml` |

### Location and naming

- Tests **mirror `lib/`**: `lib/features/courses/domain/usecases/create_course.dart`
  → `test/features/courses/domain/usecases/create_course_test.dart`.
- Shared test data per feature: `test/features/<feature>/fixtures.dart`.
  Shared helpers: `test/helpers/`.
- Mocks are declared at the top of the test file that uses them.
- `group` = the method or behaviour; `test` names are plain sentences about
  the behaviour: `'a taken code returns a CourseCodeTakenFailure'`,
  `'cancelling keeps the course'`.
- Integration tests: `integration_test/<flow>_test.dart` (e.g. `admin_course_crud_test.dart`).

### Who writes them, and when

- The developer of a ticket writes its tests in the **same pull request**
  (see CONTRIBUTING.md): every use case, repository and cubit gets unit
  tests, every page gets a widget test, and every new route gets router tests.
  A change to `firestore.rules` comes with rules tests.
- A bug fix includes a test that fails before the fix.
- The reviewer checks that the tests exist and cover the error cases,
  not only the happy path.
- Integration flows: written by the developer of the feature once the flow
  is complete, or by the sprint's test owner. The test owner is not decided
  yet (see open questions).

## 3. Critical scenarios

Levels: **U** = unit, **W** = widget, **I** = integration, **R** = Firestore
rules. Status **Done** means an automated test exists today.

### Authentication and session (SCRUM-25 to 28)

| ID | Scenario | Level | Priority | Status |
| --- | --- | --- | --- | --- |
| AUTH-01 | Valid credentials: email trimmed, user signed in, role home opened | U, W | High | Done |
| AUTH-02 | Wrong email or password: generic "Incorrect email or password" message | U, W | High | Done |
| AUTH-03 | Empty email or password: error shown, backend not called | U | High | Done |
| AUTH-04 | Disabled account / too many attempts: specific message | U | Medium | Done |
| AUTH-05 | No network at sign-in: `NetworkFailure` and translated message | U | High | Done |
| AUTH-06 | Progress shown and form disabled while signing in | W | Medium | Done |
| AUTH-07 | Log out asks for confirmation; cancelling keeps the session | W | High | Done |
| AUTH-08 | Session restored at startup: still signed in → role home, no login | U, W | High | Done |
| AUTH-09 | Missing profile or invalid role: forced sign-out, reason shown on login | U, W | High | Done |
| AUTH-10 | Race conditions: profile of a replaced / signed-out user is ignored | U | Medium | Done |
| AUTH-11 | Real sign-in per role against the Auth emulator | I | High | To do |

### Navigation and roles

| ID | Scenario | Level | Priority | Status |
| --- | --- | --- | --- | --- |
| NAV-01 | Session loading → splash; signed out → login, from any route | U, W | High | Done |
| NAV-02 | Each role opens its own home; another role's home redirects | U, W | High | Done |
| NAV-03 | Role access matrix: student cannot open `/courses`, professor cannot scan, admin cannot open a session | U, W | High | Done |
| NAV-04 | Unknown route shows "Page not found" | W | Low | Done |
| NAV-05 | Home → timetable → back | W | Medium | Done |
| NAV-06 | Every planned route shows its translated placeholder | W | Low | Done |

### Course management, UC1 (SCRUM-30)

| ID | Scenario | Level | Priority | Status |
| --- | --- | --- | --- | --- |
| CRS-01 | Course list shows name, code and semester | U, W | High | Done |
| CRS-02 | No course: empty state | W | Medium | Done |
| CRS-03 | Load error (network, permission): error state, retry works | U, W | High | Done |
| CRS-04 | Create / update: values trimmed, code upper-cased | U | High | Done |
| CRS-05 | Empty name, code or semester: field required, repository not called | U, W | High | Done |
| CRS-06 | Duplicate code: `CourseCodeTakenFailure`, form stays open with the message | U, W | High | Done |
| CRS-07 | Edit opens the form filled with the course | W | Medium | Done |
| CRS-08 | Delete asks for confirmation; cancel keeps the course; failure shown | W | High | Done |
| CRS-09 | Semester choices: current semester, January = previous fall, previous/current/next years | U | Medium | Done |
| CRS-10 | `FirestoreCourseDataSource`: list sorted by name, code check ignores the course itself on update, update copies code/name to enrolments, delete removes enrolments | U | High | **To do** (0% covered) |
| CRS-11 | Only admins write courses; students read only courses they are enrolled in | R | High | Done |
| CRS-12 | Admin creates, edits and deletes a course end to end | I | High | To do |

### Home and Settings

| ID | Scenario | Level | Priority | Status |
| --- | --- | --- | --- | --- |
| HOME-01 | Welcome cards match the role | U, W | Medium | Done |
| HOME-02 | Load error with retry | W | Medium | Done |
| HOME-03 | Settings and log out buttons in the app bar | W | Low | Done |

### Localization and persistence (SCRUM-45)

| ID | Scenario | Level | Priority | Status |
| --- | --- | --- | --- | --- |
| L10N-01 | Device in Croatian: app in Croatian | U, W | High | Done |
| L10N-02 | Device in another language: English fallback | U, W | High | Done |
| L10N-03 | Saved choice wins over the device language | U, W | High | Done |
| L10N-04 | Switching to Hrvatski in Settings translates the whole app at once and is saved | W | High | Done |
| L10N-05 | "System default" clears the saved choice | W | Medium | Done |
| L10N-06 | Language picked is restored after a restart | W | High | Done (fake restart) |
| L10N-07 | Language persisted across a real app restart on a device | I | Medium | To do |
| L10N-08 | EN and HR ARB files have the same keys and placeholders | U | High | Done |
| L10N-09 | Every failure type has its own translated message, in both languages | U | High | Done |
| L10N-10 | Croatian texts fit on screen (no overflow) on a small phone | Manual | Medium | To do |

### Cross-cutting

| ID | Scenario | Level | Priority | Status |
| --- | --- | --- | --- | --- |
| X-01 | Layer rules respected (architecture test) | U | High | Done |
| X-02 | Repositories never throw; any exception becomes a `Failure` | U | High | Done |
| X-03 | Users read their own profile only, cannot change their role; unknown collections denied | R | High | Done |

### Planned features (not built yet)

| ID | Feature | Scenario | Level | Priority | Status |
| --- | --- | --- | --- | --- | --- |
| CRS-20 | UC2 members | Search users by name / e-mail, assign professor, enrol / unenrol student | U, W, R | High | To do |
| LEC-01 | UC3 schedule | End after start, room required, only for a course the professor teaches | U, W, R | High | To do (rules: Done) |
| LEC-02 | UC4 move / cancel | New time / room saved, status `rescheduled` / `cancelled` visible to students, optional reason | U, W, R | High | To do (rules: partly done) |
| TT-01 | UC5 timetable | Day / week view, only enrolled courses, tap opens lecture details | U, W | High | To do |
| TT-02 | UC6 push | Only affected students notified; tap opens the lecture | U (Function), Manual | Medium | To do |
| TT-03 | UC7 offline | Last synced timetable shown offline with "may be outdated" indicator; refreshes when online | U, W, I | Medium | To do |
| ATT-01 | UC8 session | Open / close; one open session per lecture; no check-in after close | U, R | High | To do (rules: Done) |
| ATT-02 | UC9 QR | Token rotates (about 10 s); expired or forged token rejected; secret never readable by students | U, R | High | To do (rules: Done) |
| ATT-03 | UC10 check-in | Success screen; clear errors for expired code, closed session, wrong course; camera permission refused | U, W, I | High | To do |
| ATT-04 | UC11 location | Inside / outside radius (`GeoLocation.isWithinRadius`), location permission refused | U, W | High | To do |
| ATT-05 | UC12 corrections | Live list; manual present / absent flagged as manual | U, W, R | Medium | Done, except a scan after a correction (needs `verifyCheckIn`, SCRUM-39) |
| ATT-06 | UC13 statistics | Per lecture and per student percentages, filter by course, zero lectures | U, W | Medium | To do |
| ATT-07 | UC14 own record | Per course list and overall percentage; no record | U, W | Medium | To do |

## 4. Coverage target

### Domain layer: 90% line coverage minimum, enforced in CI

- **Scope:** `lib/features/*/domain/**` (entities, failures, use cases).
  Repository interfaces have no executable lines and do not count.
- **Why 90% and not 80%:** the domain is pure Dart, small and has no
  Flutter or Firebase code, so every line can be tested with plain unit
  tests. CONTRIBUTING.md already requires a test for every use case, and the
  current value is 100%. An 80% floor would let 1 line in 5 go untested
  without failing anything. 90% keeps the bar close to the current value and
  leaves room for code that is not worth testing (a `toString`, a trivial
  getter). **Expectation:** stay at 100%; 90% is the hard floor.

### How it is measured

```bash
flutter test --coverage                   # writes coverage/lcov.info (git-ignored)

# Optional HTML report (lcov 2.x: dnf/apt/brew install lcov)
lcov --remove coverage/lcov.info \
  'lib/l10n/app_localizations*.dart' 'lib/core/dev/*' 'lib/main.dart' \
  --ignore-errors unused -o coverage/lcov.filtered.info
genhtml coverage/lcov.filtered.info -o coverage/html
xdg-open coverage/html/index.html         # Linux; use "open" on macOS
```

Excluded files, because they are generated or debug-only:

| Pattern | Reason |
| --- | --- |
| `lib/l10n/app_localizations*.dart` | Generated by gen-l10n |
| `lib/core/dev/**` | Debug-only UI gallery |
| `lib/main.dart` | Firebase initialisation, not testable in unit tests |
| `*.g.dart`, `*.freezed.dart` | None today (no code generation); exclude them if added |

**Limitation:** `flutter test --coverage` only reports files imported by at
least one test, so a new file that no test imports does not lower the
percentage. Two safeguards cover this: the review checks that every new use
case has a matching test file, and we could add an architecture test that
fails when a file in `domain/usecases/` has no `_test.dart` file (see open
questions).

### CI enforcement (proposed)

Change the "Flutter test" entry of `.github/workflows/flutter.yml` and add
a step after "Run check". The check uses `awk` only, so it has no extra
dependency, and it has been tested on the current `lcov.info`:

```yaml
        include:
          - name: Flutter analyze
            command: flutter analyze --no-pub
          - name: Flutter test
            command: flutter test --no-pub --coverage
    steps:
      # ... checkout, setup, pub get, Run check (unchanged)
      - name: Check domain coverage
        if: matrix.name == 'Flutter test'
        run: |
          awk -v min=90 '
            /^SF:/ { domain = ($0 ~ /^SF:lib\/features\/[^\/]+\/domain\//) }
            domain && /^LF:/ { total += substr($0, 4) }
            domain && /^LH:/ { hit += substr($0, 4) }
            END {
              if (total == 0) { print "No domain lines found in lcov.info"; exit 1 }
              pct = 100 * hit / total
              printf "Domain line coverage: %.1f%% (%d/%d lines, minimum %d%%)\n", pct, hit, total, min
              if (pct < min) exit 1
            }' coverage/lcov.info
```

### Other layers (for information, not enforced)

| Layer | Current (2 Dec 2026) | Target | Note |
| --- | --- | --- | --- |
| Domain | 100% (93/93) | **≥ 90%, enforced** | |
| Data | 70.8% (148/209) | ≥ 80% | Gap: `FirestoreCourseDataSource` 0/49, `FirestoreUserProfileDataSource` 0/6 (scenario CRS-10) |
| Presentation | 97.2% (525/540) | ≥ 80% | |
| Core | 95.9% (637/664) | ≥ 80% | |
| Overall (excluding generated l10n) | 93.2% (1415/1518) | ≥ 85% | |

## 5. Test environments and data

| Item | Details |
| --- | --- |
| Flutter | 3.44.0 stable (as in CI), Java 17 for Android builds |
| CI | GitHub Actions, `ubuntu-latest`: analyze, unit + widget tests, rules tests (Node 22, Java 21, Firestore emulator) |
| Android | Emulator: Pixel, latest stable API level, plus the minimum supported API (`flutter.minSdkVersion`). One physical phone for camera (QR) and GPS (planned features). |
| iOS | Manual check on a simulator before a release, only if a team member has a Mac (open question) |
| Languages | Each manual check is done once with the device in English and once in Croatian |
| Backend for automated tests | No real Firebase: mocks in unit / widget tests, Firebase Emulator Suite (`demo-uniconnect`) for rules and integration tests |
| Demo accounts | 1 admin, 3 professors, 6 students `@uniconnect.test`, created by `scripts/seed-users.mjs`. Passwords shared privately, never in the repo. Use them for manual tests on the real project; integration tests seed the emulator instead. |
| Fixtures | `test/features/<feature>/fixtures.dart` (sample entities, models and maps), `test/helpers/` (themed pump, in-memory locale store), user and course fixtures in `firestore-tests/firestore.rules.test.mjs` |

## 6. Entry / exit criteria and reporting

### Entry criteria (a ticket can be tested)

- Acceptance criteria written in the Jira story.
- Feature branch builds and `flutter analyze` is clean.

### Definition of Done (a feature is tested)

- [ ] Unit tests for every new use case, repository, data source, cubit, including the error cases (no network, permission, not found, invalid input, empty data).
- [ ] Widget test for every new page with a mocked cubit; router tests for new routes.
- [ ] New texts in both ARB files; failure types have a message in `*_failure_messages.dart`.
- [ ] `firestore.rules` changes have matching rules tests.
- [ ] CI green: conventions, analyze, tests, rules, domain coverage ≥ 90%.
- [ ] Manual check on an Android emulator, in English and in Croatian.
- [ ] Scenario table on this page updated (status → Done).
- [ ] One approval from another team member.

### Bug reporting

- One Jira issue of type **Bug** in the SCRUM project per defect, with:
  steps to reproduce, expected and actual result, role and account used,
  device / OS / app language, branch or commit, screenshot or log.
- Priority: **High** = blocks a critical flow (sign-in, course CRUD,
  check-in) or exposes data; **Medium** = wrong behaviour with a
  workaround; **Low** = cosmetic or text.
- Fix on a `fix/SCRUM-<number>-<short-description>` branch, with a test
  that reproduces the bug.
- A sprint can only be demoed with no open High bug on its stories.

## Assumptions and open questions

**Assumptions**

- The architecture and use cases in `docs/` are the reference for the
  planned features; their scenarios will be detailed when the stories start.
- Integration tests will use the Firebase Emulator Suite, not the
  production project `uniconnect-910ca`. `firebase.json` currently only
  configures the Firestore emulator; the Auth emulator needs to be added.
- Android is the main target; iOS is checked manually if possible.

**Open questions for the team**

1. Do we agree on **90%** (rather than 80%) for the domain, enforced in CI from now on?
2. How do we unit test the Firestore data sources (CRS-10): add `fake_cloud_firestore` as a dev dependency, or test them against the Firestore emulator?
3. Should integration tests run in CI (Android emulator runner, about 10 extra minutes per PR), nightly, or only locally before demos?
4. Who owns integration tests and this page each sprint?
5. Does anyone have a Mac for iOS checks? If not, iOS goes out of scope.
6. Should we add an architecture test that fails when a use case has no test file?
7. UC6 (push) and UC9 (QR signing) will run in Cloud Functions: which test setup do we use for them (Functions emulator + Node tests, like the rules)?
