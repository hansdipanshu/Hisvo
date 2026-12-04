import '../core/config/hisvo_dev_flags.dart';
import 'app_routes.dart';

bool hisvoIsPublicAuthPath(String path) {
  return path == AppRoutes.splash ||
      path == AppRoutes.welcome ||
      path == AppRoutes.login ||
      path == AppRoutes.loginOtp ||
      path == AppRoutes.registration ||
      path == AppRoutes.verification ||
      path == AppRoutes.registrationOtp ||
      path == AppRoutes.forgotPassword ||
      path == AppRoutes.resetPassword ||
      path == AppRoutes.authSetupHelp;
}

/// Pure redirect logic — covered by unit tests.
String? resolveHisvoAuthRedirect({
  required String path,
  required bool isAuthenticated,
  bool requiresEmailVerification = false,
  bool bypassAuth = kHisvoBypassAuth,
}) {
  if (path == AppRoutes.splash) return null;

  // TODO(ourpixel): Remove bypass when Firebase Phone OTP login is re-enabled.
  if (bypassAuth) {
    if (hisvoIsPublicAuthPath(path) && path != AppRoutes.splash) {
      return AppRoutes.home;
    }
    return null;
  }

  if (isAuthenticated) {
    if (requiresEmailVerification) {
      if (path != AppRoutes.emailVerification) {
        return AppRoutes.emailVerification;
      }
      return null;
    }
    if (path == AppRoutes.welcome ||
        path == AppRoutes.login ||
        path == AppRoutes.registration) {
      return AppRoutes.home;
    }
    if (hisvoIsPublicAuthPath(path) && path != AppRoutes.splash) {
      return AppRoutes.home;
    }
    if (path == AppRoutes.emailVerification) {
      return AppRoutes.home;
    }
    return null;
  }

  if (hisvoIsPublicAuthPath(path)) return null;
  return AppRoutes.welcome;
}