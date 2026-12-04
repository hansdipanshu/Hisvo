import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../features/authentication/data/auth_gate.dart';

import '../features/authentication/presentation/forgot_password_screen.dart';
import '../features/authentication/presentation/login_screen.dart';
import '../features/authentication/presentation/auth_setup_help_screen.dart';
import '../features/authentication/presentation/registration_screen.dart';
import '../features/authentication/presentation/email_verification_screen.dart';
import '../core/config/hisvo_dev_flags.dart';
import '../features/authentication/data/auth_verification_policy.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../features/authentication/presentation/reset_password_screen.dart';
import '../features/authentication/presentation/splash_screen.dart';
import '../features/authentication/presentation/verification_screen.dart';
import '../features/authentication/presentation/welcome_screen.dart';
import '../features/company/presentation/business_config_screen.dart';
import '../features/company/presentation/company_details_screen.dart';
import '../features/company/presentation/company_management_screens.dart';
import '../features/company/presentation/company_selection_screen.dart';
import '../features/company/presentation/create_company_screen.dart';
import '../features/dashboard/presentation/flows/dashboard_flow_screens.dart';
import '../features/dashboard/presentation/home_dashboard_screen.dart';
import '../features/navigation/presentation/nav_hub_screens.dart';
import '../features/profile/presentation/profile_menu_screen.dart';
import '../features/profile/presentation/scanned_profile_screen.dart';
import '../features/reports/presentation/reports_screen.dart';
import '../features/system/presentation/main_navigation_guide_screen.dart';
import '../features/system/presentation/system_rules_screen.dart';
import 'app_routes.dart';
import 'hisvo_auth_redirect.dart';
import '../features/help/presentation/help_support_hub_screen.dart';
import 'app_shell.dart';
import 'flow_route_factory.dart';
import 'mobile_bottom_navigation.dart';
import 'smooth_page.dart';

final _rootNavigatorKey = GlobalKey<NavigatorState>();
final _shellNavigatorKey = GlobalKey<NavigatorState>();

Widget _flowRoute(Widget child) => child;

Page<void> _hisvoPage(GoRouterState state, Widget child) =>
    smoothTransitionPage(key: state.pageKey, child: child);

final _routerRefresh = ValueNotifier<int>(0);

void _ensureAuthGateRefreshHook() {
  if (_authGateHookAttached) return;
  _authGateHookAttached = true;
  HisvoAuthGate.instance.addListener(() {
    _routerRefresh.value++;
  });
}

var _authGateHookAttached = false;

String? _resolveAuthRedirect(String path) {
  final user = FirebaseAuth.instance.currentUser;
  return resolveHisvoAuthRedirect(
    path: path,
    isAuthenticated: HisvoAuthGate.instance.isAuthenticated,
    requiresEmailVerification: kHisvoBypassAuth ? false : hisvoRequiresEmailVerification(user),
  );
}

