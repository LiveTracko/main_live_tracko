import 'package:cws_app/util/app_utils.dart';
import 'package:cws_app/views/leave/leave_request_new.dart';
import 'package:cws_app/views/salary_slip/salary_slip_screen.dart';
import 'package:cws_app/widgets/constant.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class HrMsScreen extends StatefulWidget {
  const HrMsScreen({super.key});

  @override
  State<HrMsScreen> createState() => _HrMsScreenState();
}

class _HrMsScreenState extends State<HrMsScreen> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        centerTitle: true,
        backgroundColor: appthemColor,
        title: const Text('HRMS',
            style: TextStyle(color: Colors.white, fontSize: 20)),
        leading: AppUtils.backButton(),
        shape: const RoundedRectangleBorder(
            borderRadius: BorderRadius.vertical(
          bottom: Radius.circular(20),
        )),
      ),
      body: Stack(
        children: [
          Column(
            children: [
              const SizedBox(height: 20),
              GridView(
                padding: const EdgeInsets.symmetric(horizontal: 30),
                shrinkWrap: true,
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 2,
                  crossAxisSpacing: 20,
                  mainAxisSpacing: 20,
                ),
                children: [
                  GestureDetector(
                    onTap: () {
                      Get.to(() => const CustomTabBarDemo());
                    },
                    child: const Card(
                      elevation: 5,
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        crossAxisAlignment: CrossAxisAlignment.center,
                        children: [
                          Icon(Icons.holiday_village,
                              size: 50, color: appthemColor),
                          SizedBox(height: 10),
                          Text('Leave Request',
                              style:
                                  TextStyle(color: Colors.black, fontSize: 16)),
                        ],
                      ),
                    ),
                  ),
                  GestureDetector(
                    onTap: () {
                      Get.to(() => SalarySlipScreen());
                    },
                    child: Card(
                        elevation: 5,
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          crossAxisAlignment: CrossAxisAlignment.center,
                          children: [
                            Image.asset(
                              'assets/pdf.png',
                              height: 60,
                              fit: BoxFit.contain, // Not fill
                            ),
                            const SizedBox(height: 10),
                            const Text(
                              'Salary Slip',
                              style:
                                  TextStyle(color: Colors.black, fontSize: 16),
                            ),
                          ],
                        )),
                  ),
                ],
              )
            ],
          )
        ],
      ),
    );
  }
}
