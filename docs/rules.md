**Objective:**
Build a **cross-platform Flutter app** to track personal expenses and budgets with basic analytics. This will test **Flutter widgets, state management, local storage, responsive UI, code structure, and testing**.

## Directory Structure (lib/)
- services/
- models/
- bloc/
- widgets/
- pages/
- styles/
- utils/

## Documentation & Automation
- Every system/module/service/widget must have a README.md following the template in `docs/systems/*`.
- Maintain a task log in `docs/task_log.md` and active context in `docs/context.md`.
- Services should keep local caches in sync on create/update/delete/reorder.

## Testing
- Add unit tests for BLoC logic 

## UI Components — Shared Widgets Only

To ensure consistency and production-quality UX, always use the shared widgets under `lib/widgets/`:

- Text inputs: `AppTextField` (`lib/widgets/app_text_field.dart`)
- Buttons: `PrimaryButton` (`lib/widgets/buttons/primary_button.dart`)
- Spacers: `AppHeightBox` and `AppWidthBox` (`lib/widgets/spacer.dart`)
- Border radii: `AppBorderRadius` (`lib/widgets/border_radius.dart`)
- Confirmation dialogs: `ConfirmDialog` (`lib/widgets/dialogs/confirm_dialog.dart`)

Do not use raw `TextField`, `ElevatedButton`, or naked `SizedBox` for spacing in app code. Use `AppTextField`, `PrimaryButton`, and `AppHeightBox/AppWidthBox` respectively. Avoid ad-hoc `BorderRadius.circular(...)` in widgets; prefer `AppBorderRadius` constants. If a use case is missing, extend the shared widget first, then adopt it across the app.

### Toasts — No Snackbars

- The overall project must use toasts for user messages (error, info, success) instead of snackbars.
- Use the shared `AppToast.show(context, type: ToastType, message: String)` from `lib/widgets/app_toast.dart`.
- Only UI layers (screens/widgets) may invoke `AppToast`. Services and BLoCs must never call it directly; they should emit states/errors/messages which the UI observes and then shows a toast.

## Screen File Structure — Composition-first

To keep screens maintainable and readable, follow this structure under `lib/pages/.../`:

- `feature_screen/`
  - `feature_screen.dart` — entry widget that wires components together
  - `components/` — folder containing small, focused widgets used by the screen

Example (Expense Screen):

- `lib/pages/expense/expense_screen/`
  - `expense_screen.dart`
  - `components/`
    - `expense_form.dart`
    - `expense_save_button.dart`

