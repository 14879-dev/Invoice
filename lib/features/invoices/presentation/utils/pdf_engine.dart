import 'dart:io';
import 'package:flutter/services.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;

import '../../../company/data/models/company_model.dart';
import '../../../customers/data/models/customer_model.dart';
import '../../data/models/invoice_model.dart';
import '../../../../core/utils/formatters.dart';

class PdfEngine {
  static Future<pw.Document> generateInvoice(
    InvoiceModel invoice,
    CompanyModel company,
    CustomerModel customer,
  ) async {
    final pdf = pw.Document();

    // Try to load a font, fallback to default
    final font = await _loadFont();

    pw.MemoryImage? logoImage;
    if (company.logoPath != null && File(company.logoPath!).existsSync()) {
      final bytes = File(company.logoPath!).readAsBytesSync();
      logoImage = pw.MemoryImage(bytes);
    }

    pw.MemoryImage? signatureImage;
    if (company.signaturePath != null && File(company.signaturePath!).existsSync()) {
      final bytes = File(company.signaturePath!).readAsBytesSync();
      signatureImage = pw.MemoryImage(bytes);
    }

    pdf.addPage(
      pw.MultiPage(
        pageFormat: PdfPageFormat.a4,
        margin: const pw.EdgeInsets.all(32),
        theme: pw.ThemeData.withFont(base: font),
        build: (context) => [
          _buildHeader(invoice, company, logoImage),
          pw.SizedBox(height: 32),
          _buildCustomerInfo(invoice, customer),
          pw.SizedBox(height: 32),
          _buildInvoiceItems(invoice),
          pw.SizedBox(height: 24),
          _buildTotals(invoice),
          pw.SizedBox(height: 32),
          _buildFooter(invoice, signatureImage),
        ],
      ),
    );

    return pdf;
  }

  static Future<pw.Font> _loadFont() async {
    try {
      final data = await rootBundle.load('fonts/Inter-Regular.ttf');
      return pw.Font.ttf(data);
    } catch (e) {
      return pw.Font.helvetica();
    }
  }

  static pw.Widget _buildHeader(InvoiceModel invoice, CompanyModel company, pw.MemoryImage? logo) {
    return pw.Row(
      crossAxisAlignment: pw.CrossAxisAlignment.start,
      mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
      children: [
        pw.Column(
          crossAxisAlignment: pw.CrossAxisAlignment.start,
          children: [
            if (logo != null)
              pw.Container(
                height: 60,
                width: 60,
                child: pw.Image(logo),
              )
            else
              pw.Text(company.businessName, style: pw.TextStyle(fontSize: 24, fontWeight: pw.FontWeight.bold)),
            pw.SizedBox(height: 4),
            pw.Text(company.address, style: const pw.TextStyle(color: PdfColors.grey700)),
            pw.Text(company.email, style: const pw.TextStyle(color: PdfColors.grey700)),
            pw.Text(company.phone, style: const pw.TextStyle(color: PdfColors.grey700)),
          ],
        ),
        pw.Column(
          crossAxisAlignment: pw.CrossAxisAlignment.end,
          children: [
            pw.Text('INVOICE', style: pw.TextStyle(fontSize: 28, fontWeight: pw.FontWeight.bold, color: PdfColors.blueGrey800)),
            pw.SizedBox(height: 8),
            pw.Text(invoice.invoiceNumber, style: pw.TextStyle(fontSize: 16, fontWeight: pw.FontWeight.bold)),
            pw.SizedBox(height: 4),
            pw.Text('Issue Date: ${DateFormatter.formatForDisplay(invoice.issueDate)}', style: const pw.TextStyle(color: PdfColors.grey700)),
            pw.Text('Due Date: ${DateFormatter.formatForDisplay(invoice.dueDate)}', style: const pw.TextStyle(color: PdfColors.grey700)),
          ],
        ),
      ],
    );
  }

  static pw.Widget _buildCustomerInfo(InvoiceModel invoice, CustomerModel customer) {
    return pw.Row(
      crossAxisAlignment: pw.CrossAxisAlignment.start,
      children: [
        pw.Expanded(
          child: pw.Column(
            crossAxisAlignment: pw.CrossAxisAlignment.start,
            children: [
              pw.Text('Billed To:', style: pw.TextStyle(fontWeight: pw.FontWeight.bold, color: PdfColors.grey600)),
              pw.SizedBox(height: 4),
              pw.Text(customer.name, style: pw.TextStyle(fontWeight: pw.FontWeight.bold, fontSize: 14)),
              if (customer.company.isNotEmpty) pw.Text(customer.company),
              if (customer.address.isNotEmpty) pw.Text(customer.address),
              if (customer.email.isNotEmpty) pw.Text(customer.email),
              if (customer.phone.isNotEmpty) pw.Text(customer.phone),
              if (customer.taxNumber.isNotEmpty) pw.Text('Tax/VAT: ${customer.taxNumber}'),
            ],
          ),
        ),
      ],
    );
  }

