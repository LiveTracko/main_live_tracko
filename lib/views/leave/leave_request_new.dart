import 'package:cws_app/network/api_client.dart';
import 'package:cws_app/util/app_storage.dart';
import 'package:cws_app/widgets/constant.dart';
import 'package:floating_tabbar/lib.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../util/app_utils.dart';

class CustomCupertinoTabBar extends StatelessWidget {
  final Color backgroundColor;
  final Color foregroundColor;
  final List<Widget> widgets;
  final int Function() valueGetter;
  final Function(int) onTap;
  final bool useSeparators;
  final double innerHorizontalPadding;
  final double innerVerticalPadding;
  final BorderRadius borderRadius;
  final Curve curve;
  final Duration duration;
  final bool allowExpand;
  final bool allowScrollable;
  final bool fittedWhenScrollable;
  final bool animateWhenScrollable;
  final bool animateUntilScrolled;
  final double outerHorizontalPadding;
  final double outerVerticalPadding;

  const CustomCupertinoTabBar({
    super.key,
    required this.backgroundColor,
    required this.foregroundColor,
    required this.widgets,
    required this.valueGetter,
    required this.onTap,
    this.useSeparators = false,
    this.innerHorizontalPadding = 10.0,
    this.innerVerticalPadding = 10.0,
    this.borderRadius = const BorderRadius.all(Radius.circular(10.0)),
    this.curve = Curves.linearToEaseOut,
    this.duration = const Duration(milliseconds: 350),
    this.allowExpand = false,
    this.allowScrollable = false,
    this.fittedWhenScrollable = false,
    this.animateWhenScrollable = false,
    this.animateUntilScrolled = false,
    this.outerHorizontalPadding = 10.0,
    this.outerVerticalPadding = 0.0,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.symmetric(
        horizontal: outerHorizontalPadding,
        vertical: 12,
      ),
      child: Container(
        decoration: BoxDecoration(
          color: backgroundColor,
          borderRadius: borderRadius,
        ),
        padding: EdgeInsets.symmetric(
          horizontal: 0,
          vertical: 0,
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: List.generate(widgets.length, (index) {
            return Expanded(
              child: GestureDetector(
                onTap: () => onTap(index),
                child: AnimatedContainer(
                  duration: duration,
                  curve: curve,
                  decoration: BoxDecoration(
                    color: valueGetter() == index
                        ? foregroundColor
                        : backgroundColor,
                    borderRadius: borderRadius,
                  ),
                  child: Padding(
                    padding: const EdgeInsets.all(8.0),
                    child: DefaultTextStyle(
                        style: TextStyle(
                          color: valueGetter() == index
                              ? Colors.white
                              : Colors.grey,
                        ),
                        child: Center(child: widgets[index])),
                  ),
                ),
              ),
            );
          }),
        ),
      ),
    );
  }
}

class CustomTabBarDemo extends StatefulWidget {
  const CustomTabBarDemo({super.key});

  @override
  _CustomTabBarDemoState createState() => _CustomTabBarDemoState();
}

class _CustomTabBarDemoState extends State<CustomTabBarDemo> {
  int cupertinoTabBarValue = 0;
  RxBool isLoading = false.obs;

  int cupertinoTabBarValueGetter() => cupertinoTabBarValue;
  String selectedDate = DateTime.now().toString().substring(0, 10);
  String endDate = DateTime.now().toString().substring(0, 10);
  int leaveDays = 1;
  HalfDay _selectedHalf = HalfDay.firstHalf;
  String leaveType = "Select Leave Type";
  final TextEditingController _reasonController = TextEditingController();
  List<String> optionsList = [
    "Select Leave Type",
    "Casual Leave",
    "Sick Leave",
    "Earned Leave",
    "Maternity Leave",
    "Paternity Leave",
    "Compensatory Leave",
    "Special Leave",
    "Unpaid Leave",
    "Others",
  ];

