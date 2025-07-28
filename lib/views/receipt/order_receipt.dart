import 'dart:convert';
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart' show rootBundle;
import 'package:get/get.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';
import 'package:path_provider/path_provider.dart';
import 'package:intl/intl.dart';
import '../../network/api_client.dart';

class ReceiptScreen extends StatefulWidget {
  final String orderId;
  final bool isShare;

  const ReceiptScreen({
    super.key,
    required this.orderId,
    this.isShare = false,
  });

  @override
  State<ReceiptScreen> createState() => _ReceiptScreenState();
}

class _ReceiptScreenState extends State<ReceiptScreen> {
  Map<String, dynamic>? orderData;

  @override
  void initState() {
    super.initState();
    fetchOrderDetails();
  }

  Future<void> fetchOrderDetails() async {
    try {
      final response = await ApiClient.post("Common/order_details", {
        "order_id": widget.orderId,
      });

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        setState(() {
          orderData = {"order_details": data["order_details"]};
        });
      } else {
        Get.snackbar("Error", "Failed to load order details");
      }
    } catch (e) {
      Get.snackbar("Error", e.toString());
    }
  }

  Future<pw.Document> generatePdf() async {
    final pdf = pw.Document();
    final List<dynamic> items = orderData?["order_details"] ?? [];

    final orderNo = items.isNotEmpty ? items[0]["order_no"] ?? "" : "";
    final orderDate = items.isNotEmpty ? items[0]["order_date"] ?? "" : "";

    // Load logo
    final logo = pw.MemoryImage(
      (await rootBundle.load('assets/logo.png')).buffer.asUint8List(),
    );

    // Totals
    double subtotal = 0;
    double taxTotal = 0;
    double grandTotal = 0;

    for (var item in items) {
      subtotal += double.tryParse(item["special_price"] ?? "0") ?? 0;
      taxTotal += double.tryParse(item["tax_amount"] ?? "0") ?? 0;
      grandTotal += double.tryParse(item["total_price"] ?? "0") ?? 0;
    }

    final font =
        pw.Font.ttf(await rootBundle.load('assets/fonts/NotoSans-Regular.ttf'));

    final currencyFormatter =
        NumberFormat.currency(locale: 'en_IN', symbol: '₹');

    pdf.addPage(
      pw.MultiPage(
        pageFormat: PdfPageFormat.a4,
        build: (context) => [
          pw.Row(
            mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
            children: [
              pw.Image(logo, width: 100),
              pw.Column(
                crossAxisAlignment: pw.CrossAxisAlignment.end,
                children: [
                  pw.Text("Cosmic Pvt Ltd",
                      style: pw.TextStyle(
                          fontSize: 20, fontWeight: pw.FontWeight.bold)),
                  pw.Text("www.cosmic.com"),
                  pw.Text("support@cosmic.com"),
                ],
              )
            ],
          ),
          pw.SizedBox(height: 20),
          pw.Divider(),
          pw.Text("INVOICE",
              style:
                  pw.TextStyle(fontSize: 24, fontWeight: pw.FontWeight.bold)),
          pw.SizedBox(height: 10),
          pw.Text("Order No: $orderNo"),
          pw.Text("Order Date: $orderDate"),
          pw.SizedBox(height: 10),
          pw.Table.fromTextArray(
            border: pw.TableBorder.all(color: PdfColors.grey),
            headerDecoration: pw.BoxDecoration(color: PdfColors.grey300),
            cellStyle: pw.TextStyle(font: font),
            headerStyle: pw.TextStyle(
                fontWeight: pw.FontWeight.bold,
                color: PdfColors.black,
                font: font),
            headers: ['Product', 'Qty', 'Price', 'GST %', 'Tax Amt', 'Total'],
            data: items.map<List<String>>((item) {
              return [
                item['name'] ?? '',
                item['qty'] ?? '',
                currencyFormatter.format(
                    num.tryParse(item['special_price']?.toString() ?? '0') ??
                        0),
                "${item['gst']?.toString() ?? '0'}%",
                currencyFormatter.format(
                    num.tryParse(item['tax_amount']?.toString() ?? '0') ?? 0),
                currencyFormatter.format(
                    num.tryParse(item['total_price']?.toString() ?? '0') ?? 0),
                // "₹ ${item['special_price']}",
                // "${item['gst']}%",
                // "₹ ${item['tax_amount']}",
                // "₹ ${item['total_price']}",
              ];
            }).toList(),
          ),
          pw.SizedBox(height: 20),
          pw.Divider(),
          pw.Row(
            mainAxisAlignment: pw.MainAxisAlignment.end,
            children: [
              pw.Column(
                crossAxisAlignment: pw.CrossAxisAlignment.start,
                children: [
                  pw.Text(
                      "Subtotal:  ${currencyFormatter.format(num.tryParse(subtotal.toStringAsFixed(2)) ?? 0)}",
                      style: pw.TextStyle(font: font)),
                  //₹${subtotal.toStringAsFixed(2)}"),
                  pw.Text(
                      "Total Tax: ${currencyFormatter.format(num.tryParse(taxTotal.toStringAsFixed(2)) ?? 0)}",
                      style: pw.TextStyle(font: font)),
                  pw.Text(
                    "Grand Total: ${currencyFormatter.format(num.tryParse(grandTotal.toStringAsFixed(2)) ?? 0)}",
                    style: pw.TextStyle(
                        fontWeight: pw.FontWeight.bold, font: font),
                  ),
                ],
              )
            ],
          ),
          pw.SizedBox(height: 30),
          pw.Center(
            child: pw.Text(
              "Thank you for your business!",
              style: pw.TextStyle(fontSize: 14),
            ),
          ),
        ],
      ),
    );

    return pdf;
  }

  Future<void> savePdfLocally(pw.Document pdf) async {
    try {
      final directory = await getApplicationDocumentsDirectory();
      final filePath = '${directory.path}/receipt.pdf';
      final file = File(filePath);
      await file.writeAsBytes(await pdf.save());

      Get.snackbar("Success", "PDF saved to $filePath",
          backgroundColor: Colors.white, snackPosition: SnackPosition.BOTTOM);
    } catch (e) {
      Get.snackbar("Error", "Failed to save PDF: $e",
          backgroundColor: Colors.white, snackPosition: SnackPosition.BOTTOM);
    }
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Scaffold(
        body: orderData == null
            ? const Center(child: Text("Loading PDF..."))
            : FutureBuilder<pw.Document>(
                future: generatePdf(),
                builder: (context, snapshot) {
                  if (snapshot.connectionState == ConnectionState.waiting) {
                    return const Center(child: Text("Preparing PDF..."));
                  } else if (snapshot.hasError) {
                    return const Center(child: Text('Error generating PDF'));
                  } else if (snapshot.hasData) {
                    final pdf = snapshot.data!;
                    if (widget.isShare) {
                      Future.delayed(const Duration(milliseconds: 500),
                          () async {
                        await Printing.sharePdf(
                            bytes: await pdf.save(), filename: 'receipt.pdf');
                      });
                      return const Center(child: Text("Sharing PDF..."));
                    } else {
                      return PdfPreview(
                        build: (format) => pdf.save(),
                        canChangeOrientation: false,
                        canDebug: false,
                        actions: [
                          PdfPreviewAction(
                            icon: const Icon(Icons.download),
                            onPressed: (context, build, format) async {
                              savePdfLocally(pdf);
                            },
                          ),
                        ],
                      );
                    }
                  } else {
                    return const Center(child: Text('No data'));
                  }
                },
              ),
      ),
    );
  }
}
