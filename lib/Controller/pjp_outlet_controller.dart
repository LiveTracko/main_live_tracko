import 'dart:convert';
import 'dart:developer';

import 'package:cws_app/model/outlet_list.dart';
import 'package:cws_app/network/api_client.dart';
import 'package:cws_app/util/app_storage.dart';
import 'package:cws_app/util/app_utils.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class PjpOutletController extends GetxController {
  RxList outletData = <OutletData>[].obs;

  var isLoading = false.obs;
  var listOfOutlets = <dynamic>[].obs;
  var listOfDates = <String>[].obs;
  var currentIndex = 0.obs;

  saveOutletData(List<int> outletId, String userId, String startdate,
      String endDate) async {
    Map<String, dynamic> body = {
      'user_id': userId,
      'start_date': startdate,
      'end_date': endDate,
    };
    for (int i = 0; i < outletId.length; i++) {
      body['outlet_id${[i]}'] = outletId[i].toString();
    }

    var response = await ApiClient.post('Common/save_pjp', body);

    if (response.statusCode == 200) {
      AppUtils.snackBar("Your route are set Go and check your route",
          backgroundColor: Colors.green);
    }
  }

  getOutletData() async {
    var response = await ApiClient.post('Common/alloutlet_list', {});

    if (response.statusCode == 200) {
      var outletList = jsonDecode(response.body);
      var data = OutletData.fromJson(outletList);
      outletData.clear();
      outletData.add(data);

      log(response.toString());
    }
  }

  Future<void> getOutlets() async {
    try {
      isLoading(true);
      final userId = AppStorage.getUserId();

      final response = await ApiClient.post(
        "Common/outlet_list",
        {"emp_id": userId},
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);

        listOfOutlets.assignAll(data["outlet_list"] ?? []);

        // Extract and clean visit dates
        final dates =
            listOfOutlets.map((e) => e["visit_date"].toString()).toList();
        final uniqueDates = dates.toSet().toList()
          ..sort((a, b) => a.compareTo(b));

        listOfDates.assignAll(uniqueDates);

        final today = DateTime.now();
        final todayStr =
            "${today.year}-${today.month.toString().padLeft(2, '0')}-${today.day.toString().padLeft(2, '0')}";

        final index = listOfDates.indexOf(todayStr);
        currentIndex.value = index == -1 ? listOfDates.length - 1 : index;
      } else {
        listOfOutlets.clear();
      }
    } catch (e) {
      listOfOutlets.clear();
      Get.snackbar("Error", e.toString());
    } finally {
      isLoading(false);
    }
  }
}
