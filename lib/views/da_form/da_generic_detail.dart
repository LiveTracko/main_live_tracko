import 'dart:convert';

import 'package:cws_app/widgets/constant.dart';
import 'package:flutter/material.dart';

import '../../helper/app_static.dart';
import '../../network/api_client.dart';
import '../../util/app_utils.dart';

class DaGenericDetail extends StatefulWidget {
  final String daGenericId;
  const DaGenericDetail({super.key, required this.daGenericId});

  @override
  State<DaGenericDetail> createState() => _DaGenericDetailState();
}

class _DaGenericDetailState extends State<DaGenericDetail> {
  TextEditingController fromController = TextEditingController();
  TextEditingController toController = TextEditingController();
  TextEditingController fareRsController = TextEditingController();
  String? image;

  Future<void> getDetails() async {
    var body = {"generic_id": widget.daGenericId};

    var response = await ApiClient.post('Common/generic_details', body);
    print("Entire API response: ${response.body}");

    if (response.statusCode == 200) {
      var value = jsonDecode(response.body);
      var data = value["generic_details"];
      fromController.text = data["from"];
      toController.text = data["to"];
      fareRsController.text = (data["fare_rs"] ?? "").toString();
      image = data["image"] ?? "";

      setState(() {});
    } else {
      print(response.body);
    }
  }

  @override
  void initState() {
    super.initState();
    getDetails();
  }

  Widget _buildStyledField({
    required TextEditingController controller,
    required String label,
    bool readOnly = true,
    TextInputType inputType = TextInputType.text,
  }) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8.0),
      child: Material(
        elevation: 2,
        borderRadius: BorderRadius.circular(12),
        shadowColor: Colors.black26,
        child: TextFormField(
          readOnly: readOnly,
          controller: controller,
          keyboardType: inputType,
          style: const TextStyle(fontSize: 16),
          decoration: InputDecoration(
            contentPadding:
                const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
            labelText: label,
            labelStyle: const TextStyle(color: Colors.grey),
            filled: true,
            fillColor: Colors.grey[100],
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: BorderSide.none,
            ),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Scaffold(
        appBar: AppBar(
          backgroundColor: appthemColor,
          centerTitle: true,
          title: const Text('Da Generic Detail',
              style: TextStyle(color: Colors.white)),
          leading: AppUtils.backButton(),
        ),
        body: SingleChildScrollView(
          child: Padding(
            padding: const EdgeInsets.all(12.0),
            child: Column(
              children: [
                const SizedBox(height: 15),
                _buildStyledField(controller: fromController, label: 'From'),
                _buildStyledField(controller: toController, label: 'To'),
                _buildStyledField(
                  controller: fareRsController,
                  label: 'Fare Rs',
                  inputType: TextInputType.number,
                ),
                const SizedBox(height: 15),
                image != null && image!.isNotEmpty
                    ? Container(
                        height: MediaQuery.of(context).size.height * 0.3,
                        width: MediaQuery.of(context).size.width * 0.9,
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(10),
                          border: Border.all(color: Colors.grey),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.grey.withOpacity(0.5),
                              spreadRadius: 1,
                              blurRadius: 1,
                              offset: const Offset(0, 3),
                            ),
                          ],
                        ),
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(10),
                          child: Image.network(
                            staticData.baseGenericImageUrl + image!,
                            fit: BoxFit.cover,
                          ),
                        ),
                      )
                    : const SizedBox.shrink(),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
