# CampusFix UI component inventory and screen plan

## Visual direction

Material 3 with indigo primary, cyan accents, neutral surfaces, Inter typography,
consistent spacing, rounded cards and visible focus states. Preserve the existing
light and dark themes and use responsive layouts across Web and Android.

## Component inventory

| Component | Existing location | Plan |
| --- | --- | --- |
| Color, type, spacing and radius tokens | `lib/core/theme/` | Extend the existing system |
| Branding and action panels | `lib/core/widgets/brand_widgets.dart` | Reuse and refine |
| Complaint cards and badges | `lib/core/widgets/` | Preserve status and category semantics |
| Metrics and reporting cards | `lib/core/widgets/stat_card.dart`, `features/admin/` | Align hierarchy and responsive sizing |
| Filter controls | `lib/core/widgets/issue_filter_bar.dart` | Preserve behavior and improve narrow layouts |
| Navigation shell | `lib/features/shell/` | Retain sidebar, top bar, drawer and bottom bar |
| Loading, empty and error views | `lib/core/widgets/state_views.dart` | Keep meaningful states consistent |

## Screen plan

| Area | Screens | Treatment |
| --- | --- | --- |
| Student | Dashboard, submit, history, detail, tracking | Clear primary action, readable metrics and timelines |
| Admin | Dashboard, all complaints, resolution, detail, reports | Scannable tables, queue actions and responsive cards |
| Shared | Profile, settings | Consistent sections and clear preview labels |
| Entry | Role landing, login, registration, forgot password | Visual consistency only; preserve existing behavior |

Use existing Serverpod data wherever available. Leave unavailable features
labelled as previews. This milestone does not change database models,
authentication behavior, generated code, or deployment.

## Implemented and captured

The shared Material 3 light and dark themes, responsive navigation, complaint
cards, filters, student/admin screens, and preview authentication screens are
preserved. The dashboard introduction and stat cards now use a more consistent
workspace hierarchy. A custom, offline-safe campus illustration is shared
between dashboards.

Seventeen screenshots are in docs/screenshots/. They use explicitly
test-only sample records. Regenerate them with the opt-in capture test
documented there.
