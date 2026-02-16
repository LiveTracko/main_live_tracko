import 'package:cws_app/Controller/salary_slip_controller.dart';
import 'package:cws_app/model/salary_slip_model.dart';
import 'package:cws_app/util/app_utils.dart';
import 'package:cws_app/widgets/constant.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class SalarySlipScreen extends StatefulWidget {
  const SalarySlipScreen({super.key});

  @override
  State<SalarySlipScreen> createState() => _SalarySlipScreenState();
}

class _SalarySlipScreenState extends State<SalarySlipScreen> {
  @override
  void initState() {
    super.initState();
    salarySlipController.getTodaysMonth();
    // getSelectedMonth();
    salarySlipController.getSalarySlip();
    // salarySlipController.downloadSalarySlip();
  }

  // List<String> montshList = [
  //   'January',
  //   'February',
  //   'March',
  //   'April',
  //   'May',
  //   'June',
  //   'July',
  //   'August',
  //   'September',
  //   'October',
  //   'November',
  //   'December'
  // ];
  // String selectedMonth = '';
  // int selectedMonthIndex = 0;
  final SalarySlipController salarySlipController = Get.find();

  // getSelectedMonth() {
  //   DateTime now = DateTime.now();
  //   int month = now.month;
  //   selectedMonth = montshList[month - 1];
  //   selectedMonthIndex = month - 1;
  // }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        centerTitle: true,
        backgroundColor: appthemColor,
        title: const Text('Salary Slip',
            style: TextStyle(color: Colors.white, fontSize: 20)),
        leading: AppUtils.backButton(),
        shape: const RoundedRectangleBorder(
            borderRadius: BorderRadius.vertical(
          bottom: Radius.circular(20),
        )),
      ),
      body: Stack(
        children: [
          Obx(
            () => Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: Column(
                children: [
                  const SizedBox(height: 20),
                  Row(children: [
                    Expanded(
                      child: Theme(
                        data: Theme.of(context).copyWith(
                          canvasColor: Colors.white,
                        ),
                        child: DropdownButton(
                          underline: const SizedBox(),
                          iconSize: 25,
                          value: salarySlipController.selectedMonth.value,
                          isExpanded: true,
                          menuWidth: MediaQuery.of(context).size.width - 10,
                          borderRadius: BorderRadius.circular(10),
                          isDense: true,
                          hint: const Text('Month'),
                          items: salarySlipController.monthsList
                              .map((String month) {
                            return DropdownMenuItem(
                              value: month,
                              child: Text(month),
                            );
                          }).toList(),
                          onChanged: (value) {
                            printIt('selected month is $value');
                            salarySlipController.onMonthSelected(
                                salarySlipController.monthsList
                                    .indexOf(value ?? ''));
                            setState(() {});
                            // setState(() {
                            //   selectedMonth = value ?? '';
                            //   selectedMonthIndex =
                            //       salarySlipController.monthsList.indexOf(value ?? '');
                            // });
                          },
                        ),
                      ),
                    ),
                  ]),
                  const SizedBox(height: 20),
                  salarySlipTile(
                      model: salarySlipController.salarySlipList[
                          salarySlipController.selectedMonthIndex.value]),
                ],
              ),
            ),
          ),
          Obx(() {
            if (salarySlipController.isLoading.value) {
              return const Center(
                child: CircularProgressIndicator(
                    valueColor: AlwaysStoppedAnimation<Color>(appthemColor)),
              );
            } else {
              return const SizedBox();
            }
          }),
        ],
      ),
    );
  }

  Container salarySlipTile({required SalarySlipModel model}) {
    return Container(
        padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 10),
        decoration: BoxDecoration(
            border: Border.all(color: Colors.grey.withValues(alpha: 0.8)),
            color: Colors.grey.shade200,
            borderRadius: BorderRadius.all(Radius.circular(13))),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SizedBox(height: 10),
            Text('Salary Details',
                style: TextStyle(
                    color: appthemColor.withValues(alpha: 0.8),
                    fontSize: 20,
                    fontWeight: FontWeight.bold)),
            const SizedBox(height: 5),
            salarySlipTileRowWidget(
                title: 'Total Salary',
                subTitle: model.slipdata?.totalEarning ?? '0.0',
                titleFonsize: 22,
                subTitleFonsize: 20),
            // const SizedBox(height: 5),
            Divider(
              thickness: 1,
              color: appthemColor.withValues(alpha: 0.8),
            ),
            const SizedBox(height: 5),
            salarySlipTileRowWidget(
              title: 'Net Salary',
              subTitle: model.slipdata?.netSalary ?? '0.0',
            ),
            salarySlipTileRowWidget(
              title: 'HRA',
              subTitle: model.slipdata?.hra ?? '0.0',
            ),
            salarySlipTileRowWidget(
              title: 'CCA',
              subTitle: model.slipdata?.cca ?? '0.0',
            ),
            salarySlipTileRowWidget(
              title: 'Professional Tax',
              subTitle: model.slipdata?.professionalTax ?? '0.0',
            ),
            salarySlipTileRowWidget(
              title: 'Total Deduction',
              subTitle: model.slipdata?.totalDeducations ?? '0.0',
            ),
            const SizedBox(height: 5),
            Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                InkWell(
                  onTap: () {
                    salarySlipController.downloadSalarySlip();
                  },
                  child: Icon(Icons.download,
                      color: appthemColor.withValues(alpha: 0.8)),
                ),
              ],
            )
          ],
        ));
  }

  Widget salarySlipTileRowWidget(
      {required String title,
      required String subTitle,
      double? titleFonsize,
      double? subTitleFonsize}) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 5),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Expanded(
              flex: 2,
              child: Text(
                title,
                style: TextStyle(
                    fontSize: titleFonsize ?? 18, fontWeight: FontWeight.w400),
              )),
          Text(
            '₹ $subTitle',
            style: TextStyle(
                fontSize: subTitleFonsize ?? 16, fontWeight: FontWeight.w400),
          ),
        ],
      ),
    );
  }
}
