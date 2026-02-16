import 'dart:developer';
import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:cws_app/Controller/internet_checker.dart';
import 'package:cws_app/Controller/salary_slip_controller.dart';
import 'package:cws_app/views/main_screen/main_screen.dart';
import 'package:cws_app/widgets/constant.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_native_splash/flutter_native_splash.dart';
import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';
import 'package:in_app_update/in_app_update.dart';
import 'package:open_filex/open_filex.dart';
import 'package:sizer/sizer.dart';
import 'Controller/main_screen_controller.dart';
import 'Controller/new_sale_controller.dart';
import 'helper/app_static.dart';
import 'services/user_services.dart';
import 'util/app_storage.dart';
import 'views/login/login_screens.dart';
import 'package:flutter/foundation.dart';

final FlutterLocalNotificationsPlugin flutterLocalNotificationsPlugin =
    FlutterLocalNotificationsPlugin();

void main() async {
  await GetStorage.init("CWS");

  Get.put(ConnectivityController());
  WidgetsFlutterBinding.ensureInitialized();
  await Future.delayed(
      const Duration(milliseconds: 100)); // optional small delay
  FlutterNativeSplash.remove(); // hides default splash

  // staticData.baseUrl = "https://livetracko.com/cosmic/api/index.php/";
  staticData.baseUrl = "https://livetracko.com/cosmic/api/index.php/";
  staticData.comapanyName =  "demo";
  //"cosmic";

  SystemChrome.setPreferredOrientations(
      [DeviceOrientation.portraitUp, DeviceOrientation.portraitDown]).then((_) {
    Get.put(CartController());
    Get.put(MainScreenController());
    Get.put(SalarySlipController());
  });
  const AndroidInitializationSettings initializationSettingsAndroid =
      AndroidInitializationSettings('@mipmap/ic_launcher');

  final InitializationSettings initializationSettings =
      InitializationSettings(android: initializationSettingsAndroid);

  await flutterLocalNotificationsPlugin.initialize(initializationSettings,
      onDidReceiveNotificationResponse: (details) async {
    if (details.payload != null) {
      final path = details.payload!; // ✅ get file path from payload
      await OpenFilex.open(path); // open the PDF
    }
  });

  runApp(MyApp());
}

class MyApp extends StatelessWidget {
  MyApp({super.key});
  final connectivity = Connectivity();

  // final AuthController authController = Get.put(AuthController());

  @override
  Widget build(BuildContext context) {
    return Sizer(builder: (context, orientation, deviceType) {
      return SafeArea(
        top: false,
        bottom: true,
        child: GetMaterialApp(
          debugShowCheckedModeBanner: false,
          title: 'CWS',
          theme: ThemeData(
              useMaterial3: true,
              pageTransitionsTheme: PageTransitionsTheme(),
              primarySwatch: Colors.blue,
              primaryColor: Colors.white,
              scaffoldBackgroundColor: Colors.white,
              dialogTheme: DialogThemeData(backgroundColor: Colors.white)),
          // home: WelcomeSplashScreen(),
          home: PlaceholderScreen(),
          //AttendanceScreen()
          //WarehouseScreen()
          //OutletsPjpScreen()

          //CustomerLoginScreen()
          // OutletsScreen()

          //HelpScreen()
          // DAGenericFormScreen()
          //CollateralScreen()
          //SettingPage()
          //MyInfoScreen(),
          //LeaveRequestScreen(),
          //OutletsScreen(),
          //MainScreen()
          // HrMsScreen()
          //AddAttendanceScreen()
          //CustomTabBarDemo()
          //MyInfoScreen()
          //MainScreen()
          //NoticeFication()
          // builder: (context, child) {
          //   return StreamBuilder<List<ConnectivityResult>>(
          //     stream: connectivity.onConnectivityChanged,
          //     builder: (context, snapshot) {
          //       if (snapshot.hasData) {
          //         var hasConnection = snapshot.data != null &&
          //                 snapshot.data!.contains(ConnectivityResult.mobile) ||
          //             snapshot.data!.contains(ConnectivityResult.wifi);
          //         return Stack(
          //           children: [
          //             if (child != null)
          //               Positioned(
          //                 top: 0,
          //                 left: 0,
          //                 right: 0,
          //                 bottom: 0,
          //                 child: child,
          //               ),
          //             if (!hasConnection)
          //               const Positioned(
          //                 top: 0,
          //                 left: 0,
          //                 right: 0,
          //                 bottom: 0,
          //                 child: NoInternetWidget(),
          //               ),
          //           ],
          //         );
          //       }
          //       return Scaffold(
          //         backgroundColor: Colors.white,
          //         body: Center(
          //           child: FadeIn(child: Image.asset('assets/main_logo.jpg')),
          //         ),
          //       );
          //     },
          //   );
          // },
        ),
      );
    });
  }
}

class PlaceholderScreen extends StatefulWidget {
  const PlaceholderScreen({super.key});

  @override
  State<PlaceholderScreen> createState() => _PlaceholderScreenState();
}

class _PlaceholderScreenState extends State<PlaceholderScreen> {
  var userId = ''.obs;
  final controller = Get.find<ConnectivityController>();

