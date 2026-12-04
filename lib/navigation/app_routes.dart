abstract final class AppRoutes {
  // Entry & auth
  static const splash = '/';
  static const welcome = '/welcome';
  static const login = '/login';
  static const loginOtp = '/login/otp';
  static const registration = '/registration';
  static const verification = '/verification';
  static const registrationOtp = '/registration/otp';
  static const emailVerification = '/registration/email-verify';
  static const forgotPassword = '/forgot-password';
  static const resetPassword = '/reset-password';
  static const authSetupHelp = '/auth/otp-setup-help';

  // Company
  static const companySelection = '/company-selection';
  static const createCompany = '/create-company';
  static const companyDetails = '/company-details';
  static const businessConfig = '/business-config';
  static const companyProfile = '/company-profile';
  static const editCompany = '/edit-company';
  static const companySettings = '/company-settings';
  static const manageEmployees = '/manage-employees';
  static const addEmployee = '/add-employee';
  static const editEmployee = '/edit-employee';
  static const assignPermissions = '/assign-permissions';

  // Main shell (section 19 primary navigation)
  static const home = '/home';
  static const salesTab = '/hub/sales';
  static const purchasesTab = '/hub/purchases';
  static const inventoryTab = '/hub/inventory';
  static const accountsTab = '/hub/accounts';
  static const reports = '/reports';
  static const more = '/more';
  static const modules = '/modules'; // legacy → same hub as More
  static const profile = '/profile';

  // Dashboard shortcuts (sections 3–4)
  static const businessOverview = '/flow/business-overview';
  static const salesSummary = '/flow/sales-summary';
  static const salesDashboard = '/flow/sales-dashboard';
  static const purchaseSummary = '/flow/purchase-summary';
  static const purchaseDashboard = '/flow/purchase-dashboard';
  static const inventorySummary = '/flow/inventory-summary';
  static const inventoryDashboard = '/flow/inventory-dashboard';
  static const outstandingDetails = '/flow/outstanding-payments';
  static const financialSummary = '/flow/financial-summary';
  static const recentTransactions = '/flow/recent-transactions';
  static const transactionDetails = '/flow/transaction-details';

  // ─── 5. Sales & Billing ───────────────────────────────────────────────────
  static const invoiceList = '/sales/invoices';
  static const createInvoice = '/sales/invoices/create';
  static const invoiceSelectCustomer = '/sales/invoices/create/customer';
  static const invoiceSelectProducts = '/sales/invoices/create/products';
  static const invoiceAddProducts = '/sales/invoices/create/add-products';
  static const invoiceLineItems = '/sales/invoices/create/line-items';
  static const invoiceApplyTaxes = '/sales/invoices/create/taxes';
  static const invoiceCalculateTotal = '/sales/invoices/create/total';
  static const invoicePreview = '/sales/invoices/create/preview';
  static const invoiceSave = '/sales/invoices/create/save';
  static const invoiceDetails = '/sales/invoices/details';
  static const invoiceDownloadPdf = '/sales/invoices/download';
  static const invoicePrint = '/sales/invoices/print';
  static const invoiceShare = '/sales/invoices/share';
  static const invoiceEdit = '/sales/invoices/edit';
  static const salesReturn = '/sales/returns/create';

  static const quotationList = '/sales/quotations';
  static const createQuotation = '/sales/quotations/create';
  static const quotationSelectCustomer = '/sales/quotations/customer';
  static const quotationAddProducts = '/sales/quotations/products';
  static const quotationPricingTaxes = '/sales/quotations/pricing';
  static const quotationPreview = '/sales/quotations/preview';
  static const quotationSave = '/sales/quotations/save';
  static const quotationShareDownload = '/sales/quotations/share';

  static const estimateList = '/sales/estimates';
  static const createEstimate = '/sales/estimates/create';
  static const estimateSelectCustomer = '/sales/estimates/customer';
  static const estimateAddProducts = '/sales/estimates/products';
  static const estimateCalculate = '/sales/estimates/calculate';
  static const estimatePreview = '/sales/estimates/preview';
  static const estimateSaveShare = '/sales/estimates/save';

  static const proformaInvoiceList = '/sales/proforma';
  static const createProformaInvoice = '/sales/proforma/create';
  static const proformaPreview = '/sales/proforma/preview';
  static const salesHistory = '/sales/history';

  // ─── 6. Purchase Management ─────────────────────────────────────────────────
  static const purchaseBillList = '/purchases/bills';
  static const createPurchaseBill = '/purchases/bills/create';
  static const purchaseSelectSupplier = '/purchases/bills/supplier';
  static const purchaseSelectProducts = '/purchases/bills/products';
  static const purchaseQtyRate = '/purchases/bills/qty-rate';
  static const purchaseApplyTaxes = '/purchases/bills/taxes';
  static const purchaseCalculateTotal = '/purchases/bills/total';
  static const purchaseSaveBill = '/purchases/bills/save';
  static const purchaseBillDetails = '/purchases/bills/details';
  static const purchaseDownloadDoc = '/purchases/bills/download';
  static const purchaseShareDoc = '/purchases/bills/share';
  static const purchaseEditBill = '/purchases/bills/edit';
  static const purchaseReturn = '/purchases/returns/create';
  static const purchasePayment = '/purchases/payments';
  static const purchaseHistory = '/purchases/history';

  // ─── 7. Inventory ───────────────────────────────────────────────────────────
  static const productList = '/inventory/products';
  static const addProduct = '/flow/add-product';
  static const addProductForm = '/inventory/products/add';
  static const productDetails = '/inventory/products/details';
  static const editProduct = '/inventory/products/edit';
  static const viewStock = '/inventory/products/stock';
  static const productTxnHistory = '/inventory/products/history';
  static const stockAdjustment = '/inventory/stock/adjust';
  static const stockTransfer = '/inventory/stock/transfer';
  static const warehouseList = '/inventory/warehouses';
  static const addWarehouse = '/inventory/warehouses/add';
  static const warehouseDetails = '/inventory/warehouses/details';
  static const productCategories = '/inventory/categories';
  static const unitManagement = '/inventory/units';
  static const stockOverview = '/inventory/stock/overview';
  static const stockMovementHistory = '/inventory/stock/movements';

  // ─── 7. Customers & suppliers (screens 61–68) ───────────────────────────────
  static const customerDashboard = '/customers/hub';
  static const supplierDashboard = '/suppliers/hub';
  static const customerTransactionHistory = '/customers/transaction-history';
  static const supplierTransactionHistory = '/suppliers/transaction-history';

  // ─── 8. Customers ─────────────────────────────────────────────────────────
  static const customerList = '/customers';
  static const customerSelect = '/customers/select';
  static const customerDetails = '/customers/details';
  static const addCustomer = '/flow/add-customer';
  static const editCustomer = '/customers/edit';
  static const customerLedger = '/customers/ledger';
  static const customerSalesHistory = '/customers/sales-history';
  static const customerOutstanding = '/customers/outstanding';
  static const customerPaymentHistory = '/customers/payments';
  static const customerStatement = '/customers/statement';

  // ─── 9. Suppliers ───────────────────────────────────────────────────────────
  static const supplierList = '/suppliers';
  static const supplierSelect = '/suppliers/select';
  static const supplierDetails = '/suppliers/details';
  static const addSupplier = '/suppliers/add';
  static const editSupplier = '/suppliers/edit';
  static const supplierLedger = '/suppliers/ledger';
  static const supplierPurchaseHistory = '/suppliers/purchase-history';
  static const supplierOutstanding = '/suppliers/outstanding';
  static const supplierPaymentHistory = '/suppliers/payments';
  static const supplierStatement = '/suppliers/statement';

  // Shared
  static const recordPayment = '/flow/record-payment';

  // ─── 8. Accounting & finance (screens 69–80) ────────────────────────────────
  static const accountingDashboard = '/accounting';
  static const chartOfAccounts = '/accounting/chart-of-accounts';
  static const ledgerList = '/accounting/ledgers';
  static const ledgerDetails = '/accounting/ledgers/details';
  static const paymentEntry = '/accounting/payment-entry';
  static const receiptEntry = '/accounting/receipt-entry';
  static const expenseManagement = '/accounting/expenses';
  static const addExpense = '/accounting/expenses/add';
  static const bankAccounts = '/accounting/banks';
  static const bankReconciliation = '/accounting/bank-reconciliation';
  static const outstandingBalance = '/accounting/outstanding';

  // ─── 11. GST & Tax Management ────────────────────────────────────────────────
  static const gstDashboard = '/gst';
  static const gstSettings = '/gst/settings';
  static const gstConfigureTax = '/gst/settings/configure';
  static const gstr1 = '/gst/gstr-1';
  static const gstr1Import = '/gst/gstr-1/import';
  static const gstr2b = '/gst/gstr-2b';
  static const gstr2bImport = '/gst/gstr-2b/import';
  static const gstPurchaseRegister = '/gst/purchase-register';
  static const gstSalesRegister = '/gst/sales-register';
  static const gstReconciliation = '/gst/reconciliation';
  static const gstImportData = '/gst/reconciliation/import';
  static const gstCompareRecords = '/gst/reconciliation/compare';
  static const gstIdentifyMismatches = '/gst/reconciliation/mismatches';
  static const gstReviewMismatch = '/gst/reconciliation/review';
  static const gstResolveDifferences = '/gst/reconciliation/resolve';
  static const gstReconciliationReport = '/gst/reconciliation/report';
  static const gstExportExcel = '/gst/reconciliation/export-excel';
  static const gstReconciliationResults = '/gst/reconciliation/results';
  static const gstTaxSummary = '/gst/tax-summary';
  static const gstReportExport = '/gst/report-export';
  static const gstTallyImport = '/gst/tally-import';

  // ─── 12. E-Way Bill ─────────────────────────────────────────────────────────
  static const ewayDashboard = '/eway';
  static const ewayCreate = '/eway/create';
  static const ewaySelectTransaction = '/eway/create/transaction';
  static const ewayTransportDetails = '/eway/create/transport';
  static const ewayVehicleDetails = '/eway/create/vehicle';
  static const ewayReview = '/eway/create/review';
  static const ewaySubmit = '/eway/create/submit';
  static const ewayDetails = '/eway/details';
  static const ewaySaveDownloadShare = '/eway/details/share';
  static const ewayHistory = '/eway/history';

  // ─── 13. Reports & Analytics ──────────────────────────────────────────────────
  static const reportsAnalyticsDashboard = '/flow/reports-dashboard';
  static const reportSales = '/reports/sales';
  static const reportPurchase = '/reports/purchases';
  static const reportInventory = '/reports/inventory';
  static const reportCustomerOutstanding = '/reports/customer-outstanding';
  static const reportSupplierOutstanding = '/reports/supplier-outstanding';
  static const reportIncomeExpense = '/reports/income-expense';
  static const reportLedger = '/reports/ledger';
  static const reportFinancial = '/reports/financial';
  static const reportDateWiseTransactions = '/reports/date-wise';
  static const reportSelectType = '/reports/generate/type';
  static const reportDateRange = '/reports/generate/date-range';
  static const reportApplyFilters = '/reports/generate/filters';
  static const reportGenerate = '/reports/generate/run';
  static const reportViewResults = '/reports/generate/results';
  static const reportExport = '/reports/generate/export';

  // ─── 14. Document Management ──────────────────────────────────────────────────
  static const documentsDashboard = '/documents';
  static const docSelectFile = '/documents/upload/select';
  static const docUpload = '/documents/upload';
  static const docPreview = '/documents/upload/preview';
  static const docSave = '/documents/upload/save';
  static const docIncomingSelect = '/documents/incoming/select';
  static const docIncomingReview = '/documents/incoming/review';
  static const docIncomingApprove = '/documents/incoming/approve';
  static const docIncomingSave = '/documents/incoming/save';
  static const docBusinessQr = '/documents/business-qr';
  static const docHistory = '/documents/history';
  static const docDetails = '/documents/details';
  static const docApproval = '/documents/approval';
  static const docShared = '/documents/shared';
  static const uploadDocument = '/documents/upload/start';

  // ─── 13–15. Import & data management (screens 119–126) ────────────────────────
  static const dataManagementDashboard = '/data';
  static const dataImportDashboard = '/data/import-dashboard';
  static const importExcel = '/data/import/excel';
  static const importWordPdf = '/data/import/word-pdf';
  static const importPreview = '/data/import/preview-screen';
  static const dataValidation = '/data/import/validation-screen';
  static const duplicateRecords = '/data/import/duplicate-screen';
  static const dataExportScreen = '/data/export-screen';
  static const importWord = '/data/import/word';
  static const importPdf = '/data/import/pdf';
  static const exportData = '/data/export';
  static const importSelectType = '/data/import/type';
  static const importUploadFile = '/data/import/upload';
  static const importPreviewData = '/data/import/preview';
  static const importValidateRecords = '/data/import/validate';
  static const importCheckDuplicates = '/data/import/duplicates';
  static const importReviewErrors = '/data/import/errors';
  static const importConfirm = '/data/import/confirm';
  static const importSaveRecords = '/data/import/save';
  static const importHistory = '/data/import/history';
  static const exportSelectCategory = '/data/export/category';
  static const exportApplyFilters = '/data/export/filters';
  static const exportSelectFormat = '/data/export/format';
  static const exportGenerateFile = '/data/export/generate';
  static const exportDownloadShare = '/data/export/share';

  // ─── 14. Notifications & support (screens 127–133) ────────────────────────────
  static const notificationCentre = '/notifications';
  static const supportTicketDetails = '/support/ticket/details';
  static const supportTicketHistory = '/support/ticket/history';
  static const notificationSelect = '/notifications/select';
  static const notificationDetails = '/notifications/details';
  static const notificationPayment = '/notifications/payment';
  static const notificationInvoice = '/notifications/invoice';
  static const notificationPurchase = '/notifications/purchase';
  static const notificationDocument = '/notifications/document';
  static const notificationAccount = '/notifications/account';

  // ─── 17. Help & Support ─────────────────────────────────────────────────────
  static const helpSupportDashboard = '/help';
  static const helpFaq = '/help/faq';
  static const helpCreateTicket = '/help/ticket/create';
  static const helpTicketDetails = '/help/ticket/details';
  static const helpTicketSubmit = '/help/ticket/submit';
  static const helpTicketReference = '/help/ticket/reference';
  static const helpSupportHistory = '/help/history';
  static const helpSelectTicket = '/help/history/select';
  static const helpTicketStatus = '/help/history/status';

  // ─── 15. Profile & settings (screens 134–143) ─────────────────────────────────
  static const profileMenu = '/profile';
  static const logoutScreen = '/profile/logout';
  static const viewProfile = '/profile/view';
  static const editProfile = '/profile/edit';
  static const profileQr = '/profile/qr';
  static const profileScan = '/profile/scan';
  static const publicProfile = '/profile/public/:uid';

  static String publicProfilePath(String uid) => '/profile/public/$uid';
  static const accountSettings = '/profile/account-settings';
  static const securitySettings = '/profile/security';
  static const deviceManagement = '/profile/devices';
  static const notificationSettings = '/profile/notifications';
  static const appPreferences = '/profile/preferences';
  static const languageSettings = '/profile/language';
  static const subscriptionPlans = '/profile/subscription';

  // ─── 16. Main navigation structure ────────────────────────────────────────────
  static const mainNavigationGuide = '/system/main-navigation';

  // ─── 20. System navigation rules ──────────────────────────────────────────────
  static const systemNavigationRules = '/system/navigation-rules';
}