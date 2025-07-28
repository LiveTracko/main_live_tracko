import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:shimmer/shimmer.dart';

import '../../network/api_client.dart';
import '../../util/app_storage.dart';
import '../../util/app_utils.dart';
import '../../widgets/constant.dart';

class OutletsPjpScreen extends StatefulWidget {
  const OutletsPjpScreen({super.key});

  @override
  State<OutletsPjpScreen> createState() => _OutletsPjpScreenState();
}

class _OutletsPjpScreenState extends State<OutletsPjpScreen> {
  var listOfOutlets = [].obs;
  var isLoading = false.obs;
  var listOfDates = <String>[];
  var currentIndex = 0;

  getOutlets() async {
    isLoading(true);
    final userId = AppStorage.getUserId();
    ApiClient.post("Common/outlet_list", {"emp_id": userId}).then((response) {
      if (response.statusCode == 200) {
        final data = response.body;
        listOfOutlets(jsonDecode(data)["outlet_list"]);
        for (var element in listOfOutlets) {
          listOfDates.add(element["visit_date"]);
        }
        listOfDates = listOfDates.toSet().toList();
        listOfDates.sort((a, b) => a.compareTo(b));
        listOfDates = listOfDates.toList();

        final today = DateTime.now();
        final todayStr =
            "${today.year}-${today.month.toString().padLeft(2, "0")}-${today.day.toString().padLeft(2, "0")}";
        currentIndex = listOfDates.indexOf(todayStr);

        if (currentIndex == -1) {
          currentIndex = listOfDates.length - 1;
        }

        setState(() {});
      } else {
        listOfOutlets([]);
        isLoading(false);
      }
      isLoading(false);
    }).catchError((e) {
      isLoading(false);
      listOfOutlets([]);
      Get.snackbar("Error", e.toString());
    });
  }

  @override
  void initState() {
    super.initState();
    getOutlets();
  }

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;
    return Scaffold(
      appBar: AppBar(
        backgroundColor: appthemColor,
        centerTitle: true,
        title: const Text('PJP Outlets',
            style: TextStyle(color: Colors.white, fontSize: 20)),
        shape: const RoundedRectangleBorder(
            borderRadius: BorderRadius.vertical(
          bottom: Radius.circular(20),
        )),
        leading: AppUtils.backButton(),
      ),
      body: Obx(
        () => isLoading.value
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
                length: listOfDates.length,
                initialIndex: currentIndex,
                child: Column(
                  children: [
                    TabBar(
                      isScrollable: true,
                      labelColor: appthemColor,
                      unselectedLabelColor: Colors.grey,
                      indicatorColor: appthemColor,
                      tabs: listOfDates
                          .map((e) =>
                              Tab(text: AppUtils.getDateTimeFormatted(e)))
                          .toList(),
                      onTap: (index) {
                        setState(() {
                          currentIndex = index;
                        });
                      },
                    ),
                    const SizedBox(height: 4),
                    Expanded(
                      child: listOfOutlets.isEmpty
                          ? Center(
                              child: Column(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Image.asset('assets/no_outlets.png',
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
                              itemCount: listOfOutlets.length,
                              itemBuilder: (context, index) {
                                final outlet = listOfOutlets[index];
                                if (outlet["visit_date"] !=
                                    listOfDates[currentIndex]) {
                                  return const SizedBox.shrink();
                                }
                                return Card(
                                  shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(12)),
                                  elevation: 3,
                                  margin: const EdgeInsets.symmetric(
                                      vertical: 6, horizontal: 12),
                                  child: Padding(
                                    padding: const EdgeInsets.all(12),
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
                                              Text(outlet["business_name"],
                                                  style: const TextStyle(
                                                    fontWeight: FontWeight.bold,
                                                    fontSize: 16,
                                                  )),
                                              const SizedBox(height: 4),
                                              Text(
                                                'Lat: ${outlet["latitude"]} | Long: ${outlet["longitude"]}',
                                                style: const TextStyle(
                                                    fontSize: 12,
                                                    color: Colors.grey),
                                              ),
                                              const SizedBox(height: 4),
                                              if (outlet['amount'] != null &&
                                                  outlet['amount'] != "0")
                                                Text(
                                                  'Sales: ₹ ${outlet['amount']}',
                                                  style: const TextStyle(
                                                      fontWeight:
                                                          FontWeight.w500,
                                                      fontSize: 14,
                                                      color: Colors.green),
                                                ),
                                            ],
                                          ),
                                        ),
                                        if (outlet['visit_status'] == '2')
                                          Container(
                                            padding: const EdgeInsets.symmetric(
                                                horizontal: 8, vertical: 4),
                                            decoration: BoxDecoration(
                                              color: Colors.green,
                                              borderRadius:
                                                  BorderRadius.circular(8),
                                            ),
                                            child: const Text("Visited",
                                                style: TextStyle(
                                                    color: Colors.white,
                                                    fontSize: 12)),
                                          ),
                                      ],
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
  }
}
