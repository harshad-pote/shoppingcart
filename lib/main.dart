// import 'package:cartapp/Demo.dart';
import 'package:cartapp/Cart_Controller.dart';
import 'package:cartapp/Home_Screen.dart';
import 'package:cartapp/IdEnter_Screen.dart';
import 'package:cartapp/MyCart_Screen.dart';
// import 'package:cartapp/Payment_Screen.dart';
import 'package:cartapp/bill_screen.dart';
import 'package:cartapp/pastScreen/Budget_Screen.dart';
import 'package:cartapp/pastScreen/HomeScreen.dart';
import 'package:cartapp/Splash_Screen.dart';
import 'package:cartapp/pastScreen/update.dart';
import 'package:cartapp/utils/cart_snackbar_service.dart';
import 'package:cartapp/utils/snackbar_key.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';

// import 'package:nova_cart/demo.dart';
// import 'package:nova_app/HomeScreen.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  // CartSnackbarService().startListening();
  await Firebase.initializeApp(
    options: FirebaseOptions(
      appId: "1:444602140263:android:3824eae57c5f092619f6c2",
      apiKey: "AIzaSyAQK7ukWxq451F4bBiQaTfm_Kndko81cF0",
      messagingSenderId: "444602140263",
      projectId: "smart-cart-5f108",
      databaseURL: "https://smart-cart-5f108-default-rtdb.firebaseio.com",
    ),
  );
  CartSnackbarService().startListening();
  runApp(const MainApp());
}

class MainApp extends StatelessWidget {
  const MainApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      scaffoldMessengerKey: snackbarKey,
      debugShowCheckedModeBanner: false,
      // home: WeightWarningBottomSheet(),
      // home: Homescreen(cartId: 'heramb12',),
      // home: CartSuccessPage(cartId: "njbhj5",),
      home: Splashscreen(),

      // home:QRPaymentPage(amount: 2565,storeName:"jnj" ,qrImagePath: "mnnjbnj",)
      // home:BillScreen(),
    );
  }
}
