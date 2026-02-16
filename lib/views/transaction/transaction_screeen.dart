import 'dart:convert';
import 'dart:io';
import 'package:cws_app/main.dart';
import 'package:cws_app/network/api_client.dart';
import 'package:cws_app/util/app_storage.dart';
import 'package:cws_app/util/pdf_viewer.dart';
import 'package:cws_app/widgets/no_content_widget.dart';
import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:get/get.dart';
// ignore: depend_on_referenced_packages
import 'package:intl/intl.dart';
import 'package:path_provider/path_provider.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:velocity_x/velocity_x.dart';
import '../../util/app_utils.dart';
import '../../widgets/constant.dart';
import '../outlets/transaction_detail_screen.dart';
import '../receipt/order_receipt.dart';

class TransactionScreen extends StatefulWidget {
  final bool allTransaction;
  final String outletId;

  const TransactionScreen({
    super.key,
    required this.allTransaction,
    required this.outletId,
  });

  @override
  State<TransactionScreen> createState() => _TransactionScreenState();
}

class _TransactionScreenState extends State<TransactionScreen> {
  RxList<dynamic> orderList = <dynamic>[].obs;
  RxString searchValue = ''.obs;
  late Future<List<dynamic>> _transactionFuture;

  @override
  void initState() {
    super.initState();
    _transactionFuture = getTransaction();
  }

