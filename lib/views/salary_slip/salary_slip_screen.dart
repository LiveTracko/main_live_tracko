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
  final SalarySlipController salarySlipController = Get.find();

  @override
  void initState() {
    super.initState();
    salarySlipController.getTodaysMonth();
    salarySlipController.getSalarySlip();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xffF5F7FB),
      appBar: AppBar(
        elevation: 0,
        centerTitle: true,
        title: const Text("Salary Slip",
            style: TextStyle(fontWeight: FontWeight.bold, color: Colors.white)),
        flexibleSpace: Container(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: [
                appthemColor,
                appthemColor.withOpacity(0.7),
              ],
            ),
          ),
        ),
        leading: AppUtils.backButton(),
      ),
      body: Stack(
        children: [
          Obx(
            () => SingleChildScrollView(
              padding: const EdgeInsets.all(20),
              child: Column(
                children: [
                  /// Month Dropdown
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 15),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(15),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.grey.withOpacity(0.1),
                          blurRadius: 10,
                          spreadRadius: 2,
                        )
                      ],
                    ),
                    child: DropdownButtonHideUnderline(
                      child: DropdownButton(
                        value: salarySlipController.selectedMonth.value,
                        isExpanded: true,
                        icon: Icon(Icons.keyboard_arrow_down,
                            color: appthemColor),
                        items:
                            salarySlipController.monthsList.map((String month) {
                          return DropdownMenuItem(
                            value: month,
                            child: Text(
                              month,
                              style:
                                  const TextStyle(fontWeight: FontWeight.w500),
                            ),
                          );
                        }).toList(),
                        onChanged: (value) {
                          salarySlipController.onMonthSelected(
                            salarySlipController.monthsList
                                .indexOf(value ?? ''),
                          );
                        },
                      ),
                    ),
                  ),

                  const SizedBox(height: 30),

                  /// Salary Card
                  salarySlipTile(
                    model: salarySlipController.salarySlipList[
                        salarySlipController.selectedMonthIndex.value],
                  ),
                  SizedBox(
                    height: 30,
                  ),
                  InkWell(
                    onTap: () {
                      salarySlipController.downloadSalarySlip();
                    },
                    borderRadius: BorderRadius.circular(10),
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                          vertical: 10, horizontal: 14),
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        color: appthemColor.withOpacity(0.08),
                        borderRadius: BorderRadius.circular(10),
                        border: Border.all(
                          color: appthemColor.withOpacity(0.2),
                        ),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Text(
                            "Download",
                            style: TextStyle(
                              fontSize: 13,
                              fontWeight: FontWeight.w500,
                              color: appthemColor,
                            ),
                          ),
                          const SizedBox(width: 6),
                          Icon(
                            Icons.download_outlined,
                            size: 18,
                            color: appthemColor,
                          ),
                        ],
                      ),
                    ),
                  )
                ],
              ),
            ),
          ),

          /// Loader
          Obx(() {
            return salarySlipController.isLoading.value
                ? Container(
                    color: Colors.black.withOpacity(0.2),
                    child: const Center(
                      child: CircularProgressIndicator(),
                    ),
                  )
                : const SizedBox();
          })
        ],
      ),
    );
  }

  Widget salarySlipTile({required SalarySlipModel model}) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.grey.shade200),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.04),
            blurRadius: 8,
            offset: const Offset(0, 4),
          )
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          /// Header
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                "Salary Details",
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                  letterSpacing: 0.3,
                ),
              ),
              // InkWell(
              //   onTap: () {
              //     salarySlipController.downloadSalarySlip();
              //   },
              //   child: Icon(
              //     Icons.download_outlined,
              //     size: 20,
              //     color: appthemColor,
              //   ),
              // )
            ],
          ),

          const SizedBox(height: 20),

          /// Net Salary Section (Clean Highlight)
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 16),
            decoration: BoxDecoration(
              color: Colors.grey.shade50,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: Colors.grey.shade200),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text(
                  "Net Salary",
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w500,
                  ),
                ),
                Text(
                  "₹ ${model.slipdata?.netSalary ?? '0.0'}",
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w600,
                    color: appthemColor,
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(height: 22),
          Divider(color: Colors.grey.shade200),
          const SizedBox(height: 10),

          salaryRow("Total Salary", model.slipdata?.totalEarning ?? '0.0'),
          salaryRow("HRA", model.slipdata?.hra ?? '0.0'),
          salaryRow("CCA", model.slipdata?.cca ?? '0.0'),
          salaryRow(
              "Professional Tax", model.slipdata?.professionalTax ?? '0.0'),
          salaryRow(
              "Total Deduction", model.slipdata?.totalDeducations ?? '0.0'),
        ],
      ),
    );
  }

  Widget salaryRow(String title, String amount) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            title,
            style: TextStyle(
              fontSize: 13,
              color: Colors.grey.shade700,
              fontWeight: FontWeight.w500,
            ),
          ),
          Text(
            "₹ $amount",
            style: const TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }
}
