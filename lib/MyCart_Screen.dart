import 'package:cartapp/Cart_Controller.dart';
import 'package:cartapp/Model/bill_model.dart';
import 'package:flutter/material.dart';
import 'package:firebase_database/firebase_database.dart';
import 'dart:js' as js;

import 'bill_screen.dart';

class MycartScreen extends StatefulWidget {
  const MycartScreen({super.key});

  @override
  State<MycartScreen> createState() => _MycartScreenState();
}

class _MycartScreenState extends State<MycartScreen> {
  final DatabaseReference _cartRef =
      FirebaseDatabase.instance.ref("Myproducts");

  double _parseWeight(dynamic weight) {
    if (weight == null) return 0;
    return double.tryParse(
          weight.toString().replaceAll(RegExp(r'[^0-9.]'), ''),
        ) ??
        0;
  }

  void openRazorpayWeb({
    required int amount,
    required List<BillItem> billItems,
    required int totalAmount,
  }) {
    final options = js.JsObject.jsify({
      'key': 'rzp_test_1DP5mmOlF5G5ag',
      'amount': amount,
      'currency': 'INR',
      'name': 'My Store',
      'description': 'Cart Payment',
      'handler': js.allowInterop((response) async {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Row(
              children: [
                Icon(Icons.check_circle, color: Colors.white),
                SizedBox(width: 8),
                Text("Payment Successful"),
              ],
            ),
            backgroundColor: Colors.green,
          ),
        );

        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) => BillScreen(
              items: billItems,
              totalAmount: totalAmount,
            ),
          ),
        );

        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Row(
              children: [
                Icon(Icons.shopping_cart_checkout, color: Colors.white),
                SizedBox(width: 8),
                Text("Cart cleared successfully"),
              ],
            ),
            backgroundColor: Colors.blue,
          ),
        );
      }),
      'prefill': {'email': 'test@gmail.com', 'contact': '9876543210'},
      'theme': {'color': '#3399cc'},
    });

    js.context.callMethod('openRazorpay', [options]);
  }

  Future<void> _removeItem(String key) async {
    await _cartRef.child(key).remove();
  }

  void _showPaymentDialog({
    required int totalAmountInPaise,
    required List<BillItem> billItems,
    required int totalAmount,
    required double totalWeight,
  }) {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
        ),
        title: const Text(
          "Verify Cart Details",
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text("Please verify your items before payment"),
            const SizedBox(height: 12),

            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text("Total Amount"),
                Text(
                  "Rs. $totalAmount",
                  style: const TextStyle(fontWeight: FontWeight.bold),
                ),
              ],
            ),

            const SizedBox(height: 8),

            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text("Total Weight"),
                Text(
                  "${totalWeight.toStringAsFixed(2)} g",
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    color: Colors.blue,
                  ),
                ),
              ],
            ),

            const SizedBox(height: 12),

            Row(
              children: const [
                Icon(Icons.warning, color: Colors.red),
                SizedBox(width: 8),
                Expanded(
                  child: Text(
                    "Please ensure actual product weight matches bill weight",
                    style: TextStyle(fontSize: 12, color: Colors.red),
                  ),
                ),
              ],
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text("Cancel"),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(context);
              openRazorpayWeb(
                amount: totalAmountInPaise,
                billItems: billItems,
                totalAmount: totalAmount,
              );
            },
            child: const Text("Proceed to Pay"),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("My Cart")),
      body: StreamBuilder<DatabaseEvent>(
        stream: _cartRef.onValue,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          if (!snapshot.hasData || snapshot.data!.snapshot.value == null) {
            return const Center(child: Text("Cart is empty"));
          }

          final Map<dynamic, dynamic> data =
              snapshot.data!.snapshot.value as Map<dynamic, dynamic>;

          final items = data.entries.toList();

          int totalAmount = 0;
          double totalWeight = 0;

          for (var e in items) {
            totalAmount += int.tryParse(e.value['price'].toString()) ?? 0;
            totalWeight += _parseWeight(e.value['weight']);
          }

          final int totalAmountInPaise = totalAmount * 100;

          final List<BillItem> billItems = items.map((e) {
            return BillItem(
              name: e.value['name'] ?? '',
              weight: e.value['weight'] ?? '',
              price: int.tryParse(e.value['price'].toString()) ?? 0,
            );
          }).toList();

          return Column(
            children: [
              Expanded(
                child: ListView.separated(
                  padding: const EdgeInsets.all(12),
                  itemCount: items.length,
                  separatorBuilder: (_, __) => const Divider(),
                  itemBuilder: (context, index) {
                    final key = items[index].key;
                    final item = items[index].value;

                    return ListTile(
                      title: Text(item['name'] ?? ''),
                      subtitle: Text("Weight: ${item['weight']}"),
                      trailing: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text("Rs. ${item['price']}"),
                          IconButton(
                            icon: const Icon(Icons.delete, color: Colors.red),
                            onPressed: () => _removeItem(key),
                          ),
                        ],
                      ),
                    );
                  },
                ),
              ),

              Padding(
                padding: const EdgeInsets.all(16),
                child: SizedBox(
                  width: double.infinity,
                  height: 55,
                  child: ElevatedButton(
                    onPressed: () => _showPaymentDialog(
                      totalAmountInPaise: totalAmountInPaise,
                      billItems: billItems,
                      totalAmount: totalAmount,
                      totalWeight: totalWeight,
                    ),
                    child: Text(
                      "Pay Rs. $totalAmount",
                      style: const TextStyle(fontSize: 18),
                    ),
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}
