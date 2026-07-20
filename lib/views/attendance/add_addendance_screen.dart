import 'dart:io';

import 'package:camera/camera.dart';
import 'package:cws_app/helper/app_static.dart';
import 'package:cws_app/util/app_storage.dart';
import 'package:cws_app/widgets/camera_widget.dart';
import 'package:flutter/material.dart';
import 'package:flutter_widget_from_html/flutter_widget_from_html.dart';
import 'package:get/get.dart';
import 'package:lottie/lottie.dart';
import '../../util/app_utils.dart';
import 'package:intl/intl.dart';
import 'package:http/http.dart' as http;
import 'package:cws_app/widgets/constant.dart';
import 'package:permission_handler/permission_handler.dart';
import '../login/login_screens.dart';

class AddAttendanceScreen extends StatefulWidget {
  const AddAttendanceScreen({super.key});

  @override
  State<AddAttendanceScreen> createState() => _AddAttendanceScreenState();
}

class _AddAttendanceScreenState extends State<AddAttendanceScreen> {
  final Rx<File?> _selfie = Rx<File?>(null);

  CameraController? _cameraController;
  late List<CameraDescription> cameras;
  late CameraDescription frontCamera;
  RxDouble lat = 0.0.obs;
  RxDouble lng = 0.0.obs;

  Future<void> _initializeCamera() async {
    // Check and request camera permission
    var status = await Permission.camera.status;
    if (!status.isGranted) {
      status = await Permission.camera.request();
      if (!status.isGranted) {
        // If permission is denied, show a message and return
        AppUtils.snackBar("Camera permission is required to capture images.",
            backgroundColor: Colors.red);
        return;
      }
    }

    // If permission is granted, proceed to initialize the camera
    try {
      cameras = await availableCameras();
      frontCamera = cameras.firstWhere(
          (camera) => camera.lensDirection == CameraLensDirection.front);

      _cameraController = CameraController(
        frontCamera,
        ResolutionPreset.high,
        enableAudio: false,
      );
      await _cameraController?.initialize();
      setState(() {});
    } catch (e) {
      // Handle errors in camera initialization
      AppUtils.snackBar("Failed to initialize camera: $e",
          backgroundColor: Colors.red);
    }
  }

  Future<void> _captureSelfie() async {
    if (_cameraController == null) {
      _initializeCamera();
      return;
    }
    final selfie = await Get.to(
        () => CameraPreviewScreen(cameraController: _cameraController!));
    if (selfie != null) {
      _selfie.value = selfie;
      setState(() {});
    }
  }

  bool get _canSubmit =>
      _selfie.value != null && lat.value != 0.0 && lng.value != 0.0;