  static pw.Widget _buildInvoiceItems(InvoiceModel invoice) {
    final symbol = invoice.currencySymbol;
    
    return pw.TableHelper.fromTextArray(
      headers: ['Description', 'Qty', 'Unit Price', 'Total'],
      data: invoice.items.map((item) {
        return [
          item.name,
          item.quantity.toString(),
          CurrencyFormatter.format(item.unitPrice, symbol: symbol),
          CurrencyFormatter.format(item.quantity * item.unitPrice, symbol: symbol),
        ];
      }).toList(),
      border: const pw.TableBorder(
        bottom: pw.BorderSide(color: PdfColors.grey300),
        horizontalInside: pw.BorderSide(color: PdfColors.grey200),
      ),
      headerStyle: pw.TextStyle(fontWeight: pw.FontWeight.bold, color: PdfColors.white),
      headerDecoration: const pw.BoxDecoration(color: PdfColors.blueGrey800),
      cellHeight: 30,
      cellAlignments: {
        0: pw.Alignment.centerLeft,
        1: pw.Alignment.centerRight,
        2: pw.Alignment.centerRight,
        3: pw.Alignment.centerRight,
      },
    );
  }

  static pw.Widget _buildTotals(InvoiceModel invoice) {
    final symbol = invoice.currencySymbol;
    
    return pw.Container(
      alignment: pw.Alignment.centerRight,
      child: pw.Row(
        mainAxisAlignment: pw.MainAxisAlignment.end,
        children: [
          pw.Spacer(flex: 6),
          pw.Expanded(
            flex: 4,
            child: pw.Column(
              crossAxisAlignment: pw.CrossAxisAlignment.start,
              children: [
                _buildTotalRow('Subtotal', invoice.subtotal, symbol),
                pw.SizedBox(height: 4),
                _buildTotalRow('Tax', invoice.taxTotal, symbol),
                if (invoice.discount > 0) ...[
                  pw.SizedBox(height: 4),
                  _buildTotalRow('Discount', -invoice.discount, symbol),
                ],
                pw.Divider(color: PdfColors.grey400),
                pw.SizedBox(height: 4),
                pw.Row(
                  mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                  children: [
                    pw.Text('Grand Total', style: pw.TextStyle(fontWeight: pw.FontWeight.bold, fontSize: 16)),
                    pw.Text(CurrencyFormatter.format(invoice.grandTotal, symbol: symbol), style: pw.TextStyle(fontWeight: pw.FontWeight.bold, fontSize: 16)),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  static pw.Widget _buildTotalRow(String label, double amount, String symbol) {
    return pw.Row(
      mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
      children: [
        pw.Text(label, style: const pw.TextStyle(color: PdfColors.grey700)),
        pw.Text(CurrencyFormatter.format(amount, symbol: symbol)),
      ],
    );
  }

  static pw.Widget _buildFooter(InvoiceModel invoice, pw.MemoryImage? signature) {
    return pw.Column(
      crossAxisAlignment: pw.CrossAxisAlignment.start,
      children: [
        if (invoice.notes.isNotEmpty) ...[
          pw.Text('Notes', style: pw.TextStyle(fontWeight: pw.FontWeight.bold)),
          pw.SizedBox(height: 4),
          pw.Text(invoice.notes, style: const pw.TextStyle(color: PdfColors.grey700)),
          pw.SizedBox(height: 16),
        ],
        if (invoice.terms.isNotEmpty) ...[
          pw.Text('Terms & Conditions', style: pw.TextStyle(fontWeight: pw.FontWeight.bold)),
          pw.SizedBox(height: 4),
          pw.Text(invoice.terms, style: const pw.TextStyle(color: PdfColors.grey700)),
          pw.SizedBox(height: 24),
        ],
        if (signature != null) ...[
          pw.Text('Authorized Signature', style: pw.TextStyle(fontWeight: pw.FontWeight.bold)),
          pw.SizedBox(height: 8),
          pw.Container(
            height: 60,
            width: 120,
            child: pw.Image(signature),
          ),
        ],
      ],
    );
  }
}
