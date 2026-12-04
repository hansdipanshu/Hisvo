import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../core/widgets/app_card.dart';
import '../../../../core/widgets/flow_scaffold.dart';
import '../../../../core/widgets/module_flow_screen.dart';
import '../../../purchases/presentation/purchase_dashboard_body.dart';
import '../../../../core/widgets/transaction_card.dart';
import '../../data/dashboard_providers.dart';
import '../../../../navigation/app_routes.dart';
import '../../../documents/presentation/documents_hub_screen.dart';

class BusinessOverviewScreen extends StatelessWidget {
  const BusinessOverviewScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return const ModuleFlowScreen(
      title: 'Business Overview',
      flowPath: 'Dashboard (screen 17)',
      icon: LucideIcons.lineChart,
      continueRoute: AppRoutes.salesSummary,
      continueLabel: 'Sales summary',
      links: [
        FlowLink(label: 'Purchase dashboard', route: AppRoutes.purchaseDashboard),
        FlowLink(label: 'Outstanding payments', route: AppRoutes.outstandingDetails),
        FlowLink(label: 'Financial summary', route: AppRoutes.financialSummary),
        FlowLink(label: 'Recent transactions', route: AppRoutes.recentTransactions),
      ],
    );
  }
}

class SalesSummaryScreen extends StatelessWidget {
  const SalesSummaryScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return const ModuleFlowScreen(
      title: 'Sales Summary',
      flowPath: 'Dashboard → Sales Summary',
      icon: LucideIcons.shoppingBag,
      continueRoute: AppRoutes.salesDashboard,
    );
  }
}

class SalesDashboardScreen extends StatelessWidget {
  const SalesDashboardScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return const ModuleFlowScreen(
      title: 'Sales Dashboard',
      flowPath: 'Sales & Billing Flow (section 5)',
      icon: LucideIcons.layoutDashboard,
      continueRoute: AppRoutes.invoiceList,
      continueLabel: 'Invoice list',
      links: [
        FlowLink(label: 'Create invoice', route: AppRoutes.createInvoice),
        FlowLink(label: 'Invoice list', route: AppRoutes.invoiceList),
        FlowLink(label: 'Invoice preview', route: AppRoutes.invoicePreview),
        FlowLink(label: 'Invoice details', route: AppRoutes.invoiceDetails),
        FlowLink(label: 'Quotation list', route: AppRoutes.quotationList),
        FlowLink(label: 'Create quotation', route: AppRoutes.createQuotation),
        FlowLink(label: 'Quotation preview', route: AppRoutes.quotationPreview),
        FlowLink(label: 'Estimate list', route: AppRoutes.estimateList),
        FlowLink(label: 'Create estimate', route: AppRoutes.createEstimate),
        FlowLink(label: 'Proforma invoice', route: AppRoutes.proformaInvoiceList),
        FlowLink(label: 'Add customer', route: AppRoutes.addCustomer),
        FlowLink(label: 'Customer selection', route: AppRoutes.customerSelect),
        FlowLink(label: 'Product selection', route: AppRoutes.invoiceSelectProducts),
        FlowLink(label: 'Payment recording', route: AppRoutes.recordPayment),
        FlowLink(label: 'Sales return', route: AppRoutes.salesReturn),
        FlowLink(label: 'Sales history', route: AppRoutes.salesHistory),
      ],
    );
  }
}

class PurchaseSummaryScreen extends StatelessWidget {
  const PurchaseSummaryScreen({super.key});

  @override
  Widget build(BuildContext context) {
    // Legacy route — redirects to purchase dashboard in router.
    return const PurchaseDashboardScreen();
  }
}

class PurchaseDashboardScreen extends StatelessWidget {
  const PurchaseDashboardScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return FlowScaffold(
      title: 'Purchase Dashboard',
      subtitle: 'Purchase Management',
      body: const PurchaseDashboardBody(),
    );
  }
}

class InventorySummaryScreen extends StatelessWidget {
  const InventorySummaryScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return const ModuleFlowScreen(
      title: 'Inventory Summary',
      flowPath: 'Dashboard → Inventory Summary',
      icon: LucideIcons.package,
      continueRoute: AppRoutes.inventoryDashboard,
    );
  }
}

