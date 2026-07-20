import 'dart:convert';
import 'dart:developer';
import 'package:cws_app/Controller/main_screen_controller.dart';
import 'package:cws_app/Controller/notification_controller.dart';
import 'package:cws_app/helper/app_static.dart';
import 'package:cws_app/network/api_client.dart';
import 'package:cws_app/services/user_services.dart';
import 'package:cws_app/util/app_storage.dart';
import 'package:cws_app/util/colors.dart';
import 'package:cws_app/views/hrms/hrms_screen.dart';
import 'package:cws_app/views/login/login_screens.dart';
import 'package:cws_app/views/map_history.dart';
import 'package:cws_app/views/performace/performance_screen.dart';
import 'package:cws_app/widgets/constant.dart';
import 'package:floating_tabbar/Widgets/airoll.dart';
import 'package:floating_tabbar/lib.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:get/get.dart';
import 'package:in_app_review/in_app_review.dart';
import 'package:lottie/lottie.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:sizer/sizer.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../Controller/location_controller.dart';
import '../../util/app_utils.dart';
import '../about_us/feedback_screen.dart';
import '../attendance/add_addendance_screen.dart';
import '../attendance/attendance_screen.dart';
import '../collateral/collateral_screen.dart';
import '../da_form/da_generic_form.dart';
import '../editProfile/my_info_screen.dart';
import '../notification/Notification.dart';
import '../outlets/add_outlet.dart';
import '../outlets/outlet_pjp.dart';
import '../outlets/outlets_screen.dart';
import '../products/product_screen.dart';
import '../transaction/transaction_screeen.dart';
import '../warehouse/warehouse_screen.dart';
import "package:http/http.dart" as http;
// ignore: depend_on_referenced_packages
import 'package:intl/intl.dart';

class MainScreen extends StatefulWidget {
  const MainScreen({super.key});

  @override
  State<MainScreen> createState() => _MainScreenState();
}

