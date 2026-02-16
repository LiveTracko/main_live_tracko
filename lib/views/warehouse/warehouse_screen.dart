import 'dart:convert';

import 'package:cws_app/views/warehouse/warehouse_detail_screen.dart';
import 'package:cws_app/widgets/no_content_widget.dart';
import 'package:flutter/material.dart';
import 'package:flutter_widget_from_html/flutter_widget_from_html.dart';
import 'package:get/get.dart';
import 'package:shimmer/shimmer.dart';

import '../../network/api_client.dart';
import '../../util/app_utils.dart';
import '../../widgets/constant.dart';

class WarehouseScreen extends StatefulWidget {
  const WarehouseScreen({super.key});

  @override
  State<WarehouseScreen> createState() => _WarehouseScreenState();
}

class _WarehouseScreenState extends State<WarehouseScreen> {
  var listOfProduct = [].obs;
  var listOfSearch = [].obs;
  var isLoading = false.obs;
  TextEditingController searchController = TextEditingController();

  getWarehouse() async {
    isLoading(true);
    listOfProduct([]);
    try {
      final response = await ApiClient.post("Service/warehouse_list", {});
      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        listOfProduct(data["data"]);
        isLoading(false);
      } else {
        isLoading(false);
        listOfProduct([]);
      }
    } catch (e) {
      isLoading(false);
      listOfProduct([]);
    }
  }

  @override
  void initState() {
    super.initState();
    getWarehouse();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
        appBar: AppBar(
          centerTitle: true,
          backgroundColor: appthemColor,
          title: const Text('Warehouse',
              style: TextStyle(color: Colors.white, fontSize: 20)),
          leading: AppUtils.backButton(),
          shape: const RoundedRectangleBorder(
              borderRadius: BorderRadius.vertical(
            bottom: Radius.circular(20),
          )),
        ),
        body: Column(children: [
          const SizedBox(height: 3),
          Obx(
            () => Padding(
              padding: const EdgeInsets.all(8.0),
              child: TextField(
                controller: searchController,
                onChanged: (value) {
                  listOfSearch.clear();
                  for (var i = 0; i < listOfProduct.length; i++) {
                    if (listOfProduct[i]["warehouse_name"]
                        .toString()
                        .toLowerCase()
                        .contains(value.toLowerCase())) {
                      listOfSearch.add(listOfProduct[i]);
                    }
                  }
                },
                decoration: InputDecoration(
                  hintText: 'Search Warehouse',
                  hintStyle: TextStyle(color: Colors.grey.shade500),
                   filled: true,
                  fillColor: Colors.grey.shade100,
                  prefixIcon: const Icon(Icons.search, color: Colors.grey),
                  suffixIcon: (searchController.text.isNotEmpty ||
                          listOfSearch.isNotEmpty)
                      ? GestureDetector(
                          onTap: () {
                            listOfSearch.clear();
                            searchController.clear();
                          },
                          child: const Icon(Icons.clear, color: Colors.grey),
                        )
                      : null,
                  contentPadding:
                      const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                  enabledBorder: OutlineInputBorder(
                    borderSide: BorderSide(color: Colors.grey.shade300),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderSide: BorderSide(
                        color: Theme.of(context).primaryColor, width: 1.5),
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                style: const TextStyle(fontSize: 16),
              ),
            ),
          ),
          Obx(
            () => isLoading.value
                ? Expanded(
                    child: Shimmer.fromColors(
                        baseColor: Colors.grey.shade300,
                        highlightColor: Colors.grey.shade100,
                        child: ListView.separated(
                            itemBuilder: ((context, index) => ClipRRect(
                                  borderRadius: BorderRadius.circular(10),
                                  child: ListTile(
                                    tileColor: Colors.grey.shade100,
                                    title: ClipRRect(
                                      borderRadius: BorderRadius.circular(10),
                                      child: Container(
                                        height: 20,
                                        color: Colors.grey.shade300,
                                      ),
                                    ),
                                    subtitle: ClipRRect(
                                      borderRadius: BorderRadius.circular(10),
                                      child: Container(
                                        height: 15,
                                        color: Colors.grey.shade300,
                                      ),
                                    ),
                                    trailing: Icon(
                                      Icons.arrow_forward_ios_rounded,
                                      color: Colors.grey.shade300,
                                    ),
                                  ),
                                )),
                            separatorBuilder: (context, index) => SizedBox(
                                  height: 10,
                                ),
                            itemCount: 10)),
                  )
                : Expanded(
                    child: listOfProduct.isEmpty
                        ? NoContentScreen()
                        : ListView.separated(
                            separatorBuilder: (context, index) =>
                                const SizedBox(height: 15),
                            padding: const EdgeInsets.all(12),
                            itemCount: listOfSearch.isNotEmpty
                                ? listOfSearch.length
                                : listOfProduct.length,
                            itemBuilder: (context, index) {
                              final warehouse = listOfSearch.isNotEmpty
                                  ? listOfSearch[index]
                                  : listOfProduct[index];
                              return InkWell(
                                onTap: () {
                                  Get.to(() => WarehouseDetailScreen(
                                      warehouse: warehouse));
                                },
                                child: Container(
                                  decoration: BoxDecoration(
                                    color: Colors.grey
                                        .shade300, // Slightly off-white to stand out
                                    borderRadius: BorderRadius.circular(16),
                                    boxShadow: [
                                      BoxShadow(
                                        color: Colors.black.withOpacity(0.08),
                                        blurRadius: 8,
                                        offset: const Offset(0, 4),
                                      ),
                                    ],
                                  ),
                                  margin: const EdgeInsets.symmetric(
                                      vertical: 4, horizontal: 2),
                                  padding: const EdgeInsets.all(16),
                                  child: Row(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Container(
                                        padding: const EdgeInsets.all(10),
                                        decoration: BoxDecoration(
                                          color: appthemColor.withOpacity(0.1),
                                          borderRadius:
                                              BorderRadius.circular(12),
                                        ),
                                        child: const Icon(
                                          Icons.warehouse_rounded,
                                          color: appthemColor,
                                          size: 30,
                                        ),
                                      ),
                                      const SizedBox(width: 14),
                                      Expanded(
                                        child: Column(
                                          crossAxisAlignment:
                                              CrossAxisAlignment.start,
                                          children: [
                                            Text(
                                              warehouse["warehouse_name"] ?? '',
                                              style: const TextStyle(
                                                fontSize: 17,
                                                fontWeight: FontWeight.w600,
                                              ),
                                            ),
                                            const SizedBox(height: 6),
                                            HtmlWidget(
                                              warehouse["address"] ?? '',
                                            ),
                                            const SizedBox(height: 4),
                                            Text(
                                              'Lat: ${warehouse["latitude"]}, Long: ${warehouse["logitude"]}',
                                              style: const TextStyle(
                                                fontSize: 13,
                                                color: Colors.black54,
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                      const Icon(
                                        Icons.chevron_right_rounded,
                                        size: 24,
                                        color: Colors.grey,
                                      ),
                                    ],
                                  ),
                                ),
                              );
                            }),
                  ),
          ),
        ]));
  }
}