final appRouterProvider = Provider<GoRouter>((ref) {
  _ensureAuthGateRefreshHook();

  return GoRouter(
    navigatorKey: _rootNavigatorKey,
    initialLocation: AppRoutes.splash,
    refreshListenable: _routerRefresh,
    redirect: (context, state) {
      final path = state.matchedLocation;
      final authRedirect = _resolveAuthRedirect(path);
      if (authRedirect != null) return authRedirect;
      if (path.startsWith('/documents/') && path != AppRoutes.documentsDashboard) {
        return AppRoutes.documentsDashboard;
      }
      return null;
    },
    routes: [
      GoRoute(path: AppRoutes.splash, pageBuilder: (context, state) => _hisvoPage(state, const SplashScreen())),
      GoRoute(path: AppRoutes.welcome, pageBuilder: (context, state) => _hisvoPage(state, const WelcomeScreen())),
      GoRoute(path: AppRoutes.login, pageBuilder: (context, state) => _hisvoPage(state, const LoginScreen())),
      GoRoute(
        path: AppRoutes.loginOtp,
        redirect: (context, state) => AppRoutes.login,
      ),
      GoRoute(path: AppRoutes.registration, pageBuilder: (context, state) => _hisvoPage(state, const RegistrationScreen())),
      GoRoute(
        path: AppRoutes.registrationOtp,
        redirect: (context, state) => AppRoutes.registration,
      ),
      GoRoute(path: AppRoutes.emailVerification, pageBuilder: (context, state) => _hisvoPage(state, const EmailVerificationScreen())),
      GoRoute(path: AppRoutes.verification, pageBuilder: (context, state) => _hisvoPage(state, const VerificationScreen())),
      GoRoute(path: AppRoutes.forgotPassword, pageBuilder: (context, state) => _hisvoPage(state, const ForgotPasswordScreen())),
      GoRoute(path: AppRoutes.resetPassword, pageBuilder: (context, state) => _hisvoPage(state, const ResetPasswordScreen())),
      GoRoute(path: AppRoutes.authSetupHelp, pageBuilder: (context, state) => _hisvoPage(state, const AuthSetupHelpScreen())),

      GoRoute(path: AppRoutes.companySelection, pageBuilder: (context, state) => _hisvoPage(state, const CompanySelectionScreen())),
      GoRoute(path: AppRoutes.createCompany, pageBuilder: (context, state) => _hisvoPage(state, const CreateCompanyScreen())),
      GoRoute(path: AppRoutes.companyDetails, pageBuilder: (context, state) => _hisvoPage(state, const CompanyDetailsScreen())),
      GoRoute(path: AppRoutes.businessConfig, pageBuilder: (context, state) => _hisvoPage(state, const BusinessConfigScreen())),

      GoRoute(path: AppRoutes.companyProfile, pageBuilder: (context, state) => _hisvoPage(state, const CompanyProfileHubScreen())),
      GoRoute(path: AppRoutes.editCompany, pageBuilder: (context, state) => _hisvoPage(state, const EditCompanyScreen())),
      GoRoute(path: AppRoutes.companySettings, pageBuilder: (context, state) => _hisvoPage(state, const CompanySettingsScreen())),
      GoRoute(path: AppRoutes.manageEmployees, pageBuilder: (context, state) => _hisvoPage(state, const ManageEmployeesScreen())),
      GoRoute(path: AppRoutes.addEmployee, pageBuilder: (context, state) => _hisvoPage(state, const AddEmployeeScreen())),
      GoRoute(path: AppRoutes.editEmployee, pageBuilder: (context, state) => _hisvoPage(state, const EditEmployeeScreen())),
      GoRoute(path: AppRoutes.assignPermissions, pageBuilder: (context, state) => _hisvoPage(state, const AssignPermissionsScreen())),

      GoRoute(
        path: AppRoutes.businessOverview,
        parentNavigatorKey: _rootNavigatorKey,
        pageBuilder: (context, state) => _hisvoPage(state, _flowRoute(const BusinessOverviewScreen())),
      ),
      GoRoute(path: AppRoutes.salesSummary, parentNavigatorKey: _rootNavigatorKey, pageBuilder: (context, state) => _hisvoPage(state, _flowRoute(const SalesSummaryScreen()))),
      GoRoute(path: AppRoutes.salesDashboard, parentNavigatorKey: _rootNavigatorKey, pageBuilder: (context, state) => _hisvoPage(state, _flowRoute(const SalesDashboardScreen()))),
      GoRoute(
        path: AppRoutes.purchaseSummary,
        redirect: (context, state) => AppRoutes.purchasesTab,
      ),
      GoRoute(path: AppRoutes.purchaseDashboard, parentNavigatorKey: _rootNavigatorKey, pageBuilder: (context, state) => _hisvoPage(state, _flowRoute(const PurchaseDashboardScreen()))),
      GoRoute(path: AppRoutes.inventorySummary, parentNavigatorKey: _rootNavigatorKey, pageBuilder: (context, state) => _hisvoPage(state, _flowRoute(const InventorySummaryScreen()))),
      GoRoute(path: AppRoutes.inventoryDashboard, parentNavigatorKey: _rootNavigatorKey, pageBuilder: (context, state) => _hisvoPage(state, _flowRoute(const InventoryDashboardScreen()))),
      GoRoute(path: AppRoutes.outstandingDetails, parentNavigatorKey: _rootNavigatorKey, pageBuilder: (context, state) => _hisvoPage(state, _flowRoute(const OutstandingDetailsScreen()))),
      GoRoute(path: AppRoutes.financialSummary, parentNavigatorKey: _rootNavigatorKey, pageBuilder: (context, state) => _hisvoPage(state, _flowRoute(const FinancialSummaryScreen()))),
      GoRoute(path: AppRoutes.recentTransactions, parentNavigatorKey: _rootNavigatorKey, pageBuilder: (context, state) => _hisvoPage(state, _flowRoute(const RecentTransactionsScreen()))),
      GoRoute(path: AppRoutes.transactionDetails, parentNavigatorKey: _rootNavigatorKey, pageBuilder: (context, state) => _hisvoPage(state, _flowRoute(const TransactionDetailsScreen()))),

      GoRoute(
        path: AppRoutes.customerDashboard,
        parentNavigatorKey: _rootNavigatorKey,
        pageBuilder: (context, state) => _hisvoPage(state, _flowRoute(const CustomerDashboardScreen())),
      ),
      GoRoute(
        path: AppRoutes.supplierDashboard,
        parentNavigatorKey: _rootNavigatorKey,
        pageBuilder: (context, state) => _hisvoPage(state, _flowRoute(const SupplierDashboardScreen())),
      ),
      GoRoute(
        path: AppRoutes.accountingDashboard,
        parentNavigatorKey: _rootNavigatorKey,
        pageBuilder: (context, state) => _hisvoPage(state, _flowRoute(const AccountingDashboardScreen())),
      ),
      GoRoute(path: AppRoutes.gstDashboard, parentNavigatorKey: _rootNavigatorKey, pageBuilder: (context, state) => _hisvoPage(state, _flowRoute(const GstDashboardScreen()))),
      GoRoute(path: AppRoutes.ewayDashboard, parentNavigatorKey: _rootNavigatorKey, pageBuilder: (context, state) => _hisvoPage(state, _flowRoute(const EwayDashboardScreen()))),
      GoRoute(
        path: AppRoutes.reportsAnalyticsDashboard,
        parentNavigatorKey: _rootNavigatorKey,
        pageBuilder: (context, state) => _hisvoPage(state, _flowRoute(const ReportsAnalyticsDashboardScreen())),
      ),
      GoRoute(path: AppRoutes.documentsDashboard, parentNavigatorKey: _rootNavigatorKey, pageBuilder: (context, state) => _hisvoPage(state, _flowRoute(const DocumentsDashboardScreen()))),
      GoRoute(
        path: AppRoutes.dataManagementDashboard,
        parentNavigatorKey: _rootNavigatorKey,
        pageBuilder: (context, state) => _hisvoPage(state, _flowRoute(const DataManagementDashboardScreen())),
      ),
      GoRoute(
        path: AppRoutes.dataImportDashboard,
        parentNavigatorKey: _rootNavigatorKey,
        pageBuilder: (context, state) => _hisvoPage(state, _flowRoute(const DataManagementDashboardScreen())),
      ),
      GoRoute(
        path: AppRoutes.notificationCentre,
        parentNavigatorKey: _rootNavigatorKey,
        pageBuilder: (context, state) => _hisvoPage(state, _flowRoute(const NotificationCentreScreen())),
      ),
      GoRoute(
        path: AppRoutes.helpSupportDashboard,
        parentNavigatorKey: _rootNavigatorKey,
        pageBuilder: (context, state) => _hisvoPage(state, const HelpSupportHubScreen()),
      ),
      GoRoute(
        path: AppRoutes.systemNavigationRules,
        parentNavigatorKey: _rootNavigatorKey,
        pageBuilder: (context, state) => _hisvoPage(state, const SystemRulesScreen()),
      ),
      GoRoute(
        path: AppRoutes.mainNavigationGuide,
        parentNavigatorKey: _rootNavigatorKey,
        pageBuilder: (context, state) => _hisvoPage(state, const MainNavigationGuideScreen()),
      ),

      ...buildModuleFlowRoutes(rootNavigatorKey: _rootNavigatorKey),

      GoRoute(
        path: AppRoutes.publicProfile,
        parentNavigatorKey: _rootNavigatorKey,
        pageBuilder: (context, state) {
          final uid = state.pathParameters['uid'] ?? '';
          return _hisvoPage(state, ScannedProfileScreen(uid: uid));
        },
      ),

      GoRoute(
        path: AppRoutes.inventoryTab,
        redirect: (_, __) => AppRoutes.home,
      ),

      ShellRoute(
        navigatorKey: _shellNavigatorKey,
        builder: (context, state, child) {
          final location = state.uri.path;
          final nav = switch (location) {
            AppRoutes.salesTab => MainNavItem.sales,
            AppRoutes.purchasesTab => MainNavItem.purchases,
            AppRoutes.accountsTab => MainNavItem.accounts,
            AppRoutes.reports => MainNavItem.reports,
            AppRoutes.more || AppRoutes.modules => MainNavItem.more,
            AppRoutes.profile => MainNavItem.more,
            _ => MainNavItem.home,
          };
          return AppShell(currentNav: nav, child: child);
        },
        routes: [
          GoRoute(
            path: AppRoutes.home,
            pageBuilder: (_, __) => const NoTransitionPage(child: HomeDashboardScreen()),
          ),
          GoRoute(
            path: AppRoutes.salesTab,
            pageBuilder: (_, __) => const NoTransitionPage(child: SalesTabScreen()),
          ),
          GoRoute(
            path: AppRoutes.purchasesTab,
            pageBuilder: (_, __) => const NoTransitionPage(child: PurchasesTabScreen()),
          ),
          GoRoute(
            path: AppRoutes.accountsTab,
            pageBuilder: (_, __) => const NoTransitionPage(child: AccountsTabScreen()),
          ),
          GoRoute(
            path: AppRoutes.reports,
            pageBuilder: (_, __) => const NoTransitionPage(child: ReportsScreen()),
          ),
          GoRoute(
            path: AppRoutes.more,
            pageBuilder: (_, __) => const NoTransitionPage(child: MoreTabScreen()),
          ),
          GoRoute(
            path: AppRoutes.modules,
            redirect: (_, __) => AppRoutes.more,
          ),
          GoRoute(
            path: AppRoutes.profile,
            pageBuilder: (_, __) => const NoTransitionPage(child: ProfileMenuScreen()),
          ),
        ],
      ),
    ],
  );
});