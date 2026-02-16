import 'dart:convert';
import 'package:cws_app/widgets/no_content_widget.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:shimmer/shimmer.dart';
import '../../network/api_client.dart';
import '../../util/app_storage.dart';
import '../../util/app_utils.dart';
import '../../widgets/constant.dart';
import 'add_outlet.dart';
import 'outlet_detail_screen.dart';

class OutletsScreen extends StatefulWidget {
  const OutletsScreen({super.key});

  @override
  State<OutletsScreen> createState() => _OutletsScreenState();
}

class _OutletsScreenState extends State<OutletsScreen> {
  var listOfOutlets = [].obs;
  var listOfSearch = [].obs;
  var isLoading = false.obs;

  TextEditingController searchController = TextEditingController();

  getOutlets() async {
    isLoading(true);
    final userId = AppStorage.getUserId();
    ApiClient.post("Common/sales_outlet_list", {"emp_id": userId})
        .then((response) {
      if (response.statusCode == 200) {
        final data = response.body;
        listOfOutlets(jsonDecode(data)["sales_outlet_list"]);
        listOfOutlets(listOfOutlets.reversed.toList());
      } else {
        listOfOutlets([]);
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
    searchController.addListener(() {
      final searchQuery = searchController.text.toLowerCase();
      if (searchQuery.isEmpty) {
        listOfSearch.clear();
      } else {
        listOfSearch.value = listOfOutlets
            .where((outlet) =>
                outlet["business_name"]
                    .toString()
                    .toLowerCase()
                    .contains(searchQuery) ||
                outlet['address']
                    .toString()
                    .toLowerCase()
                    .contains(searchQuery))
            .toList();
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey.shade100,
      appBar: AppBar(
        backgroundColor: appthemColor,
        centerTitle: true,
        title: const Text(
          'Outlets',
          style: TextStyle(color: Colors.white, fontSize: 20),
        ),
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(bottom: Radius.circular(20)),
        ),
        leading: AppUtils.backButton(),
        actions: [
          IconButton(
            onPressed: () {
              Get.to(() => const AddOutletScreen());
            },
            icon: const Icon(Icons.add_business_rounded, color: Colors.white),
          ),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: () => getOutlets(),
        child: Obx(
          () => isLoading.value
              ? _buildShimmerList()
              : Column(
                  children: [
                    const SizedBox(height: 8),
                    _buildSearchBar(),
                    const SizedBox(height: 8),
                    Expanded(
                      child: listOfOutlets.isEmpty
                          ? const NoContentScreen()
                          : ListView.builder(
                              padding: const EdgeInsets.all(8),
                              itemCount: listOfSearch.isEmpty
                                  ? listOfOutlets.length
                                  : listOfSearch.length,
                              itemBuilder: (context, index) {
                                final outlet = listOfSearch.isEmpty
                                    ? listOfOutlets[index]
                                    : listOfSearch[index];

                                return _buildOutletCard(outlet);
                              },
                            ),
                    ),
                  ],
                ),
        ),
      ),
    );
  }

  /// **Modern Search Bar**
  Widget _buildSearchBar() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 12.0),
      child: TextField(
        controller: searchController,
        decoration: InputDecoration(
          hintText: 'Search Outlet',
          prefixIcon: const Icon(Icons.search),
          suffixIcon: searchController.text.isNotEmpty
              ? IconButton(
                  onPressed: () {
                    searchController.clear();
                    listOfSearch.clear();
                  },
                  icon: const Icon(Icons.clear),
                )
              : null,
          filled: true,
          fillColor: Colors.white,
          contentPadding:
              const EdgeInsets.symmetric(vertical: 0, horizontal: 16),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: BorderSide.none,
          ),
        ),
      ),
    );
  }

  /// **Outlet Card with Full Click Area**
  Widget _buildOutletCard(dynamic outlet) {
    return InkWell(
      borderRadius: BorderRadius.circular(12),
      onTap: () {
        Get.to(() => AddOutletScreen(
              isEdit: true,
              outlet: outlet,
              isView: true,
            ));
        // Navigate to details screen on card tap
        // Get.to(() => OutletDetailsScreen(
        //       outlet: outlet,
        //       checkVisit: false,
        //     ));
      },
      child: Card(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        elevation: 3,
        margin: const EdgeInsets.symmetric(vertical: 6),
        child: ListTile(
          contentPadding:
              const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          leading: CircleAvatar(
            radius: 26,
            backgroundColor: appthemColor,
            child: Text(
              outlet["business_name"][0].toUpperCase(),
              style: const TextStyle(color: Colors.white, fontSize: 20),
            ),
          ),
          title: Text(
            outlet["business_name"],
            style: const TextStyle(
                fontWeight: FontWeight.bold,
                fontSize: 16,
                color: Colors.black87),
          ),
          subtitle: Text(
            outlet["address"].replaceAll(RegExp(r'<[^>]*>'), '') ?? "",
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(color: Colors.black54, fontSize: 13),
          ),
          // trailing: IconButton(
          //   icon: const Icon(Icons.info_outline_rounded, color: Colors.blue),
          //   onPressed: () {
          //     Get.to(() => AddOutletScreen(
          //           isEdit: true,
          //           outlet: outlet,
          //           isView: true,
          //         ));
          //   },
          // ),
        ),
      ),
    );
  }

  /// **Shimmer Loader**
  Widget _buildShimmerList() {
    return ListView.builder(
      padding: const EdgeInsets.all(8),
      itemCount: 6,
      itemBuilder: (context, index) {
        return Shimmer.fromColors(
          baseColor: Colors.grey.shade300,
          highlightColor: Colors.grey.shade100,
          child: Card(
            shape:
                RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
            child: ListTile(
              contentPadding:
                  const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              leading: CircleAvatar(
                radius: 24,
                backgroundColor: Colors.grey.shade300,
              ),
              title: Container(
                height: 16,
                color: Colors.grey.shade300,
              ),
              subtitle: Container(
                margin: const EdgeInsets.only(top: 8),
                height: 12,
                color: Colors.grey.shade300,
              ),
            ),
          ),
        );
      },
    );
  }
}
