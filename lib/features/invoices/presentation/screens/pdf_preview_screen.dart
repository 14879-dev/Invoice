import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:printing/printing.dart';

import '../../../../core/widgets/shared_widgets.dart';
import '../../../company/presentation/providers/company_provider.dart';
import '../../../customers/presentation/providers/customers_provider.dart';
import '../providers/invoices_provider.dart';
import '../utils/pdf_engine.dart';

class PdfPreviewScreen extends ConsumerWidget {
  const PdfPreviewScreen({super.key, required this.invoiceId});
  final String invoiceId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final invoice = ref.watch(invoiceProvider(invoiceId)).valueOrNull;
    final company = ref.watch(companyProvider).valueOrNull;
    
    // We need customer as well
    final customer = invoice != null 
        ? ref.watch(customerProvider(invoice.customerId)).valueOrNull 
        : null;

    if (invoice == null || company == null || customer == null) {
      return const Scaffold(
        appBar: GlassAppBar(title: 'Preview', showBack: true),
        body: Center(child: CircularProgressIndicator()),
      );
    }

    return Scaffold(
      appBar: GlassAppBar(
        title: 'Invoice ${invoice.invoiceNumber}',
        showBack: true,
      ),
      body: PdfPreview(
        build: (format) => PdfEngine.generateInvoice(invoice, company, customer).then((doc) => doc.save()),
        allowSharing: true,
        allowPrinting: true,
        canChangeOrientation: false,
        canChangePageFormat: false,
        canDebug: false,
        loadingWidget: const Center(child: CircularProgressIndicator()),
      ),
    );
  }
}
