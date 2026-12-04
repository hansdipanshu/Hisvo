import 'package:flutter_test/flutter_test.dart';
import 'package:hisvo/navigation/app_routes.dart';
import 'package:hisvo/navigation/flow_page_config.dart';
import 'package:hisvo/core/widgets/module_flow_screen.dart';
import 'package:hisvo/navigation/module_flow_chain_resolver.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

void main() {
  test('create invoice wizard steps collapse under single head', () {
    final pages = [
      FlowPageConfig(
        path: AppRoutes.createInvoice,
        title: 'Create Invoice',
        flowPath: 'Sales',
        continueRoute: AppRoutes.invoiceSelectCustomer,
      ),
      FlowPageConfig(
        path: AppRoutes.invoiceSelectCustomer,
        title: 'Select Customer',
        flowPath: 'Customer',
        continueRoute: AppRoutes.invoiceSave,
      ),
      FlowPageConfig(
        path: AppRoutes.invoiceSave,
        title: 'Save Invoice',
        flowPath: 'Save',
        continueRoute: AppRoutes.invoiceDetails,
      ),
      FlowPageConfig(
        path: AppRoutes.invoiceDetails,
        title: 'Invoice Details',
        flowPath: 'Details',
        icon: LucideIcons.fileCheck,
        links: [
          FlowLink(label: 'A', route: AppRoutes.invoicePrint),
          FlowLink(label: 'B', route: AppRoutes.invoiceShare),
          FlowLink(label: 'C', route: AppRoutes.invoiceDownloadPdf),
        ],
      ),
    ];

    final resolved = resolveModuleFlowChains(pages);
    expect(resolved.heads[AppRoutes.createInvoice]?.length, 3);
    expect(resolved.redirectToHead[AppRoutes.invoiceSelectCustomer], AppRoutes.createInvoice);
  });
}