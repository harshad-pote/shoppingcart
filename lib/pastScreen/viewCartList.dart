// import 'package:flutter/material.dart';

// class CardlistScreen extends StatefulWidget {
//   const CardlistScreen({super.key});

//   @override
//   State<CardlistScreen> createState() => _CardlistScreenState();
// }

// class _CardlistScreenState extends State<CardlistScreen> {

//   // Demo product list
//   final List<String> demoProducts = [
//     "Milk - ₹40",
//     "Bread - ₹30",
//     "Eggs - ₹60",
//     "Rice - ₹120",
//     "Sugar - ₹45",
//   ];

//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       appBar: AppBar(
//         title: const Text("Product List"),
//         centerTitle: true,
//       ),
//       body: Column(
//         children: [
//           Expanded(
//             child: ListView.builder(
//               itemCount: demoProducts.length,
//               itemBuilder: (context, index) {
//                 return Card(
//                   elevation: 4,
//                   margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
//                   child: ListTile(
//                     leading: const Icon(Icons.shopping_cart),
//                     title: Text(
//                       demoProducts[index],
//                       style: const TextStyle(
//                         fontSize: 16,
//                         fontWeight: FontWeight.bold,
//                       ),
//                     ),
//                     trailing: IconButton(
//                       icon: const Icon(Icons.delete, color: Colors.red),
//                       onPressed: () {
//                         setState(() {
//                           demoProducts.removeAt(index);
//                         });
//                       },
//                     ),
//                   ),
//                 );
//               },
//             ),
//           ),

//           SizedBox(height: 20,),


          
//         ],
//       ),

      
//     );
//   }
// }