  Future<void> _selectDate(BuildContext context) async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: DateTime.now(),
      firstDate: DateTime.now(),
      lastDate: DateTime(2101),
    );
    if (picked != null) {
      setState(() {
        selectedDate = picked.toString().substring(0, 10);
        endDate = picked.toString().substring(0, 10);
        leaveDays = 1;
      });
    }
  }

  Future<void> _selectDateRange(BuildContext context) async {
    final DateTimeRange? picked = await showDateRangePicker(
      context: context,
      initialDateRange: DateTimeRange(
        start: DateTime.now(),
        end: DateTime.now().add(Duration(days: 1)),
      ),
      firstDate: DateTime.now(),
      lastDate: DateTime(2101),
    );
    if (picked != null) {
      setState(() {
        selectedDate = picked.start.toString().substring(0, 10);
        endDate = picked.end.toString().substring(0, 10);
        leaveDays = picked.end.difference(picked.start).inDays + 1;
      });
    }
  }

  Future<void> uploadData() async {
    isLoading.value = true;
    var userId = AppStorage.getUserId();
    var data = {
      "emp_id": userId,
      "leave_days": cupertinoTabBarValue == 0 ? "0.5" : leaveDays.toString(),
      "start_date": selectedDate,
      "end_date": endDate,
      "leave_reason": _reasonController.text,
      "halfday_type": cupertinoTabBarValue == 0
          ? _selectedHalf == HalfDay.firstHalf
              ? "First half"
              : "Second half"
          : '',
      "type_reason": leaveType,
      "day_type": cupertinoTabBarValue == 0
          ? "1"
          : cupertinoTabBarValue == 1
              ? "2"
              : "3",
    };

    print(data);

    var response = await ApiClient.post("Common/leave_request", data);

    print(response.body);
    print("response.statusCode ${response.statusCode}");
    if (response.statusCode == 200) {
      print("Success");

      AppUtils.snackBar('Leave applied successfully');
      Get.back();
    } else {
      print("Failed");
      AppUtils.snackBar('Failed to apply leave');
    }
    isLoading.value = false;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        automaticallyImplyLeading: false,
        backgroundColor: appthemColor,
        centerTitle: true,
        shape: const RoundedRectangleBorder(
            borderRadius: BorderRadius.vertical(
          bottom: Radius.circular(20),
        )),
        title: Text(
          'APPLY FOR LEAVE',
          style: TextStyle(color: Colors.white, fontSize: 16),
        ),
        leading: AppUtils.backButton(),
      ),
      // appBar: PreferredSize(
      //   preferredSize: Size.fromHeight(kToolbarHeight),

      //   child: Container(
      //     decoration: BoxDecoration(color: appthemColor),
      //     child: AppBar(
      //       automaticallyImplyLeading: false,
      //       backgroundColor: Colors.transparent,
      //       centerTitle: true,

      //       title: Text(
      //         'APPLY FOR LEAVE',
      //         style: TextStyle(color: Colors.white, fontSize: 16),
      //       ),
      //       leading: AppUtils.backButton(),

      //     ),
      //   ),
      // ),
      body: Padding(
        padding: const EdgeInsets.all(12.0),
        child: SingleChildScrollView(
          physics: BouncingScrollPhysics(),
          child: Column(
            children: [
              CustomCupertinoTabBar(
                backgroundColor: Colors.grey.shade200,
                foregroundColor: appthemColor,
                borderRadius: BorderRadius.circular(50),
                widgets: [
                  Text('HALF-DAY'),
                  Text('FULL-DAY'),
                  Text('Period'),
                ],
                valueGetter: cupertinoTabBarValueGetter,
                onTap: (int index) {
                  setState(() {
                    cupertinoTabBarValue = index;
                  });
                },
              ),
              Padding(
                padding: const EdgeInsets.all(16),
                child: Material(
                  elevation: 2,
                  borderRadius: BorderRadius.circular(12),
                  child: Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text("Date",
                            style:
                                TextStyle(fontSize: 16, color: Colors.black87)),
                        const SizedBox(height: 8),
                        GestureDetector(
                          onTap: () {
                            if (cupertinoTabBarValue == 2) {
                              _selectDateRange(context);
                            } else {
                              _selectDate(context);
                            }
                          },
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 12, vertical: 14),
                            decoration: BoxDecoration(
                              border: Border.all(color: Colors.grey.shade400),
                              borderRadius: BorderRadius.circular(10),
                            ),
                            child: Row(
                              children: [
                                Expanded(
                                  child: Text(
                                    cupertinoTabBarValue == 2
                                        ? "$selectedDate to $endDate"
                                        : selectedDate,
                                    style: TextStyle(
                                        fontSize: 16, color: Colors.black87),
                                  ),
                                ),
                                const Icon(Icons.calendar_today_outlined,
                                    color: Colors.grey),
                              ],
                            ),
                          ),
                        ),
                        if (cupertinoTabBarValue == 0) ...[
                          const SizedBox(height: 16),
                          Text("Select Half Day",
                              style: TextStyle(fontSize: 16)),
                          Row(
                            children: [
                              Expanded(
                                child: RadioListTile<HalfDay>(
                                  contentPadding: EdgeInsets.zero,
                                  value: HalfDay.firstHalf,
                                  groupValue: _selectedHalf,
                                  title: const Text("First Half"),
                                  onChanged: (val) =>
                                      setState(() => _selectedHalf = val!),
                                ),
                              ),
                              Expanded(
                                child: RadioListTile<HalfDay>(
                                  contentPadding: EdgeInsets.zero,
                                  value: HalfDay.secondHalf,
                                  groupValue: _selectedHalf,
                                  title: const Text("Second Half"),
                                  onChanged: (val) =>
                                      setState(() => _selectedHalf = val!),
                                ),
                              ),
                            ],
                          ),
                        ],
                        const SizedBox(height: 16),
                        DropdownButtonFormField<String>(
                          value: leaveType,
                          decoration: InputDecoration(
                            labelText: "Leave Type",
                            border: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(10)),
                            contentPadding: EdgeInsets.symmetric(
                                horizontal: 12, vertical: 16),
                          ),
                          items: optionsList.map((e) {
                            return DropdownMenuItem(
                              value: e,
                              child: Text(e),
                            );
                          }).toList(),
                          onChanged: (value) =>
                              setState(() => leaveType = value!),
                          validator: (value) {
                            if (value == null || value == "Select Leave Type") {
                              return "Please select a leave type";
                            }
                            return null;
                          },
                        ),
                        const SizedBox(height: 16),
                        Text("Reason", style: TextStyle(fontSize: 16)),
                        const SizedBox(height: 8),
                        TextFormField(
                          controller: _reasonController,
                          maxLines: 3,
                          decoration: InputDecoration(
                            hintText: 'Enter Reason',
                            border: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(10)),
                          ),
                        ),
                        const SizedBox(height: 24),
                        Obx(() => SizedBox(
                              width: double.infinity,
                              child: ElevatedButton(
                                onPressed: isLoading.value
                                    ? null
                                    : () async {
                                        if (leaveType == "Select Leave Type") {
                                          AppUtils.snackBar(
                                              'Please select leave type');
                                          return;
                                        }
                                        if (cupertinoTabBarValue == 2 &&
                                            selectedDate == endDate) {
                                          AppUtils.snackBar(
                                              'Please select valid date range');
                                          return;
                                        }
                                        if (_reasonController.text.isEmpty) {
                                          AppUtils.snackBar(
                                              'Please enter reason');
                                          return;
                                        }

                                        await uploadData();
                                      },
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: appthemColor,
                                  padding: EdgeInsets.symmetric(vertical: 16),
                                  shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(10)),
                                ),
                                child: isLoading.value
                                    ? const CircularProgressIndicator(
                                        color: Colors.white, strokeWidth: 2)
                                    : const Text(
                                        "APPLY",
                                        style: TextStyle(
                                            fontSize: 16, color: Colors.white),
                                      ),
                              ),
                            )),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

enum HalfDay { firstHalf, secondHalf }
