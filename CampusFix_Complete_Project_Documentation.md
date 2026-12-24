# CampusFix

## Software Requirements Specification (SRS), System Architecture, User Guide, Testing and Deployment Handbook

**Project:** CampusFix --- Campus Issue Reporting and Resolution
Platform\
**Document type:** Product and technical documentation\
**Version:** 1.0\
**Documentation date:** 22 December 2026\
**Status:** Living document --- reflects the implementation audit
available on 22 December 2026\
**Technology baseline:** Flutter 3.50.3, Dart 3.14.3, Serverpod 4.2.0,
PostgreSQL\
**Repository:** https://github.com/jeeveshpara/campusfix

------------------------------------------------------------------------

## Document status and accuracy note

This document combines the agreed product requirements, the reported
implementation, and the latest read-only audit. It is intended to be the
main project reference for developers, administrators, testers, and
future contributors.

It is important to distinguish **planned behaviour** from **verified
implementation**:

-   The project has implemented substantial student and administrator
    screens and backend endpoints.
-   Static analysis, formatting checks, five server validation tests,
    eleven Flutter tests, and a Flutter Web build have been reported as
    passing.
-   The new authentication/audit migration
    `20261221202159079-campusfix-auth-fk-and-audit` has **not been
    approved or applied**.
-   PostgreSQL was stopped during the latest audit, so the live database
    state was not independently verified in that audit.
-   The Flutter login, registration, and password-reset screens are
    currently preview UI, not fully connected to the real authentication
    endpoints.
-   The Flutter client currently uses in-memory authentication storage.
    Sessions therefore do not persist reliably after a browser refresh
    or application restart.
-   Live end-to-end integration, production email delivery, production
    configuration, Android release signing, and deployment have not been
    completed.

Do not treat a feature marked "planned", "partial", "blocked", or "not
verified" as production-ready.

### Status vocabulary

  -----------------------------------------------------------------------
  Status                              Meaning
  ----------------------------------- -----------------------------------
  Completed                           Implemented and supported by
                                      verification evidence.

  Partially implemented               Some of the feature exists, but
                                      important functionality or
                                      integration remains.

  Blocked                             Work depends on a prerequisite,
                                      approval, infrastructure, or
                                      configuration.

  Not verified                        Source code may exist, but runtime
                                      behaviour has not been
                                      demonstrated.

  Planned                             Requirement or recommended future
                                      work; not a claim of
                                      implementation.
  -----------------------------------------------------------------------

------------------------------------------------------------------------

# 1. Executive overview

## 1.1 What is CampusFix?

CampusFix is a campus issue reporting and management system. It gives
students a simple way to report problems around their institution and
gives authorised administrators a central place to review, assign,
track, and resolve those problems.

Examples of reportable issues include:

-   Wi-Fi or internet connectivity problems.
-   Classroom or laboratory equipment faults.
-   Electrical and lighting problems.
-   Water, washroom, or sanitation issues.
-   Library or study-area maintenance.
-   Furniture and infrastructure damage.
-   Campus cleanliness and facility concerns.
-   Other institution-approved categories.

Instead of depending entirely on verbal complaints, paper registers, or
scattered messages, CampusFix provides a structured workflow with
complaint references, status updates, administrator assignment, and a
history of important changes.

## 1.2 Main objectives

1.  Make reporting a campus issue straightforward for students.
2.  Give each complaint a trackable reference.
3.  Keep complaint information in a central database.
4.  Help administrators prioritise and assign work.
5.  Make complaint progress visible to the appropriate student.
6.  Maintain a history of status changes and administrator remarks.
7.  Provide useful operational statistics and reports.
8.  Protect student information through authentication and server-side
    authorisation.
9.  Support a responsive web experience and an Android application.
10. Provide a foundation that can be extended to other campuses.

## 1.3 Stakeholders

  -----------------------------------------------------------------------
  Stakeholder                         Main interest
  ----------------------------------- -----------------------------------
  Students                            Submit complaints, follow progress,
                                      view their own history.

  Campus administrators               Review, assign, update, and resolve
                                      complaints.

  Facilities/maintenance teams        Receive assigned work and report
                                      progress.

  Institution management              Understand recurring issues and
                                      service performance.

  System owner/developer              Maintain the application,
                                      infrastructure, security, and
                                      releases.

  Testers                             Verify workflows, permissions, data
                                      integrity, and usability.
  -----------------------------------------------------------------------

## 1.4 Product scope

### In scope

-   Student account registration and sign-in.
-   Student profile and role-aware navigation.
-   Complaint submission and reference numbers.
-   Student complaint history and tracking.
-   Administrator dashboard and complaint queues.
-   Complaint assignment and reassignment.
-   Status transitions and resolution remarks.
-   Complaint status history/audit trail.
-   Operational statistics and reports.
-   Responsive Flutter Web and Android clients.
-   Serverpod backend APIs and PostgreSQL persistence.
-   Authentication, role checks, validation, and testing.

### Not yet confirmed as implemented

-   Real production email verification and password-reset delivery.
-   Persistent authentication sessions on Web and Android.
-   Image/file uploads.
-   Push notifications, SMS, or email notifications for every status
    change.
-   A separate maintenance-worker role and dedicated worker application.
-   Production hosting, monitoring, backups, and disaster recovery.
-   Production Android signing and store release.

These can be considered future scope unless explicitly added to the
approved requirements.

------------------------------------------------------------------------

# 2. Software Requirements Specification (SRS)

## 2.1 Product perspective

CampusFix is a client-server application.

-   The **Flutter application** provides the user interface.
-   The **Serverpod backend** handles authentication, business rules,
    permissions, validation, and database access.
-   **PostgreSQL** stores users, complaints, assignments, and status
    history.
-   The **Serverpod-generated client** provides typed communication
    between Flutter and the backend.

The Flutter client must not be trusted to enforce security by itself.
The server is the authority for identity, roles, complaint ownership,
and administrator actions.

## 2.2 User classes and permissions

### Student

A student can:

-   Register and sign in.
-   View their profile.
-   Submit a complaint.
-   View their own complaints.
-   Search and filter their complaint history.
-   Open a complaint using its reference or identifier.
-   View its current status and available history.
-   View administrator remarks intended for the student.
-   Sign out.

A student must not:

-   View another student's private complaints.
-   Assign complaints to administrators.
-   Change complaint status directly.
-   Add administrator-only internal remarks.
-   Promote themselves to administrator.
-   Access administrator reports or management queues.

### Administrator

An administrator is an authenticated user whose administrator role has
been granted by the server-side role-management process.

An administrator can:

-   View the administrative dashboard.
-   View and filter campus complaints.
-   Open complaint details.
-   Assign, reassign, or unassign complaints.
-   Update complaint status according to allowed transitions.
-   Add remarks.
-   Resolve complaints with the required resolution remarks.
-   Reopen a resolved complaint where the workflow permits it.
-   View status history and audit activity.
-   View authorised administrator lists.
-   View aggregate operational statistics.

An administrator must not:

-   Bypass server-side authorisation.
-   Assign work to an account that is not an authorised administrator.
-   silently erase audit history.
-   access or disclose student information beyond the administrative
    purpose.

### System operator/developer

A system operator manages:

-   Application configuration.
-   Server deployment.
-   Database operations and backups.
-   Secrets and credentials.
-   Monitoring and incident response.
-   Approved administrator provisioning.
-   Software releases.

The system operator is not automatically a CampusFix administrator
unless the account is granted the appropriate application role.

## 2.3 Functional requirements

### FR-01: Authentication and account lifecycle

The system shall support:

-   Email/password registration.
-   Registration-code verification, where enabled.
-   Email/password login.
-   Password-reset initiation.
-   Password-reset-code verification.
-   Password reset completion.
-   Token refresh.
-   Sign-out and session revocation.
-   Retrieval of the authenticated user's profile.

**Current status:** Server-side Serverpod Auth Core/Auth IDP endpoints
are reported as implemented. Flutter authentication screens remain
preview-only and persistent sessions are not implemented. Production
email delivery is not configured.

### FR-02: Role management

The system shall distinguish student and administrator roles.

-   New self-registered accounts should receive the student role by
    default.