class InventoryDashboardScreen extends StatelessWidget {
  const InventoryDashboardScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return const ModuleFlowScreen(
      title: 'Inventory Dashboard',
      flowPath: 'Inventory Management Flow (section 7)',
      icon: LucideIcons.warehouse,
      continueRoute: AppRoutes.productList,
      continueLabel: 'Product list',
      links: [
        FlowLink(label: 'Add product', route: AppRoutes.addProductForm),
        FlowLink(label: 'Edit product', route: AppRoutes.editProduct),
        FlowLink(label: 'Product details', route: AppRoutes.productDetails),
        FlowLink(label: 'Product categories', route: AppRoutes.productCategories),
        FlowLink(label: 'Unit management', route: AppRoutes.unitManagement),
        FlowLink(label: 'Stock overview', route: AppRoutes.stockOverview),
        FlowLink(label: 'Stock adjustment', route: AppRoutes.stockAdjustment),
        FlowLink(label: 'Stock transfer', route: AppRoutes.stockTransfer),
        FlowLink(label: 'Warehouse list', route: AppRoutes.warehouseList),
        FlowLink(label: 'Add warehouse', route: AppRoutes.addWarehouse),
        FlowLink(label: 'Stock movement history', route: AppRoutes.stockMovementHistory),
      ],
    );
  }
}

class OutstandingDetailsScreen extends StatelessWidget {
  const OutstandingDetailsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return const ModuleFlowScreen(
      title: 'Outstanding Payments',
      flowPath: 'Dashboard → Outstanding',
      icon: LucideIcons.wallet,
      continueRoute: AppRoutes.recordPayment,
    );
  }
}

class FinancialSummaryScreen extends StatelessWidget {
  const FinancialSummaryScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return const ModuleFlowScreen(
      title: 'Financial Summary',
      flowPath: 'Accounting (screen 79)',
      icon: LucideIcons.pieChart,
      continueRoute: AppRoutes.accountingDashboard,
      continueLabel: 'Accounting dashboard',
      links: [
        FlowLink(label: 'Outstanding balance', route: AppRoutes.outstandingBalance),
        FlowLink(label: 'Expense management', route: AppRoutes.expenseManagement),
      ],
    );
  }
}

class RecentTransactionsScreen extends ConsumerWidget {
  const RecentTransactionsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final dashboardAsync = ref.watch(dashboardSnapshotProvider);

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(title: const Text('Recent Transactions')),
      body: dashboardAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (_, __) => Center(
          child: Text(
            'Could not load transactions.',
            style: AppTextStyles.bodySecondary(),
          ),
        ),
        data: (data) {
          if (data.allTransactions.isEmpty) {
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Text(
                  'No transactions in Firebase for this company yet.',
                  style: AppTextStyles.bodySecondary(),
                  textAlign: TextAlign.center,
                ),
              ),
            );
          }
          return ListView.separated(
            padding: const EdgeInsets.all(16),
            itemCount: data.allTransactions.length,
            separatorBuilder: (_, __) => const SizedBox(height: 8),
            itemBuilder: (context, index) {
              final tx = data.allTransactions[index];
              return AppCard(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                child: TransactionCard(
                  reference: tx.reference,
                  partyName: tx.partyName,
                  amount: tx.amount,
                  status: tx.status,
                  isPurchase: tx.isPurchase,
                ),
              );
            },
          );
        },
      ),
    );
  }
}

class TransactionDetailsScreen extends StatelessWidget {
  const TransactionDetailsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return const ModuleFlowScreen(
      title: 'Transaction Details',
      flowPath: 'Recent Transactions → Details',
      icon: LucideIcons.fileText,
    );
  }
}

class CustomerDashboardScreen extends StatelessWidget {
  const CustomerDashboardScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return const ModuleFlowScreen(
      title: 'Customers',
      flowPath: 'Customer management (screens 61–64)',
      icon: LucideIcons.users,
      continueRoute: AppRoutes.customerList,
      continueLabel: 'Customer list',
      links: [
        FlowLink(label: 'Customer details', route: AppRoutes.customerDetails),
        FlowLink(label: 'Customer ledger', route: AppRoutes.customerLedger),
        FlowLink(label: 'Transaction history', route: AppRoutes.customerTransactionHistory),
        FlowLink(label: 'Add customer', route: AppRoutes.addCustomer),
      ],
    );
  }
}