  Future<void> submitAttendance() async {
    AppUtils.showLoader();
    try {
      final userId = AppStorage.getUserId();
      var headers = {'x-api-key': 'ftc_apikey@'};
      var request = http.MultipartRequest(
          'POST', Uri.parse('${staticData.baseUrl}/Common/present_mark'));
      request.fields.addAll({
        'emp_id': userId,
        'check_in': DateTime.now().toString(),
        'check_out': '',
        'notes': '',
        'latitude': lat.value.toString(),
        'longitude': lng.value.toString()
      });
      request.files
          .add(await http.MultipartFile.fromPath('selfie', _selfie.value!.path));
      request.headers.addAll(headers);

      print(
          'api in use for add attendance is ${'${staticData.baseUrl}/Common/present_mark'}');

      http.StreamedResponse response = await request.send();

      if (response.statusCode == 200) {
        AppUtils.hideLoader();
        Get.back();
        Get.back();
        staticData.logInTime =
            DateFormat('HH:mm a').format(DateTime.now()).toString();
        showDialog(
            context: (context),
            builder: (context) => AlertDialog(
                  content: Container(
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Lottie.asset("assets/Animations/success.json",
                              height: 100, width: 100),
                          Center(
                              child: const Text(
                            "Attendance Marked",
                            style: TextStyle(
                                fontSize: 16, fontWeight: FontWeight.bold),
                          )),
                        ],
                      )),
                  actions: [
                    Center(
                      child: FractionallySizedBox(
                        widthFactor: 0.6,
                        child: ElevatedButton(
                          style: ButtonStyle(
                              backgroundColor:
                                  WidgetStateProperty.all(appthemColor)),
                          onPressed: () {
                            Get.back();
                          },
                          child: const Text(
                            "Okay",
                            style: TextStyle(color: Colors.white),
                          ),
                        ),
                      ),
                    )
                  ],
                ));
      } else {
        AppUtils.hideLoader();
        AppUtils.snackBar("Failed to mark attendance");
      }
    } catch (e) {
      AppUtils.hideLoader();
      Get.snackbar("Error", e.toString());
    }
  }

  Future<void> getLocation() async {
    var position = await AppUtils.getCurrentPosition();
    lat.value = position!.latitude;
    lng.value = position.longitude;
  }

  @override
  void initState() {
    super.initState();
    getLocation();
    _initializeCamera();
  }

  @override
  @override
  void dispose() {
    _cameraController?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final userDetails = AppStorage.getUserDetails();
    return PopScope(
        canPop: false,
        child: Scaffold(
            resizeToAvoidBottomInset: true,
            backgroundColor: Colors.white,
            appBar: AppBar(
              elevation: 3,
              automaticallyImplyLeading: false,
              backgroundColor: appthemColor,
              shape: const RoundedRectangleBorder(
                borderRadius: BorderRadius.vertical(
                  bottom: Radius.circular(20),
                ),
              ),
              actions: [
                IconButton(
                    onPressed: () {
                      Get.defaultDialog(
                        barrierDismissible: false,
                        onWillPop: () async {
                          await AppStorage.clearAll();
                          Get.offAll(() => CustomerLoginScreen());
                          return true;
                        },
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
                            child: Text('Close'),
                          ),
                        ],
                      );
                    },
                    icon: Icon(
                      Icons.logout,
                      color: Colors.white,
                    ))
              ],
              title: const Text('Attendance',
                  style: TextStyle(color: Colors.white, fontSize: 20)),
            ),
            bottomSheet: Obx(() {
              lat.value;
              lng.value;
              _selfie.value;
              return Container(
              margin: const EdgeInsets.only(bottom: 20),
              color: Colors.white,
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 40),
                child: GestureDetector(
                  onTap: _canSubmit ? () => submitAttendance() : null,
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 200),
                    padding: const EdgeInsets.symmetric(
                        vertical: 14, horizontal: 30),
                    decoration: BoxDecoration(
                      gradient: _canSubmit
                          ? const LinearGradient(
                              colors: [
                                Color(0xFF43A047),
                                Color(0xFF2E7D32),
                              ],
                              begin: Alignment.topLeft,
                              end: Alignment.bottomRight,
                            )
                          : LinearGradient(
                              colors: [Colors.grey.shade300, Colors.grey.shade400],
                              begin: Alignment.topLeft,
                              end: Alignment.bottomRight,
                            ),
                      borderRadius: BorderRadius.circular(15),
                      boxShadow: _canSubmit
                          ? [
                              BoxShadow(
                                color: Colors.green.withOpacity(0.4),
                                blurRadius: 10,
                                offset: const Offset(0, 5),
                              ),
                            ]
                          : [],
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(Icons.send,
                            color: _canSubmit ? Colors.white : Colors.grey.shade500,
                            size: 22),
                        const SizedBox(width: 10),
                        Text(
                          "SUBMIT",
                          style: TextStyle(
                            color: _canSubmit ? Colors.white : Colors.grey.shade500,
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                            letterSpacing: 1,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            );
            }),
            body: Padding(
              padding: const EdgeInsets.all(16.0),
              child: SingleChildScrollView(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // 👤 User Info Section
                    Center(
                      child: Column(
                        children: [
                          Text(
                            userDetails.name.toString().capitalize ?? '',
                            style: const TextStyle(
                              color: Colors.black,
                              fontSize: 20,
                              fontWeight: FontWeight.bold,
                              letterSpacing: 0.5,
                            ),
                          ),
                          const SizedBox(height: 6),
                          Text(
                            "User ID: ${userDetails.employeeCode}",
                            style: const TextStyle(
                              color: Colors.black54,
                              fontSize: 16,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 16),
                    const Divider(thickness: 1.5),

                    // 🏠 Address
                    const SizedBox(height: 10),
                    _buildDetailRow(
                      "Address",
                      HtmlWidget(userDetails.address.toString()),
                    ),
                    const Divider(color: Colors.black12),
                    const SizedBox(height: 10),

                    // 📞 Phone
                    _buildDetailRow(
                        "Phone", Text(userDetails.mobile.toString())),
                    const Divider(color: Colors.black12),
                    const SizedBox(height: 20),

                    // 📸 Capture Selfie Button
                    if (_selfie.value != null)
                      Center(
                        child: ClipOval(
                          child: SizedBox(
                            width: MediaQuery.of(context).size.width * 0.5,
                            height: MediaQuery.of(context).size.height * 0.25,
                            child: FittedBox(
                              fit: BoxFit.cover,
                              child: Image.file(_selfie.value!),
                            ),
                          ),
                        ),
                      ),

                    const SizedBox(height: 20),

                    // 🎯 Capture Button — consistent design
                    Center(
                      child: GestureDetector(
                        onTap: _captureSelfie,
                        child: AnimatedContainer(
                          duration: const Duration(milliseconds: 200),
                          padding: const EdgeInsets.symmetric(
                              vertical: 14, horizontal: 32),
                          decoration: BoxDecoration(
                            gradient: LinearGradient(
                              colors: [
                                appthemColor.withOpacity(0.9),
                                appthemColor,
                              ],
                              begin: Alignment.topLeft,
                              end: Alignment.bottomRight,
                            ),
                            borderRadius: BorderRadius.circular(12),
                            boxShadow: [
                              BoxShadow(
                                color: appthemColor.withOpacity(0.4),
                                blurRadius: 10,
                                offset: const Offset(0, 4),
                              ),
                            ],
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              const Icon(Icons.camera_alt, color: Colors.white),
                              const SizedBox(width: 10),
                              Text(
                                _selfie.value != null
                                    ? "Capture Again"
                                    : "Capture Selfie",
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontSize: 16,
                                  fontWeight: FontWeight.bold,
                                  letterSpacing: 0.5,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),

                    const SizedBox(height: 30),

                    // 📍 Location Info
                    Center(
                      child: Column(
                        children: [
                          Text(
                            "Current Location",
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w600,
                              color: appthemColor,
                            ),
                          ),
                          const SizedBox(height: 8),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Column(
                                children: [
                                  Row(
                                    children: [
                                      const Icon(Icons.location_on,
                                          color: Colors.red),
                                      const SizedBox(width: 8),
                                      Obx(() => Text(
                                            'Lat: ${lat.value}',
                                            style: const TextStyle(
                                              fontSize: 16,
                                              fontWeight: FontWeight.bold,
                                            ),
                                          )),
                                    ],
                                  ),
                                  const SizedBox(height: 8),
                                  Row(
                                    children: [
                                      const Icon(Icons.location_on,
                                          color: Colors.red),
                                      const SizedBox(width: 8),
                                      Obx(() => Text(
                                            'Lng: ${lng.value}',
                                            style: const TextStyle(
                                              fontSize: 16,
                                              fontWeight: FontWeight.bold,
                                            ),
                                          )),
                                    ],
                                  ),
                                ],
                              ),
                              IconButton(
                                icon: const Icon(Icons.refresh,
                                    color: Colors.blueGrey),
                                onPressed: getLocation,
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            )));
  }

  Widget _buildDetailRow(String title, Widget detail) {
    return Row(
      children: [
        Text(
          title,
          style: const TextStyle(color: Colors.black, fontSize: 14),
        ),
        const Spacer(),
        Expanded(
          child: detail,
        ),
      ],
    );
  }

}
