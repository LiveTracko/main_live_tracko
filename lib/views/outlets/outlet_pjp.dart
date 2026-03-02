import 'package:cws_app/Controller/pjp_outlet_controller.dart';
import 'package:cws_app/Controller/route_plan_controller.dart';
import 'package:cws_app/views/outlets/outlet_detail_screen.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:html/parser.dart' as html_parser;
import 'package:shimmer/shimmer.dart';
import 'package:sizer/sizer.dart';
import 'package:intl/intl.dart';
import '../../util/app_storage.dart';
import '../../util/app_utils.dart';
import '../../widgets/constant.dart';

class OutletsPjpScreen extends StatefulWidget {
  const OutletsPjpScreen({super.key});

  @override
  State<OutletsPjpScreen> createState() => _OutletsPjpScreenState();
}

class _OutletsPjpScreenState extends State<OutletsPjpScreen> {
  // var listOfOutlets = [].obs;
  // var isLoading = false.obs;
  // var listOfDates = <String>[];
  // var currentIndex = 0;
  final routeCtrl = Get.put(RoutePlanController());
  static final now = DateTime.now();
  final formattedDate = DateFormat('yyyy-MM-dd').format(now);

  final PjpOutletController _pjpOutletController =
      Get.put(PjpOutletController());

  // getOutlets() async {
  //   isLoading(true);
  //   final userId = AppStorage.getUserId();
  //   await ApiClient.post("Common/outlet_list", {"emp_id": userId})
  //       .then((response) {
  //     if (response.statusCode == 200) {
  //       final data = response.body;
  //       listOfOutlets(jsonDecode(data)["outlet_list"]);
  //       for (var element in listOfOutlets) {
  //         listOfDates.add(element["visit_date"]);
  //       }
  //       listOfDates = listOfDates.toSet().toList();
  //       listOfDates.sort((a, b) => a.compareTo(b));
  //       listOfDates = listOfDates.toList();

  //       final today = DateTime.now();
  //       final todayStr =
  //           "${today.year}-${today.month.toString().padLeft(2, "0")}-${today.day.toString().padLeft(2, "0")}";
  //       currentIndex = listOfDates.indexOf(todayStr);

  //       if (currentIndex == -1) {
  //         currentIndex = listOfDates.length - 1;
  //       }

  //       setState(() {});
  //     } else {
  //       listOfOutlets([]);
  //       isLoading(false);
  //     }
  //     isLoading(false);
  //   }).catchError((e) {
  //     isLoading(false);
  //     listOfOutlets([]);
  //     Get.snackbar("Error", e.toString());
  //   });
  // }

  @override
  void initState() {
    super.initState();
    _pjpOutletController.getOutletData();
    _pjpOutletController.getOutlets();
  }

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;

