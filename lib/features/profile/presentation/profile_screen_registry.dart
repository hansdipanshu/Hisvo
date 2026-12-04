import 'package:flutter/material.dart';

import '../../../navigation/app_routes.dart';
import 'business_profile_setup_screen.dart';
import 'profile_qr_screen.dart';
import 'profile_scan_screen.dart';
import 'profile_view_screen.dart';

final Map<String, Widget Function()> profileScreenBuilders = {
  AppRoutes.viewProfile: () => const ProfileViewScreen(),
  AppRoutes.editProfile: () => const BusinessProfileSetupScreen(),
  AppRoutes.profileQr: () => const ProfileQrScreen(),
  AppRoutes.profileScan: () => const ProfileScanScreen(),
};