-   Administrator access must be granted through a trusted server-side
    allowlist or an authorised role-management process.
-   The backend must check roles on every protected endpoint.
-   Client-side route restrictions are additional user-experience
    controls, not a security boundary.
-   Role changes should invalidate or revoke sessions where required.

**Current status:** Server-side scope assignment and administrator
checks are reported as implemented. Live database/authentication
verification remains blocked.

### FR-03: Student profile

The system shall provide the authenticated student's profile, including
appropriate display information and role.

The client must use the authenticated backend profile rather than
trusting a user-supplied role or identity.

**Current status:** Backend profile endpoint is reported as implemented.
The profile screen still contains preview text and needs to be connected
to real profile data.

### FR-04: Complaint submission

A student shall be able to submit a complaint with:

-   Title.
-   Category.
-   Building or campus location.
-   Optional room number.
-   Description.
-   Creation timestamp assigned by the server.
-   Initial status assigned by the server.

The server shall:

-   Validate required fields.
-   Trim and validate user input.
-   Reject invalid categories and invalid content.
-   Derive the student identity from the authenticated session.
-   Set the initial status to `Pending` (or the approved equivalent).
-   Store the complaint.
-   Return a result that lets the client display a reference.

The client should prevent accidental duplicate taps while a request is
in progress.

**Current status:** The complaint submission UI and backend workflow
exist. A sequential duplicate-submission edge case has been identified
for improvement. Image upload is not enabled; the UI should continue to
state this clearly.

### FR-05: Student complaint list and history

The system shall allow a student to view only complaints belonging to
their authenticated account.

Supported user-facing controls include:

-   Search.
-   Status filter.
-   Category filter.
-   Location filter.
-   Date filter.
-   Sort order.
-   Pagination.

The backend should perform access control and, where practical,
filtering and pagination. Client-side pagination over a limited dataset
must not be presented as complete campus-wide search.

**Current status:** Student history screen and filters exist. Some
filtering/pagination is client-side. Tracking search currently searches
the loaded list rather than always fetching a record directly by ID.

### FR-06: Complaint detail and tracking

A student shall be able to open a complaint and see:

-   Reference/complaint identifier.
-   Title and description.
-   Category and location.
-   Current status.
-   Submitted and updated dates.
-   Assignment information if permitted.
-   Resolution remarks if available.
-   Actual status history.

The tracking interface may present a simplified progress path such as:

1.  Submitted.
2.  Reviewed.
3.  In Progress.
4.  Resolved.

The progress display must be derived from the actual backend status and
history. It must not invent activity entries.

**Current status:** Detail retrieval and status-history display are
reported as implemented. Live authenticated end-to-end verification
remains pending.

### FR-07: Administrator dashboard

The dashboard should show real server-side statistics, such as:

-   Total complaints.
-   Pending complaints.
-   In-progress complaints.
-   Resolved complaints.
-   Complaints submitted today.
-   Complaints awaiting attention.
-   Status distribution.
-   Category distribution.
-   Location distribution.
-   Recent activity.
-   Fourteen-day trend.

The dashboard must not use fabricated production values.

**Current status:** These dashboard components and backend statistics
are reported as implemented. Runtime verification against the migrated
database remains pending.

### FR-08: Administrator complaint management

An authorised administrator shall be able to:

-   View complaint queues.
-   Search and filter complaints.
-   View complaint details.
-   Assign or reassign complaints.
-   Remove an assignment.
-   Update status according to valid transitions.
-   Add remarks.
-   Resolve a complaint with required resolution remarks.
-   Reopen a resolved complaint if allowed.
-   View the audit history.

The server must validate every operation and record relevant changes in
the status-history/audit table.

**Current status:** Backend operations and UI are reported as
implemented. Known gaps include client-side queue filtering over the
currently loaded page and UI dropdowns that may offer invalid status
transitions. The backend is reported to reject invalid transitions.

### FR-09: Status history and audit trail

Important complaint changes shall create history records containing
appropriate information:

-   Complaint identifier.
-   Previous status, if any.
-   New status.
-   Actor identity where available.
-   Actor display name.
-   Remarks where applicable.
-   Change timestamp.

History creation should be part of the same database transaction as the
operation it records.

Hard deletion must not silently remove an audit trail. The current
schema uses a restrictive relationship from history to complaint, as
reported in the migration review.

### FR-10: Reports and analytics

Administrators should be able to review:

-   Complaint volume.
-   Resolution rate.
-   Average resolution time.
-   Unassigned complaint count.
-   Status breakdown.
-   Category breakdown.
-   Location breakdown.
-   Daily trend.

Metric definitions, time zones, and date boundaries must be documented.
For example, "submitted today" must use a clearly defined
campus/business timezone rather than an accidental mixture of local time
and UTC.

**Current status:** Report screens and statistic fields are reported as
implemented. Metric definitions and live data need integration
verification.

### FR-11: Error handling

The system should provide clear handling for:

-   Invalid input.
-   Unauthenticated requests.
-   Insufficient permissions.
-   Missing complaints.
-   Network failures.
-   Server errors.
-   Expired sessions.
-   Duplicate submissions.
-   Database failures.

Sensitive implementation details and secrets must not be shown to end
users.

### FR-12: Notifications

**Recommended future requirement:** The system may notify students and
administrators when a complaint is submitted, assigned, updated, or
resolved.

Potential channels:

-   In-app notifications.
-   Email.
-   Push notifications.

No production notification service should be assumed until a provider
and delivery workflow are configured and tested.

## 2.4 Non-functional requirements

  -----------------------------------------------------------------------
  Area                                Requirement
  ----------------------------------- -----------------------------------
  Security                            Authentication and role/ownership
                                      checks enforced by the backend.

  Privacy                             Students can access only their own
                                      complaint records.

  Integrity                           Complaint updates and history
                                      entries remain consistent.

  Availability                        Backend and database should be
                                      monitored and recoverable.

  Performance                         Lists should use server-side
                                      pagination for large datasets.

  Usability                           Simple language, clear actions,
                                      responsive layouts, readable
                                      errors.

  Accessibility                       Adequate contrast, labels, keyboard
                                      navigation, scalable text.

  Compatibility                       Web and Android support; other
                                      platforms only after testing.

  Maintainability                     Feature-based Flutter structure,
                                      typed APIs, generated protocol.

  Auditability                        Important status and assignment
                                      changes are recorded.

  Scalability                         Database indexes and pagination
                                      support increasing complaint
                                      volume.

  Recoverability                      Regular database backups and tested
                                      restore procedures.
  -----------------------------------------------------------------------

## 2.5 Business rules

1.  Every complaint belongs to the student who submitted it, once
    authenticated ownership is active.
2.  The backend determines the submitting student from the session.
3.  A new complaint begins in the configured initial status, currently
    reported as `Pending`.
4.  Students cannot change administrative status fields.
5.  Only authorised administrators can assign and manage complaints.
6.  Assignment targets must be authorised administrator accounts.
7.  A complaint cannot be resolved without the required resolution
    remarks.
8.  Only valid status transitions are accepted by the backend.
9.  Important status changes and assignment operations are recorded in
    history.
10. Soft-deleted complaints must not be modified by normal
    assignment/status/remark operations. Guards for this behaviour were
    identified as missing and must be added.
11. Hard deletion must not destroy complaint audit history.
12. All date/time handling must be consistent and documented.

------------------------------------------------------------------------

# 3. System architecture and technology structure

## 3.1 High-level architecture

``` text
+------------------------------------------------------+
|                    USERS                             |
|              Students / Administrators              |
+---------------------------+--------------------------+
                            |
                            v
+------------------------------------------------------+
|                 FLUTTER APPLICATION                  |
|                                                      |
|  Authentication UI | Student Module | Admin Module  |
|  Profile           | History        | Reports        |
|  Tracking          | Submit Issue   | Management     |
|                                                      |
|  Controllers / State / Gateways / Reusable Widgets   |
+---------------------------+--------------------------+
                            |
                            v
+------------------------------------------------------+
|              GENERATED SERVERPOD CLIENT              |
|       Typed RPC methods, models, protocol classes     |
+---------------------------+--------------------------+
                            |
                     HTTPS in production
                            |
                            v
+------------------------------------------------------+
|                SERVERPOD BACKEND                      |
|                                                      |
|  Authentication / JWT / Email IDP                    |
|  User Profile / Role Management                      |
|  Campus Issue Endpoints                               |
|  Validation / Ownership / Admin Authorisation        |
|  Statistics / Assignment / Status History             |
+---------------------------+--------------------------+
                            |
                            v
+------------------------------------------------------+
|                    POSTGRESQL                        |
|                                                      |
|  Serverpod Auth Tables                                |
|  campus_issue                                        |
|  complaint_status_history                            |
|  Serverpod module and support tables                  |
+------------------------------------------------------+
```

