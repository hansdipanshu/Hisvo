import 'package:flutter_test/flutter_test.dart';
import 'package:hisvo/navigation/app_routes.dart';
import 'package:hisvo/navigation/hisvo_auth_redirect.dart';

/// Regression: dashboard must not redirect to welcome when session flag is on
/// (simulates persisted login while Firebase briefly returns null).
void main() {
  test('authenticated session on home does not redirect to welcome', () {
    expect(
      resolveHisvoAuthRedirect(path: AppRoutes.home, isAuthenticated: true, bypassAuth: false),
      isNull,
    );
  });

  test('only explicit guest state redirects shell routes to welcome', () {
    final shellPaths = [
      AppRoutes.home,
      AppRoutes.salesTab,
      AppRoutes.profile,
      AppRoutes.companySelection,
    ];
    for (final path in shellPaths) {
      expect(
        resolveHisvoAuthRedirect(path: path, isAuthenticated: false, bypassAuth: false),
        AppRoutes.welcome,
        reason: 'Guest on $path should go to welcome',
      );
    }
  });
}