class SupplierDashboardScreen extends StatelessWidget {
  const SupplierDashboardScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return const ModuleFlowScreen(
      title: 'Suppliers',
      flowPath: 'Supplier management (screens 65–68)',
      icon: LucideIcons.truck,
      continueRoute: AppRoutes.supplierList,
      continueLabel: 'Supplier list',
      links: [
        FlowLink(label: 'Supplier details', route: AppRoutes.supplierDetails),
        FlowLink(label: 'Supplier ledger', route: AppRoutes.supplierLedger),
        FlowLink(label: 'Transaction history', route: AppRoutes.supplierTransactionHistory),
        FlowLink(label: 'Add supplier', route: AppRoutes.addSupplier),
      ],
    );
  }
}

class AccountingDashboardScreen extends StatelessWidget {
  const AccountingDashboardScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return const ModuleFlowScreen(
      title: 'Accounting Dashboard',
      flowPath: 'Accounting & finance (screens 69–80)',
      icon: LucideIcons.landmark,
      continueRoute: AppRoutes.chartOfAccounts,
      continueLabel: 'Chart of accounts',
      links: [
        FlowLink(label: 'Ledger list', route: AppRoutes.ledgerList),
        FlowLink(label: 'Ledger details', route: AppRoutes.ledgerDetails),
        FlowLink(label: 'Payment entry', route: AppRoutes.paymentEntry),
        FlowLink(label: 'Receipt entry', route: AppRoutes.receiptEntry),
        FlowLink(label: 'Expense management', route: AppRoutes.expenseManagement),
        FlowLink(label: 'Add expense', route: AppRoutes.addExpense),
        FlowLink(label: 'Bank accounts', route: AppRoutes.bankAccounts),
        FlowLink(label: 'Bank reconciliation', route: AppRoutes.bankReconciliation),
        FlowLink(label: 'Financial summary', route: AppRoutes.financialSummary),
        FlowLink(label: 'Outstanding balance', route: AppRoutes.outstandingBalance),
      ],
    );
  }
}

class GstDashboardScreen extends StatelessWidget {
  const GstDashboardScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return const ModuleFlowScreen(
      title: 'GST Dashboard',
      flowPath: 'GST & Tax (screens 81–92)',
      icon: LucideIcons.receipt,
      continueRoute: AppRoutes.gstSettings,
      continueLabel: 'GST settings',
      links: [
        FlowLink(label: 'GSTR-1', route: AppRoutes.gstr1),
        FlowLink(label: 'GSTR-2B', route: AppRoutes.gstr2b),
        FlowLink(label: 'Purchase register', route: AppRoutes.gstPurchaseRegister),
        FlowLink(label: 'Sales register', route: AppRoutes.gstSalesRegister),
        FlowLink(label: 'GST reconciliation', route: AppRoutes.gstReconciliation),
        FlowLink(label: 'Reconciliation results', route: AppRoutes.gstReconciliationResults),
        FlowLink(label: 'Mismatch details', route: AppRoutes.gstReviewMismatch),
        FlowLink(label: 'Tax summary', route: AppRoutes.gstTaxSummary),
        FlowLink(label: 'GST report export', route: AppRoutes.gstReportExport),
        FlowLink(label: 'Tally XML import', route: AppRoutes.gstTallyImport),
      ],
    );
  }
}

class EwayDashboardScreen extends StatelessWidget {
  const EwayDashboardScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return const ModuleFlowScreen(
      title: 'E-Way Bill Dashboard',
      flowPath: 'E-Way Bill Flow (section 12)',
      icon: LucideIcons.truck,
      continueRoute: AppRoutes.ewayCreate,
      continueLabel: 'Create E-Way Bill',
      links: [
        FlowLink(label: 'Transport details', route: AppRoutes.ewayTransportDetails),
        FlowLink(label: 'Vehicle details', route: AppRoutes.ewayVehicleDetails),
        FlowLink(label: 'E-Way bill details', route: AppRoutes.ewayDetails),
        FlowLink(label: 'E-Way bill history', route: AppRoutes.ewayHistory),
      ],
    );
  }
}