## 3.2 Technology stack

  ------------------------------------------------------------------------
  Layer                   Technology              Responsibility
  ----------------------- ----------------------- ------------------------
  Mobile/Web UI           Flutter                 Shared application
                                                  interface.

  Language                Dart                    Flutter and Serverpod
                                                  client/server language.

  Backend framework       Serverpod 4.2.0         Typed RPC endpoints,
                                                  sessions, server
                                                  services.

  Authentication          Serverpod Auth Core +   Account and
                          Auth IDP                authentication
                                                  lifecycle.

  Database                PostgreSQL              Persistent application
                                                  and authentication data.

  Data contract           Serverpod               Typed client/server
                          protocol/generation     models and methods.

  Fonts                   Bundled Inter static    Consistent typography,
                          fonts                   including offline use.

  Android                 Android SDK/Gradle      Android build and
                                                  packaging.

  Web                     Flutter Web             Browser application.

  Source control          Git/GitHub              Version history and
                                                  collaboration.

  Deployment target       Serverpod-compatible    Backend and database
                          hosting                 hosting; final
                                                  provider/configuration
                                                  pending.
  ------------------------------------------------------------------------

Version numbers above reflect the audit snapshot, not a recommendation
to upgrade. Do not upgrade dependencies without checking Serverpod
compatibility.

## 3.3 Repository layout

The following is a conceptual view of the current workspace. Some files
may be generated or added as implementation evolves.

``` text
ServerPod-Hackathon/
│
├── hello_serverpod_flutter/
│   ├── lib/
│   │   ├── main.dart
│   │   ├── client.dart
│   │   ├── driver.dart
│   │   ├── core/
│   │   │   ├── theme/
│   │   │   ├── widgets/
│   │   │   └── navigation/
│   │   └── features/
│   │       ├── auth/
│   │       ├── profile/
│   │       ├── student/
│   │       ├── complaints/
│   │       └── admin/
│   ├── assets/
│   │   └── google_fonts/
│   ├── android/
│   ├── web/
│   ├── test/
│   └── pubspec.yaml
│
├── hello_serverpod_client/
│   ├── lib/
│   └── pubspec.yaml
│
├── hello_serverpod_server/
│   ├── lib/
│   │   └── src/
│   │       ├── auth/
│   │       ├── campus_issues/
│   │       └── generated/
│   ├── config/
│   │   ├── development.yaml
│   │   ├── passwords.yaml
│   │   └── production.yaml
│   ├── migrations/
│   ├── test/
│   └── pubspec.yaml
│
├── README.md
├── AGENTS.md
└── pubspec.yaml
```

### Important directory notes

-   `hello_serverpod_flutter/lib`: Flutter screens, controllers,
    gateways, and widgets.
-   `hello_serverpod_client`: generated client package used by Flutter.
-   `hello_serverpod_server/lib/src`: backend endpoints, models,
    services, and validation.
-   `*.spy.yaml`: Serverpod model and endpoint declarations.
-   `generated/`: generated files; regenerate them through Serverpod
    tooling rather than editing manually.
-   `migrations/`: versioned database changes.
-   `config/passwords.yaml`: local secret configuration; must remain out
    of Git.
-   `config/production.yaml`: production configuration; must be reviewed
    before deployment.

## 3.4 Backend request flow

Example: student submits a complaint.

1.  Student opens the report form.
2.  Flutter validates required fields for immediate feedback.
3.  Flutter calls the generated Serverpod client method.
4.  Serverpod receives the request.
5.  The endpoint verifies the authenticated session.
6.  The endpoint derives the student ID from the session.
7.  The endpoint validates and normalises the input.
8.  The server creates a complaint with its initial status and
    timestamp.
9.  The database stores the complaint.
10. The server returns the result.
11. Flutter displays the complaint reference and a tracking action.

The client must never send an arbitrary student ID and expect the server
to trust it.

## 3.5 Database design

### `campus_issue`

The complaint record is reported to contain fields equivalent to:

  -----------------------------------------------------------------------
  Field                               Purpose
  ----------------------------------- -----------------------------------
  `id`                                Unique complaint identifier.

  `title`                             Short complaint title.

  `description`                       Detailed explanation.

  `category`                          Approved issue category.

  `location`                          Campus building/location and
                                      optional room information.

  `status`                            Current complaint status.

  `createdAt`                         Server-assigned creation time.

  `studentId`                         Authenticated submitting user,
                                      nullable for legacy records.

  `assignedAdminId`                   Assigned administrator, nullable.

  `resolutionRemarks`                 Final resolution explanation, where
                                      applicable.

  `updatedAt`                         Last update time.

  `resolvedAt`                        Resolution time, where applicable.

  `deletedAt`                         Soft-deletion timestamp, where
                                      applicable.

  `deletedBy`                         User responsible for soft deletion,
                                      where applicable.
  -----------------------------------------------------------------------

The exact generated model is authoritative. Verify names and nullability
against the current `.spy.yaml` model before changing code or SQL.

### `complaint_status_history`

The audit/history record is reported to contain:

  Field              Purpose
  ------------------ -----------------------------------------------
  `id`               Unique history row identifier.
  `issueId`          Related complaint.
  `previousStatus`   Previous status, nullable for initial events.
  `newStatus`        New status.
  `updatedBy`        Actor user ID, nullable where appropriate.
  `updatedByName`    Display name captured for the event.
  `remarks`          Change or resolution remarks.
  `changedAt`        Change timestamp.

### Relationships and deletion policy

The pending incremental migration was reported to include:

-   `campus_issue.studentId` → Serverpod auth user,
    `ON DELETE SET NULL`.
-   `campus_issue.assignedAdminId` → Serverpod auth user,
    `ON DELETE SET NULL`.
-   `campus_issue.deletedBy` → Serverpod auth user,
    `ON DELETE SET NULL`.
-   `complaint_status_history.issueId` → `campus_issue.id`,
    `ON DELETE RESTRICT`.

These are findings from the migration audit report, not confirmation
that the constraints are installed in the live database. The migration
remains pending approval/application.

### Indexing

Reported indexes include complaint student, assigned administrator,
status, category, creation date, deletion date, and history lookup by
complaint and timestamp. Verify actual indexes after the migration is
approved and applied.

## 3.6 API and endpoint responsibilities

The exact generated method signatures should be checked in the current
generated protocol. The following is the reported logical endpoint
structure.

  -----------------------------------------------------------------------
  Endpoint/module                     Responsibility
  ----------------------------------- -----------------------------------
  Email IDP endpoint                  Registration, login, verification,
                                      password reset, account checks.

  JWT refresh endpoint                Refresh authentication tokens.

  User profile endpoint               Current profile, role verification,
                                      profile update, admin list, role
                                      management.

  Campus issue endpoint               Create, list, detail, student list,
                                      admin list, assignment, status,
                                      remarks, statistics, history.
  -----------------------------------------------------------------------

Reported campus issue operations include logical methods such as:

-   `create`
-   `listMyIssues`
-   `getDetail`
-   `listAllDetailed`
-   `getStats`
-   `assign`
-   `updateStatus`
-   `addRemark`
-   `softDelete`

Do not assume a method is available or callable under an exact signature
without checking the generated client.

## 3.7 Security architecture

### Authentication

-   Use Serverpod Auth Core/Auth IDP.
-   Store secrets in protected configuration, not source code.
-   Use HTTPS in production.
-   Configure token signing and refresh-token hashing secrets.
-   Configure real email delivery before relying on verification or
    password reset.

