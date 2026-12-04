import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../../core/widgets/module_flow_screen.dart';
import '../../../navigation/app_routes.dart';

class CompanyProfileHubScreen extends StatelessWidget {
  const CompanyProfileHubScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return const ModuleFlowScreen(
      title: 'Company Profile',
      flowPath: 'Company Management Flow',
      icon: LucideIcons.building2,
      links: [
        FlowLink(label: 'Company selection', route: AppRoutes.companySelection),
        FlowLink(label: 'Create company', route: AppRoutes.createCompany),
        FlowLink(label: 'Edit company details', route: AppRoutes.editCompany),
        FlowLink(label: 'Company settings', route: AppRoutes.companySettings),
        FlowLink(label: 'Manage users', route: AppRoutes.manageEmployees),
        FlowLink(label: 'Add employee', route: AppRoutes.addEmployee),
        FlowLink(label: 'User roles & permissions', route: AppRoutes.assignPermissions),
      ],
    );
  }
}

class EditCompanyScreen extends StatelessWidget {
  const EditCompanyScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return const ModuleFlowScreen(
      title: 'Edit Company Details',
      flowPath: 'Company Profile → Edit',
      icon: LucideIcons.pencil,
      continueRoute: AppRoutes.companySettings,
      continueLabel: 'Save & open settings',
    );
  }
}

class CompanySettingsScreen extends StatelessWidget {
  const CompanySettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return const ModuleFlowScreen(
      title: 'Company Settings',
      flowPath: 'Company Profile → Settings',
      icon: LucideIcons.settings,
      continueRoute: AppRoutes.manageEmployees,
      continueLabel: 'Manage employees',
    );
  }
}

class ManageEmployeesScreen extends StatelessWidget {
  const ManageEmployeesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return const ModuleFlowScreen(
      title: 'Manage Users',
      flowPath: 'Company Profile → Employees',
      icon: LucideIcons.users,
      links: [
        FlowLink(label: 'Add Employee', route: AppRoutes.addEmployee),
        FlowLink(label: 'Edit Employee', route: AppRoutes.editEmployee),
        FlowLink(label: 'Assign Permissions', route: AppRoutes.assignPermissions),
      ],
    );
  }
}

class AddEmployeeScreen extends StatelessWidget {
  const AddEmployeeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return const ModuleFlowScreen(
      title: 'Add Employee',
      flowPath: 'Manage Employees → Add',
      icon: LucideIcons.userPlus,
      continueRoute: AppRoutes.assignPermissions,
    );
  }
}

class EditEmployeeScreen extends StatelessWidget {
  const EditEmployeeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return const ModuleFlowScreen(
      title: 'Edit Employee',
      flowPath: 'Manage Employees → Edit',
      icon: LucideIcons.userCog,
    );
  }
}

class AssignPermissionsScreen extends StatelessWidget {
  const AssignPermissionsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return const ModuleFlowScreen(
      title: 'User Roles & Permissions',
      flowPath: 'Manage users → Roles',
      icon: LucideIcons.shield,
      continueRoute: AppRoutes.home,
      continueLabel: 'Back to dashboard',
    );
  }
}