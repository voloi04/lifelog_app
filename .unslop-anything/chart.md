# LifeLog Design & Brand Chart (`.unslop-anything/chart.md`)

## Core Brand Identity (Keep Unchanged)
- **Primary Brand Color**: Baby Blue (`#38BDF8` -> `#89CFF0`, Deep Sky `#0284C7`, Ink `#0F172A`).
- **Brand Logo**: `LifeLogBrandLogo` — Baby Blue rounded-square gradient with white rounded `L`, rising bar, and warm yellow dot (`#FEF08A`).
- **App Wallpapers**: Custom built-in pastel wallpapers + user-selected gallery wallpaper via `WallpaperController`.
- **Navigation Structure**: Keep the exact module order & floating dock + module hub (`Tổng quan`, `Ma trận`, `Nhật ký`, `Chỉ số`, `Khoảnh khắc`, `Lịch`, `Bạn bè`, `[Admin]`, `Thống kê`). Never move familiar user buttons without explicit approval.

## Top User Workflows
1. Daily quick actions: `+1` activity logging, checking off daily todos, maintaining RPG Streak.
2. Time & priority discipline: Eisenhower Matrix Q1–Q4 with custom minute reminders.
3. Long-term memory & reflection (2026–2040+): Daily ruled-notebook journal, sealed Future Letters, sectioned Permanent Notes, notebook-style Life Goals with H2 roadmap steps, HD Photo+Video Moments.
4. Focused social accountability: Close friends (`@username`), letters/activity suggestions, Discipline Challenge Groups with daily check-in proof.

## Intentional Exceptions (Not Slop)
- **HSV Full-Spectrum Color Picker** (`lib/widgets/color_picker_row.dart`): Rainbow spectrum gradients are functional UI controls requested by the user to choose any custom color.
- **Calendar Event Indicator Dots** (`lib/screens/calendar/calendar_tab.dart`): Small dots underneath calendar dates indicate real events, holidays, and starred days.
- **Chart Legend Dots** (`lib/screens/stats/stats_tab.dart`, `lib/screens/metrics/metrics_tab.dart`): Small colored dots map line/bar colors to their corresponding metrics/activities.
- **OS Push Notification Emojis** (`lib/services/notification_service.dart`): Android notification titles only accept plain text; emojis serve as visual category cues on the OS status bar.
- **Fixed Constant UI Grids/Chips**: 3x4 PIN keypad (`app_lock_gate.dart`), blood-type & gender presets (`personal_bio_sheet.dart`), 6 date presets (`future_mailbox_sheet.dart`).

## Quality Rules to Enforce
- Virtualize every user-growing list (journal entries, activity logs, friend lists, discipline groups, calendar events, admin inbox/accounts) using `ListView.builder` / `ListView.separated` for 10+ year scalability.
- Prefer neutral soft elevation shadows for regular cards (`AppTheme.cardShadows`) instead of neon colored glow shadows; reserve accent glow strictly for the brand logo and primary FAB.
- Prefer crisp Material vector icons over inline UI emojis inside widgets.
- Avoid purple/indigo AI-default gradients; stay anchored in LifeLog's Baby Blue, Sky, Emerald, Warm Amber, and Coral semantic palette.
