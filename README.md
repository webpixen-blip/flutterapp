# POS Mobile App (Flutter)

Multi-tenant POS mobile client that connects to your existing Firebase backend
(project: `luminous-smithy-498007-m1`). Staff sign in with accounts created via
your invite-token flow — there is no self-signup in this app.

## Architecture

- **Tenant isolation**: `businessId` and `role` are read from Firebase Auth
  **Custom Claims** (never from client input), set by your Cloud Function when
  a staff member registers via invite token. See `lib/providers/app_state.dart`.
- **Firestore paths**: everything is scoped under `businesses/{businessId}/...`
  in `lib/services/firestore_service.dart`. This mirrors your Security Rules —
  the client path scoping is a UX convenience, the Rules are the real
  enforcement boundary.
- **Roles**: `owner` / `manager` get Inventory management, Staff, and Reports
  tabs. `cashier` only sees the Sell (POS) and Inventory (read-only) tabs.

## Firestore schema this app expects

```
businesses/{businessId}/products/{productId}
  { name, price, stock, category, imageUrl }

businesses/{businessId}/sales/{saleId}
  { items: [{productId, name, price, quantity}], total, cashierId, cashierName, createdAt }

businesses/{businessId}/staff/{staffId}
  { name, email, role, active }
```

Adjust `lib/models/*.dart` and `lib/services/firestore_service.dart` if your
actual field names differ.

## Setup

1. Install Flutter SDK (3.24+) if you haven't already.
2. From this project folder:
   ```bash
   flutter pub get
   ```
3. Wire up real Firebase config (replaces the placeholder in `firebase_options.dart`):
   ```bash
   dart pub global activate flutterfire_cli
   flutterfire configure --project=luminous-smithy-498007-m1
   ```
4. Make sure your Cloud Function that finalizes invite-token registration sets
   custom claims, e.g.:
   ```js
   await admin.auth().setCustomUserClaims(uid, { businessId, role });
   ```
   Without this claim, the app will show an error screen after login instead
   of the dashboard (see `_Root` in `lib/main.dart`).
5. Run it:
   ```bash
   flutter run
   ```

## What's included

- Email/password login (`login_screen.dart`)
- POS / checkout screen with product grid + cart, writes a `sales` doc and
  decrements stock in a single batch (`pos_screen.dart`)
- Inventory list + add/edit product, manager-only (`inventory_screen.dart`)
- Staff list with active/inactive toggle, manager-only (`staff_screen.dart`)
- Basic reports: today / week / month totals (`reports_screen.dart`)

## What's not included (next steps)

- Barcode scanning
- Receipt printing
- Offline queueing for sales made without connectivity
- Push notifications (low stock alerts, etc.)

Let me know which of these you want next and I'll build it out.
