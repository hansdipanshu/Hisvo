import 'package:flutter/material.dart';

import '../../../../navigation/app_routes.dart';
import 'add_customer_workbench_screen.dart';
import 'add_product_workbench_screen.dart';
import 'create_invoice_workbench_screen.dart';
import 'create_purchase_workbench_screen.dart';
import 'record_payment_workbench_screen.dart';

/// Quick-action and create flows with real forms (one screen each).
final Map<String, Widget Function()> moduleWorkbenchBuilders = {
  AppRoutes.createInvoice: () => const CreateInvoiceWorkbenchScreen(),
  AppRoutes.createPurchaseBill: () => const CreatePurchaseWorkbenchScreen(),
  AppRoutes.addProduct: () => const AddProductWorkbenchScreen(),
  AppRoutes.addProductForm: () => const AddProductWorkbenchScreen(),
  AppRoutes.addCustomer: () => const AddCustomerWorkbenchScreen(),
  AppRoutes.recordPayment: () => const RecordPaymentWorkbenchScreen(),
};