class _MainScreenState extends State<MainScreen> {
  String logo = "";
  LocationService? _locationService;
  final InAppReview inAppReview = InAppReview.instance;
  NotificationController notificationController =
      Get.put(NotificationController());

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      await checkAttendance();
      showGreetDialogOncePerDay();
      // AppUtils.greetDialogue();
      await mainScreenController.getDailySales();
      await mainScreenController.salesVisitCount();
      getLogo();
      await checkLocationPermission();
      mainScreenController.getAppInfo();
      getAttendance();
      await notificationController.getNotifications();
    });
  }

  Future<void> showGreetDialogOncePerDay() async {
    final prefs = await SharedPreferences.getInstance();
    final today = DateTime.now();
    final lastShownDate = prefs.getString('lastGreetDate');

    // If not shown today
    if (lastShownDate != "${today.year}-${today.month}-${today.day}") {
      AppUtils.greetDialogue(); // ✅ Your dialog call

      await prefs.setString(
          'lastGreetDate', "${today.year}-${today.month}-${today.day}");
    }
  }

  @override
  void dispose() {
    _locationService?.stopLocationUpdates();
    super.dispose();
  }

  Future<void> checkLocationPermission() async {
    await AppUtils.getCurrentPosition();
  }

  Future<void> getAttendance() async {
    String userId = AppStorage.getUserId();
    var response =
        await ApiClient.post('Common/attendance_list', {'emp_id': userId});

    if (response.statusCode == 200) {
      final data = jsonDecode(response.body);
      final presentList = data['present_list'] as List<dynamic>;

      String today = DateFormat('dd/MM/yyyy').format(DateTime.now());
      for (var e in presentList) {
        print('checking ${e['check_in']} == $today');
        if (DateFormat('dd/MM/yyyy').format(DateTime.parse(e['check_in'])) ==
            today.toString()) {
          print('todays date found ${e['check_in']}');
          staticData.logInTime =
              DateFormat('HH:mm a').format(DateTime.parse(e['check_in']));
        }
      }
    }

    _locationService = LocationService(userId);
    _locationService?.startLocationUpdates();
  }

  Future<void> checkAttendance() async {
    final userId = AppStorage.getUserId();
    final response = await ApiClient.post(
      "Common/attendance_list",
      {'emp_id': userId},
    );

    print('response ${response.statusCode}');
    if (response.statusCode == 200) {
      final data = jsonDecode(response.body);
      final presentList = data['present_list'] as List<dynamic>;
      final absentList = data['absent_list'] as List<dynamic>;

      String today = DateFormat('dd/MM/yyyy').format(DateTime.now());
      bool checkedInToday = false;
      for (var e in presentList) {
        final checkInDate = DateTime.tryParse(e['check_in'] ?? '');
        if (checkInDate != null &&
            DateFormat('dd/MM/yyyy').format(checkInDate) == today) {
          checkedInToday = true;
          break;
        }
      }

      if (!checkedInToday) {
        bool absentToday = false;
        for (var e in absentList) {
          final leaveDay = DateTime.tryParse(e['leave_day'] ?? '');
          if (leaveDay != null &&
              DateFormat('dd/MM/yyyy').format(leaveDay) == today) {
            absentToday = true;
            break;
          }
        }

        if (absentToday) {
          Get.dialog(
            WillPopScope(
              onWillPop: () async {
                SystemNavigator.pop();
                return false;
              },
              child: AlertDialog(
                title: Text(
                  "Absent Today",
                  style: TextStyle(color: Colors.black),
                ),
                content: Text(
                  "You are absent today",
                  style: TextStyle(color: Colors.black),
                ),
                backgroundColor: Colors.white,
                actions: [
                  TextButton(
                    onPressed: () async {
                      await AppStorage.clearAll();
                      Get.offAll(() => CustomerLoginScreen());
                    },
                    child: Text("Logout"),
                  ),
                  TextButton(
                    onPressed: () {
                      SystemNavigator.pop();
                    },
                    child: Text("Close App"),
                  ),
                ],
              ),
            ),
            barrierDismissible: false,
          );
        } else {
          Get.to(() => AddAttendanceScreen());
        }
      }
    } else {
      AppUtils.snackBar("Failed to check attendance, Please try again later.",
          backgroundColor: Colors.green.shade500);
    }
  }

  Future<void> checkOut() async {
    String userId = AppStorage.getUserId();
    var body = {'emp_id': userId, 'check_out': DateTime.now().toString()};

    var response = await ApiClient.post('Common/present_mark', body);
    print('checkout done response is ${response.body}');
    if (response.statusCode == 200) {
      print("closing app");
      SystemNavigator.pop();
    }
  }

  Future<void> getLogo() async {
    var headers = {'x-api-key': 'ftc_apikey@'};

    final response = await http.post(
        Uri.parse("${staticData.baseUrl}/Common/websetting"),
        headers: headers);

    if (response.statusCode == 200) {
      final data = jsonDecode(response.body);
      // print("logo response is 200 and got logo data ");
      if (mounted) {
        setState(() {
          logo = data['websetting_fetch']['value'];
        });
      }
    } else {
      // AppUtils.snackBar("Sales visit count not found, Please try again later.",
      //     backgroundColor: Colors.green.shade500);
    }
  }

  final MainScreenController mainScreenController = Get.find();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      drawerEnableOpenDragGesture: false,
      floatingActionButton: Padding(
        padding: const EdgeInsets.only(bottom: 30.0),
        child: FloatingActionButton(
            shape:
                RoundedRectangleBorder(borderRadius: BorderRadius.circular(50)),
            onPressed: () {
              Get.to(() => VisitedPlacesScreen());
            },
            child: ImageIcon(
              AssetImage('assets/location.png'),
              color: kPrimaryColor,
              size: 35,
            )),
      ),
      appBar: AppBar(
        leading: Builder(
          builder: (context) => IconButton(
              icon: const Icon(Icons.menu, color: Colors.white),
              onPressed: () => Scaffold.of(context).openDrawer()),
        ),
        backgroundColor: appthemColor,
        elevation: 0,
        centerTitle: true,
        // title: Image.asset(
        //   "assets/logo.png",
        //   color: Colors.white,
        //   height: 23,
        // ),
        actions: [
          Obx(() {
            final count = notificationController.notificationCount.value;

            return Stack(
              clipBehavior: Clip.none,
              children: [
                IconButton(
                  icon: const FaIcon(
                    FontAwesomeIcons.bell,
                    color: Colors.white,
                    size: 22,
                  ),
                  onPressed: () {
                    Get.to(() => const NoticeFication());
                  },
                ),
                if (count > 0)
                  Positioned(
                    right: 4,
                    top: 4,
                    child: Container(
                      padding: const EdgeInsets.all(3),
                      decoration: const BoxDecoration(
                        color: Colors.red,
                        shape: BoxShape.circle,
                      ),
                      constraints: const BoxConstraints(
                        minWidth: 16,
                        minHeight: 16,
                      ),
                      child: Text(
                        '$count',
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 10,
                          fontWeight: FontWeight.bold,
                        ),
                        textAlign: TextAlign.center,
                      ),
                    ),
                  ),
              ],
            );
          }),
          const SizedBox(width: 10),
        ],
      ),
      drawer: buildDrawer(context),
      body: SafeArea(
        child: Column(
          children: [
            Container(
              height: 80,
              decoration: const BoxDecoration(
                  color: appthemColor,
                  borderRadius: BorderRadius.only(
                    bottomLeft: Radius.circular(20),
                    bottomRight: Radius.circular(20),
                  )),
              child: Stack(
                clipBehavior: Clip.none,
                children: [
                  Positioned(
                    bottom: -50,
                    left: 0,
                    right: 0,
                    top: 0,
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Obx(
                          () => Text(
                              "Hello, ${UserServices.instance.userDetails.value.name?.toString().split(" ").first ?? ''}",
                              style: const TextStyle(
                                  color: Colors.white,
                                  fontSize: 20,
                                  fontWeight: FontWeight.bold)),
                        ),
                        Container(
                          margin:
                              EdgeInsets.only(left: 2.w, right: 2.w, top: 2.h),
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
                              Radius.circular(20),
                            ),
                          ),
                          child: Padding(
                            padding: const EdgeInsets.all(6.0),
                            child: Row(
                              children: [
                                Expanded(
                                  child: Column(
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    children: [
                                      Text('Daily Sales',
                                          style: TextStyle(
                                              color: Colors.grey.shade700,
                                              fontSize: 16,
                                              fontWeight: FontWeight.bold)),
                                      Text(
                                          '₹ ${priceFormatter(mainScreenController.dailySales.value)}',
                                          style: TextStyle(
                                              color: appthemColor,
                                              fontSize: 16,
                                              fontWeight: FontWeight.bold)),
                                    ],
                                  ),
                                ),
                                Container(
                                  height: 50,
                                  width: 1,
                                  color: Colors.black12,
                                ),
                                Expanded(
                                  child: Padding(
                                    padding: const EdgeInsets.symmetric(
                                        horizontal: 4.0),
                                    child: Column(
                                      mainAxisAlignment:
                                          MainAxisAlignment.center,
                                      children: [
                                        Text('Monthly Target',
                                            maxLines: 1,
                                            overflow: TextOverflow.ellipsis,
                                            style: TextStyle(
                                                color: Colors.grey.shade700,
                                                fontSize: 16,
                                                fontWeight: FontWeight.bold)),
                                        Text(
                                            '₹ ${priceFormatter(mainScreenController.target.value)}',
                                            style: TextStyle(
                                                color: appthemColor,
                                                fontSize: 16,
                                                fontWeight: FontWeight.bold)),
                                      ],
                                    ),
                                  ),
                                ),
                                Container(
                                  height: 50,
                                  width: 1,
                                  color: Colors.black12,
                                ),
                                SizedBox(
                                  width: 70,
                                  child: Column(
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    children: [
                                      Text('Visit',
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                          style: TextStyle(
                                              color: Colors.grey.shade700,
                                              fontSize: 16,
                                              fontWeight: FontWeight.bold)),
                                      Obx(
                                        () => Text(
                                            mainScreenController
                                                .salesVisit.value,
                                            style: TextStyle(
                                                color: appthemColor,
                                                fontSize: 16,
                                                fontWeight: FontWeight.bold)),
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 40),
            Expanded(
              child: Padding(
                padding: const EdgeInsets.all(12.0),
                child: Column(
                  children: [
                    Expanded(
                      child: GridView(
                        padding: const EdgeInsets.symmetric(horizontal: 30),
                        shrinkWrap: true,
                        gridDelegate:
                            const SliverGridDelegateWithFixedCrossAxisCount(
                          crossAxisCount: 2,
                          crossAxisSpacing: 20,
                          mainAxisSpacing: 20,
                        ),
                        children: [
                          GestureDetector(
                            onTap: () {
                              Get.to(() => OutletsPjpScreen());
                            },
                            child: const Card(
                              elevation: 5,
                              child: Column(
                                mainAxisAlignment: MainAxisAlignment.center,
                                crossAxisAlignment: CrossAxisAlignment.center,
                                children: [
                                  Icon(Icons.work_rounded,
                                      size: 50, color: appthemColor),
                                  SizedBox(height: 10),
                                  Text(
                                    'Route Plan',
                                    style: TextStyle(
                                        color: Colors.black, fontSize: 16),
                                  ),
                                ],
                              ),
                            ),
                          ),
                          GestureDetector(
                            onTap: () {
                              Get.to(() => const OutletsScreen());
                            },
                            child: const Card(
                              elevation: 5,
                              child: Column(
                                mainAxisAlignment: MainAxisAlignment.center,
                                crossAxisAlignment: CrossAxisAlignment.center,
                                children: [
                                  Icon(Icons.store,
                                      size: 50, color: appthemColor),
                                  SizedBox(height: 10),
                                  Text('Outlets',
                                      style: TextStyle(
                                          color: Colors.black, fontSize: 16)),
                                ],
                              ),
                            ),
                          ),
                          // GestureDetector(
                          //   onTap: () {
                          //     Get.to(() => const ItemsScreen());
                          //   },
                          //   child: Card(
                          //     child: Column(
                          //       mainAxisAlignment: MainAxisAlignment.center,
                          //       crossAxisAlignment: CrossAxisAlignment.center,
                          //       children: [
                          //         Icon(Icons.indeterminate_check_box_rounded, size: 50, color: appthemColor),
                          //         SizedBox(height: 10),
                          //         Text('Items', style: TextStyle(color: Colors.black, fontSize: 16)),
                          //       ],
                          //     ),
                          //   ),
                          // ),
                          GestureDetector(
                            onTap: () {
                              Get.to(() => const AttendanceScreen());
                            },
                            child: const Card(
                              elevation: 5,
                              child: Column(
                                mainAxisAlignment: MainAxisAlignment.center,
                                crossAxisAlignment: CrossAxisAlignment.center,
                                children: [
                                  Icon(Icons.fingerprint_rounded,
                                      size: 50, color: appthemColor),
                                  SizedBox(height: 10),
                                  Text('Attendance',
                                      style: TextStyle(
                                          color: Colors.black, fontSize: 16)),
                                ],
                              ),
                            ),
                          ),
                          GestureDetector(
                            onTap: () {
                              Get.to(() => WarehouseScreen());
                            },
                            child: const Card(
                              elevation: 5,
                              child: Column(
                                mainAxisAlignment: MainAxisAlignment.center,
                                crossAxisAlignment: CrossAxisAlignment.center,
                                children: [
                                  Icon(Icons.warehouse_rounded,
                                      size: 50, color: appthemColor),
                                  SizedBox(height: 10),
                                  Text('WareHouse',
                                      style: TextStyle(
                                          color: Colors.black, fontSize: 16)),
                                ],
                              ),
                            ),
                          ),
                          GestureDetector(
                            onTap: () {
                              Get.to(() => const TransactionScreen(
                                    allTransaction: true,
                                    outletId: "0",
                                  ));
                            },
                            child: const Card(
                              elevation: 5,
                              child: Column(
                                mainAxisAlignment: MainAxisAlignment.center,
                                crossAxisAlignment: CrossAxisAlignment.center,
                                children: [
                                  Icon(Icons.sticky_note_2_rounded,
                                      size: 50, color: appthemColor),
                                  SizedBox(height: 10),
                                  Text('Transactions',
                                      style: TextStyle(
                                          color: Colors.black, fontSize: 16)),
                                ],
                              ),
                            ),
                          ),
                          // GestureDetector(
                          //   onTap: () {
                          //     Get.to(() => const HelpScreen());
                          //   },
                          //   child: const Card(
                          //     child: Column(
                          //       mainAxisAlignment: MainAxisAlignment.center,
                          //       crossAxisAlignment: CrossAxisAlignment.center,
                          //       children: [
                          //         Icon(Icons.help_rounded,
                          //             size: 50, color: appthemColor),
                          //         SizedBox(height: 10),
                          //         Text('Help',
                          //             style: TextStyle(
                          //                 color: Colors.black, fontSize: 16)),
                          //       ],
                          //     ),
                          //   ),
                          // ),
                          GestureDetector(
                            onTap: () {
                              Get.to(() => ProductsScreen());
                            },
                            child: const Card(
                              elevation: 5,
                              child: Column(
                                mainAxisAlignment: MainAxisAlignment.center,
                                crossAxisAlignment: CrossAxisAlignment.center,
                                children: [
                                  Icon(Icons.shopping_bag,
                                      size: 50, color: appthemColor),
                                  SizedBox(height: 10),
                                  Text('All Products',
                                      style: TextStyle(
                                          color: Colors.black, fontSize: 16)),
                                ],
                              ),
                            ),
                          ),
                          GestureDetector(
                            onTap: () {
                              Get.to(() => HrMsScreen());
                            },
                            child: const Card(
                              elevation: 5,
                              child: Column(
                                mainAxisAlignment: MainAxisAlignment.center,
                                crossAxisAlignment: CrossAxisAlignment.center,
                                children: [
                                  Icon(Icons.call,
                                      size: 50, color: appthemColor),
                                  SizedBox(height: 10),
                                  Text('HRMS',
                                      style: TextStyle(
                                          color: Colors.black, fontSize: 16)),
                                ],
                              ),
                            ),
                          ),

                          //leaves
                          // GestureDetector(
                          //   onTap: () {
                          //     Get.to(() => HrMsScreen());
                          //   },
                          //   child: const Card(
                          //     elevation: 5,
                          //     child: Column(
                          //       mainAxisAlignment: MainAxisAlignment.center,
                          //       crossAxisAlignment: CrossAxisAlignment.center,
                          //       children: [
                          //         Icon(LucideIcons.calendarDays,
                          //             size: 40, color: appthemColor),
                          //         SizedBox(height: 10),
                          //         Text('Leaves',
                          //             style: TextStyle(
                          //                 color: Colors.black, fontSize: 16)),
                          //       ],
                          //     ),
                          //   ),
                          // ),
                        ],
                      ),
                    ),
                    SizedBox(
                      height: 5,
                    ),
                    // Align(
                    //   alignment: Alignment.bottomCenter,
                    //   child: GestureDetector(
                    //     onTap: () {
                    //       // Handle button tap here
                    //       showCheckOutDialogue();
                    //       print("Checkout after marking presence");
                    //     },
                    //     child: Container(
                    //       padding:
                    //           EdgeInsets.symmetric(vertical: 9, horizontal: 17),
                    //       decoration: BoxDecoration(
                    //         color:
                    //             kPrimaryColor, // A professional green color for confirmation
                    //         borderRadius:
                    //             BorderRadius.circular(30), // Rounded corners
                    //         // border: Border.all(
                    //         //     color: Colors.white,
                    //         //     width: 0), // White border for emphasis
                    //         boxShadow: [
                    //           BoxShadow(
                    //             color: Colors.black26, // Shadow color
                    //             offset: Offset(0, 6), // Shadow position
                    //             blurRadius: 5, // Shadow blur
                    //           ),
                    //         ],
                    //       ),
                    //       child: Row(
                    //         mainAxisSize: MainAxisSize.min,
                    //         children: [
                    //           Icon(
                    //             Icons
                    //                 .personal_injury_rounded, // Presence confirmation icon
                    //             color: Colors.white, // Icon color
                    //           ),
                    //           SizedBox(width: 12),
                    //           Text(
                    //             'Checkout', // Button text
                    //             style: TextStyle(
                    //               color: Colors.white, // Text color
                    //               fontSize: 18, // Text size
                    //               fontWeight: FontWeight.bold, // Text weight
                    //             ),
                    //           ),
                    //         ],
                    //       ),
                    //     ),
                    //   ),
                    // ),

                    //Link
                    // const Spacer(),
                    // const SizedBox(height: 10),
                    //   const Divider(color: Colors.black12),
                    // const SizedBox(height: 10),
                    Text("Logged in at ${staticData.logInTime}",
                        style: TextStyle(
                            color: Colors.black54,
                            fontSize: 14,
                            fontWeight: FontWeight.bold)),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Drawer buildDrawer(BuildContext context) {
    final userProfile = AppStorage.getUserDetails();
    getLogo(); // Assuming it sets the logo somewhere

    return Drawer(
      child: Column(
        children: [
          // --- Profile Header ---
          Obx(() {
            final user = UserServices.instance.userDetails.value;
            final profileImage = user.profileImage?.isNotEmpty == true
                ? NetworkImage(staticData.profileUrl + user.profileImage!)
                : null;

            return UserAccountsDrawerHeader(
              decoration: const BoxDecoration(color: kPrimaryColor),
              currentAccountPicture: CircleAvatar(
                backgroundColor: Colors.white,
                backgroundImage: profileImage,
                child: profileImage == null
                    ? Text(
                        user.name?.substring(0, 1).toUpperCase() ?? '?',
                        style: const TextStyle(
                            fontSize: 26,
                            fontWeight: FontWeight.bold,
                            color: appthemColor),
                      )
                    : null,
              ),
              accountName: Text(user.name ?? '',
                  style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      color: Colors.white70)),
              accountEmail: Text(user.email ?? '',
                  style: const TextStyle(fontSize: 13, color: Colors.white70)),
              onDetailsPressed: () {
                Get.back();
                Get.to(() => MyInfoScreen());
              },
            );
          }),

          // --- Menu Items ---
          buildDrawerTile(Icons.money, "Product Catalogue", () {
            Get.to(() => const CollateralScreen());
          }),
          buildDrawerTile(Icons.sticky_note_2_outlined, "Daily Expenses", () {
            Get.to(() => DAGenericFormScreen());
          }),
          buildDrawerTile(Icons.bar_chart, "Performance", () {
            Get.to(() => PerformanceScreen());
          }),
          buildDrawerTile(Icons.add_business_rounded, "Add Outlet", () {
            Get.to(() => const AddOutletScreen());
          }),
          // buildDrawerTile(Icons.work_history_rounded, "Leave Request", () {
          //   Get.to(() => const CustomTabBarDemo());
          // }),
          buildDrawerTile(Icons.feedback_rounded, "Feedback", () {
            Get.to(() => FeedBackScreen());
          }),

          buildDrawerTile(Icons.info_outline, "About us", () {
            _launchWebsite('https://livetracko.com/about/');
          }),
          buildDrawerTile(Icons.star, "Rate us", () {
            // requestReview();
            _launchWebsite(
                'https://play.google.com/store/apps/details?id=com.cws.livetracko');
          }),

          buildDrawerTile(Icons.personal_injury_rounded, "checkout", () {
            showCheckOutDialogue();
          }),

          const Spacer(),
          const Divider(),

          // --- Logout ---
          buildDrawerTile(
            Icons.logout_rounded,
            "Logout",
            () => showLogoutDialog(context),
            iconColor: Colors.red.shade700,
            textColor: Colors.red.shade700,
          ),

          const SizedBox(height: 10),
          Text("Version ${mainScreenController.appVersion.value}",
              style: const TextStyle(color: Colors.black45)),
          const SizedBox(height: 10),
        ],
      ),
    );
  }

// ------------------- Helper Widgets -------------------

  // Widget buildDrawerTile(
  //   IconData icon,
  //   String title,
  //   VoidCallback onTap, {
  //   Color iconColor = Colors.black,
  //   Color textColor = Colors.black,
  // }) {
  //   return Flexible(
  //     child: ListTile(
  //       leading: Icon(icon, color: iconColor),
  //       title: Text(
  //         title,
  //         style: TextStyle(
  //           color: textColor,
  //           fontSize: 16,
  //           fontWeight: FontWeight.bold,
  //         ),
  //       ),
  //       onTap: () {
  //         Get.back();
  //         onTap();
  //       },
  //     ),
  //   );
  // }

  Widget buildDrawerTile(
    IconData icon,
    String title,
    VoidCallback onTap, {
    Color iconColor = Colors.black,
    Color textColor = Colors.black,
    Color backgroundColor = Colors.white,
    Color highlightColor = Colors.grey,
  }) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
      child: InkWell(
        borderRadius: BorderRadius.circular(12),
        splashColor: Colors.grey.shade300,
        highlightColor: highlightColor,
        onTap: () {
          Get.back();
          onTap();
        },
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
          decoration: BoxDecoration(
            color: backgroundColor,
            borderRadius: BorderRadius.circular(12),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.05),
                blurRadius: 4,
                offset: const Offset(0, 2),
              ),
            ],
          ),
          child: Row(
            children: [
              Icon(icon, color: iconColor, size: 24),
              const SizedBox(width: 16),
              Expanded(
                child: Text(
                  title,
                  style: TextStyle(
                    color: textColor,
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
              const Icon(Icons.arrow_forward_ios, size: 16, color: Colors.grey),
            ],
          ),
        ),
      ),
    );
  }

  void showLogoutDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (c) => AlertDialog(
        content: const Text("Are you sure you want to logout?"),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text("Cancel")),
          ElevatedButton(
            onPressed: () {
              Get.defaultDialog(
                barrierDismissible: false,
                title: "Have a nice day!",
                content: Column(
                  children: [
                    Lottie.asset('assets/Animations/bye_smile.json',
                        height: 100, width: 100),
                  ],
                ),
                actions: [
                  TextButton(
                    onPressed: () async {
                      await AppStorage.clearAll();
                      Get.offAll(() => CustomerLoginScreen());
                    },
                    child: const Text('Close'),
                  ),
                ],
              );
            },
            child: const Text("Logout"),
          )
        ],
      ),
    );
  }

  Future<void> showCheckOutDialogue() async {
    Get.dialog(
      AlertDialog(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
        ),
        titlePadding: EdgeInsets.zero,
        contentPadding:
            const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
        actionsPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
        title: Container(
          height: 50, // ↓ Slightly reduced
          decoration: BoxDecoration(
            color: kPrimaryColor,
            borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
          ),
          child: Center(
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: const [
                Icon(Icons.personal_injury_sharp,
                    color: Colors.white, size: 22),
                SizedBox(width: 8),
                Text(
                  'Check Out',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                ),
              ],
            ),
          ),
        ),
        content: const Text(
          'Are you sure you want to checkout?',
          textAlign: TextAlign.center,
          style: TextStyle(
            fontSize: 15,
            color: Colors.black87,
          ),
        ),
        actions: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: [
              TextButton(
                onPressed: () {
                  Get.back();
                },
                style: TextButton.styleFrom(foregroundColor: Colors.black),
                child: const Text('No'),
              ),
              TextButton(
                onPressed: () {
                  SystemNavigator.pop();
                },
                style: TextButton.styleFrom(foregroundColor: Colors.redAccent),
                child: const Text('Close App'),
              ),
              TextButton(
                onPressed: () async {
                  await checkOut();
                },
                style: TextButton.styleFrom(foregroundColor: Colors.green),
                child: const Text('Yes'),
              ),
            ],
          ),
        ],
      ),
    );
  }

  String priceFormatter(dynamic price) {
    String val = '';
    // if (price == "null") return '0';
    try {
      final formatter = NumberFormat.decimalPattern('en_IN');
      dynamic pr;
      // int? pr = int.tryParse(price);
      if (price.toString().contains('.')) {
        final parsed = double.tryParse(price.toString());
        pr = parsed?.toInt(); // this will floor the decimal part
      } else {
        pr = double.tryParse("$price");
      }
      if (pr != 0 || price != '0' || pr != '0.0' || pr != 0.0) {
        val = formatter.format(pr);
      } else if (pr == null || pr == 'null') {
        // double? p = double.tryParse(price);
        // val = formatter.format(p);
      } else {
        val = price;
      }
    } catch (e) {
      customLog("unable to format price $e", name: "priceFormatter ");
      val = price;
    }
    return val;
  }

  Future<void> _launchWebsite(String link) async {
    final Uri url = Uri.parse(link); // your site
    if (!await launchUrl(url, mode: LaunchMode.externalApplication)) {
      throw Exception('Could not launch $url');
    }
  }

  Future<void> requestReview() async {
    try {
      log("Checking if in-app review is available...");
      bool available = await inAppReview.isAvailable();
      log("In-app review available: $available");

      if (available) {
        log("Requesting in-app review...");
        await inAppReview.requestReview();
        log("requestReview() called. Note: System may decide not to show dialog.");
      } else {
        log("In-app review not available, opening store listing as fallback...");
        await inAppReview.openStoreListing();
        log("openStoreListing() called.");
      }
    } catch (e) {
      log('Error requesting in-app review: $e');
    }
  }
}