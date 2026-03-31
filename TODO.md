# Tenant Late Rent Penalty Implementation

## Steps (0/6 complete)

### 1. ✅ Add helpers to date_utils.dart (fixed lint)
- `computeUnpaidMonths`: Count tenant pending payments (# late months).
- `computeLateRentPenalty`: 1000 * months.

### 2. ✅ Update main_shell.dart _loadData()
- Added tenant late loop (uses tenantNow).
- Generates Late Rent Penalty for unpaid past day 5, scaled by pending payments count.
- Notifications for landlord (shared badge visible tenant too).
- Core logic complete.

### 3. ✅ Update home_screen.dart
- Landlord: Separate 'Landlord Penalties' & 'Late Rent Penalties' stats.
- Tenant: 'Late Penalty Due' card if self penalty >0.
- totalCollected excludes penalties.

### 4. ✅ Update other_screens.dart PaymentsScreen
- 'Landlord Penalty Charges' & new 'Late Rent Penalty Charges' sections.
- Lists with danger styling.

### 5. ✅ Update tenants_screen.dart
- Updated unpaid badge to 'Late Rent ⚠️'.
- Added late penalty badge if !rentPaid && DateTime.now().day >5.

### 6. Test & Complete
- flutter pub get && flutter run
- Mock date >5th, unpaid tenant (Alice) → penalties/notifs/stats appear on refresh.
- Update this TODO with progress.

**Priority**: Step 1-2 core logic, 3-5 UI.

