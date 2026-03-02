import 'dart:async';
import 'dart:convert';
import 'package:cws_app/Controller/main_screen_controller.dart';
import 'package:cws_app/network/api_client.dart';
import 'package:cws_app/views/outlets/return_screen.dart';
import 'package:cws_app/views/transaction/transaction_screeen.dart';
import 'package:floating_tabbar/lib.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:velocity_x/velocity_x.dart';
import '../../util/app_utils.dart';
import '../../widgets/constant.dart';
import 'add_outlet.dart';
import 'mark_visit.dart';
import 'new_sales.dart';
import 'outlet_controller/pjp_outlet_controller.dart';

class OutletDetailsScreen extends StatefulWidget {
  const OutletDetailsScreen(
      {super.key, required this.outlet, this.checkVisit = true});
  final Map outlet;
  final bool checkVisit;

  @override
  State<OutletDetailsScreen> createState() => _OutletDetailsScreenState();
}

class _OutletDetailsScreenState extends State<OutletDetailsScreen> {
  RxBool isCheckingOut = false.obs;

  // FIX: Use Get.put() instead of Get.find()
  late final CheckInController checkInController;

  @override
  void initState() {
    super.initState();

    // Initialize controller here
    checkInController = Get.put(CheckInController());

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (widget.checkVisit) {
        checkInController.markVisitCheck(widget.outlet["id"]);
      }
      if (widget.checkVisit) {
        checkInController.checkIn(widget.outlet["id"]);
      } else {
        checkInController.manuallyCheckIn(widget.outlet['id']);
      }
      checkInController.startCheckInTimer(
          widget.checkVisit, widget.outlet["id"]);
      checkInController
          .getOutletSales(widget.outlet['outlet_id'] ?? widget.outlet['id']);
    });
  }

  Future<void> checkOut(String pjpId) async {
    // Prevent multiple checkout requests
    if (isCheckingOut.value) return;

    var outletId = pjpId;
    isCheckingOut.value = true;

    var body = {"pjpid": outletId, 'checkout_time': DateTime.now().toString()};

    print("body is $body");

    var response = await ApiClient.post("Common/outlet_checkout", body);

    if (response.statusCode == 200) {
      var data = jsonDecode(response.body);
      AppUtils.snackBar("Outlet checked out successfully",
          backgroundColor: Colors.green, textColor: Colors.black);
      print('data $data');
      Get.back();
    }
    isCheckingOut.value = false;
  }

  @override
  Widget build(BuildContext context) {
    print("visit status is ${widget.checkVisit}");
    return Scaffold(
      appBar: AppBar(
        leading: AppUtils.backButton(),
        backgroundColor: appthemColor,
        elevation: 0,
        centerTitle: true,
        title: Text(widget.outlet["business_name"],
            style: const TextStyle(
                color: Colors.white,
                fontSize: 20,
                fontWeight: FontWeight.bold)),
      ),
      body: Column(
        children: [
          Container(
            height: 90,
            decoration: const BoxDecoration(
                color: appthemColor,
                borderRadius: BorderRadius.only(
                  bottomLeft: Radius.circular(20),
                  bottomRight: Radius.circular(20),
                )),
            child: SingleChildScrollView(
              physics: const NeverScrollableScrollPhysics(),
              clipBehavior: Clip.none,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Obx(
                        () => Text('₹ ${checkInController.totalSales.value} ',
                            style: const TextStyle(
                                color: Colors.white,
                                fontSize: 22,
                                fontWeight: FontWeight.bold)),
                      )
                    ],
                  ),
                  Container(
                    margin: const EdgeInsets.only(left: 20, right: 20, top: 20),
                    decoration: BoxDecoration(
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withOpacity(0.1),
                          blurRadius: 10,
                          spreadRadius: 5,
                        )
                      ],
                      color: Colors.white,
                      borderRadius: const BorderRadius.all(
                        Radius.circular(14),
                      ),
                    ),
                    child: Padding(
                      padding: const EdgeInsets.all(8.0),
                      child: Row(
                        children: [
                          Expanded(
                            child: GestureDetector(
                              onTap: () {
                                AppUtils.launchUrlFunction(
                                    'tel:${widget.outlet["mobile_number"]}');
                              },
                              child: Container(
                                height: 50,
                                width: double.infinity,
                                color: Colors.white10,
                                child: Column(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    const Icon(Icons.call_rounded,
                                        color: appthemColor, size: 28),
                                    Text('Call',
                                        style: TextStyle(
                                            color: Colors.grey.shade800,
                                            fontSize: 15,
                                            fontWeight: FontWeight.bold)),
                                  ],
                                ),
                              ),
                            ),
                          ),
                          Container(
                            height: 50,
                            width: 1,
                            color: Colors.black12,
                          ),
                          Expanded(
                            child: GestureDetector(
                              onTap: () {
                                AppUtils.launchUrlFunction(
                                    'https://www.google.com/maps/search/?api=1&query=${widget.outlet["latitude"]},${widget.outlet["longitude"]}');
                              },
                              child: Container(
                                height: 50,
                                width: double.infinity,
                                color: Colors.white10,
                                child: Column(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    const Icon(Icons.location_on_rounded,
                                        color: appthemColor, size: 28),
                                    Text('Location',
                                        style: TextStyle(
                                            color: Colors.grey.shade800,
                                            fontSize: 15,
                                            fontWeight: FontWeight.bold)),
                                  ],
                                ),
                              ),
                            ),
                          ),
                          Container(
                            height: 50,
                            width: 1,
                            color: Colors.black12,
                          ),
                          Expanded(
                            child: GestureDetector(
                              onTap: () {
                                Get.to(() => AddOutletScreen(
                                      isEdit: true,
                                      outlet: widget.outlet,
                                      isView: true,
                                    ));
                              },
                              child: Container(
                                height: 50,
                                width: double.infinity,
                                color: Colors.white10,
                                child: Column(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    const Icon(Icons.remove_red_eye,
                                        color: appthemColor, size: 28),
                                    Text('View',
                                        style: TextStyle(
                                            color: Colors.grey.shade800,
                                            fontSize: 15,
                                            fontWeight: FontWeight.bold)),
                                  ],
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 50),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: [
              Column(
                children: [
                  const Text("Check In Time",
                      style: TextStyle(
                          color: Color.fromARGB(255, 86, 67, 67),
                          fontSize: 14)),
                  const SizedBox(height: 5),
                  Obx(
                    () => Text(checkInController.checkInTime.value,
                        style: const TextStyle(
                            color: appthemColor,
                            fontSize: 16,
                            fontWeight: FontWeight.bold)),
                  ),
                  Obx(
                    () => InkWell(
                      onTap: (checkInController.isCheckIn.value ||
                              checkInController.isCheckOutDone.value)
                          ? null
                          : () async {
                              // Prevent multiple taps
                              if (checkInController.isLoading.value) return;

                              checkInController.isLoading.value = true;
                              final bool? result =
                                  await Get.to(() => MarkVisitScreen(
                                        outletId: widget.checkVisit
                                            ? widget.outlet["id"]
                                            : widget.outlet['outlet_id'],
                                        pjpId: widget.outlet["id"],
                                        manualVisit:
                                            widget.checkVisit ? false : true,
                                      ));

                              if (result == true) {
                                if (widget.checkVisit) {
                                  checkInController
                                      .checkIn(widget.outlet["id"]);
                                } else {
                                  checkInController
                                      .manuallyCheckIn(widget.outlet['id']);
                                }
                              }
                              checkInController.isLoading.value = false;
                            },
                      child: Container(
                        decoration: BoxDecoration(
                          color: checkInController.isCheckIn.value
                              ? const Color(0xAA008001)
                              : (checkInController.isCheckOutDone.value
                                  ? Colors.grey
                                  : appthemColor),
                          borderRadius: BorderRadius.circular(50.0),
                        ),
                        width: MediaQuery.of(context).size.width * 0.4,
                        child: Padding(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 20, vertical: 10),
                          child: Center(
                            child: checkInController.isLoading.value
                                ? const SizedBox(
                                    height: 20,
                                    width: 20,
                                    child: CircularProgressIndicator(
                                      color: Colors.white,
                                      strokeWidth: 2,
                                    ))
                                : Text(
                                    checkInController.isCheckIn.value
                                        ? "Checked In"
                                        : (checkInController
                                                .isCheckOutDone.value
                                            ? "Checked Out"
                                            : "Check In"),
                                    style: const TextStyle(
                                        color: Colors.white, fontSize: 16)),
                          ),
                        ),
                      ),
                    ),
                  )
                ],
              ),
              Container(width: 1, height: 70, color: Colors.grey.shade200),
              Obx(
                () => Column(
                  children: [
                    const Text("Check Out Time",
                        style: TextStyle(color: Colors.black, fontSize: 14)),
                    const SizedBox(height: 5),
                    Text(checkInController.checkOutTime.value,
                        style: const TextStyle(
                            color: appthemColor,
                            fontSize: 16,
                            fontWeight: FontWeight.bold)),
                    InkWell(
                      onTap: (!checkInController.isCheckIn.value ||
                              checkInController.isCheckOutDone.value ||
                              isCheckingOut.value)
                          ? null
                          : () async {
                              if (widget.checkVisit) {
                                await checkOut(widget.outlet["id"]);
                              } else {
                                await checkOut(checkInController.pjpId.value);
                              }
                            },
                      child: Container(
                        width: MediaQuery.of(context).size.width * 0.4,
                        decoration: BoxDecoration(
                          color: checkInController.isCheckOutDone.value
                              ? const Color(0xAA008001)
                              : (checkInController.isCheckIn.value &&
                                      !isCheckingOut.value
                                  ? appthemColor
                                  : Colors.grey),
                          borderRadius: BorderRadius.circular(50.0),
                        ),
                        padding: const EdgeInsets.symmetric(
                            horizontal: 20, vertical: 10),
                        child: Center(
                          child: isCheckingOut.value
                              ? const SizedBox(
                                  height: 20,
                                  width: 20,
                                  child: CircularProgressIndicator(
                                    color: Colors.white,
                                    strokeWidth: 2,
                                  ))
                              : Text(
                                  checkInController.isCheckOutDone.value
                                      ? "Checked Out"
                                      : "Check Out",
                                  style: const TextStyle(
                                      color: Colors.white, fontSize: 16),
                                ),
                        ),
                      ),
                    ),
                  ],
                ),
              )
            ],
          ),
          15.heightBox,
          Expanded(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 12.0),
              child: GridView(
                physics: const BouncingScrollPhysics(),
                padding: const EdgeInsets.symmetric(horizontal: 30),
                shrinkWrap: true,
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 2,
                  crossAxisSpacing: 12,
                  mainAxisSpacing: 12,
                ),
                children: [
                  // Mark Visit Button
                  Obx(() {
                    final isDisabled = checkInController.isMarkVisit.value ||
                        checkInController.isCheckOutDone.value;

                    return AbsorbPointer(
                      absorbing: isDisabled,
                      child: GestureDetector(
                        onTap: isDisabled
                            ? null
                            : () async {
                                // Prevent multiple taps
                                if (checkInController.isLoading.value) return;

                                checkInController.isLoading.value = true;
                                final bool? result =
                                    await Get.to(() => MarkVisitScreen(
                                          outletId: widget.checkVisit
                                              ? widget.outlet["id"]
                                              : widget.outlet['outlet_id'],
                                          pjpId: widget.outlet["id"],
                                          manualVisit:
                                              widget.checkVisit ? false : true,
                                        ));

                                if (result == true) {
                                  if (widget.checkVisit) {
                                    checkInController
                                        .checkIn(widget.outlet["id"]);
                                  } else {
                                    checkInController
                                        .manuallyCheckIn(widget.outlet['id']);
                                  }
                                }

                                final MainScreenController
                                    mainScreenController = Get.find();
                                mainScreenController.salesVisitCount();
                                mainScreenController.getDailySales();
                                checkInController.isLoading.value = false;
                              },
                        child: Card(
                          color: isDisabled ? Colors.green : null,
                          elevation: isDisabled ? 4 : 1,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(
                                isDisabled
                                    ? Icons.check_circle
                                    : Icons.settings_accessibility_rounded,
                                size: 50,
                                color: isDisabled ? Colors.white : appthemColor,
                              ),
                              const SizedBox(height: 10),
                              Text(
                                isDisabled ? 'Visited' : 'Mark Visit',
                                style: TextStyle(
                                  color:
                                      isDisabled ? Colors.white : Colors.black,
                                  fontSize: 16,
                                  fontWeight: isDisabled
                                      ? FontWeight.bold
                                      : FontWeight.normal,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    );
                  }),

                  // New Sale Button
                  Obx(
                    () => GestureDetector(
                      onTap: (checkInController.isShopClosed.value ||
                              !checkInController.isCheckIn.value ||
                              checkInController.isCheckOutDone.value)
                          ? null
                          : () {
                              Get.to(() => NewSalesScreen(
                                    outletId: widget.checkVisit
                                        ? widget.outlet["outlet_id"]
                                        : widget.outlet['id'],
                                  ));
                            },
                      child: Card(
                        color: (checkInController.isShopClosed.value ||
                                !checkInController.isCheckIn.value ||
                                checkInController.isCheckOutDone.value)
                            ? Colors.grey.shade200
                            : null,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          crossAxisAlignment: CrossAxisAlignment.center,
                          children: [
                            Icon(Icons.assignment,
                                size: 50,
                                color: (checkInController.isShopClosed.value ||
                                        !checkInController.isCheckIn.value ||
                                        checkInController.isCheckOutDone.value)
                                    ? Colors.grey
                                    : appthemColor),
                            const SizedBox(height: 10),
                            Text('New Sale',
                                style: TextStyle(
                                    color:
                                        (checkInController.isShopClosed.value ||
                                                !checkInController
                                                    .isCheckIn.value ||
                                                checkInController
                                                    .isCheckOutDone.value)
                                            ? Colors.grey
                                            : Colors.black,
                                    fontSize: 16)),
                          ],
                        ),
                      ),
                    ),
                  ),

                  // Transactions Button
                  GestureDetector(
                    onTap: () {
                      Get.to(() => TransactionScreen(
                            allTransaction: false,
                            outletId: widget.checkVisit
                                ? widget.outlet["outlet_id"]
                                : widget.outlet['id'],
                          ));
                    },
                    child: Card(
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        crossAxisAlignment: CrossAxisAlignment.center,
                        children: [
                          const Icon(Icons.currency_rupee_outlined,
                              size: 50, color: appthemColor),
                          const SizedBox(height: 10),
                          const Text('Transactions',
                              style:
                                  TextStyle(color: Colors.black, fontSize: 16)),
                        ],
                      ),
                    ),
                  ),

                  // Return Button
                  GestureDetector(
                    onTap: () {
                      Get.to(() => ReturnScreen(outletId: widget.outlet["id"]));
                    },
                    child: Card(
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        crossAxisAlignment: CrossAxisAlignment.center,
                        children: [
                          const Icon(Icons.assignment_return_rounded,
                              size: 50, color: appthemColor),
                          const SizedBox(height: 10),
                          const Text('Return',
                              style:
                                  TextStyle(color: Colors.black, fontSize: 16)),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          )
        ],
      ),
    );
  }
}
