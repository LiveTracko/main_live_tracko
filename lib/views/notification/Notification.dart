import 'package:cws_app/Controller/notification_controller.dart';
import 'package:cws_app/widgets/no_content_widget.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';
import 'package:shimmer/shimmer.dart';
import 'package:sizer/sizer.dart';
import '../../Controller/main_screen_controller.dart';
import '../../util/app_utils.dart';
import '../../widgets/constant.dart';

class NoticeFication extends StatefulWidget {
  const NoticeFication({super.key});

  @override
  State<NoticeFication> createState() => _NoticeFicationState();
}

class _NoticeFicationState extends State<NoticeFication> {
  // RxBool isLoading = false.obs;
  // List<dynamic> notificationList = [];
  NotificationController notificationController =
      Get.find<NotificationController>();

  @override
  void initState() {
    super.initState();
    notificationController.getNotifications();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        elevation: 0.0,
        backgroundColor: appthemColor,
        centerTitle: true,
        title:
            const Text("Notification", style: TextStyle(color: Colors.white)),
        leading: AppUtils.backButton(),
      ),
      body: Obx(() {
        if (notificationController.isLoading.value)
          return _buildShimmerEffect();
        if (notificationController.notificationList.isEmpty) {
          return const Center(child: NoContentScreen());
        }

        return Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12.0, vertical: 8),
          child: ListView.builder(
            itemCount: notificationController.notificationList.length,
            itemBuilder: (context, index) {
              final notification =
                  notificationController.notificationList[index];

              return Dismissible(
                key: Key(notification["id"].toString()),
                direction: DismissDirection.endToStart,
                movementDuration: const Duration(milliseconds: 200),
                onDismissed: (direction) {
                  final removedItem =
                      notificationController.notificationList[index];

                  showDialog(
                    context: context,
                    builder: (BuildContext context) {
                      return AlertDialog(
                        title: const Text("Confirm Delete"),
                        content: const Text(
                            "Are you sure you want to delete this notification?"),
                        actions: [
                          TextButton(
                            onPressed: () {
                              Navigator.of(context).pop(); // close dialog
                            },
                            child: const Text("Cancel"),
                          ),
                          TextButton(
                            onPressed: () {
                              Navigator.of(context).pop(); // close dialog first

                              notificationController.notificationList
                                  .removeAt(index);

                              notificationController.notificationCount.value =
                                  notificationController
                                      .notificationList.length;

                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(
                                  content: const Text('Notification deleted'),
                                  action: SnackBarAction(
                                    label: 'Undo',
                                    onPressed: () {
                                      notificationController.notificationList
                                          .insert(index, removedItem);

                                      notificationController
                                              .notificationCount.value =
                                          notificationController
                                              .notificationList.length;
                                    },
                                  ),
                                ),
                              );
                            },
                            child: const Text("Delete",
                                style: TextStyle(color: Colors.red)),
                          ),
                        ],
                      );
                    },
                  );

                  // final removedItem = notificationList[index];

                  // setState(() {
                  //   notificationList.removeAt(index);
                  // });

                  // final controller = Get.find<MainScreenController>();
                  // controller.notificationCount.value = notificationList.length;

                  // ScaffoldMessenger.of(context).showSnackBar(
                  //   SnackBar(
                  //     content: const Text('Notification dismissed'),
                  //     action: SnackBarAction(
                  //       label: 'Undo',
                  //       onPressed: () {
                  //         setState(() {
                  //           notificationList.insert(index, removedItem);
                  //         });
                  //         controller.notificationCount.value =
                  //             notificationList.length;
                  //       },
                  //     ),
                  //   ),
                  // );
                },
                child: Padding(
                  padding: EdgeInsets.symmetric(vertical: 0.5.h),
                  child: Material(
                    elevation: 1.5,
                    borderRadius: BorderRadius.circular(8),
                    color: Colors.white,
                    child: InkWell(
                      borderRadius: BorderRadius.circular(8),
                      onTap: () {
                        showDialog(
                          context: context,
                          builder: (context) => AlertDialog(
                            shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(12)),
                            titlePadding: const EdgeInsets.only(
                                top: 8, left: 10, right: 10),
                            contentPadding:
                                const EdgeInsets.fromLTRB(16, 8, 16, 0),
                            title: Text(
                              notification["name"] ?? "Notification",
                              style: GoogleFonts.poppins(
                                  fontWeight: FontWeight.w600, fontSize: 14),
                            ),
                            content: Column(
                              mainAxisSize: MainAxisSize.min,
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(notification["msg"] ?? "",
                                    style: GoogleFonts.poppins(fontSize: 12.5)),
                                const SizedBox(height: 6),
                                Text(
                                  "Date: ${DateFormat('dd-MM-yyyy').format(DateTime.parse(notification["created"]))}",
                                  style: GoogleFonts.poppins(
                                      fontSize: 12, color: Colors.grey[700]),
                                ),
                                Text(
                                  "ID: ${notification["id"]}",
                                  style: GoogleFonts.poppins(
                                      fontSize: 12, color: Colors.grey[700]),
                                ),
                              ],
                            ),
                            actions: [
                              TextButton(
                                onPressed: () => Navigator.pop(context),
                                child: Text("Close",
                                    style: TextStyle(
                                        color: appthemColor, fontSize: 13)),
                              ),
                            ],
                          ),
                        );
                      },
                      child: Padding(
                        padding: EdgeInsets.symmetric(
                            horizontal: 4.w, vertical: 2.h),
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            CircleAvatar(
                              radius: 20,
                              backgroundColor: appthemColor,
                              child: Icon(
                                Icons.notifications_outlined,
                                color: Colors.white,
                              ),
                            ),
                            SizedBox(width: 4.w),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    notification["name"] ?? '',
                                    style: GoogleFonts.poppins(
                                      fontSize: 16.sp,
                                      fontWeight: FontWeight.w600,
                                      color: Colors.black87,
                                    ),
                                  ),
                                  SizedBox(height: 0.5.h),
                                  Text(
                                    notification["msg"] ?? '',
                                    maxLines: 2,
                                    overflow: TextOverflow.ellipsis,
                                    style: GoogleFonts.poppins(
                                      fontSize: 13.5.sp,
                                      color: Colors.grey[800],
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            Container(
                              padding: EdgeInsets.symmetric(
                                  horizontal: 2.w, vertical: 0.5.h),
                              margin: EdgeInsets.only(left: 2.w),
                              decoration: BoxDecoration(
                                color: appthemColor,
                                borderRadius: BorderRadius.circular(8),
                              ),
                              child: Text(
                                DateFormat('dd MMM').format(
                                  DateTime.parse(notification["created"]),
                                ),
                                style: GoogleFonts.poppins(
                                  fontSize: 14.sp,
                                  color: Colors.white,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              );
            },
          ),
        );
      }),
    );
  }

  Widget _buildShimmerEffect() {
    return ListView.builder(
      itemCount: 6,
      padding: EdgeInsets.symmetric(horizontal: 4.w, vertical: 2.h),
      itemBuilder: (context, index) {
        return Shimmer.fromColors(
          baseColor: Colors.grey[300]!,
          highlightColor: Colors.grey[100]!,
          child: Container(
            margin: EdgeInsets.only(bottom: 2.h),
            padding: EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Row(
              children: [
                CircleAvatar(radius: 20, backgroundColor: Colors.grey[400]),
                SizedBox(width: 4.w),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Container(height: 12, width: 80.w, color: Colors.grey),
                      SizedBox(height: 8),
                      Container(height: 10, width: 60.w, color: Colors.grey),
                    ],
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