  // @override
  // void initState() {
  //   super.initState();
  //   WidgetsBinding.instance.addPostFrameCallback((_) {
  //     checkForUpdate();
  //   });

  //   //  checkUser();
  // }

  bool _didRunStartup = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    // Run startup flow once
    if (!_didRunStartup) {
      _didRunStartup = true;
      _startupFlow();
    }
  }

  void _startupFlow() {
    // Check if online first
    if (!controller.isOnline.value) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (Get.isDialogOpen != true) {
          Get.dialog(
            NoInternetWidget(),
            barrierDismissible: false,
          );
        }
      });

      // Listen for internet restoration
      controller.isOnline.listen((isOnline) {
        if (isOnline && Get.isDialogOpen == true) {
          Get.back(); // close dialog
          checkForUpdate();
        }
      });

      return;
    }
    checkForUpdate();
  }

  void checkUser() {
    // WidgetsBinding.instance.addPostFrameCallback((_) async {
    print('going');
    final storedUserId = AppStorage.getUserId();
    staticData.baseUrl = AppStorage.getBaseUrl();
    staticData.comapanyName = AppStorage().getCompanyName();

    log("User Id: $storedUserId");
    if (storedUserId.isNotEmpty) {
      UserServices.instance.init();
      userId.value = storedUserId;
      Get.offAll(() => const MainScreen());
    } else {
      Get.offAll(() => CustomerLoginScreen());
    }
    //});
  }

  Future<void> checkForUpdate() async {
    // Skip update checks entirely in debug mode
    if (kDebugMode) {
      debugPrint("🚫 Skipping in-app update in debug mode.");
      navigateToHome();
      return;
    }

    try {
      AppUpdateInfo updateInfo = await InAppUpdate.checkForUpdate();

      if (updateInfo.updateAvailability == UpdateAvailability.updateAvailable &&
          updateInfo.immediateUpdateAllowed) {
        // Force the user to update immediately
        await InAppUpdate.performImmediateUpdate();
      } else {
        // No update needed
        navigateToHome();
      }
    } catch (e) {
      final errorMsg = e.toString();

      // Specific handling for sideload/debug error
      if (errorMsg.contains("ERROR_APP_NOT_OWNED") ||
          errorMsg.contains("Install Error(-10)") ||
          errorMsg.contains('PlatformException(TASK_FAILURE') ||
          errorMsg.contains('java.lang.NullPointerException')) {
        debugPrint("⚠️ Skipping update: app not owned by Play Store.");
        // Don’t stop app — just continue normally
        navigateToHome();
        // WidgetsBinding.instance.addPostFrameCallback((_) {
        //   navigateToHome();
        // });
      } else {
        debugPrint("❌ Update check failed: $e");
        navigateToHome();
      }
    }
  }

  // void navigateToHome() {
  //   checkUser();
  // }

  Future<void> navigateToHome() async {
    await Future.delayed(const Duration(milliseconds: 100));
    checkUser();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Image.asset(
              'assets/app_logo.png', // your logo
              width: 180,
              height: 180,
            ),
            const SizedBox(height: 20),
            // const Text(
            //   "Live Tracko", // optional brand name
            //   style: TextStyle(
            //     fontSize: 20,
            //     fontWeight: FontWeight.bold,
            //     color: Colors.blueAccent,
            //   ),
            // ),
          ],
        ),
      ),
    );
  }

  // body: Center(
  //   child: FadeIn(child: Image.asset('assets/main_logo.jpg')),
  // ),
}

class NoInternetWidget extends StatelessWidget {
  NoInternetWidget({super.key});
  final connectivityController = Get.put(ConnectivityController());

  @override
  Widget build(BuildContext context) {
    return Material(
      child: Container(
        color: Colors.white,
        width: double.maxFinite,
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            Image.asset("assets/no_internet.png"),
            const SizedBox(
              height: 20,
            ),
            const Text(
              "No Network",
              style: TextStyle(fontSize: 20, fontWeight: FontWeight.w600),
            ),
            const SizedBox(
              height: 20,
            ),
            const Text(
              "It’s look like you are not connected to \ninternet. Check your network.",
              textAlign: TextAlign.center,
              style: TextStyle(fontWeight: FontWeight.w500),
            ),
            const SizedBox(
              height: 20,
            ),
            ElevatedButton(
              style: OutlinedButton.styleFrom(
                  backgroundColor: appthemColor,
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(10.0),
                  ),
                  fixedSize: Size(context.width * 0.9, 54)),
              onPressed: () async {
                if (!connectivityController.isOnline.value) {
                  Get.rawSnackbar(
                    message: "No Internet Connection",
                    backgroundColor: Colors.red,
                    duration: const Duration(seconds: 2),
                  );
                  return;
                }

                if (Get.isDialogOpen == true) Get.back();
              },
              child: const Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.refresh, color: Colors.white),
                  SizedBox(width: 10),
                  Text("Try Again"),
                ],
              ),
            ),
            const SizedBox(
              height: 50,
            ),
          ],
        ),
      ),
    );
  }
}