### Authorisation

-   Derive user identity from the Serverpod session.
-   Enforce student ownership on the server.
-   Enforce administrator role on every administrative endpoint.
-   Validate administrator assignment targets on the server.
-   Do not trust role values stored only in Flutter state.

### Data protection

-   Avoid exposing student email addresses in general administrative
    lists.
-   Use display names where appropriate.
-   Validate and limit user input.
-   Use parameterised database operations/ORM methods.
-   Keep secrets and local database files ignored by Git.
-   Back up the database and test restoration.

### Outstanding security work from the audit

-   Add `deletedAt != null` rejection to assignment, status-update, and
    remark operations.
-   Replace in-memory authentication storage with secure persistent
    session handling.
-   Configure production auth cookies and allowed origins for Web,
    following Serverpod's current version-specific documentation.
-   Configure Android secure storage backed by platform security
    facilities.
-   Configure production email delivery.
-   Complete live integration tests.

------------------------------------------------------------------------

# 4. Application modules and user interface

## 4.1 Design system

The current interface is reported to use:

-   Material 3.
-   Indigo primary colour and cyan secondary accents.
-   Light and dark themes.
-   Inter typography with bundled font files.
-   Rounded cards and consistent spacing.
-   Responsive navigation.
-   Desktop sidebar and mobile/tablet navigation bar or drawer.

The interface should remain clean and task-focused. Avoid excessive
decoration, unnecessary animations, or charts that do not help users
make decisions.

### Design principles

1.  Keep the most common action easy to find.
2.  Use plain language rather than technical database terminology.
3.  Make complaint status visually clear.
4.  Show loading, empty, error, and success states.
5.  Keep student and administrator navigation separate.
6.  Provide clear confirmation for important actions.
7.  Make destructive or irreversible actions difficult to trigger
    accidentally.
8.  Do not display fake statistics or fake history.

## 4.2 Student module

### A. Student dashboard

Purpose: give the student a quick overview of their reports.

Expected content:

-   Personalised welcome.
-   Summary cards for complaint counts.
-   Recent complaints.
-   Category shortcuts.
-   Report an Issue action.
-   Navigation to history and profile.

Typical dashboard cards:

  Card          Meaning
  ------------- ---------------------------------------------
  Total         Total complaints submitted by this student.
  Pending       Complaints waiting for review.
  In Progress   Complaints currently being handled.
  Resolved      Complaints marked resolved.

These values must be calculated from the authenticated student's
records.

### B. Report an Issue

Purpose: submit a new campus complaint.

Recommended form fields:

  -----------------------------------------------------------------------
  Field                   Required?               Description
  ----------------------- ----------------------- -----------------------
  Title                   Yes                     Short and specific
                                                  issue title.

  Category                Yes                     Select from approved
                                                  categories.

  Building/location       Yes                     Campus location.

  Room number             No                      More precise location,
                                                  if applicable.

  Description             Yes                     Explain what happened
                                                  and what needs
                                                  attention.

  Image                   Not currently enabled   Do not show as an
                                                  active upload feature
                                                  until implemented.
  -----------------------------------------------------------------------

Suggested student workflow:

1.  Open **Report an Issue**.
2.  Enter a clear title.
3.  Select the closest category.
4.  Enter building/location.
5.  Add a room number if useful.
6.  Describe the issue.
7.  Review the information.
8.  Submit once.
9.  Save the returned complaint reference.
10. Open **Track** to view progress.

Good complaint example:

-   Title: Wi-Fi unavailable in Reading Hall.
-   Category: Internet/Wi-Fi.
-   Location: Central Library.
-   Room: Reading Hall.
-   Description: "The campus Wi-Fi is not connecting to student devices
    in the reading hall. The issue has continued during study hours."

Avoid entering passwords, personal sensitive information, or unrelated
details in a complaint.

### C. My Complaints / History

Purpose: show the student's previous reports.

Useful controls:

-   Search by title/reference.
-   Filter by status.
-   Filter by category.
-   Filter by location.
-   Filter by date.
-   Sort by newest or oldest.
-   Navigate between pages.

Each complaint row/card should show:

-   Reference.
-   Title.
-   Category.
-   Location.
-   Current status.
-   Submitted date.
-   Last updated date.
-   Open/Track action.

### D. Complaint tracking

Purpose: explain what is happening to a complaint.

Suggested stages:

  Stage         Meaning
  ------------- -------------------------------------
  Submitted     The report has been received.
  Reviewed      An administrator has reviewed it.
  In Progress   Work is being carried out.
  Resolved      The issue has been marked resolved.

The displayed progress must be based on actual status/history records. A
stage should not be shown as completed merely because time has passed.

The detail view should show resolution remarks where available.

### E. Student profile

Expected information:

-   Display name.
-   Account email, where appropriate.
-   Role.
-   Account/session state.
-   Sign-out action.

The current profile screen needs to be connected to the real backend
profile rather than preview text.

### F. Student settings

Possible settings:

-   Theme preference.
-   Notification preference.
-   Account options.

Notification toggles must not imply that email or push delivery is
active until the notification service is implemented.

## 4.3 Administrator module

### A. Administrator dashboard

Purpose: give administrators a view of the campus complaint workload.

Expected KPI cards:

1.  Total complaints.
2.  Pending.
3.  In Progress.
4.  Resolved.
5.  Submitted Today.
6.  Awaiting Attention.

Expected visual sections:

-   Status distribution.
-   Category distribution.
-   Location distribution.
-   Fourteen-day trend.
-   Recent administrative activity.
-   Recent complaints.

Every statistic must come from backend data. The dashboard should define
whether "today" uses the campus timezone or UTC.

### B. All complaints / issue management

Purpose: search and manage campus-wide complaints.

Recommended filters:

-   Search text.
-   Status.
-   Category.
-   Location.
-   Date range.
-   Assigned/unassigned.
-   Specific administrator.

Desktop table may show:

-   Complaint ID.
-   Title.
-   Student display name.
-   Category.
-   Location.
-   Submission date.
-   Assigned administrator.
-   Status.
-   Actions.

Mobile should use readable cards rather than forcing a wide table onto a
small screen.

### C. Resolution queue

Purpose: help administrators focus on work that needs action.

Useful queue views:

-   Open.
-   Unassigned.
-   Assigned to an administrator.
-   In Progress.
-   Awaiting attention.
-   Resolved/reopened, where appropriate.

**Known implementation gap:** The current resolution screen was reported
to filter only the currently loaded 20-item page. It should use backend
filters so that older records are not hidden from the queue.

### D. Assignment

Administrator workflow:

1.  Open a complaint.
2.  Review title, description, category, and location.
3.  Select an authorised administrator.
4.  Confirm assignment.
5.  Check that the assignment is reflected in the complaint and activity
    history.

Administrators should be able to reassign or unassign according to
permissions.

The backend must verify the target account's administrator role.

### E. Status management

The application should present only valid next actions.

Example conceptual workflow:

``` text
Pending
   |
   v
Reviewed
   |
   v
In Progress
   |
   v
Resolved
   |
   +---- Reopen (if permitted) ----> In Progress
```

The exact transition matrix must be defined in backend business rules.
The user interface must not offer transitions that the backend will
reject.

When resolving:

1.  Select the resolved status.
2.  Enter meaningful resolution remarks.
3.  Confirm.
4.  The backend validates the transition and remarks.
5.  The status and audit history are stored consistently.

### F. Remarks and audit history

Administrators should be able to add appropriate remarks and review the
timeline.

A history entry should identify:

-   What changed.
-   When it changed.
-   Who made the change, where available.
-   The relevant remarks.

Do not edit or delete history records casually. Audit records are
important for accountability.

### G. Reports and analytics

Expected reports:

-   Total complaint volume.
-   Resolution rate.
-   Average resolution time.
-   Unassigned complaints.
-   Status breakdown.
-   Category breakdown.
-   Location breakdown.
-   Daily trend.

Future improvements may include date-range export, CSV/PDF reports, and
comparisons between periods. These should be added only with clear
definitions and access controls.

### H. Administrator profile

Expected:

-   Display name.
-   Account email, where appropriate.
-   Administrator role.
-   Sign-out.
-   Profile update, if supported.

