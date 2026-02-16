import 'package:cws_app/Controller/new_sale_controller.dart';
import 'package:cws_app/util/app_utils.dart';
import 'package:cws_app/views/main_screen/main_screen.dart';
import 'package:cws_app/views/outlets/transaction_detail_screen.dart';
import 'package:cws_app/views/receipt/order_receipt.dart';
import 'package:cws_app/views/transaction/transaction_screeen.dart';
import 'package:cws_app/widgets/constant.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:lottie/lottie.dart';
import 'package:shimmer/shimmer.dart';

// ... (your other imports)

class ReviewOrderScreen extends StatefulWidget {
  const ReviewOrderScreen({super.key, required this.outletId});
  final String outletId;

  @override
  State<ReviewOrderScreen> createState() => _ReviewOrderScreenState();
}

class _ReviewOrderScreenState extends State<ReviewOrderScreen> {
  final CartController cartController = Get.find();
  String orderId = '';

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      cartController.updateCartOnServer(widget.outletId);
      cartController.loadCart(widget.outletId);
    });
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      onPopInvoked: (didPop) {
        if (didPop) {
          cartController.clearCart();
        }
      },
      child: Scaffold(
        appBar: _buildAppBar(),
        body: _buildBody(),
        bottomNavigationBar: _buildBottomBar(),
      ),
    );
  }

  AppBar _buildAppBar() {
    return AppBar(
      backgroundColor: appthemColor,
      centerTitle: true,
      title: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          const Text('Review Order',
              style: TextStyle(color: Colors.white, fontSize: 20)),
          Obx(() => Text.rich(
                TextSpan(
                  children: [
                    const WidgetSpan(
                      child: Icon(Icons.shopping_bag,
                          color: Colors.yellow, size: 18),
                    ),
                    TextSpan(
                      text: " ${cartController.totalItems} ",
                      style: const TextStyle(
                        color: Colors.yellowAccent,
                        fontSize: 16,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    TextSpan(
                      text: "item ",
                      style: TextStyle(
                        color: Colors.white.withOpacity(0.9),
                        fontSize: 16,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                    TextSpan(
                      text: "| ",
                      style: TextStyle(
                        color: Colors.white.withOpacity(0.7),
                        fontSize: 16,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                    const WidgetSpan(
                      child: Icon(Icons.shopping_cart,
                          color: Colors.yellow, size: 18),
                    ),
                    TextSpan(
                      text: " ${cartController.totalQuantity} ",
                      style: const TextStyle(
                        color: Colors.yellowAccent,
                        fontSize: 16,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    TextSpan(
                      text: "qty",
                      style: TextStyle(
                        color: Colors.white.withOpacity(0.9),
                        fontSize: 16,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ],
                ),
              )),
        ],
      ),
      shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(
        bottom: Radius.circular(16),
      )),
      leading: AppUtils.backButton(),
    );
  }

  Widget _buildBody() {
    return Obx(() {
      if (cartController.isLoading.value) {
        return _buildShimmerLoader();
      }

      if (cartController.cartItems.isEmpty) {
        return const Center(child: Text("Your cart is empty"));
      }

      return Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(12.0),
            child: Column(
              children: [
                const Row(
                  children: [
                    Text(
                      "Items",
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
                SizedBox(
                  height: MediaQuery.of(context).size.height * 0.67,
                  child: ListView.separated(
                    separatorBuilder: (context, index) =>
                        const SizedBox(height: 10),
                    itemCount: cartController.cartDetails.length,
                    itemBuilder: (context, index) {
                      final item = cartController.cartDetails[index];
                      return _buildCartItem(item);
                    },
                  ),
                ),
              ],
            ),
          ),
        ],
      );
    });
  }

  Widget _buildShimmerLoader() {
    return SizedBox(
      child: Shimmer.fromColors(
        baseColor: Colors.grey.shade300,
        highlightColor: Colors.grey.shade100,
        child: ListView.builder(
          itemCount: 10,
          itemBuilder: (context, index) => Padding(
            padding: const EdgeInsets.all(8.0),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(10),
              child: ListTile(
                tileColor: Colors.grey.shade100,
                title: Column(
                  children: [
                    ClipRRect(
                      borderRadius: BorderRadius.circular(10),
                      child: Container(
                        height: 40,
                        color: Colors.grey.shade300,
                      ),
                    ),
                    const SizedBox(height: 10),
                    ClipRRect(
                      borderRadius: BorderRadius.circular(10),
                      child: Container(
                        height: 20,
                        color: Colors.grey.shade300,
                      ),
                    ),
                  ],
                ),
                leading: ClipRRect(
                  borderRadius: BorderRadius.circular(10),
                  child: Container(
                    height: 150,
                    width: 90,
                    color: Colors.grey.shade300,
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildCartItem(Map<String, dynamic> item) {
    final productId = item["product_id"];
    final price = double.parse(item["new_price"] ?? "0");
    final quantity = cartController.getQuantity(productId);

    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        border: Border.all(color: Colors.grey.shade200),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(item["name"],
                        style:
                            const TextStyle(color: Colors.black, fontSize: 16)),
                    Text("₹ $price/pcs",
                        style: const TextStyle(
                            color: Colors.black54, fontSize: 16)),
                  ],
                ),
              ),
              _buildQuantityControls(productId, item),
            ],
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 8.0, vertical: 8.0),
            child: Align(
              alignment: Alignment.centerRight,
              child: Text(
                "₹ ${(price * quantity).toStringAsFixed(2)}",
                style: const TextStyle(
                  color: Colors.black,
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildQuantityControls(String productId, Map<String, dynamic> item) {
    return Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        children: [
          // Decrease button
          GestureDetector(
            onTap: () => _handleDecreaseQuantity(productId, item),
            child: Container(
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(50),
                boxShadow: [
                  BoxShadow(
                    color: Colors.grey.withOpacity(0.2),
                    spreadRadius: 2,
                    blurRadius: 5,
                    offset: const Offset(0, 3),
                  ),
                ],
              ),
              child: CircleAvatar(
                child: Container(
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(50),
                    color: Colors.grey.shade100,
                  ),
                  height: 40,
                  width: 40,
                  child: Obx(() {
                    int qty = cartController.getQuantity(productId);
                    return Icon(
                      qty == 1 ? Icons.delete : Icons.remove,
                      color: qty > 0 ? appthemColor : Colors.black45,
                      size: 25,
                    );
                  }),
                ),
              ),
            ),
          ),

          // Quantity display
          SizedBox(
            height: 40,
            width: 60,
            child: Center(
              child: Obx(() {
                int qty = cartController.getQuantity(productId);
                return Text(
                  "$qty",
                  style: TextStyle(
                    color: qty > 0 ? appthemColor : Colors.black45,
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                );
              }),
            ),
          ),

          // Increase button
          GestureDetector(
            onTap: () => _handleIncreaseQuantity(productId, item),
            child: Container(
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(50),
                boxShadow: [
                  BoxShadow(
                    color: Colors.grey.withOpacity(0.2),
                    spreadRadius: 2,
                    blurRadius: 5,
                    offset: const Offset(0, 3),
                  ),
                ],
              ),
              child: CircleAvatar(
                child: Container(
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(50),
                    color: Colors.grey.shade100,
                  ),
                  height: 40,
                  width: 40,
                  child: Icon(
                    Icons.add,
                    color: appthemColor,
                    size: 25,
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildBottomBar() {
    return Obx(() {
      final isLoading = cartController.isCheckoutLoading.value;
      final isCartEmpty = cartController.cartItems.isEmpty;

      return SizedBox(
        height: 70,
        child: Material(
          color: Colors.white,
          child: Padding(
            padding: const EdgeInsets.all(8.0),
            child: Row(
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      "Total Amount",
                      style: TextStyle(
                        color: Colors.black,
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    Text(
                      "₹ ${cartController.totalAmount.toStringAsFixed(2)}",
                      style: const TextStyle(
                        color: Colors.black,
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
                const Spacer(),
                GestureDetector(
                  onTap:
                      isLoading || isCartEmpty ? null : () => _handleCheckout(),
                  child: Container(
                    height: 50,
                    width: 150,
                    decoration: BoxDecoration(
                      color:
                          isLoading || isCartEmpty ? Colors.grey : appthemColor,
                      borderRadius: const BorderRadius.all(Radius.circular(12)),
                    ),
                    child: Center(
                      child: isLoading
                          ? const CircularProgressIndicator(color: Colors.white)
                          : const Text(
                              "Place Order",
                              style: TextStyle(
                                color: Colors.white,
                                fontSize: 16,
                              ),
                            ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      );
    });
  }

  Future<void> _handleDecreaseQuantity(
      String productId, Map<String, dynamic> item) async {
    if (cartController.getQuantity(productId) == 0) return;

    cartController.removeFromCart(productId);

    if (cartController.getQuantity(productId) == 0) {
      await cartController.removeFromCartApi(item['id']);
    } else {
      await cartController.updateCartItem(
        productId: productId,
        outletId: item['outlet_id'],
        price: cartController.getPrice(productId),
        quantity: cartController.getQuantity(productId),
      );
    }
  }

  Future<void> _handleIncreaseQuantity(
      String productId, Map<String, dynamic> item) async {
    cartController.addToCart(productId);
    await cartController.updateCartItem(
      productId: productId,
      outletId: item['outlet_id'],
      price: cartController.getPrice(productId),
      quantity: cartController.getQuantity(productId),
    );
  }

  Future<void> _handleCheckout() async {
    if (cartController.isCheckoutLoading.value) return;
    if (cartController.cartItems.isEmpty) {
      AppUtils.snackBar("Cart is empty");
      return;
    }

    final success = await cartController.checkOut(widget.outletId);
    if (success) {
      cartController.clearCart();
      Get.off(
        () => TransactionScreen(
          allTransaction: true,
          outletId: widget.outletId,
        ),
      );

      Get.rawSnackbar(
        messageText: Row(
          children: [
            const Icon(Icons.check_circle, color: Colors.white),
            const SizedBox(width: 10),
            const Expanded(
              child: Text(
                'Sales invoice created successfully!',
                style: TextStyle(color: Colors.white, fontSize: 15),
              ),
            ),
            TextButton(
              onPressed: () => Get.to(
                  () => ReceiptScreen(orderId: cartController.orderId.value)),
              child: const Text('PRINT', style: TextStyle(color: Colors.white)),
            ),
            TextButton(
              onPressed: () => Get.to(() => TransactionDetailScreen(
                  orderId: cartController.orderId.value)),
              child: const Text('VIEW', style: TextStyle(color: Colors.white)),
            ),
          ],
        ),
        backgroundColor: Colors.green.shade600,
        borderRadius: 10,
        margin: const EdgeInsets.all(12),
        snackPosition: SnackPosition.BOTTOM,
        duration: const Duration(seconds: 4),
      );

      // Get.snackbar(
      //   'Success',
      //   'Sales invoice created successfully!',
      //   icon: const Icon(Icons.check_circle, color: Colors.white),
      //   snackPosition: SnackPosition.BOTTOM,
      //   backgroundColor: Colors.green.shade600,
      //   colorText: Colors.white,
      //   duration: const Duration(seconds: 3),
      //   margin: const EdgeInsets.all(12),
      //   borderRadius: 10,
      // );
      // await _showSuccessDialog(cartController.orderId.value);
    }
  }

  Future<void> _showSuccessDialog(String orderId) async {
    await showDialog(
      context: context,
      builder: (context) => AlertDialog(
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Lottie.asset(
              "assets/Animations/success.json",
              repeat: false,
              height: 100,
              width: 100,
            ),
            const Text(
              "Sales invoice created successfully.",
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 20),
            const Divider(color: Colors.black12),
            Row(
              children: [
                _buildDialogButton(
                  icon: Icons.print,
                  label: "Print",
                  onTap: () => Get.to(() => ReceiptScreen(orderId: orderId)),
                ),
                Container(height: 50, width: 1, color: Colors.black12),
                _buildDialogButton(
                  icon: Icons.remove_red_eye,
                  label: "View",
                  onTap: () =>
                      Get.to(() => TransactionDetailScreen(orderId: orderId)),
                ),
              ],
            ),
          ],
        ),
      ),
    ).then((_) => Get.offAll(() => MainScreen()));
  }

  Widget _buildDialogButton({
    required IconData icon,
    required String label,
    required VoidCallback onTap,
  }) {
    return Expanded(
      child: GestureDetector(
        onTap: onTap,
        child: Container(
          color: Colors.transparent,
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(icon, color: appthemColor),
              const SizedBox(height: 10),
              Text(label),
            ],
          ),
        ),
      ),
    );
  }
}
