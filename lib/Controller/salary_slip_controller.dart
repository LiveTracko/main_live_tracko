import 'dart:convert';
import 'dart:io';

import 'package:cws_app/model/salary_slip_model.dart';
import 'package:cws_app/util/app_storage.dart';
import 'package:cws_app/util/app_utils.dart';
import 'package:cws_app/widgets/constant.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:http/http.dart' as http;
import 'package:path_provider/path_provider.dart';
import 'package:permission_handler/permission_handler.dart';

import '../network/api_client.dart';
import 'package:flutter_native_html_to_pdf/flutter_native_html_to_pdf.dart';

class SalarySlipController extends GetxController {
  RxString selectedMonth = ''.obs;
  RxInt selectedMonthIndex = 0.obs;
  List<String> monthsList = [
    'January',
    'February',
    'March',
    'April',
    'May',
    'June',
    'July',
    'August',
    'September',
    'October',
    'November',
    'December'
  ];
  List<SalarySlipModel> salarySlipList =
      List.generate(12, (ind) => SalarySlipModel()).obs;
  RxBool isLoading = false.obs;
  getTodaysMonth() {
    DateTime now = DateTime.now();
    int month = now.month;
    selectedMonth.value = monthsList[month - 1];
    selectedMonthIndex.value = month - 1;
  }

  onMonthSelected(int index) {
    selectedMonthIndex.value = index;
    selectedMonth.value = monthsList[index];
    getSalarySlip();
  }

  getSalarySlip() async {
    isLoading.value = true;
    final userData = AppStorage.getUserDetails();
    String userId = userData.id ?? '';
    printIt('user id is $userId');
    final body = {
      "emp_id": userId,
      "month": (selectedMonthIndex.value + 1).toString(),
    };
    printIt('body is $body');
    final response = await ApiClient.post(
      "Common/salary_fetch",
      body,
    );
    try {
      printIt('response ${response.statusCode}');
      if (response.statusCode == 200) {
        customLog(response.body.toString());
        final data = jsonDecode(response.body);
        SalarySlipModel salarySlipModel = SalarySlipModel.fromJson(data);
        salarySlipList[selectedMonthIndex.value] = salarySlipModel;
        printIt(selectedMonthIndex.value.toString());
        printIt('salary slip data $data');
      } else {
        AppUtils.snackBar("Failed to get salary slip, Please try again later.",
            backgroundColor: Colors.red.shade500);
      }
    } catch (e) {
      AppUtils.snackBar("Failed to get salary slip, Please try again later.",
          backgroundColor: Colors.red.shade500);
      // printIt('error is $e');
      customLog('Error is $e', name: 'getSalarySlip');

      isLoading.value = false;
    }
    isLoading.value = false;
  }

  Future<String?> getSalarySlipData() async {
    String? html;
    try {
      final response = await http.get(Uri.parse(
          'https://livetracko.com/cosmic/Salaryslip/printsalaryslip/${selectedMonthIndex.value + 1}'));
      //   ApiClient.post(
      //   "Salaryslip/printsalaryslip/${selectedMonthIndex.value + 1}",
      //   {},
      // );
      printIt('response ${response.statusCode}');
      if (response.statusCode == 200) {
        customLog(response.body.toString());
        html = response.body;
        // AppUtils.snackBar("Salary slip downloaded successfully.",
        //     backgroundColor: Colors.green.shade500);
      } else {
        AppUtils.snackBar("Failed to download salary slip, Please try again.",
            backgroundColor: Colors.red.shade500);
      }
    } catch (e) {
      AppUtils.snackBar("Failed to download salary slip, Please try again.",
          backgroundColor: Colors.red.shade500);
      // printIt('error is $e');
      customLog('Error is $e', name: 'getSalarySlip');
      // isLoading.value = false;
    }
    // isLoading.value = false;
    return html;
  }

  downloadSalarySlip() async {
    isLoading.value = true;
    bool isPermissionGranted = await getStoragePersmission();
    String? html = await getSalarySlipData();
    try {
      if (isPermissionGranted && html != null) {
        // final pdf = pw.Document();
        // final textOnly = html_parser.parse(html).body?.text ?? '';

        // pdf.addPage(
        //   pw.Page(
        //     build: (pw.Context context) => pw.Text(textOnly),
        //   ),
        // );

        Directory? dir;
        if (Platform.isAndroid) {
          dir = Directory('/storage/emulated/0/Download');
        } else {
          dir = await getApplicationDocumentsDirectory();
        }

        // final filePath =
        //     "${dir.path}/salaryslip${selectedMonth}_${DateTime.now().year}.pdf";
        // Directory appDocDir = await getApplicationDocumentsDirectory();
        // const targetFileName = "mytext";
        final generatedPdfFile =
            await FlutterNativeHtmlToPdf().convertHtmlToPdf(
          html: html,
          targetDirectory: dir.path,
          targetName: "salaryslip${selectedMonth}_${DateTime.now().year}.pdf",
        );

        // final generatedPdfFilePath = generatedPdfFile?.path;

        AppUtils.snackBar("Salary slip downloaded at downlod folder.",
            backgroundColor: Colors.green.shade500);
      } else {
        AppUtils.snackBar("Failed to download salary slip, Please try again.",
            backgroundColor: Colors.red.shade500);
      }
      isLoading.value = false;
    } catch (e) {
      AppUtils.snackBar("Failed to download salary slip, Please try again.",
          backgroundColor: Colors.red.shade500);
      customLog('Error is $e', name: 'getSalarySlip');
      isLoading.value = false;
    }
  }

  Future<bool> getStoragePersmission() async {
    final status = await Permission.storage.request();
    if (status.isGranted) {
      // You can use the permission
      printIt('Storage permission granted');
      return true;
    } else {
      // Handle the case when permission is denied
      AppUtils.snackBar("Please grant storage permission to download file.",
          backgroundColor: Colors.red.shade500);
      return false;
    }
  }
}
