import 'dart:convert';
import 'package:cws_app/util/app_utils.dart';
import 'package:get/get.dart';
import 'package:cws_app/network/api_client.dart';
import 'package:cws_app/util/app_storage.dart';

class CartController extends GetxController {
  // Local cart state
  var cartItems = <String, int>{}.obs; // productId -> quantity
  var productPrices = <String, double>{}.obs; // productId -> price
  var cartDetails = <Map<String, dynamic>>[].obs; // Full cart details from API

  // Loading states
  var isLoading = false.obs;
  var isCheckoutLoading = false.obs;
  var orderId = ''.obs;

  // Convert any dynamic value to double safely
  double _toDouble(dynamic value) {
    if (value == null) return 0;
    if (value is num) return value.toDouble();
    return double.tryParse(value.toString()) ?? 0;
  }

  // Cart getters
  int getQuantity(String productId) => cartItems[productId] ?? 0;
  int get totalItems => cartItems.length;
  int get totalQuantity => cartItems.values.fold(0, (sum, qty) => sum + qty);

  double get totalAmount {
    return cartItems.entries.fold(0, (sum, entry) {
      final price = productPrices[entry.key] ?? 0.0;
      return sum + (price * entry.value);
    });
  }

  // Price management
  void updatePrice(String productId, double price) {
    productPrices[productId] = price;
    _updateCartDetailsPrice(productId, price);
  }

  double getPrice(String productId) => productPrices[productId] ?? 0.0;

  // Cart operations
  void addToCart(String productId) {
    final newQty = (cartItems[productId] ?? 0) + 1;
    cartItems[productId] = newQty;
    _updateCartDetailsQty(productId, newQty);
  }

  void removeFromCart(String productId) {
    if (!cartItems.containsKey(productId)) return;

    final newQty = cartItems[productId]! - 1;
    if (newQty > 0) {
      cartItems[productId] = newQty;
      _updateCartDetailsQty(productId, newQty);
    } else {
      cartItems.remove(productId);
      final index = cartDetails
          .indexWhere((item) => item["product_id"].toString() == productId);
      if (index != -1) cartDetails.removeAt(index);
    }
  }

  void modifyQty(int qty, String productId) {
    if (qty <= 0) {
      cartItems.remove(productId);
      cartDetails
          .removeWhere((item) => item["product_id"].toString() == productId);
    } else {
      cartItems[productId] = qty;
      _updateCartDetailsQty(productId, qty);
    }
  }

  void clearCart() {
    cartItems.clear();
    productPrices.clear();
    cartDetails.clear();
  }

  // Internal helper to keep cartDetails in sync
  void _updateCartDetailsQty(String productId, int qty) {
    final index = cartDetails
        .indexWhere((item) => item["product_id"].toString() == productId);
    if (index != -1) {
      cartDetails[index]["qty"] = qty;
      cartDetails.refresh();
    }
  }

  void _updateCartDetailsPrice(String productId, double price) {
    final index = cartDetails
        .indexWhere((item) => item["product_id"].toString() == productId);
    if (index != -1) {
      cartDetails[index]["new_price"] = price.toString();
      cartDetails.refresh();
    }
  }

  // API Operations
  Future<void> loadCart(String outletId) async {
    try {
      isLoading(true);
      final response = await ApiClient.post("Service/getcartbyoutlet", {
        'emp_id': AppStorage.getUserId(),
        'outlet_id': outletId,
      });

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        final items = (data["data"] ?? []) as List;
        cartDetails.assignAll(items.cast<Map<String, dynamic>>());

        // Sync with local cart state
        cartItems.clear();
        productPrices.clear();
        for (var item in cartDetails) {
          final productId = item["product_id"].toString();
          final qty = (item['qty'] is num)
              ? (item['qty'] as num).toInt()
              : int.tryParse(item['qty'].toString()) ?? 0;
          modifyQty(qty, productId);

          if (item["new_price"] != null) {
            updatePrice(productId, _toDouble(item["new_price"]));
          }
        }
      }
    } catch (e) {
      cartDetails.clear();
    } finally {
      isLoading(false);
    }
  }

  Future<bool> updateCartItem({
    required String productId,
    required String outletId,
    required double price,
    required int quantity,
  }) async {
    try {
      final response = await ApiClient.post("Service/addtocart", {
        'emp_id': AppStorage.getUserId(),
        'outlet_id': outletId,
        'product_id': productId,
        'new_price': price.toString(),
        'qty': quantity.toString(),
      });
      return response.statusCode == 200;
    } catch (e) {
      return false;
    }
  }

  Future<bool> removeFromCartApi(String cartId) async {
    try {
      final response = await ApiClient.post("Service/cartremove", {
        'cart_id': cartId,
      });
      return response.statusCode == 200;
    } catch (e) {
      return false;
    }
  }

  Future<bool> checkOut(String outletId) async {
    try {
      isCheckoutLoading(true);
      final response = await ApiClient.post("Service/checkoutorder", {
        'emp_id': AppStorage.getUserId(),
        'outlet_id': outletId,
      });

      if (response.statusCode == 200) {
        orderId.value = jsonDecode(response.body)['order_id'].toString();
        return true;
      }
      return false;
    } catch (e) {
      return false;
    } finally {
      isCheckoutLoading(false);
    }
  }





  Future<void> updateCartOnServer(String outletId) async {
    final items = cartItems;

    try {
      for (var entry in items.entries) {
        double price = getPrice(entry.key);
        final response = await ApiClient.post("Service/addtocart", {
          'emp_id': AppStorage.getUserId(),
          'outlet_id': outletId,
          'product_id': entry.key,
          'new_price': price.toString(),
          'qty': entry.value.toString(),
        });

        if (response.statusCode != 200) {
          AppUtils.snackBar("Failed to update cart");
          throw Exception('Failed to update cart');
        }
      }
 
    } catch (e) {
      AppUtils.snackBar("Failed to update cart: ${e.toString()}");
    }
  }

}