  Future<List<dynamic>> getTransaction() async {
    var userId = AppStorage.getUserId();

    var response = widget.allTransaction
        ? await ApiClient.post("Common/order_list", {"emp_id": userId})
        : await ApiClient.post("Common/outlet_orders_list", {
            "emp_id": userId,
            "outlet_id": widget.outletId,
          });

    if (response.statusCode == 200) {
      var data = jsonDecode(response.body);
      orderList.clear();

      orderList.value = widget.allTransaction
          ? data['order_list']
          : data['outlet_order_list'];

      if (searchValue.value.isNotEmpty) {
        orderList.value = orderList.where((element) {
          return element['order_no']
                  .toString()
                  .toLowerCase()
                  .contains(searchValue.value.toLowerCase()) ||
              element['business_name']
                  .toString()
                  .toLowerCase()
                  .contains(searchValue.value.toLowerCase());
        }).toList();
      }
    }
    return orderList;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        centerTitle: true,
        backgroundColor: appthemColor,
        title: const Text(
          'Transactions',
          style: TextStyle(color: Colors.white, fontSize: 20),
        ),
        leading: AppUtils.backButton(),
        shape: const RoundedRectangleBorder(
            borderRadius: BorderRadius.vertical(
          bottom: Radius.circular(20),
        )),
      ),
      body: Column(
        children: [
          // Search Bar
          Padding(
            padding: const EdgeInsets.all(12.0),
            child: TextField(
              decoration: InputDecoration(
                hintText: 'Search by Order No or Name',
                prefixIcon: const Icon(Icons.search, color: Colors.grey),
                filled: true,
                fillColor: Colors.grey.shade100,
                contentPadding:
                    const EdgeInsets.symmetric(vertical: 12, horizontal: 16),
                enabledBorder: OutlineInputBorder(
                  borderSide: BorderSide(color: Colors.grey.shade300),
                  borderRadius: BorderRadius.circular(12),
                ),
                focusedBorder: OutlineInputBorder(
                  borderSide: BorderSide(
                      color: Theme.of(context).primaryColor, width: 1.5),
                  borderRadius: BorderRadius.circular(12),
                ),
                hintStyle: TextStyle(color: Colors.grey.shade500),
              ),
              onChanged: (value) {
                searchValue.value = value;
                _transactionFuture = getTransaction();
                setState(() {});
              },
            ),
          ),

          // Transaction List
          Expanded(
            child: FutureBuilder<List<dynamic>>(
              future: _transactionFuture,
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Center(child: CircularProgressIndicator());
                }

                if (!snapshot.hasData || snapshot.data!.isEmpty) {
                  return const Center(
                      child: NoContentScreen(message: 'No Transactions'));
                }

                return ListView.separated(
                  padding: const EdgeInsets.all(10),
                  separatorBuilder: (_, __) => const SizedBox(height: 12),
                  itemCount: snapshot.data!.length,
                  itemBuilder: (context, index) {
                    final order = snapshot.data![index];

                    return GestureDetector(
                      onTap: () {
                        Get.to(() => TransactionDetailScreen(
                              orderId: order['order_id'],
                            ));
                      },
                      child: Container(
                        decoration: BoxDecoration(
                          color: Colors.white,
                          border: Border.all(color: Colors.grey.shade200),
                          borderRadius: BorderRadius.circular(12),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black12,
                              blurRadius: 4,
                              offset: const Offset(0, 2),
                            ),
                          ],
                        ),
                        padding: const EdgeInsets.all(12),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            // Order Number
                            Text(
                              "${order['order_no']}",
                              style: const TextStyle(
                                  fontSize: 16, fontWeight: FontWeight.bold),
                            ),
                            const SizedBox(height: 8),

                            // Customer + Amount
                            Row(
                              children: [
                                const Icon(Icons.person_outline_rounded,
                                    size: 18, color: Colors.black54),
                                const SizedBox(width: 6),
                                Expanded(
                                  child: Text(
                                    order['business_name'] ?? "Customer",
                                    style: const TextStyle(fontSize: 15),
                                  ),
                                ),
                                Text(
                                  NumberFormat.currency(
                                          locale: 'en_IN', symbol: '₹')
                                      .format(num.tryParse(
                                          order['amount'].toString())),
                                  //  "₹ ${order['amount']}",
                                  style: const TextStyle(
                                      fontSize: 16,
                                      fontWeight: FontWeight.bold,
                                      color: Colors.green),
                                ),
                              ],
                            ),
                            const SizedBox(height: 6),

                            // Order Date
                            Row(
                              children: [
                                const Icon(Icons.calendar_today_rounded,
                                    size: 16, color: Colors.black54),
                                const SizedBox(width: 6),
                                Text(
                                  DateFormat('dd-MM-yyyy HH:mm').format(
                                      DateTime.parse(order['order_date'])),
                                  style: const TextStyle(
                                      fontSize: 14, color: Colors.black54),
                                ),
                              ],
                            ),

                            const Divider(height: 20, thickness: 1),

                            // Buttons: Print & Share
                            Row(
                              mainAxisAlignment: MainAxisAlignment.end,
                              children: [
                                _actionButton(
                                    icon: Icons.print_rounded,
                                    color: Colors.green,
                                    text: "Print",
                                    onTap: () => Get.to(() => PDFViewerFromUrl(
                                        url:
                                            'https://livetracko.com/cosmic/Invoice/invoice/${base64Encode(utf8.encode(order['id']))}'))

                                    // ReceiptScreen(
                                    //     orderId: order['order_id'])),
                                    ),
                                12.widthBox,
                                _actionButton(
                                  icon: Icons.share_rounded,
                                  color: Colors.blue,
                                  text: "Share",
                                  onTap: () => Get.to(() => ReceiptScreen(
                                      orderId: order['order_id'],
                                      isShare: true)),
                                ),
                                12.widthBox,
                                _actionButton(
                                    icon: Icons.download,
                                    color: Colors.red,
                                    text: "Download",
                                    onTap: () =>
                                        // downloadPdfFromUrl(order['order_id']))
                                        _showDownloadConfirmation(
                                            context, order['order_id'])),
                              ],
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  /// Button Builder
  Widget _actionButton({
    required IconData icon,
    required Color color,
    required String text,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        decoration: BoxDecoration(
          border: Border.all(color: color, width: 2),
          borderRadius: BorderRadius.circular(8),
        ),
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
        child: Row(
          children: [
            Icon(icon, color: color, size: 20),
            const SizedBox(width: 5),
            Text(
              text,
              style: TextStyle(
                  color: color, fontSize: 15, fontWeight: FontWeight.bold),
            ),
          ],
        ),
      ),
    );
  }

  void _showDownloadConfirmation(BuildContext context, String orderId) {
    showDialog(
      context: context,
      barrierDismissible: true,
      builder: (BuildContext dialogContext) {
        return Dialog(
          shape:
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
          backgroundColor: Colors.white,
          child: Padding(
            padding: const EdgeInsets.all(24.0),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(Icons.picture_as_pdf, size: 50, color: appthemColor),
                const SizedBox(height: 16),
                Text(
                  'Download Invoice?',
                  style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                    color: Colors.black87,
                  ),
                ),
                const SizedBox(height: 12),
                Text(
                  'Would you like to download the invoice now?',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 16,
                    color: Colors.black54,
                  ),
                ),
                const SizedBox(height: 24),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                  children: [
                    TextButton.icon(
                      onPressed: () {
                        Navigator.of(dialogContext).pop();
                      },
                      icon: Icon(Icons.close, color: Colors.grey),
                      label: Text("Cancel"),
                      style: TextButton.styleFrom(
                        foregroundColor: Colors.grey[700],
                      ),
                    ),
                    ElevatedButton.icon(
                      onPressed: () {
                        Navigator.of(dialogContext).pop();
                        downloadPdfFromUrl(orderId); // your download logic
                      },
                      icon: Icon(Icons.download),
                      label: Text("Download"),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: appthemColor,
                        foregroundColor: Colors.white,
                        padding:
                            EdgeInsets.symmetric(horizontal: 20, vertical: 12),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Future<void> downloadPdfFromUrl(String orderId) async {
    try {
      // Encode orderId
      final encodedOrderId = base64Encode(utf8.encode(orderId));
      final url =
          'https://livetracko.com/cosmic/Invoice/invoice/$encodedOrderId';

      // App-specific external storage
      final dir = Directory('/storage/emulated/0/Download');
      if (!dir.existsSync()) {
        dir.createSync(recursive: true);
      }

      final filePath = '${dir.path}/invoice_$orderId.pdf';
      // Download PDF as bytes
      final response = await Dio().get<List<int>>(
        url,
        options: Options(
          responseType: ResponseType.bytes, // important
          followRedirects: true,
          validateStatus: (status) => status! < 500,
        ),
      );
      final file = File(filePath);
      await file.writeAsBytes(response.data!);

      // Download PDF
      //await Dio().download(url, filePath);

      await requestNotificationPermission();
      await showDownloadNotification(orderId, file.path);

      print('PDF downloaded to $filePath');
    } catch (e) {
      print('Error downloading PDF: $e');
    }
  }

  Future<void> requestNotificationPermission() async {
    if (await Permission.notification.isDenied ||
        await Permission.notification.isPermanentlyDenied) {
      await Permission.notification.request();
    }
  }

  final platform = MethodChannel('com.cws.cws_app/download_channel');

  Future<void> showDownloadNotification(
    String orderId,
    final filePath,
  ) async {
    const AndroidNotificationDetails androidDetails =
        AndroidNotificationDetails(
      'com.cws.cws_app', // channel ID
      'Download Notifications', // channel name
      channelDescription: 'Notification for completed downloads',
      importance: Importance.high,
      priority: Priority.high,
    );

    const NotificationDetails notificationDetails =
        NotificationDetails(android: androidDetails);

    await flutterLocalNotificationsPlugin.show(0, 'Download Completed',
        'Invoice $orderId downloaded. Tap to open.', notificationDetails,
        payload: filePath);
  }
}
