# Task: Global Fetch API & Auth Handling

## Status

- [x] Analyze existing network layer (Dio + Retrofit)
- [x] Verify Router redirection logic
- [x] Implement `onRequest` in `AuthInterceptor` to inject Bearer token
- [x] Verify `onError` in `AuthInterceptor` handles 401 and triggers logout/redirect
- [x] **Refactor manual API calls**:
  - [x] `lib/widgets/molecules/credit_usage_modal.dart`: Replaced `Dio()` and `http.get` with `apiClientProvider`.
  - [x] `lib/screens/file_download_screen.dart`: Replaced `Dio()` with `apiClientProvider`.

## Summary

The system now adheres to a "Global Fetch API" pattern.

1.  **Centralized Client**: `apiClientProvider` is the single source of truth for authenticated HTTP requests.
2.  **Interceptor Logic**: `AuthInterceptor` automatically attempts to attach the Bearer token to _every_ request made via this client, and listens for 401 Unauthorized errors to trigger a global logout/redirect flow.
3.  **Codebase Consistency**: Scanned and refactored manual `Dio` and `http` usages to ensure even ad-hoc file downloads and image processing steps utilize the secured, intercepted client.
