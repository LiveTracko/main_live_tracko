import 'dart:convert';
import 'dart:math';

import 'package:cws_app/network/api_client.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:sizer/sizer.dart';

import '../../util/app_storage.dart';
import '../../util/app_utils.dart';
import '../../widgets/constant.dart';

class PerformanceScreen extends StatefulWidget {
  const PerformanceScreen({super.key});

  @override
  State<PerformanceScreen> createState() => _PerformanceScreenState();
}

class _PerformanceScreenState extends State<PerformanceScreen> {
  RxString totalDays = "0".obs;
  RxString workingDays = "0".obs;
  RxString presentDay = "0".obs;
  RxString absentDay = "0".obs;
  RxString paidLeaveDay = "0".obs;
  RxString visitedOutlet = "0".obs;
  RxString totalSales = "0".obs;
  RxString totalOrder = "0".obs;
  RxString totalOutlet = "0".obs;
  RxList topFiveOutlet = <dynamic>[].obs;

  final List<DataItem> _graphData = List.generate(
      30,
      (index) => DataItem(
          x: index,
          y1: Random().nextInt(20) + Random().nextDouble(),
          y2: Random().nextInt(20) + Random().nextDouble(),
          y3: Random().nextInt(20) + Random().nextDouble()));

  Future<void> getData() async {
    var userId = AppStorage.getUserId();
    var attendanceResponse =
        await ApiClient.post("Common/attendance_report", {"emp_id": userId});

    if (attendanceResponse.statusCode == 200) {
      var data = jsonDecode(attendanceResponse.body);
      totalDays.value = data["totalDays"].toString();
      workingDays.value = data["workingDays"].toString();
      presentDay.value = data["present_days"]['present_count'] ?? "0";
      absentDay.value = data["absent_days"]['absent_count'] ?? "0";
      paidLeaveDay.value = data["paidleave_days"]['paidleave_count'] ?? "0";
      print(data);
    } else {
      print("Failed to load data");
    }
    var performanceResponse =
        await ApiClient.post("Common/perfomance", {"emp_id": userId});

    if (performanceResponse.statusCode == 200) {
      var data = jsonDecode(performanceResponse.body);
      visitedOutlet.value = data["visited_outlet"].toString();
      totalSales.value = data["total_sales_amount"]['total_sales'] ?? '0';
      totalOrder.value = data["total_order"]['total_order'] ?? "0";
      totalOutlet.value = data["total_outlet"]['total_outlet'] ?? "0";
      print(data);
    } else {
      print("Failed to load performance data");
    }
    var topFiveOutletResponse =
        await ApiClient.post("Common/top5outlet", {"emp_id": userId});

    if (topFiveOutletResponse.statusCode == 200) {
      var data = jsonDecode(topFiveOutletResponse.body);
      topFiveOutlet(data["top5outlet"]);
      print(data);
    } else {
      print("Failed to load top five outlet data");
    }
  }

