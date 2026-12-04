import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../navigation/app_routes.dart';
import 'search_entry.dart';

/// Searchable destinations across HISVO (pages, modules, actions).
abstract final class AppSearchCatalog {
  static const maxRecents = 8;

  static final List<SearchEntry> entries = [
    // Shell & hubs
    SearchEntry('Home dashboard', AppRoutes.home, LucideIcons.home, category: 'Module', keywords: ['dashboard', 'overview']),
    SearchEntry('Sales hub', AppRoutes.salesTab, LucideIcons.shoppingBag, category: 'Module', keywords: ['billing', 'revenue']),
    SearchEntry('Purchases hub', AppRoutes.purchasesTab, LucideIcons.shoppingCart, category: 'Module', keywords: ['procurement', 'buy']),
    SearchEntry('Add product', AppRoutes.addProduct, LucideIcons.packagePlus, category: 'Module', keywords: ['stock', 'inventory', 'product']),
    SearchEntry('Accounts hub', AppRoutes.accountsTab, LucideIcons.landmark, category: 'Module', keywords: ['finance', 'ledger']),
    SearchEntry('Reports', AppRoutes.reports, LucideIcons.barChart3, category: 'Module'),
    SearchEntry('More modules', AppRoutes.more, LucideIcons.layoutGrid, category: 'Module', keywords: ['tools', 'menu']),
    SearchEntry('Profile & settings', AppRoutes.profile, LucideIcons.userCircle, category: 'Module', keywords: ['account', 'preferences']),

    // Dashboard flows
    SearchEntry('Business overview', AppRoutes.businessOverview, LucideIcons.chartLine, category: 'Dashboard'),
    SearchEntry('Sales summary', AppRoutes.salesSummary, LucideIcons.chartPie, category: 'Dashboard'),
    SearchEntry('Sales dashboard', AppRoutes.salesDashboard, LucideIcons.chartNoAxesCombined, category: 'Sales'),
    SearchEntry('Purchase dashboard', AppRoutes.purchasesTab, LucideIcons.chartNoAxesCombined, category: 'Purchases'),
    SearchEntry('Inventory summary', AppRoutes.inventorySummary, LucideIcons.warehouse, category: 'Inventory'),
    SearchEntry('Outstanding payments', AppRoutes.outstandingDetails, LucideIcons.clock, category: 'Payments'),
    SearchEntry('Financial summary', AppRoutes.financialSummary, LucideIcons.landmark, category: 'Accounts'),
    SearchEntry('Recent transactions', AppRoutes.recentTransactions, LucideIcons.history, category: 'Dashboard'),
    SearchEntry('Income & expense report', AppRoutes.reportIncomeExpense, LucideIcons.scale, category: 'Reports'),

    // Sales
    SearchEntry('Create invoice', AppRoutes.createInvoice, LucideIcons.filePlus, category: 'Action', keywords: ['new invoice', 'bill']),
    SearchEntry('Invoice list', AppRoutes.invoiceList, LucideIcons.files, category: 'Invoices'),
    SearchEntry('Invoice details', AppRoutes.invoiceDetails, LucideIcons.fileText, category: 'Invoices'),
    SearchEntry('Quotations', AppRoutes.quotationList, LucideIcons.fileStack, category: 'Sales'),
    SearchEntry('Estimates', AppRoutes.estimateList, LucideIcons.filePen, category: 'Sales'),
    SearchEntry('Proforma invoices', AppRoutes.proformaInvoiceList, LucideIcons.file, category: 'Sales'),
    SearchEntry('Sales history', AppRoutes.salesHistory, LucideIcons.history, category: 'Sales'),
    SearchEntry('Sales return', AppRoutes.salesReturn, LucideIcons.undo2, category: 'Sales'),
    SearchEntry('Record payment', AppRoutes.recordPayment, LucideIcons.wallet, category: 'Payments', keywords: ['receipt', 'collection']),

    // Purchases
    SearchEntry('Create purchase bill', AppRoutes.createPurchaseBill, LucideIcons.plus, category: 'Action'),
    SearchEntry('Purchase bills', AppRoutes.purchaseBillList, LucideIcons.receipt, category: 'Purchases'),
    SearchEntry('Purchase payment', AppRoutes.purchasePayment, LucideIcons.creditCard, category: 'Payments'),
    SearchEntry('Purchase history', AppRoutes.purchaseHistory, LucideIcons.history, category: 'Purchases'),

    // Inventory & products
    SearchEntry('Product list', AppRoutes.productList, LucideIcons.package, category: 'Products'),
    SearchEntry('Add product', AppRoutes.addProduct, LucideIcons.packagePlus, category: 'Action'),
    SearchEntry('Stock overview', AppRoutes.stockOverview, LucideIcons.chartBar, category: 'Inventory'),
    SearchEntry('Stock adjustment', AppRoutes.stockAdjustment, LucideIcons.slidersHorizontal, category: 'Inventory'),
    SearchEntry('Warehouses', AppRoutes.warehouseList, LucideIcons.warehouse, category: 'Inventory'),
    SearchEntry('Product categories', AppRoutes.productCategories, LucideIcons.tags, category: 'Products'),

    // Customers & suppliers
    SearchEntry('Customer list', AppRoutes.customerList, LucideIcons.users, category: 'Customers'),
    SearchEntry('Add customer', AppRoutes.addCustomer, LucideIcons.userPlus, category: 'Action'),
    SearchEntry('Customer ledger', AppRoutes.customerLedger, LucideIcons.bookOpen, category: 'Customers'),
    SearchEntry('Customer outstanding', AppRoutes.customerOutstanding, LucideIcons.alertCircle, category: 'Customers'),
    SearchEntry('Supplier list', AppRoutes.supplierList, LucideIcons.truck, category: 'Suppliers'),
    SearchEntry('Add supplier', AppRoutes.addSupplier, LucideIcons.truck, category: 'Action'),
    SearchEntry('Supplier ledger', AppRoutes.supplierLedger, LucideIcons.bookOpen, category: 'Suppliers'),
    SearchEntry('Customer dashboard', AppRoutes.customerDashboard, LucideIcons.users, category: 'Customers'),
    SearchEntry('Supplier dashboard', AppRoutes.supplierDashboard, LucideIcons.truck, category: 'Suppliers'),

    // Accounting
    SearchEntry('Accounting dashboard', AppRoutes.accountingDashboard, LucideIcons.landmark, category: 'Accounts'),
    SearchEntry('Chart of accounts', AppRoutes.chartOfAccounts, LucideIcons.listTree, category: 'Accounts'),
    SearchEntry('Payment entry', AppRoutes.paymentEntry, LucideIcons.arrowUpRight, category: 'Payments'),
    SearchEntry('Receipt entry', AppRoutes.receiptEntry, LucideIcons.arrowDownLeft, category: 'Payments'),
    SearchEntry('Expenses', AppRoutes.expenseManagement, LucideIcons.banknote, category: 'Accounts'),
    SearchEntry('Bank accounts', AppRoutes.bankAccounts, LucideIcons.building2, category: 'Accounts'),

    // GST & compliance
    SearchEntry('GST dashboard', AppRoutes.gstDashboard, LucideIcons.percent, category: 'GST'),
    SearchEntry('GSTR-1', AppRoutes.gstr1, LucideIcons.fileSpreadsheet, category: 'GST'),
    SearchEntry('E-way bill', AppRoutes.ewayDashboard, LucideIcons.route, category: 'Compliance'),

    // Reports
    SearchEntry('Reports dashboard', AppRoutes.reportsAnalyticsDashboard, LucideIcons.barChart3, category: 'Reports'),
    SearchEntry('Sales report', AppRoutes.reportSales, LucideIcons.chartColumn, category: 'Reports'),
    SearchEntry('Purchase report', AppRoutes.reportPurchase, LucideIcons.chartColumn, category: 'Reports'),
    SearchEntry('Inventory report', AppRoutes.reportInventory, LucideIcons.chartColumn, category: 'Reports'),
    SearchEntry('Generate report', AppRoutes.reportGenerate, LucideIcons.sparkles, category: 'Reports'),

    // Documents & data
    SearchEntry('Documents', AppRoutes.documentsDashboard, LucideIcons.folderOpen, category: 'Documents'),
    SearchEntry('Import data', AppRoutes.importExcel, LucideIcons.fileUp, category: 'Data'),
    SearchEntry('Export data', AppRoutes.exportData, LucideIcons.fileDown, category: 'Data'),
    SearchEntry('Data management', AppRoutes.dataManagementDashboard, LucideIcons.database, category: 'Data'),

    // Notifications & help
    SearchEntry('Notifications', AppRoutes.notificationCentre, LucideIcons.bell, category: 'Settings'),
    SearchEntry('Help & support', AppRoutes.helpSupportDashboard, LucideIcons.lifeBuoy, category: 'Help'),
    SearchEntry('FAQ', AppRoutes.helpFaq, LucideIcons.circleHelp, category: 'Help'),
    SearchEntry('Create support ticket', AppRoutes.helpCreateTicket, LucideIcons.ticket, category: 'Help'),
    SearchEntry('Company selection', AppRoutes.companySelection, LucideIcons.building, category: 'Company'),
    SearchEntry('Company settings', AppRoutes.companySettings, LucideIcons.settings, category: 'Settings'),
    SearchEntry('Security settings', AppRoutes.securitySettings, LucideIcons.shield, category: 'Settings'),
    SearchEntry('Subscription plans', AppRoutes.subscriptionPlans, LucideIcons.crown, category: 'Settings'),
  ];

  static List<SearchEntry> query(String raw) {
    final q = raw.trim().toLowerCase();
    if (q.isEmpty) return [];

  return entries.where((e) => e.matches(q)).toList()
      ..sort((a, b) => b.scoreFor(q).compareTo(a.scoreFor(q)));
  }
}