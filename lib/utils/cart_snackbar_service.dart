import 'package:firebase_database/firebase_database.dart';
import 'package:flutter/material.dart';
import '../utils/snackbar_key.dart';

class CartSnackbarService {
  static final CartSnackbarService _instance =
      CartSnackbarService._internal();

  factory CartSnackbarService() => _instance;

  CartSnackbarService._internal();

  final DatabaseReference _ref =
      FirebaseDatabase.instance.ref('cart/latestAction');

  String? _lastValue;

  void startListening() {
    _ref.onValue.listen((event) {
      final value = event.snapshot.value as String?;

      // prevent snackbar on app start / duplicate value
      if (value != null && value != _lastValue) {
        _lastValue = value;
        _showSnackbar(value);
      }
    });
  }

  void _showSnackbar(String action) {
    String message;
    Color color;

    if (action == 'ADDED') {
      message = 'Item added to cart';
      color = Colors.green;
    } else {
      message = 'Item removed from cart';
      color = Colors.red;
    }

    snackbarKey.currentState?.showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: color,
        duration: const Duration(seconds: 2),
      ),
    );
  }
}