class ReportsAnalyticsDashboardScreen extends StatelessWidget {
  const ReportsAnalyticsDashboardScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return const ModuleFlowScreen(
      title: 'Reports Dashboard',
      flowPath: 'Reports & Analytics (section 13)',
      icon: LucideIcons.barChart3,
      continueRoute: AppRoutes.reportSales,
      continueLabel: 'Sales reports',
      links: [
        FlowLink(label: 'Purchase Reports', route: AppRoutes.reportPurchase),
        FlowLink(label: 'Inventory Reports', route: AppRoutes.reportInventory),
        FlowLink(label: 'Customer Outstanding', route: AppRoutes.reportCustomerOutstanding),
        FlowLink(label: 'Supplier Outstanding', route: AppRoutes.reportSupplierOutstanding),
        FlowLink(label: 'Income & Expense', route: AppRoutes.reportIncomeExpense),
        FlowLink(label: 'Ledger Reports', route: AppRoutes.reportLedger),
        FlowLink(label: 'Financial Reports', route: AppRoutes.reportFinancial),
        FlowLink(label: 'Date-wise Transactions', route: AppRoutes.reportDateWiseTransactions),
        FlowLink(label: 'Export reports', route: AppRoutes.reportExport),
        FlowLink(label: 'Generate (common flow)', route: AppRoutes.reportSelectType),
      ],
    );
  }
}

class DocumentsDashboardScreen extends StatelessWidget {
  const DocumentsDashboardScreen({super.key});

  @override
  Widget build(BuildContext context) {
    // Re-export — implementation lives in documents hub (single screen).
    return const DocumentsHubScreen();
  }
}

class DataManagementDashboardScreen extends StatelessWidget {
  const DataManagementDashboardScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return const ModuleFlowScreen(
      title: 'Data Import Dashboard',
      flowPath: 'Import & data management (screens 119–126)',
      icon: LucideIcons.database,
      continueRoute: AppRoutes.importExcel,
      continueLabel: 'Import Excel',
      links: [
        FlowLink(label: 'Import Word / PDF', route: AppRoutes.importWordPdf),
        FlowLink(label: 'Import preview', route: AppRoutes.importPreview),
        FlowLink(label: 'Data validation', route: AppRoutes.dataValidation),
        FlowLink(label: 'Duplicate records', route: AppRoutes.duplicateRecords),
        FlowLink(label: 'Import history', route: AppRoutes.importHistory),
        FlowLink(label: 'Data export', route: AppRoutes.dataExportScreen),
      ],
    );
  }
}

class NotificationCentreScreen extends StatelessWidget {
  const NotificationCentreScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return const ModuleFlowScreen(
      title: 'Notification Centre',
      flowPath: 'Notifications & support (screens 127–128)',
      icon: LucideIcons.bell,
      continueRoute: AppRoutes.notificationSelect,
      continueLabel: 'View notifications',
      links: [
        FlowLink(label: 'Notification details', route: AppRoutes.notificationDetails),
      ],
    );
  }
}

class HelpSupportDashboardScreen extends StatelessWidget {
  const HelpSupportDashboardScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return const ModuleFlowScreen(
      title: 'Help & Support',
      flowPath: 'Screens 129–133',
      icon: LucideIcons.lifeBuoy,
      continueRoute: AppRoutes.helpFaq,
      continueLabel: 'FAQ',
      links: [
        FlowLink(label: 'Create support ticket', route: AppRoutes.helpCreateTicket),
        FlowLink(label: 'Support ticket details', route: AppRoutes.supportTicketDetails),
        FlowLink(label: 'Support ticket history', route: AppRoutes.supportTicketHistory),
        FlowLink(label: 'Main navigation guide', route: AppRoutes.mainNavigationGuide),
      ],
    );
  }
}