  @override
  void initState() {
    super.initState();
    getData();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey[50],
      appBar: AppBar(
        centerTitle: true,
        backgroundColor: appthemColor,
        elevation: 0,
        title: Text(
          'Performance Dashboard',
          style: TextStyle(
            color: Colors.white,
            fontSize: 18.sp,
            fontWeight: FontWeight.w600,
          ),
        ),
        leading: AppUtils.backButton(),
        toolbarHeight: 7.h,
        titleSpacing: 0,
      ),
      body: SingleChildScrollView(
        padding: EdgeInsets.all(4.w),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Monthly Performance Card
            Container(
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(4.w),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.05),
                    blurRadius: 2.w,
                    offset: Offset(0, 1.h),
                  ),
                ],
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Padding(
                    padding: EdgeInsets.all(4.w),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          "Monthly Performance",
                          style: TextStyle(
                            fontSize: 15.sp,
                            fontWeight: FontWeight.w600,
                            color: Colors.black87,
                          ),
                        ),
                        Container(
                          padding: EdgeInsets.symmetric(
                            horizontal: 3.w,
                            vertical: 1.h,
                          ),
                          decoration: BoxDecoration(
                            color: appthemColor.withOpacity(0.1),
                            borderRadius: BorderRadius.circular(5.w),
                          ),
                          child: Text(
                            "This Month",
                            style: TextStyle(
                              fontSize: 14.sp,
                              color: appthemColor,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const Divider(height: 1),
                  SizedBox(
                    height: 25.h,
                    child: Padding(
                      padding: EdgeInsets.all(4.w),
                      child: BarChart(
                        BarChartData(
                          alignment: BarChartAlignment.spaceAround,
                          maxY: 30,
                          barTouchData: BarTouchData(
                            enabled: true,
                            touchTooltipData: BarTouchTooltipData(
                              getTooltipItem:
                                  (group, groupIndex, rod, rodIndex) {
                                return BarTooltipItem(
                                  '${rod.toY.toStringAsFixed(1)}',
                                  const TextStyle(
                                    color: Colors.white,
                                    fontWeight: FontWeight.bold,
                                  ),
                                );
                              },
                            ),
                          ),
                          titlesData: FlTitlesData(
                            show: true,
                            bottomTitles: AxisTitles(
                              sideTitles: SideTitles(
                                showTitles: true,
                                getTitlesWidget: (value, meta) {
                                  const titles = [
                                    'Week 1',
                                    'Week 2',
                                    'Week 3',
                                    'Week 4'
                                  ];
                                  if (value.toInt() - 1 < titles.length) {
                                    return Padding(
                                      padding: EdgeInsets.only(top: 1.h),
                                      child: Text(
                                        titles[value.toInt() - 1],
                                        style: TextStyle(
                                          fontSize: 12.sp,
                                          color: Colors.grey,
                                        ),
                                      ),
                                    );
                                  }
                                  return const Text('');
                                },
                                reservedSize: 4.h,
                              ),
                            ),
                            leftTitles: AxisTitles(
                              sideTitles: SideTitles(
                                showTitles: true,
                                getTitlesWidget: (value, meta) {
                                  if (value % 5 == 0) {
                                    return Text(
                                      value.toInt().toString(),
                                      style: TextStyle(
                                        fontSize: 12.sp,
                                        color: Colors.grey,
                                      ),
                                    );
                                  }
                                  return const Text('');
                                },
                                reservedSize: 8.w,
                              ),
                            ),
                            topTitles: const AxisTitles(
                              sideTitles: SideTitles(showTitles: false),
                            ),
                            rightTitles: const AxisTitles(
                              sideTitles: SideTitles(showTitles: false),
                            ),
                          ),
                          gridData: FlGridData(
                            show: true,
                            drawHorizontalLine: true,
                            horizontalInterval: 5,
                            drawVerticalLine: false,
                            getDrawingHorizontalLine: (value) {
                              return FlLine(
                                color: Colors.grey.withOpacity(0.2),
                                strokeWidth: 0.2.w,
                              );
                            },
                          ),
                          borderData: FlBorderData(show: false),
                          barGroups: [
                            BarChartGroupData(
                              x: 1,
                              barRods: [
                                BarChartRodData(
                                  toY: 18,
                                  width: 4.w,
                                  color: appthemColor,
                                  borderRadius: const BorderRadius.only(
                                    topLeft: Radius.circular(6),
                                    topRight: Radius.circular(6),
                                  ),
                                ),
                              ],
                            ),
                            BarChartGroupData(
                              x: 2,
                              barRods: [
                                BarChartRodData(
                                  toY: 22,
                                  width: 4.w,
                                  color: appthemColor,
                                  borderRadius: const BorderRadius.only(
                                    topLeft: Radius.circular(6),
                                    topRight: Radius.circular(6),
                                  ),
                                ),
                              ],
                            ),
                            BarChartGroupData(
                              x: 3,
                              barRods: [
                                BarChartRodData(
                                  toY: 15,
                                  width: 4.w,
                                  color: appthemColor,
                                  borderRadius: const BorderRadius.only(
                                    topLeft: Radius.circular(6),
                                    topRight: Radius.circular(6),
                                  ),
                                ),
                              ],
                            ),
                            BarChartGroupData(
                              x: 4,
                              barRods: [
                                BarChartRodData(
                                  toY: 25,
                                  width: 4.w,
                                  color: appthemColor,
                                  borderRadius: const BorderRadius.only(
                                    topLeft: Radius.circular(6),
                                    topRight: Radius.circular(6),
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),

            SizedBox(height: 2.h),

            // Attendance Summary Card
            Container(
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(4.w),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.05),
                    blurRadius: 2.w,
                    offset: Offset(0, 1.h),
                  ),
                ],
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Padding(
                    padding: EdgeInsets.all(4.w),
                    child: Row(
                      children: [
                        Container(
                          padding: EdgeInsets.all(2.5.w),
                          decoration: BoxDecoration(
                            color: appthemColor.withOpacity(0.1),
                            borderRadius: BorderRadius.circular(3.w),
                          ),
                          child: Icon(
                            Icons.calendar_today,
                            color: appthemColor,
                            size: 5.w,
                          ),
                        ),
                        SizedBox(width: 3.w),
                        Text(
                          "Attendance Summary",
                          style: TextStyle(
                            fontSize: 15.sp,
                            fontWeight: FontWeight.w600,
                            color: Colors.black87,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const Divider(height: 0),
                  Padding(
                    padding: EdgeInsets.all(4.w),
                    child: Column(
                      children: [
                        Obx(() => Row(
                              children: [
                                _buildAttendanceIndicator(
                                  icon: Icons.check_circle,
                                  color: Colors.green,
                                  label: "Present",
                                  value: presentDay.value,
                                ),
                                _buildAttendanceIndicator(
                                  icon: Icons.cancel,
                                  color: Colors.red,
                                  label: "Absent",
                                  value: absentDay.value,
                                ),
                                _buildAttendanceIndicator(
                                  icon: Icons.beach_access,
                                  color: Colors.blue,
                                  label: "Leave",
                                  value: paidLeaveDay.value,
                                ),
                              ],
                            )),
                        SizedBox(height: 2.h),
                        Obx(() => Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Text(
                                  "Total Days: ${totalDays.value}",
                                  style: TextStyle(
                                    fontSize: 14.sp,
                                    color: Colors.grey[600],
                                    fontWeight: FontWeight.w500,
                                  ),
                                ),
                                Text(
                                  "Working Days: ${workingDays.value}",
                                  style: TextStyle(
                                    fontSize: 14.sp,
                                    color: Colors.grey[600],
                                    fontWeight: FontWeight.w500,
                                  ),
                                ),
                              ],
                            )),
                      ],
                    ),
                  ),
                ],
              ),
            ),

            SizedBox(height: 2.h),

            // Summary Grid Card
            Container(
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(4.w),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.05),
                    blurRadius: 2.w,
                    offset: Offset(0, 1.h),
                  ),
                ],
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Padding(
                    padding: EdgeInsets.all(4.w),
                    child: Row(
                      children: [
                        Container(
                          padding: EdgeInsets.all(2.5.w),
                          decoration: BoxDecoration(
                            color: appthemColor.withOpacity(0.1),
                            borderRadius: BorderRadius.circular(3.w),
                          ),
                          child: Icon(
                            Icons.analytics,
                            color: appthemColor,
                            size: 5.w,
                          ),
                        ),
                        SizedBox(width: 3.w),
                        Text(
                          "Performance Summary",
                          style: TextStyle(
                            fontSize: 15.sp,
                            fontWeight: FontWeight.w600,
                            color: Colors.black87,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const Divider(height: 0),
                  Padding(
                    padding: EdgeInsets.all(4.w),
                    child: GridView.count(
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      crossAxisCount: 2,
                      mainAxisSpacing: 2.h,
                      crossAxisSpacing: 4.w,
                      childAspectRatio: 1.5,
                      children: [
                        _buildSummaryCard(
                          icon: Icons.store,
                          iconColor: Colors.orange,
                          label: "Total Outlet",
                          value: totalOutlet,
                        ),
                        _buildSummaryCard(
                          icon: Icons.tour,
                          iconColor: Colors.blue,
                          label: "Visited Outlet",
                          value: visitedOutlet,
                        ),
                        _buildSummaryCard(
                          icon: Icons.currency_rupee,
                          iconColor: Colors.green,
                          label: "Total Sales",
                          value: totalSales,
                        ),
                        _buildSummaryCard(
                          icon: Icons.shopping_bag,
                          iconColor: Colors.purple,
                          label: "Total Order",
                          value: totalOrder,
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),

            SizedBox(height: 2.h),

            // Top Outlets Card
            Container(
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(4.w),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.05),
                    blurRadius: 2.w,
                    offset: Offset(0, 1.h),
                  ),
                ],
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Padding(
                    padding: EdgeInsets.all(4.w),
                    child: Row(
                      children: [
                        Container(
                          padding: EdgeInsets.all(2.5.w),
                          decoration: BoxDecoration(
                            color: appthemColor.withOpacity(0.1),
                            borderRadius: BorderRadius.circular(3.w),
                          ),
                          child: Icon(
                            Icons.star,
                            color: appthemColor,
                            size: 5.w,
                          ),
                        ),
                        SizedBox(width: 3.w),
                        Text(
                          "Top 5 Outlet",
                          style: TextStyle(
                            fontSize: 15.sp,
                            fontWeight: FontWeight.w600,
                            color: Colors.black87,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const Divider(height: 0),
                  Obx(() => topFiveOutlet.isEmpty
                      ? Padding(
                          padding: EdgeInsets.all(5.w),
                          child: Center(
                            child: Text(
                              "No data available",
                              style: TextStyle(
                                fontSize: 12.sp,
                                color: Colors.grey,
                              ),
                            ),
                          ),
                        )
                      : ListView.separated(
                          separatorBuilder: (context, index) => Divider(
                            height: 0,
                            indent: 4.w,
                            endIndent: 4.w,
                          ),
                          shrinkWrap: true,
                          physics: const NeverScrollableScrollPhysics(),
                          itemCount: topFiveOutlet.length,
                          itemBuilder: (context, index) {
                            return ListTile(
                              contentPadding: EdgeInsets.symmetric(
                                horizontal: 4.w,
                                vertical: 1.h,
                              ),
                              leading: Container(
                                width: 9.w,
                                height: 9.w,
                                decoration: BoxDecoration(
                                  gradient: LinearGradient(
                                    colors: [
                                      appthemColor.withOpacity(0.8),
                                      appthemColor,
                                    ],
                                    begin: Alignment.topLeft,
                                    end: Alignment.bottomRight,
                                  ),
                                  borderRadius: BorderRadius.circular(2.5.w),
                                ),
                                child: Center(
                                  child: Text(
                                    "${index + 1}",
                                    style: TextStyle(
                                      color: Colors.white,
                                      fontWeight: FontWeight.bold,
                                      fontSize: 14.sp,
                                    ),
                                  ),
                                ),
                              ),
                              title: Text(
                                topFiveOutlet[index]["business_name"] ??
                                    "Unknown",
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: TextStyle(
                                  fontWeight: FontWeight.w600,
                                  fontSize: 15.sp,
                                ),
                              ),
                              trailing: Container(
                                padding: EdgeInsets.symmetric(
                                  horizontal: 3.w,
                                  vertical: 1.h,
                                ),
                                decoration: BoxDecoration(
                                  color: Colors.green.withOpacity(0.1),
                                  borderRadius: BorderRadius.circular(5.w),
                                ),
                                child: Text(
                                  "₹${topFiveOutlet[index]["amount"] ?? "0"}",
                                  style: TextStyle(
                                    color: Colors.green,
                                    fontWeight: FontWeight.w600,
                                    fontSize: 14.sp,
                                  ),
                                ),
                              ),
                            );
                          },
                        )),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildAttendanceIndicator({
    required IconData icon,
    required Color color,
    required String label,
    required String value,
  }) {
    return Expanded(
      child: Column(
        children: [
          Container(
            padding: EdgeInsets.all(2.w),
            decoration: BoxDecoration(
              color: color.withOpacity(0.1),
              shape: BoxShape.circle,
            ),
            child: Icon(
              icon,
              color: color,
              size: 6.w,
            ),
          ),
          SizedBox(height: 1.h),
          Text(
            value,
            style: TextStyle(
              fontSize: 17.sp,
              fontWeight: FontWeight.bold,
              color: Colors.black87,
            ),
          ),
          Text(
            label,
            style: TextStyle(
              fontSize: 14.sp,
              color: Colors.grey[600],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSummaryCard({
    required IconData icon,
    required Color iconColor,
    required String label,
    required RxString value,
  }) {
    return Obx(() => Container(
          padding: EdgeInsets.all(3.w),
          decoration: BoxDecoration(
            color: Colors.grey[50],
            borderRadius: BorderRadius.circular(4.w),
            border: Border.all(color: Colors.grey[200]!),
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize:
                MainAxisSize.min, // Add this to prevent unnecessary expansion
            children: [
              Container(
                padding: EdgeInsets.all(2.w),
                decoration: BoxDecoration(
                  color: iconColor.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(2.5.w),
                ),
                child: Icon(
                  icon,
                  color: iconColor,
                  size: 6.w, // Slightly reduced size
                ),
              ),
              SizedBox(height: 0.8.h),
              Flexible(
                // Wrap text in Flexible to prevent overflow
                child: Text(
                  value.value,
                  style: TextStyle(
                    fontSize: 14.sp, // Slightly reduced
                    fontWeight: FontWeight.bold,
                    color: Colors.black87,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              SizedBox(height: 0.3.h),
              Flexible(
                // Wrap text in Flexible to prevent overflow
                child: Text(
                  label,
                  style: TextStyle(
                    fontSize: 14.sp, // Slightly reduced
                    color: Colors.grey[600],
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ],
          ),
        ));
  }
}

class DataItem {
  int x;
  double y1;
  double y2;
  double y3;

  DataItem(
      {required this.x, required this.y1, required this.y2, required this.y3});
}
