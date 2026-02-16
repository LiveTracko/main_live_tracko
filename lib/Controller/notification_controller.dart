import 'dart:convert';
import 'package:cws_app/util/app_storage.dart';
import 'package:get/get.dart';
import '../network/api_client.dart';

class NotificationController extends GetxController {
  List<dynamic> notificationList = [].obs;
  RxBool isLoading = true.obs;
  RxInt notificationCount = 0.obs;

  Future<void> getNotifications() async {
    isLoading.value = true;
    var userId = AppStorage.getUserId();
    var body = {"emp_id": userId};

    var response = await ApiClient.post('Common/notification_list', body);

    if (response.statusCode == 200) {
      var data = jsonDecode(response.body);

      notificationList =
          (data["notification_list"] ?? []).reversed.toList(); // Reversed here

      notificationCount.value = notificationList.length;
    } else {
      isLoading.value = false;
      throw Exception('Failed to load data');
    }
    isLoading.value = false;
  }
}
