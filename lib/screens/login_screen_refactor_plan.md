Refactor Login Screen UI

1.  **Adjust Card Height**:

    - Target: `lib/screens/login_screen.dart`
    - Change: Remove `SizedBox(height: double.infinity)` and `LayoutBuilder` wrapper from the `bottomSheet` body.
    - Change: Use `SingleChildScrollView` containing a `Column` with `mainAxisSize: MainAxisSize.min` to ensure the bottom sheet only takes up as much space as needed by its content.

2.  **Add Spacing Below Title**:

    - Target: `lib/screens/login_screen.dart`
    - Change: Insert `const SizedBox(height: 24)` between the `Text(t.loginTitle)` and `const LoginForm()`.

3.  **Verification**:
    - The "White Card" (bottom sheet) should now wrap its content instead of expanding to full screen height.
    - There should be more visible whitespace between "Masuk ke MamaStoria" and the input fields.
