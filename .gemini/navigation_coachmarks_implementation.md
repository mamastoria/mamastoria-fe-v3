# Navigation Coachmarks Implementation

## Overview
Implemented a tutorial coachmarks feature that introduces users to the bottom navigation menu functions after completing the onboarding process.

## Changes Made

### 1. Added Tutorial Coach Mark Package
**File**: `pubspec.yaml`
- Added `tutorial_coach_mark: ^1.2.11` dependency

### 2. Updated AppNavigationBar Widget
**File**: `lib/widgets/molecules/app_navigation_bar.dart`
- Added optional `navItemKeys` parameter to accept GlobalKeys for each navigation item
- Modified the widget to assign GlobalKeys to navigation items for coachmark targeting

### 3. Enhanced Auth Provider
**File**: `lib/providers/authentication/auth_provider.dart`
- Added `shouldShowNavigationCoachmarks()` method to check if coachmarks should be shown
- Added `setNavigationCoachmarksShown()` method to mark coachmarks as shown
- Uses SharedPreferences to persist the state

### 4. Implemented Coachmarks in AppShell
**File**: `lib/core/router/shells/app_shell.dart`
- Converted AppShell from StatelessWidget to ConsumerStatefulWidget
- Created GlobalKeys for each navigation item:
  - `_createComicKey` - Buat Komik menu
  - `_topUpKey` - Top Up menu
  - `_notificationKey` - Notification menu
  - `_profileKey` - Profile menu
- Implemented `_checkAndShowCoachmarks()` to automatically show coachmarks after onboarding
- Created custom styled tooltips for each menu with:
  - **Buat Komik**: "Mulai berkarya, klik disini untuk membuat komik"
  - **Topup**: "Yuk topup, agar kamu bisa membuat komik dengan bebas"
  - **Notifikasi**: "Semua informasi pemberitahuan ada disini ya, mulai dari komisi, like, view, dan informasi lainnya"
  - **Profile**: "Dimenu ini kamu bisa edit profil, lihat komik buatanmu, cek komisi, penarikan hasil komisimu, informasi siapa saja followermu, history transaksi, dan list referal, dll"

## Features

### User Experience
1. **Automatic Display**: Coachmarks automatically appear after the user completes the post-login onboarding
2. **Next Button**: Each tooltip has a "Lanjut" (Next) button to proceed to the next menu
3. **Skip Option**: Users can skip the tutorial at any time with the "Lewati" button
4. **One-time Display**: Coachmarks only show once per user (tracked via SharedPreferences)
5. **Custom Styling**: Beautiful white cards with shadows, matching the app's design system

### Technical Details
- Uses `tutorial_coach_mark` package for the coachmark functionality
- GlobalKeys are used to target specific navigation items
- State is persisted using SharedPreferences with key `has_seen_navigation_coachmarks`
- Coachmarks are shown 500ms after the AppShell is built to ensure widgets are rendered
- Properly disposed when the widget is destroyed

## Flow
1. User completes login
2. User sees post-login onboarding (3 slides about commission, token usage, and packages)
3. User clicks "Mulai Sekarang" or "Lewati" to finish onboarding
4. User is navigated to home screen
5. AppShell checks if navigation coachmarks have been shown
6. If not shown, coachmarks automatically appear highlighting each navigation menu
7. User can navigate through the tutorial or skip it
8. State is saved to prevent showing again

## Testing
To test the coachmarks:
1. Clear app data or use a new user account
2. Complete the login and onboarding process
3. The coachmarks should automatically appear on the home screen
4. Navigate through each tooltip using the "Lanjut" button
5. Verify that coachmarks don't appear again on subsequent app launches

To reset and see coachmarks again:
- Clear SharedPreferences or set `has_seen_navigation_coachmarks` to `false`