    return Obx(() {
      final selectedDate = routeCtrl.selectedDate.value.isNotEmpty
          ? routeCtrl.selectedDate.value
          : (_pjpOutletController.listOfDates.isNotEmpty
              ? _pjpOutletController
                  .listOfDates[_pjpOutletController.currentIndex.value]
              : "");

      bool isSame = selectedDate == formattedDate;
      return Scaffold(
        appBar: AppBar(
          backgroundColor: appthemColor,
          centerTitle: true,
          title: const Text('PJP Outletsr',
              style: TextStyle(color: Colors.white, fontSize: 20)),
          shape: const RoundedRectangleBorder(
              borderRadius: BorderRadius.vertical(
            bottom: Radius.circular(20),
          )),
          leading: AppUtils.backButton(),
          actions: [
            isSame
                ? GestureDetector(
                    onTap: () {
                      routeCtrl.items.assignAll(
                        _pjpOutletController.outletData
                            .expand((outletData) => outletData.outletList)
                            .map((e) => {
                                  'id': e['id'] ?? '', // fallback if null
                                  'name': e['business_name'] ??
                                      '', // fallback if null
                                  'address': removeHtmlTags(
                                      e['address'] ?? ''), // fallback if null
                                })
                            .toList(),
                      );

                      showDialog(
                        context: context,
                        builder: (ctx) {
                          return Padding(
                            padding: EdgeInsets.only(top: 5.h),
                            child: AlertDialog(
                              title: const Text(
                                "Choose your route",
                                style: TextStyle(fontSize: 18),
                              ),
                              contentPadding: EdgeInsets.all(0),
                              content: Obx(() => SingleChildScrollView(
                                    child: Column(
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                        // ✅ Select All Checkbox
                                        CheckboxListTile(
                                          title: const Text("Select All"),
                                          value: routeCtrl.isAllSelected,
                                          onChanged: (val) => routeCtrl
                                              .toggleSelectAll(val ?? false),
                                        ),
                                        const Divider(),

                                        // ✅ Items List
                                        ...routeCtrl.items.map((item) {
                                          final id =
                                              int.parse(item['id'].toString());
                                          return CheckboxListTile(
                                            dense: true,
                                            visualDensity:
                                                VisualDensity.compact,
                                            contentPadding:
                                                EdgeInsets.symmetric(
                                                    horizontal: 25,
                                                    vertical: 0),
                                            title: Text(item['name']),
                                            subtitle: Text(item['address']),
                                            value:
                                                routeCtrl.selected.contains(id),
                                            onChanged: (val) => routeCtrl
                                                .toggleItem(id, val ?? false),
                                          );
                                        }),
                                      ],
                                    ),
                                  )),
                              actions: [
                                TextButton(
                                  onPressed: () => Navigator.pop(ctx),
                                  child: const Text("Cancel"),
                                ),
                                ElevatedButton(
                                  onPressed: () async {
                                    final storedUserId = AppStorage.getUserId();
                                    AppUtils.showLoader();

                                    await _pjpOutletController.saveOutletData(
                                      routeCtrl.selected,
                                      storedUserId,
                                      formattedDate,
                                      formattedDate,
                                    );

                                    await _pjpOutletController.getOutlets();

                                    // ignore: use_build_context_synchronously
                                    AppUtils.hideLoader();
                                    Navigator.pop(ctx);
                                  },
                                  child: const Text("Save"),
                                ),
                              ],
                            ),
                          );
                        },
                      );
                    },
                    child: Container(
                      margin: const EdgeInsets.all(6),
                      padding: const EdgeInsets.symmetric(
                          horizontal: 10, vertical: 6),
                      decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(10),
                          color: appthemColor,
                          border: Border.all(color: Colors.white, width: 2)),
                      child: const Text(
                        'Create Route Plan',
                        style: TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.bold,
                          fontSize: 14,
                        ),
                      ),
                    ),
                  )
                : SizedBox.shrink()
          ],
        ),
        body: Obx(
          () => _pjpOutletController.isLoading.value
              ? Shimmer.fromColors(
                  baseColor: Colors.grey.shade300,
                  highlightColor: Colors.grey.shade100,
                  child: Padding(
                    padding: const EdgeInsets.all(8.0),
                    child: Column(
                      children: [
                        Container(
                          height: 40,
                          width: screenWidth,
                          color: Colors.grey.shade300,
                        ),
                        const SizedBox(height: 10),
                        Expanded(
                          child: ListView.separated(
                            itemBuilder: (context, index) => ClipRRect(
                              borderRadius: BorderRadius.circular(10),
                              child: ListTile(
                                tileColor: Colors.grey.shade100,
                                title: Container(
                                  color: Colors.grey.shade300,
                                  height: 20,
                                ),
                                subtitle: Container(
                                  color: Colors.grey.shade300,
                                  height: 15,
                                  width: 100,
                                ),
                                trailing: Container(
                                  color: Colors.grey.shade300,
                                  height: 20,
                                  width: 50,
                                ),
                                leading: CircleAvatar(
                                  backgroundColor: Colors.grey.shade300,
                                  radius: 30,
                                ),
                              ),
                            ),
                            separatorBuilder: (context, index) =>
                                const SizedBox(height: 10),
                            itemCount: 10,
                          ),
                        ),
                      ],
                    ),
                  ),
                )
              : DefaultTabController(
                  length: _pjpOutletController.listOfDates.length,
                  initialIndex: _pjpOutletController.currentIndex.value,
                  child: Column(
                    children: [
                      TabBar(
                        isScrollable: true,
                        labelColor: appthemColor,
                        unselectedLabelColor: Colors.grey,
                        indicatorColor: appthemColor,
                        tabs: _pjpOutletController.listOfDates
                            .map((e) =>
                                Tab(text: AppUtils.getDateTimeFormatted(e)))
                            .toList(),
                        onTap: (index) {
                          routeCtrl.selectedDate.value =
                              _pjpOutletController.listOfDates[index];

                          _pjpOutletController.currentIndex.value = index;
                        },
                      ),
                      const SizedBox(height: 4),
                      Expanded(
                        child: _pjpOutletController.listOfOutlets.isEmpty
                            ? Center(
                                child: Column(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    Image.asset('assets/no_content.jpg',
                                        height: 200),
                                    const SizedBox(height: 10),
                                    const Text(
                                      "No outlets found for this date.",
                                      style: TextStyle(
                                          fontSize: 16, color: Colors.grey),
                                    ),
                                  ],
                                ),
                              )
                            : ListView.builder(
                                padding: const EdgeInsets.all(8),
                                itemCount:
                                    _pjpOutletController.listOfOutlets.length,
                                itemBuilder: (context, index) {
                                  final outlet =
                                      _pjpOutletController.listOfOutlets[index];
                                  if (outlet["visit_date"] !=
                                      _pjpOutletController.listOfDates[
                                          _pjpOutletController
                                              .currentIndex.value]) {
                                    return const SizedBox.shrink();
                                  }
                                  return GestureDetector(
                                    onTap: () {
                                      if (isSame) {
                                        Get.to(
                                            () => OutletDetailsScreen(
                                                  outlet: outlet,
                                                  checkVisit: true,
                                                ),
                                            transition:
                                                Transition.noTransition);
                                      } else {
                                        AppUtils.warningDialogue(
                                            'This store visit has already ended. You can’t check in now');
                                      }
                                    },
                                    child: Card(
                                      shape: RoundedRectangleBorder(
                                          borderRadius:
                                              BorderRadius.circular(10)),
                                      elevation: 3,
                                      margin: const EdgeInsets.symmetric(
                                          vertical: 6, horizontal: 10),
                                      child: Padding(
                                        padding: const EdgeInsets.all(10),
                                        child: Row(
                                            crossAxisAlignment:
                                                CrossAxisAlignment.start,
                                            children: [
                                              CircleAvatar(
                                                backgroundColor: appthemColor,
                                                child: Text(
                                                  outlet["business_name"][0],
                                                  style: const TextStyle(
                                                      color: Colors.white),
                                                ),
                                              ),
                                              const SizedBox(width: 12),
                                              Expanded(
                                                child: Column(
                                                  crossAxisAlignment:
                                                      CrossAxisAlignment.start,
                                                  children: [
                                                    Row(
                                                      mainAxisAlignment:
                                                          MainAxisAlignment
                                                              .spaceBetween,
                                                      children: [
                                                        Expanded(
                                                          child: Text(
                                                              outlet[
                                                                  "business_name"],
                                                              style:
                                                                  const TextStyle(
                                                                overflow:
                                                                    TextOverflow
                                                                        .ellipsis,
                                                                fontWeight:
                                                                    FontWeight
                                                                        .bold,
                                                                fontSize: 16,
                                                              )),
                                                        ),
                                                        if (outlet['amount'] !=
                                                                null &&
                                                            outlet['amount'] !=
                                                                "0")
                                                          Text(
                                                            'Sales: ₹ ${outlet['amount']}',
                                                            style: const TextStyle(
                                                                fontWeight:
                                                                    FontWeight
                                                                        .w500,
                                                                fontSize: 14,
                                                                color: Colors
                                                                    .green),
                                                          ),
                                                      ],
                                                    ),
                                                    const SizedBox(height: 2),
                                                    Text(
                                                      removeHtmlTags(
                                                          outlet['address']),
                                                      style: const TextStyle(
                                                          fontSize: 12,
                                                          color: Colors.grey),
                                                    ),

                                                    // Text(
                                                    //   'Lat: ${outlet["latitude"]} | Long: ${outlet["longitude"]}',
                                                    //   style: const TextStyle(
                                                    //       fontSize: 12,
                                                    //       color: Colors.grey),
                                                    // ),
                                                    // const SizedBox(height: 4),
                                                    // if (outlet['amount'] != null &&
                                                    //     outlet['amount'] != "0")
                                                    //   Text(
                                                    //     'Sales: ₹ ${outlet['amount']}',
                                                    //     style: const TextStyle(
                                                    //         fontWeight:
                                                    //             FontWeight.w500,5
                                                    //         fontSize: 14,
                                                    //         color: Colors.green),
                                                    //   ),
                                                  ],
                                                ),
                                              ),
                                              if (outlet['visit_status'] ==
                                                  '2') ...[
                                                SizedBox(width: 3.w),
                                                Container(
                                                  padding: const EdgeInsets
                                                      .symmetric(
                                                      horizontal: 8,
                                                      vertical: 4),
                                                  decoration: BoxDecoration(
                                                    color: Colors.green,
                                                    borderRadius:
                                                        BorderRadius.circular(
                                                            8),
                                                  ),
                                                  child: const Text("Visited",
                                                      style: TextStyle(
                                                          color: Colors.white,
                                                          fontSize: 12)),
                                                ),
                                              ],
                                            ]),
                                      ),
                                    ),
                                  );
                                },
                              ),
                      )
                    ],
                  ),
                ),
        ),
      );
    });
  }

  String removeHtmlTags(String htmlString) {
    final document = html_parser.parse(htmlString);
    return document.body?.text ?? htmlString;
  }
}