Administrator role changes must be performed through an authorised
server-side process, not a normal profile field.

------------------------------------------------------------------------

# 5. Complaint lifecycle and operating procedure

## 5.1 Standard lifecycle

1.  Student submits an issue.
2.  Server validates and stores the complaint.
3.  Complaint receives its reference and initial status.
4.  Administrator reviews the queue.
5.  Administrator assigns the issue if required.
6.  Responsible administrator updates progress.
7.  Administrator adds resolution remarks.
8.  Complaint is marked resolved.
9.  Student can view the final status and history.

## 5.2 Suggested operational responsibilities

  -----------------------------------------------------------------------
  Activity                              Student             Administrator
  ------------------- ------------------------- -------------------------
  Submit complaint                          Yes         If policy permits

  View own complaint                        Yes   Yes, within admin scope

  View all complaints                        No                       Yes

  Assign complaint                           No                       Yes

  Change                                     No                       Yes
  administrative                                
  status                                        

  Add resolution                             No                       Yes
  remarks                                       

  View own history                          Yes   Yes, within admin scope

  View campus                                No                       Yes
  analytics                                     

  Manage                                     No         Only specifically
  administrator roles                                     authorised role
                                                  manager/system operator
  -----------------------------------------------------------------------

## 5.3 Recommended service-level targets

These are suggested operational targets, not current system guarantees.

  -----------------------------------------------------------------------
  Priority                Example                 Suggested first review
  ----------------------- ----------------------- -----------------------
  Critical                Safety or major campus  Immediately under
                          service interruption    campus policy

  High                    Major classroom/lab     Within 1 working day
                          disruption              

  Normal                  Standard maintenance or Within 2 working days
                          connectivity issue      

  Low                     Minor improvement       Within 5 working days
                          request                 
  -----------------------------------------------------------------------

The institution should approve its own priorities, escalation process,
holidays, and working-hour definitions before these targets are used
operationally.

------------------------------------------------------------------------

# 6. Implementation guide for developers

## 6.1 Development prerequisites

Install and verify:

-   Git.
-   Flutter SDK.
-   Dart SDK compatible with the project's Flutter release.
-   Serverpod CLI matching the project's Serverpod version.
-   Android Studio/Android SDK for Android builds.
-   Chrome for Flutter Web.
-   A supported PostgreSQL environment.
-   An editor such as VS Code or Google Antigravity.

The audited baseline was:

``` text
Flutter:          3.50.3
Dart:             3.14.3
Serverpod CLI:    4.2.0
Serverpod:        4.2.0
Docker:           29.10.1
```

Use the versions pinned by the project. Do not run broad dependency
upgrades as a routine troubleshooting step.

## 6.2 Clone the repository

``` powershell
git clone https://github.com/jeeveshpara/campusfix.git
cd campusfix
```

If the repository folder contains a workspace with a different name, use
the actual cloned folder.

Check Git state:

``` powershell
git status --short
git branch --show-current
git remote -v
```

Do not reset or clean the repository to make it look tidy. Review and
preserve existing changes.

## 6.3 Resolve dependencies

From the workspace root, use the package manager/workspace instructions
already present in the repository.

For individual packages, use the commands appropriate to their
directory, for example:

``` powershell
cd hello_serverpod_server
dart pub get
```

Then resolve the Flutter application and client packages as required by
the workspace.

Avoid dependency upgrades unless a specific compatibility issue has been
identified.

## 6.4 Local configuration and secrets

The server uses configuration files under:

``` text
hello_serverpod_server/config/
```

Typical files include:

-   `development.yaml`
-   `passwords.yaml`
-   `production.yaml`

`passwords.yaml` must remain local and ignored by Git.

The audit reported that the local file currently has only the
development database key. Authentication requires additional secrets,
including:

-   JWT refresh-token hash pepper.
-   JWT HMAC signing private key.
-   Email IDP secret hash pepper.
-   Optional administrator email allowlist.
-   Test environment configuration for integration tests.

Use the exact key names and structure required by the installed
Serverpod 4.2.0 package and the project's `JwtConfigFromPasswords` /
`EmailIdpConfigFromPasswords` configuration. Do not copy placeholder
values literally.

Generate strong random secrets locally. Do not paste them into chat,
source code, Git, screenshots, or issue reports.

The administrator allowlist must contain only addresses controlled by
the institution. Normal self-registration must not grant administrator
access.

## 6.5 Start the local backend

Follow the Serverpod 4.2.0 project instructions and current repository
scripts.

Before starting:

1.  Confirm the intended development configuration.
2.  Confirm the database path and port.
3.  Confirm local secrets exist.
4.  Confirm no other process is using the configured ports.
5.  Confirm you are not pointing to production.

The audited development database configuration was reported as:

``` yaml
database:
  host: localhost
  port: 8090
  name: hello_serverpod
  user: postgres
  dataPath: .serverpod/development/pgdata
```

This is a snapshot from the project audit. Check the current file before
relying on it.

Do not delete `.serverpod/development/pgdata` to solve a startup
problem.

## 6.6 Database migration workflow

**Migration application requires a separate review and explicit
approval.**

The project contains these reported migrations:

1.  `20261219112425389`
2.  `20261220235258397-campusfix-issues`
3.  `20261221202159079-campusfix-auth-fk-and-audit` --- pending
    approval/application at the time of the audit.

There are two different SQL artefacts to distinguish:

-   `migration.sql`: incremental migration intended to upgrade the
    existing schema.
-   `definition.sql` or a full-schema export: schema definition intended
    for fresh database creation/review, not to be blindly executed
    against an existing database.

Never run the full-schema export on an existing database containing
complaint records.

### Safe migration procedure

1.  Stop and identify the target environment.
2.  Confirm the current database and applied migration versions.
3.  Create a verified backup.
4.  Inspect the complete incremental SQL.
5.  Review all `ALTER`, `CREATE`, `DROP`, `DELETE`, `TRUNCATE`,
    constraints, indexes, and functions.
6.  Check nullable changes and legacy-row compatibility.
7.  Verify the migration registry.
8.  Obtain explicit approval from the database owner.
9.  Apply only the approved incremental migration using the appropriate
    Serverpod workflow.
10. Verify the schema and application behaviour.
11. Preserve the backup until restore and data integrity are confirmed.

Do not use this handbook as approval to apply the pending migration.

## 6.7 Generate Serverpod code

When a Serverpod model or endpoint declaration changes:

1.  Update the source declaration, such as the relevant `.spy.yaml`.
2.  Run the generation command supported by the installed Serverpod CLI.
3.  Review the generated diff.
4.  Do not hand-edit generated protocol/client/server files.
5.  Run formatting and analysis.
6.  Run relevant tests.

Generated code should always match the model declarations and endpoint
definitions.

## 6.8 Run Flutter Web locally

1.  Confirm the backend is running.
2.  Confirm the Flutter client's API URL points to the local backend.
3.  Confirm the browser can reach the backend.
4.  Start the Flutter Web application using the repository's normal run
    configuration.
5.  Test the student and administrator flows with appropriate test
    accounts.

The current configuration was reported to use:

``` json
{
  "apiUrl": "http://localhost:8080"
}
```

This is a local development URL only. It must not be used for a public
production deployment.

## 6.9 Android development

Before testing on a physical Android device:

-   Use a reachable backend address, not `localhost` on the phone.
-   Configure the development network appropriately.
-   Prefer HTTPS for non-local environments.
-   Avoid broad cleartext HTTP allowances in release builds.
-   Confirm permissions and Android application identity.
-   Test session storage and logout on a real device.

The audit reported that debug manifest cleartext traffic is enabled for
development. Do not carry insecure development settings into production.

------------------------------------------------------------------------

# 7. Testing strategy and quality assurance

## 7.1 Test levels

### Unit tests

Test small pieces independently:

-   Input validation.
-   Category validation.
-   Status transition rules.
-   Statistics calculations.
-   Controller state.
-   Duplicate submission handling.
-   Formatting and display helpers.

### Widget tests

Test UI behaviour:

-   Student dashboard.
-   Complaint form validation.
-   History filters.
-   Tracking display.
-   Admin dashboard.
-   Admin table/cards.
-   Navigation and role restrictions.
-   Loading, error, and empty states.

