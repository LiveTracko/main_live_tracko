import 'package:cws_app/util/app_storage.dart';
import 'package:cws_app/util/app_utils.dart';
import 'package:floating_tabbar/lib.dart';
import 'package:flutter_widget_from_html/flutter_widget_from_html.dart';
import 'package:geolocator/geolocator.dart';
import 'package:get/get.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';

import '../../network/api_client.dart';
import '../../widgets/constant.dart';

class AddOutletScreen extends StatefulWidget {
  const AddOutletScreen(
      {super.key, this.isEdit = false, this.outlet, this.isView = false});
  final bool isEdit;
  final bool isView;
  final dynamic outlet;

  @override
  State<AddOutletScreen> createState() => _AddOutletScreenState();
}

class _AddOutletScreenState extends State<AddOutletScreen> {
  TextEditingController businessNameController = TextEditingController();
  TextEditingController mobileController = TextEditingController();
  TextEditingController emailController = TextEditingController();
  TextEditingController gstinController = TextEditingController();
  TextEditingController contactPersonController = TextEditingController();
  TextEditingController addressController = TextEditingController();

  final _formKey = GlobalKey<FormState>();

  late Position? _currentPosition;
  RxBool isLoading = false.obs;
  var markers = <MarkerId, Marker>{};
  @override
  void initState() {
    // TODO: implement initState
    super.initState();
    if (widget.isEdit) {
      businessNameController.text = widget.outlet["business_name"];
      mobileController.text = widget.outlet["mobile_number"];
      emailController.text = widget.outlet["email_id"];
      gstinController.text = widget.outlet["gst_number"];
      contactPersonController.text = widget.outlet["contact_person_name"];
      addressController.text = widget.outlet["address"];
    }
  }

