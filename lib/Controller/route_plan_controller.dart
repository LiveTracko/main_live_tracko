import 'package:get/get.dart';

class RoutePlanController extends GetxController {
  var items = <Map<String, dynamic>>[].obs;
  var selected = <int>[].obs; // store ids
  var selectedDate = ''.obs;

  

  void toggleItem(int id, bool value) {
    if (value) {
      selected.add(id);
    } else {
      selected.remove(id);
    }
  }

  void toggleSelectAll(bool value) {
    if (value) {
      selected.assignAll(items.map((e) => int.parse(e['id'].toString())));
    } else {
      selected.clear();
    }
  }

  bool get isAllSelected => items.isNotEmpty && selected.length == items.length;
}