### Integration tests

Test real components together:

-   Authentication and token lifecycle.
-   Student complaint creation.
-   Student ownership checks.
-   Complaint detail retrieval.
-   Administrator assignment.
-   Status changes and remarks.
-   Audit history persistence.
-   Database foreign keys and deletion behaviour.

### End-to-end tests

Test a complete user journey in a controlled environment:

1.  Register a student.
2.  Verify the account.
3.  Sign in.
4.  Submit a complaint.
5.  Confirm the complaint is stored.
6.  Sign out.
7.  Sign in as an administrator.
8.  Find and assign the complaint.
9.  Update its status.
10. Resolve it with remarks.
11. Sign in as the student.
12. Confirm the final status and history are visible.

Do not run this flow against production test data without an approved
test plan.

## 7.2 Test cases

  -----------------------------------------------------------------------
  ID                      Test                    Expected result
  ----------------------- ----------------------- -----------------------
  TC-01                   Submit valid complaint  Complaint stored and
                                                  reference returned.

  TC-02                   Submit without title    Validation error.

  TC-03                   Submit invalid category Request rejected.

  TC-04                   Submit while            Authentication
                          unauthenticated         required.

  TC-05                   Student lists           Only own complaints
                          complaints              returned.

  TC-06                   Student requests        Access denied or not
                          another user's          found, according to
                          complaint               policy.

  TC-07                   Student calls admin     Access denied.
                          endpoint                

  TC-08                   Admin assigns to valid  Assignment stored and
                          admin                   history recorded.

  TC-09                   Admin assigns to        Request rejected.
                          student                 

  TC-10                   Resolve without remarks Validation error.

  TC-11                   Resolve with valid      Status and history
                          remarks                 stored.

  TC-12                   Invalid status          Request rejected.
                          transition              

  TC-13                   Add remark to           Request rejected;
                          soft-deleted complaint  requires missing guards
                                                  to be implemented.

  TC-14                   Refresh Web after login Session restored once
                                                  persistent auth is
                                                  implemented.

  TC-15                   Restart Android after   Session restored once
                          login                   secure persistent auth
                                                  is implemented.

  TC-16                   Logout                  Session/token
                                                  invalidated as
                                                  designed.

  TC-17                   Search old complaint in Backend search returns
                          admin queue             records beyond current
                                                  page.

  TC-18                   Open older activity     Complaint detail is
                          item                    fetched by ID.

  TC-19                   Database restart        Existing complaint
                                                  records remain
                                                  available.

  TC-20                   Restore database backup Application data is
                                                  recovered and verified.
  -----------------------------------------------------------------------

## 7.3 Latest reported verification results

The read-only audit reported:

  -----------------------------------------------------------------------
  Check                               Result
  ----------------------------------- -----------------------------------
  `dart analyze`                      Passed --- no issues.

  Formatting check                    Passed --- 77 files, zero changes.

  Server validation unit tests        Passed --- 5/5.

  Flutter unit/widget tests           Passed --- 11/11.

  Flutter Web release build           Previously passed; not rerun during
                                      the audit.

  Server integration tests            Blocked by missing test
                                      configuration/secrets and stopped
                                      PostgreSQL.

  Android debug APK                   Not built during the audit.

  Android release APK                 Not verified.

  Production deployment               Not completed.
  -----------------------------------------------------------------------

These are reported historical results. Re-run tests in the intended
development environment before a release.

## 7.4 Suggested safe verification commands

Run from the appropriate package/workspace directory and check the exit
code:

``` powershell
dart analyze
```

Formatting check without changing files:

``` powershell
dart format --output=none --set-exit-if-changed .
```

Flutter tests:

``` powershell
flutter test -r expanded
```

Server unit tests:

``` powershell
dart test test/campus_issue_validation_test.dart -r expanded
```

Integration tests only after the test database and secrets have been
configured:

``` powershell
dart test test/integration/campus_fix_integration_test.dart -r expanded
```

Web build:

``` powershell
flutter build web --no-pub --base-href /
```

Android debug build, when Android build prerequisites are installed:

``` powershell
flutter build apk --debug --no-pub
```

A successful build does not prove that authentication, database
migration, or live APIs work correctly.

------------------------------------------------------------------------

# 8. Authentication implementation plan

This is one of the most important unfinished areas.

## 8.1 Current reported state

-   Serverpod Auth Core and Auth IDP packages are present.
-   Server-side email IDP endpoints are reported as implemented.
-   Login, registration, and password-reset screens exist as UI
    previews.
-   Those screens do not yet call the real authentication methods.
-   The client uses `_InMemoryAuthSuccessStorage`.
-   Browser refresh or Android restart loses the in-memory session.
-   Web cookie authentication and allowed-origin configuration are not
    complete.
-   Android Keystore-backed persistence is not complete.
-   Logout and session restoration are not complete.
-   Production email delivery is not configured.

## 8.2 Required implementation

### Registration

1.  Student enters registration details.
2.  Flutter calls the real registration-start method.
3.  Backend validates the request.
4.  Verification code is delivered through the configured email
    provider.
5.  Student enters the code.
6.  Flutter calls code verification.
7.  Registration is completed.
8.  Backend creates the account with the default student role.
9.  Client receives the appropriate authentication state.
10. Student is routed to the student application.

### Login

1.  User enters email and password.
2.  Flutter calls the real email IDP login method.
3.  Backend validates credentials.
4.  Client receives authentication/session information.
5.  Client loads the authenticated profile.
6.  Application routes according to the verified server-side role.

### Password reset

1.  User enters account email.
2.  Backend starts password reset.
3.  Real email provider sends the code.
4.  User verifies the code.
5.  User enters a new password.
6.  Backend completes the reset.
7.  User signs in using the new password.

### Persistent sessions

Implement platform-appropriate session persistence using the supported
Serverpod 4.2.0 authentication APIs.

-   Web: configure the recommended cookie-based authentication approach,
    secure cookie settings, domain, and allowed origins.
-   Android: use an appropriate secure storage implementation backed by
    Android platform security.
-   Never store plaintext passwords.
-   Do not invent custom token persistence if the framework provides a
    supported mechanism.
-   Test expiration, refresh, logout, restart, and revocation.

Because these details are version-specific, consult the installed
Serverpod 4.2.0 API and documentation before implementation.

------------------------------------------------------------------------

# 9. Deployment guide --- Serverpod and Flutter

## 9.1 Deployment architecture

A production deployment normally contains:

``` text
Students / Administrators
          |
          | HTTPS
          v
Flutter Web Hosting / Android App
          |
          | HTTPS API
          v
Serverpod Backend Service
          |
          v
Managed PostgreSQL Database
          |
          +---- Backups
          +---- Monitoring
          +---- Logs
```

The Web frontend and Serverpod backend may be hosted separately. The
Android app connects to the public backend API.

## 9.2 Deployment prerequisites

Before production deployment:

-   Complete the pending database migration through an approved process.
-   Configure all production secrets.
-   Configure a production database.
-   Configure a real email provider.
-   Configure public HTTPS domains.
-   Configure Serverpod auth cookies and allowed origins for Web.
-   Configure CORS/origin behaviour according to the Serverpod version.
-   Set the correct public API URL in the Flutter app.
-   Configure production logging and monitoring.
-   Configure backups and test restore.
-   Configure Android application ID and release signing.
-   Complete integration and end-to-end tests.
-   Remove development-only configuration and credentials.
-   Review privacy, retention, and access policies with the institution.

## 9.3 Serverpod deployment

Use the official deployment workflow supported by the project's
Serverpod version and the selected hosting provider.

General process:

1.  Choose a supported Serverpod hosting target.
2.  Create the production environment.
3.  Provision PostgreSQL.
4.  Configure production environment variables/secrets.
5.  Configure database connectivity and TLS as required.
6.  Configure the public Serverpod API domain.
7.  Configure auth cookie/domain/origin settings.
8.  Configure email delivery.
9.  Deploy the backend.
10. Apply only the reviewed and approved production migrations.
11. Verify health checks and logs.
12. Run smoke tests using controlled test accounts.
13. Confirm backups and restoration procedures.

