import 'package:cws_app/widgets/welcomeButton_widget.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:sizer/sizer.dart';
import 'package:velocity_x/velocity_x.dart';
import 'package:url_launcher/url_launcher.dart';
import 'controller/login_controller.dart';

class CustomerLoginScreen extends StatelessWidget {
  CustomerLoginScreen({super.key});

  final LoginController _loginController = Get.put(LoginController());

  RxBool showPass = false.obs;

  Future<void> _launchUrl(String url) async {
    launchUrl(Uri.parse(url));
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Scaffold(
        resizeToAvoidBottomInset: true,
        body: Form(
          key: _loginController.loginform,
          autovalidateMode: AutovalidateMode.onUserInteraction,
          child: Column(
            children: [
              /// Fixed Logo
              5.h.heightBox,
              Center(
                child: Image.asset(
                  "assets/main_logo.jpg",
                  width: MediaQuery.of(context).size.width * 0.6,
                ),
              ),
              2.h.heightBox,

              /// Scrollable Form Section
              Expanded(
                child: SingleChildScrollView(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                  physics: const BouncingScrollPhysics(),
                  child: Column(
                    children: [
                      /// Mobile Number
                      TextFormField(
                        controller: _loginController.username,
                        keyboardType: TextInputType.number,
                        maxLength: 10,
                        validator: (value) {
                          if (value == '') return 'Please enter Mobile No';
                          return null;
                        },
                        decoration: const InputDecoration(
                          hintText: 'Mobile Number',
                          prefixIcon: Padding(
                            padding: EdgeInsets.symmetric(horizontal: 8),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Text('🇮🇳 +91',
                                    style: TextStyle(fontSize: 16)),
                              ],
                            ),
                          ),
                          border: OutlineInputBorder(),
                        ),
                      ).pSymmetric(h: 4.w),

                      2.h.heightBox,

                      /// Password
                      Obx(
                        () => TextFormField(
                          controller: _loginController.password,
                          obscureText: !showPass.value,
                          validator: _loginController.validatepassword,
                          decoration: InputDecoration(
                            hintText: 'Password',
                            suffixIcon: IconButton(
                              icon: Icon(
                                showPass.value
                                    ? Icons.visibility_off
                                    : Icons.visibility,
                              ),
                              onPressed: () => showPass.value = !showPass.value,
                            ),
                            border: const OutlineInputBorder(),
                          ),
                        ).pSymmetric(h: 4.w),
                      ),

                      3.h.heightBox,

                      /// Sign In Button
                      Obx(
                        () => WelcomeButtonWidget(
                          isloading: _loginController.isLoading.value,
                          btnText: "SIGN IN",
                          ontap: () => _loginController.checkLogin(),
                        ),
                      ),

                      2.h.heightBox,

                      /// Forgot Password
                      InkWell(
                        onTap: () {
                          Get.dialog(AlertDialog(
                            title: const Center(child: Text('Alert')),
                            content: const Text(
                              'Please contact your Manager for Assistant',
                              textAlign: TextAlign.center,
                            ),
                            actions: [
                              TextButton(
                                onPressed: () => Get.back(),
                                child: const Text('Ok'),
                              )
                            ],
                          ));
                        },
                        child: Text(
                          "Forget Password?",
                          style: GoogleFonts.poppins(
                            fontWeight: FontWeight.w500,
                            color: const Color.fromARGB(255, 0, 5, 69),
                          ),
                        ),
                      ).px12(),

                      5.h.heightBox,
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),

        /// Bottom site link
        bottomNavigationBar: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Center(
              child: TextButton(
                onPressed: () {
                  _launchUrl('http://livetracko.com/');
                },
                child: const Text('www.livetracko.com'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
