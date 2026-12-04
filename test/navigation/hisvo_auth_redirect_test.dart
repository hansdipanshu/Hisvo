import 'package:flutter_test/flutter_test.dart';
import 'package:hisvo/navigation/app_routes.dart';
import 'package:hisvo/navigation/hisvo_auth_redirect.dart';

void main() {
  group('resolveHisvoAuthRedirect', () {
    test('splash never redirects', () {
      expect(
        resolveHisvoAuthRedirect(path: AppRoutes.splash, isAuthenticated: false, bypassAuth: false),
        isNull,
      );
      expect(
        resolveHisvoAuthRedirect(path: AppRoutes.splash, isAuthenticated: true, bypassAuth: false),
        isNull,
      );
    });

    test('logged-in user on home stays', () {
      expect(
        resolveHisvoAuthRedirect(path: AppRoutes.home, isAuthenticated: true, bypassAuth: false),
        isNull,
      );
    });

    test('logged-in user cannot stay on login or welcome', () {
      expect(
        resolveHisvoAuthRedirect(path: AppRoutes.login, isAuthenticated: true, bypassAuth: false),
        AppRoutes.home,
      );
      expect(
        resolveHisvoAuthRedirect(path: AppRoutes.welcome, isAuthenticated: true, bypassAuth: false),
        AppRoutes.home,
      );
    });

    test('guest on dashboard shell is sent to welcome', () {
      expect(
        resolveHisvoAuthRedirect(path: AppRoutes.home, isAuthenticated: false, bypassAuth: false),
        AppRoutes.welcome,
      );
      expect(
        resolveHisvoAuthRedirect(path: AppRoutes.salesTab, isAuthenticated: false, bypassAuth: false),
        AppRoutes.welcome,
      );
    });

    test('guest can open login and registration', () {
      expect(
        resolveHisvoAuthRedirect(path: AppRoutes.login, isAuthenticated: false, bypassAuth: false),
        isNull,
      );
      expect(
        resolveHisvoAuthRedirect(path: AppRoutes.registration, isAuthenticated: false, bypassAuth: false),
        isNull,
      );
    });
  });
}