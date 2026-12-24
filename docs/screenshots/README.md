# CampusFix UI previews

The images in this folder are rendered from the real Flutter screens using
clearly fictional, test-only complaint fixtures. They are design previews and
do not represent production records or authenticated production workflows.

| Screen | Screenshot |
| --- | --- |
| Student dashboard | [Light](preview_student_dashboard.png) · [Dark](preview_student_dashboard_dark.png) · [Mobile](preview_mobile_dashboard.png) |
| Submit complaint | [Form](preview_submit_complaint.png) |
| My complaints | [History](preview_my_complaints.png) |
| Complaint details | [Details and status history](preview_complaint_detail.png) |
| Complaint tracking | [Tracking](preview_complaint_tracking.png) |
| Admin dashboard | [Overview](preview_admin_dashboard.png) |
| All complaints | [Admin table](preview_admin_complaints.png) |
| Resolution | [Assignment and status workspace](preview_admin_resolution.png) |
| Analytics | [Reports](preview_admin_analytics.png) |
| Role landing | [Workspace selection](preview_role_landing.png) |
| Login UI | [Preview screen](preview_login.png) |
| Registration UI | [Preview screen](preview_registration.png) |
| Forgot password UI | [Preview screen](preview_forgot_password.png) |
| Profile | [Profile screen](preview_profile.png) |
| Settings | [Preferences](preview_settings.png) |

Regenerate the previews from the hello_serverpod_flutter directory.

~~~sh
flutter test --no-pub --dart-define=CAPTURE_UI=true test/ui_preview_capture_test.dart
~~~

The capture test is skipped in the normal test suite. No authentication flow,
database schema, generated Serverpod file, or deployment is changed by it.