Do not assume that a local Serverpod Cloud project ID or `scloud.yaml`
belongs to the CampusFix project. Verify ownership and deployment target
before using any cloud deployment command.

## 9.4 Production configuration checklist

The audit found that `production.yaml` still contains placeholder
domains such as `examplepod.com`, a localhost database host, and
commented authentication cookie/allowed-origin configuration.

These must be replaced with real environment-specific values.

  Setting                     Production requirement
  --------------------------- -----------------------------------------------------
  Database host               Actual production database endpoint.
  Database credentials        Secret manager/environment secrets.
  JWT signing key             Strong private secret.
  Refresh-token hash pepper   Strong private secret.
  Email IDP secret            Strong private secret.
  Email provider              Real SMTP/API delivery provider.
  Public API domain           Real HTTPS domain.
  Auth cookie                 Secure production configuration.
  Allowed origins             Exact trusted frontend origins.
  Logging                     No passwords, tokens, or unnecessary personal data.
  Backups                     Scheduled and restore-tested.

Do not put production secrets in Git or this documentation.

## 9.5 Flutter Web deployment

General process:

1.  Set the production API URL.
2.  Confirm HTTPS backend access.
3.  Configure the Web authentication cookie/origin approach.
4.  Build the Web release.
5.  Host the generated Flutter Web output on a supported static
    host/CDN.
6.  Configure the correct base path and fallback routing.
7.  Configure HTTPS and trusted domains.
8.  Test login, refresh, logout, and complaint workflows in a real
    browser.
9.  Confirm that the Web application does not point to localhost.

Example build command:

``` powershell
flutter build web --release --base-href /
```

The actual base path may differ depending on the hosting domain and
route configuration.

## 9.6 Android deployment

Before a release build:

-   Set a unique application ID.
-   Configure release signing securely.
-   Keep signing keys and passwords out of Git.
-   Use the production HTTPS API URL.
-   Remove development-only cleartext allowances.
-   Test on supported Android versions and physical devices.
-   Verify authentication persistence and logout.
-   Verify app permissions and privacy disclosures.
-   Build and test a signed release APK/AAB.

The audit reported that the current release Gradle configuration still
uses debug signing and contains a TODO for the application ID. This is
not ready for production distribution.

## 9.7 Backups and disaster recovery

Recommended minimum policy:

1.  Schedule database backups.
2.  Encrypt backup storage.
3.  Restrict backup access.
4.  Retain backups according to institutional policy.
5.  Monitor backup job success.
6.  Test restoration periodically.
7.  Document recovery time and recovery point objectives.
8.  Keep a record of schema migrations and release versions.

A backup is not proven useful until a restore has been tested.

## 9.8 Monitoring and operations

Monitor:

-   Backend availability.
-   API error rate.
-   Request latency.
-   Database connectivity.
-   Database storage.
-   Failed authentication attempts.
-   Email delivery failures.
-   Migration failures.
-   Backup status.
-   Unexpected spikes in complaint submissions.

Logs should be useful for troubleshooting without exposing credentials,
access tokens, or unnecessary student information.

------------------------------------------------------------------------

# 10. Known gaps and recommended roadmap

The following work was identified in the latest audit. Recheck each item
against the current code before implementation.

## Priority 1 --- Database and backend verification

1.  Review the complete incremental migration SQL.
2.  Confirm database backup and restore.
3.  Configure local JWT and email IDP secrets.
4.  Configure a test database.
5.  Run the Serverpod integration tests.
6.  Approve and apply the development migration only after review.
7.  Verify actual database schema and foreign keys.
8.  Add `deletedAt` guards to assignment, status update, and remark
    operations.

## Priority 2 --- Authentication (M6)

1.  Connect login UI to real email IDP login.
2.  Connect registration UI to registration and verification.
3.  Implement password-reset verification and completion.
4.  Replace in-memory session storage with supported persistent storage.
5.  Implement session restoration.
6.  Implement logout and token/session revocation.
7.  Handle expired sessions and unauthorised navigation.
8.  Route users based on the backend profile/role.
9.  Connect ProfileScreen to real profile data.
10. Configure production email delivery.

## Priority 3 --- Student experience

1.  Improve sequential duplicate-submission protection.
2.  Fetch complaint details by ID from the backend rather than relying
    only on loaded records.
3.  Verify filters and pagination against large datasets.
4.  Confirm ownership checks using integration tests.
5.  Add image uploads only after storage, size limits, file validation,
    and access control are designed.

## Priority 4 --- Administrator experience

1.  Move resolution queue filters to the backend.
2.  Trigger server-side search/filter requests when filters are applied.
3.  Show only valid status transitions in the UI.
4.  Fetch activity-linked complaints by ID.
5.  Improve administrator display-name fallback.
6.  Verify assignment and role enforcement with real database
    integration tests.

## Priority 5 --- Production readiness (M7)

1.  Replace production placeholder domains.
2.  Configure production database and secrets.
3.  Configure auth cookies and allowed origins.
4.  Configure real email delivery.
5.  Configure HTTPS.
6.  Set Android application ID and release signing.
7.  Build and test Web and Android releases.
8.  Document backup/recovery.
9.  Complete security review.
10. Run end-to-end smoke tests.
11. Update README and remove stale starter-repository instructions.

------------------------------------------------------------------------

# 11. User guides

## 11.1 Student quick-start guide

1.  Open the CampusFix website or Android app.
2.  Register with the institution-approved account details.
3.  Verify the account if email verification is enabled.
4.  Sign in.
5.  Review the student dashboard.
6.  Select **Report an Issue**.
7.  Enter the issue title, category, location, and description.
8.  Submit the complaint.
9.  Save the complaint reference.
10. Open **My Complaints** or **Track** to see progress.
11. Review administrator updates and resolution remarks.
12. Sign out when finished, especially on a shared device.

### Tips for students

-   Use a clear, specific title.
-   Select the most relevant category.
-   Mention the exact building and room where possible.
-   Describe the problem, not assumptions about who caused it.
-   Do not submit the same issue repeatedly.
-   Do not include passwords or sensitive personal information.
-   Use the complaint reference when contacting campus support.

## 11.2 Administrator quick-start guide

1.  Sign in using an account granted administrator access by the
    institution.
2.  Open the administrator dashboard.
3.  Review Pending and Awaiting Attention counts.
4.  Open the complaint queue.
5.  Search or filter the complaints.
6.  Open a complaint and review its details.
7.  Assign it to an authorised administrator.
8.  Update its status as work progresses.
9.  Add meaningful remarks.
10. When resolved, enter resolution remarks and confirm.
11. Check the audit history.
12. Review reports to identify recurring issues.

### Tips for administrators

-   Do not resolve a complaint before work is complete.
-   Keep remarks factual and useful.
-   Assign work to the correct authorised person.
-   Avoid including unnecessary student personal information in remarks.
-   Do not bypass the status workflow.
-   Use reports to identify recurring infrastructure problems.
-   Follow the institution's escalation policy for urgent issues.

## 11.3 System operator quick-start guide

1.  Verify the deployment environment.
2.  Verify database availability and backups.
3.  Check backend health and logs.
4.  Confirm production secrets are configured.
5.  Confirm email delivery.
6.  Verify that the correct frontend and API domains are active.
7.  Check that only authorised accounts have administrator access.
8.  Monitor failures and storage.
9.  Follow the approved migration and release process.
10. Test recovery procedures periodically.

------------------------------------------------------------------------