  Future<void> saveOutlet() async {
    // setState(() {
    isLoading.value = true;
    // });
    final userPosition = await AppUtils.getCurrentPosition();

    ApiClient.post("Common/outlet_save", {
      'emp_id': AppStorage.getUserId(),
      'business_name': businessNameController.text,
      'mobile_number': mobileController.text,
      'email_id': emailController.text,
      'gst_number': gstinController.text,
      'contact_person_name': contactPersonController.text,
      'address': addressController.text,
      'latitude': userPosition!.latitude.toString(),
      'longitude': userPosition.longitude.toString(),
    }).then((value) {
      print(value);

      // setState(() {
      isLoading.value = false;
      // });
    }).catchError((e) {
      // setState(() {
      isLoading.value = false;
      // });
      print(e);
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
        appBar: AppBar(
          centerTitle: true,
          shape: const RoundedRectangleBorder(
              borderRadius: BorderRadius.vertical(bottom: Radius.circular(20))),
          backgroundColor: appthemColor,
          title: Text('${widget.isEdit ? 'View' : 'Add'} Outlet',
              style: const TextStyle(color: Colors.white, fontSize: 20)),
          leading: AppUtils.backButton(),
        ),
        body: SingleChildScrollView(
          child: Padding(
            padding: const EdgeInsets.all(12.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // ---------------- Google Map Card ----------------
                ClipRRect(
                  borderRadius: BorderRadius.circular(15),
                  child: Container(
                    height: 160,
                    width: double.infinity,
                    decoration: BoxDecoration(
                      border: Border.all(color: Colors.grey.shade300),
                      borderRadius: BorderRadius.circular(15),
                      color: Colors.grey[200],
                    ),
                    child: GoogleMap(
                      initialCameraPosition:
                          CameraPosition(target: LatLng(0, 0), zoom: 15),
                      myLocationEnabled: true,
                      myLocationButtonEnabled: true,
                      markers: markers.values.toSet(),
                      onMapCreated: (GoogleMapController controller) async {
                        // Get current position and place marker
                        _currentPosition = await AppUtils.getCurrentPosition();
                        markers[MarkerId('1')] = Marker(
                          markerId: MarkerId('1'),
                          position: widget.isView
                              ? LatLng(double.parse(widget.outlet["latitude"]),
                                  double.parse(widget.outlet["longitude"]))
                              : LatLng(_currentPosition!.latitude,
                                  _currentPosition!.longitude),
                        );
                        // Move camera to current or outlet position
                        controller.animateCamera(
                          CameraUpdate.newCameraPosition(CameraPosition(
                            target: widget.isView
                                ? LatLng(
                                    double.parse(widget.outlet["latitude"]),
                                    double.parse(widget.outlet["longitude"]))
                                : LatLng(_currentPosition!.latitude,
                                    _currentPosition!.longitude),
                            zoom: 16,
                          )),
                        );
                        setState(() {});
                      },
                    ),
                  ),
                ),

                const SizedBox(height: 20),
                // if (_currentPosition.longitude != 0 && _currentPosition.latitude != 0)
                //   Padding(
                //     padding: const EdgeInsets.symmetric(horizontal: 12.0, vertical: 6),
                //     child: Row(
                //       children: [
                //         Text('Latitude: ${_currentPosition.latitude.toStringAsFixed(5)}', style: const TextStyle(fontSize: 16)),
                //         const SizedBox(width: 15),
                //         Text('Longitude: ${_currentPosition.longitude.toStringAsFixed(5)}', style: const TextStyle(fontSize: 16)),
                //       ],
                //     ),
                //   ),
                // Container(
                //     margin: EdgeInsets.symmetric(horizontal: 22),
                //     height: 45,
                //     width: double.maxFinite,
                //     decoration: BoxDecoration(
                //       border: Border.all(color: appthemColor),
                //       borderRadius: BorderRadius.circular(8),
                //     ),
                //     child: Center(
                //         child: const Text("Get Current Location",
                //             style: TextStyle(color: appthemColor, fontWeight: FontWeight.bold, fontSize: 15)))),
                //  const SizedBox(height: 10),
                // TextFields for business name , mobile , email , gstin, contact person , address
                Form(
                  key: _formKey,
                  child: Column(
                    children: [
                      // Business Name Field
                      buildStyledTextField(
                        label: 'Business Name',
                        controller: businessNameController,
                        readOnly: widget.isView,
                        validator: (value) {
                          if (value == null || value.isEmpty) {
                            return 'This field is required';
                          }
                          final textRegex = RegExp(r'^[a-zA-Z\s]+$');
                          if (!textRegex.hasMatch(value)) {
                            return 'Enter a valid text (letters only)';
                          }
                          return null;
                        },
                      ),

                      // Mobile Number Field
                      buildStyledTextField(
                        label: 'Mobile Number',
                        controller: mobileController,
                        keyboardType: TextInputType.number,
                        maxLength: 10,
                        readOnly: widget.isView,
                        validator: (value) {
                          if (value == null || value.isEmpty) {
                            return 'This field is required';
                          }
                          final mobileRegex = RegExp(r'^[0-9]{10}$');
                          if (!mobileRegex.hasMatch(value)) {
                            return 'Enter a valid 10-digit mobile number';
                          }
                          return null;
                        },
                      ),

                      // Email Address Field
                      buildStyledTextField(
                        label: 'Email ID',
                        controller: emailController,
                        keyboardType: TextInputType.emailAddress,
                        readOnly: widget.isView,
                        validator: (value) {
                          if (value == null || value.isEmpty) {
                            return 'This field is required';
                          }
                          final emailRegex = RegExp(r'^[^@]+@[^@]+\.[^@]+');
                          if (!emailRegex.hasMatch(value)) {
                            return 'Enter a valid email address';
                          }
                          return null;
                        },
                      ),

                      // GST Number Field
                      buildStyledTextField(
                        label: 'GST Number',
                        controller: gstinController,
                        maxLength: 15,
                        readOnly: widget.isView,
                      ),

                      // Contact Person Name Field
                      buildStyledTextField(
                        label: 'Contact Person',
                        controller: contactPersonController,
                        readOnly: widget.isView,
                      ),

                      // Address: Either TextField or Rendered HTML
                      widget.isEdit
                          ? Container(
                              margin: const EdgeInsets.symmetric(vertical: 10),
                              padding: const EdgeInsets.all(12),
                              width: double.infinity,
                              decoration: BoxDecoration(
                                color: Colors.grey[100],
                                border: Border.all(color: Colors.grey.shade300),
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: HtmlWidget(
                                widget.outlet["address"],
                                textStyle: const TextStyle(fontSize: 14),
                              ),
                            )
                          : buildStyledTextField(
                              label: 'Address',
                              controller: addressController,
                              readOnly: widget.isView,
                              minLines: 3,
                              maxLines: 5,
                              validator: (value) =>
                                  value == null || value.isEmpty
                                      ? 'This field is required'
                                      : null,
                            ),

                      const SizedBox(height: 16),

                      // ---------------- Submit Button ----------------
                      if (!widget.isEdit)
                        Obx(() => ElevatedButton.icon(
                              icon: isLoading.value
                                  ? const SizedBox(
                                      height: 18,
                                      width: 18,
                                      child: CircularProgressIndicator(
                                          color: Colors.white, strokeWidth: 2),
                                    )
                                  : const Icon(
                                      Icons.check_circle_outline,
                                      color: Colors.white,
                                    ),
                              style: ElevatedButton.styleFrom(
                                backgroundColor: appthemColor,
                                minimumSize: const Size.fromHeight(50),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(12),
                                ),
                              ),
                              onPressed: () async {
                                if (_formKey.currentState!.validate()) {
                                  Get.back();
                                  await saveOutlet();
                                  AppUtils.snackBar(
                                    "Outlet added, sent for approval",
                                    backgroundColor: Colors.green,
                                  );
                                }
                              },
                              label: Text(
                                '${widget.isEdit ? 'Update' : 'Add'} Outlet',
                                style: const TextStyle(
                                    color: Colors.white,
                                    fontSize: 16,
                                    fontWeight: FontWeight.bold),
                              ),
                            )),
                    ],
                  ),
                ),

                const SizedBox(height: 20),
              ],
            ),
          ),
        ));
  }

  Widget buildStyledTextField({
    required String label,
    required TextEditingController controller,
    bool readOnly = false,
    TextInputType keyboardType = TextInputType.text,
    int? maxLength,
    int? minLines,
    int? maxLines,
    String? Function(String?)? validator,
  }) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8.0),
      child: TextFormField(
        controller: controller,
        readOnly: readOnly,
        keyboardType: keyboardType,
        maxLength: maxLength,
        minLines: minLines,
        maxLines: maxLines,
        validator: validator,
        decoration: InputDecoration(
          labelText: label,
          filled: true,
          fillColor: Colors.white,
          counterText: '',
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(10),
            borderSide: BorderSide(color: appthemColor, width: 1.5),
          ),
          contentPadding:
              const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(10),
            borderSide: BorderSide(color: Colors.grey.shade400),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(10),
            borderSide: BorderSide(color: appthemColor, width: 1.5),
          ),
          errorBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(10),
            borderSide: BorderSide(color: errorColor, width: 1.5),
          ),
        ),
      ),
    );
  }
}