# 12. Glossary

  -----------------------------------------------------------------------
  Term                                Simple meaning
  ----------------------------------- -----------------------------------
  Campus issue                        A problem reported about campus
                                      facilities or services.

  Complaint                           A recorded issue submitted through
                                      CampusFix.

  Reference ID                        Identifier used to locate a
                                      complaint.

  Student                             User who reports and tracks their
                                      own issues.

  Administrator                       Authorised user who manages campus
                                      complaints.

  Endpoint                            Backend method that performs an
                                      operation.

  API                                 A defined way for the Flutter app
                                      to communicate with the backend.

  Authentication                      Checking who the user is.

  Authorisation                       Checking what the user is allowed
                                      to do.

  Role                                Permission category such as student
                                      or administrator.

  JWT                                 A signed token format used in
                                      authentication systems.

  Session                             The authenticated state associated
                                      with a user.

  ORM                                 A tool for working with database
                                      records through application
                                      objects.

  Migration                           A versioned change to the database
                                      structure.

  Foreign key                         A database rule linking related
                                      records.

  Soft delete                         Marking a record as deleted without
                                      immediately removing it.

  Audit history                       Records describing important
                                      changes and who made them.

  Pagination                          Dividing a large list into smaller
                                      pages.

  KPI                                 Key Performance Indicator; a
                                      summary measurement.

  Deployment                          Releasing the application to a
                                      server or hosting platform.

  Smoke test                          A short test to confirm that the
                                      main deployed functions work.

  Rollback                            Returning to a previous
                                      application/database version using
                                      an approved recovery procedure.
  -----------------------------------------------------------------------

------------------------------------------------------------------------

# 13. Project acceptance checklist

Use this checklist before declaring CampusFix complete.

## Product and UI

-   [ ] Student and administrator workflows are documented.
-   [ ] All screens use real data where required.
-   [ ] Empty, loading, success, and error states work.
-   [ ] Responsive Web and Android layouts are tested.
-   [ ] Profile and settings screens reflect actual capabilities.
-   [ ] No preview labels or fake production data remain.

## Authentication and security

-   [ ] Registration works end-to-end.
-   [ ] Email verification works with a real provider.
-   [ ] Login works end-to-end.
-   [ ] Password reset works end-to-end.
-   [ ] Student role is assigned by the backend.
-   [ ] Administrator access is controlled server-side.
-   [ ] Session restoration works on Web.
-   [ ] Secure session persistence works on Android.
-   [ ] Logout and session revocation work.
-   [ ] Student ownership checks pass integration tests.
-   [ ] Administrative endpoints reject unauthorised users.
-   [ ] Secrets are not committed or logged.

## Complaint management

-   [ ] Complaint submission persists in PostgreSQL.
-   [ ] Student history shows only the student's own records.
-   [ ] Search and filters work across all relevant records.
-   [ ] Complaint detail can be fetched directly by identifier.
-   [ ] Assignment and reassignment work.
-   [ ] Invalid status transitions are rejected.
-   [ ] Resolution remarks are required.
-   [ ] Audit history is transactionally consistent.
-   [ ] Soft-deleted records cannot be modified through normal
    operations.

## Database

-   [ ] Incremental migration has been reviewed.
-   [ ] Backup has been created and restore tested.
-   [ ] Migration has explicit approval.
-   [ ] Migration has been applied to the intended environment.
-   [ ] Actual schema and foreign keys have been verified.
-   [ ] Existing complaint records remain intact.
-   [ ] Indexes and query performance have been checked.

## Testing and deployment

-   [ ] Static analysis passes.
-   [ ] Formatting check passes.
-   [ ] Server unit tests pass.
-   [ ] Flutter unit/widget tests pass.
-   [ ] Server integration tests pass.
-   [ ] End-to-end student workflow passes.
-   [ ] End-to-end administrator workflow passes.
-   [ ] Web release build passes.
-   [ ] Android release build is signed correctly.
-   [ ] Production API URL and HTTPS work.
-   [ ] Production email delivery works.
-   [ ] Monitoring and backup alerts are configured.
-   [ ] Recovery procedure is documented and tested.

------------------------------------------------------------------------

# 14. Current project status --- 22 December 2026

This section records the latest reported audit snapshot. Update it after
each approved milestone.

  -----------------------------------------------------------------------
  Milestone               Scope                   Reported status
  ----------------------- ----------------------- -----------------------
  M1                      Architecture and        Completed
                          project analysis        

  M2                      UI/UX foundation        Partially implemented

  M3                      Authentication,         Blocked pending
                          authorisation, database migration
                          migration, audit        approval/application
                          history                 and live integration

  M4                      Student module          Partially implemented

  M5                      Administrator module    Partially implemented

  M6                      Authentication UI and   Partially implemented;
                          persistent sessions     core wiring/storage not
                                                  complete

  M7                      Integration, testing,   Blocked
                          security, deployment    
                          readiness               
  -----------------------------------------------------------------------

### Reported verification snapshot

-   `dart analyze`: passed, no issues reported.
-   Formatting check: passed, 77 files, no changes.
-   Server validation tests: 5/5 passed.
-   Flutter unit/widget tests: 11/11 passed.
-   Flutter Web release build: previously passed; not rerun during the
    latest audit.
-   Server integration tests: blocked by missing test
    configuration/secrets and stopped PostgreSQL.
-   Android APK: not built during the audit.
-   Production deployment: not completed.

### Important pending migration

`20261221202159079-campusfix-auth-fk-and-audit`

-   Reported as pending.
-   Not approved for execution in this document.
-   Do not execute the full-schema export against the existing
    development database.
-   Review the actual incremental `migration.sql` separately.
-   Confirm backup, environment, migration state, and approval before
    applying it.

### Current overall verdict

CampusFix has a substantial working foundation, including the Flutter
UI, Serverpod backend logic, student and administrator modules, and
automated test coverage.

It should **not yet be described as production-ready**. The most
important remaining work is:

1.  Complete the database migration review and controlled integration
    verification.
2.  Finish real Flutter authentication and persistent sessions.
3.  Close the identified student/admin workflow gaps.
4.  Complete production configuration, email, HTTPS, Android signing,
    backups, and end-to-end testing.

------------------------------------------------------------------------

# 15. Change log

  -----------------------------------------------------------------------
  Version                 Date                    Change
  ----------------------- ----------------------- -----------------------
  1.0                     22 Dec 2026             Initial consolidated
                                                  SRS, architecture, user
                                                  guide, testing,
                                                  deployment, and
                                                  implementation-status
                                                  document.

  -----------------------------------------------------------------------

------------------------------------------------------------------------

## Document maintenance

Update this document whenever an approved change affects:

-   Product scope or user roles.
-   Complaint fields or status workflow.
-   API endpoints or database schema.
-   Authentication and authorisation.
-   UI navigation or module behaviour.
-   Test strategy or acceptance criteria.
-   Hosting, domains, secrets, or deployment.
-   Operational procedures or backup policy.

For each update, record the date, version, changed sections, and
implementation status. Keep the documentation aligned with the actual
code and deployed system.

## Follow-up verification — 23 December 2026

Version 1.1 addresses the complaint workflow portions of sections 10 and 14.

- Resolution queue views now filter on the server before pagination and have
  their own page controls. The assigned view includes resolved complaints.
- Complaint ID tracking and admin activity links fetch details directly.
- Admin dashboard recent complaints use a separate, unfiltered query.
- Status choices follow the available transitions. Immediate repeat submissions
  are blocked in the current app session for 30 seconds.
- Admin complaint search also matches category and numeric complaint IDs.

Verification passed for Dart analysis, formatting, 15 Flutter tests, five
server validation tests, the Flutter web build, and an Android debug APK build.
Serverpod code was regenerated from the endpoint source.

Live database integration and runner log checks remain unverified in this
session because the Serverpod MCP tools were unavailable. No migration was
applied. Persistent sessions, production configuration, deployment, and
end-to-end verification remain outstanding. Student lists still load the
student's complete complaint set before displaying local pages.

## Milestone 4 — Student module follow-up

The student experience now includes the dashboard summary and recent
complaints, responsive complaint submission, searchable and filterable
complaint history, local page sizing for large rendered lists, complaint
details, and backend-backed tracking history. Submission validation covers
title, description, building/location, category selection, loading/error
states, success feedback, optional room composition, and immediate repeat
submission protection.

Tracking cards fetch each complaint's detail record before displaying the
visual stepper and recorded status-history entries. Missing history is shown
as an explicit backend response state instead of an invented timeline.

Verification completed with Dart formatting, Dart analysis, and the Flutter
test suite. Sixteen tests passed, and the opt-in visual capture test also
passed when run explicitly. Image attachments remain unavailable until an
approved storage endpoint and schema contract exist. Student list paging
remains client-side after the authenticated student endpoint returns the
scoped complaint set.
