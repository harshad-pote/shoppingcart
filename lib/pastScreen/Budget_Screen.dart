// import 'package:flutter/material.dart';

// class BudgetSetScreen extends StatefulWidget {
//   const BudgetSetScreen({super.key});

//   @override
//   State<BudgetSetScreen> createState() => _BudgetSetScreenState();
// }

// class _BudgetSetScreenState extends State<BudgetSetScreen>
//     with SingleTickerProviderStateMixin {
//   double budget = 3000;
//   late AnimationController _controller;
//   late Animation<double> _scaleAnimation;

//   @override
//   void initState() {
//     super.initState();
//     _controller = AnimationController(
//       duration: const Duration(milliseconds: 300),
//       vsync: this,
//     );
//     _scaleAnimation = Tween<double>(
//       begin: 1.0,
//       end: 1.1,
//     ).animate(CurvedAnimation(parent: _controller, curve: Curves.easeInOut));
//   }

//   @override
//   void dispose() {
//     _controller.dispose();
//     super.dispose();
//   }

//   void _onBudgetChanged(double value) {
//     setState(() {
//       budget = value;
//     });
//     _controller.forward().then((_) => _controller.reverse());
//   }

//   @override
//   Widget build(BuildContext context) {
//     final screenHeight = MediaQuery.of(context).size.height;
//     final progress = (budget - 500) / (20000 - 500);

//     return Scaffold(
//       body: Container(
//         decoration: BoxDecoration(
//           gradient: LinearGradient(
//             begin: Alignment.topLeft,
//             end: Alignment.bottomRight,
//             colors: [Color(0xFF667eea), Color(0xFF764ba2), Color(0xFFf093fb)],
//           ),
//         ),
//         child: SafeArea(
//           child: Column(
//             children: [
//               // App Bar
//               Padding(
//                 padding: const EdgeInsets.all(20),
//                 child: Row(
//                   children: [
//                     IconButton(
//                       icon: Icon(Icons.arrow_back_ios, color: Colors.white),
//                       onPressed: () => Navigator.of(context).pop(),
//                     ),
//                     Expanded(
//                       child: Text(
//                         "Set Your Budget",
//                         textAlign: TextAlign.center,
//                         style: TextStyle(
//                           fontSize: 24,
//                           fontWeight: FontWeight.bold,
//                           color: Colors.white,
//                         ),
//                       ),
//                     ),
//                     SizedBox(width: 48),
//                   ],
//                 ),
//               ),

//               Expanded(
//                 child: Container(
//                   margin: const EdgeInsets.only(top: 20),
//                   decoration: BoxDecoration(
//                     color: Colors.white,
//                     borderRadius: BorderRadius.only(
//                       topLeft: Radius.circular(40),
//                       topRight: Radius.circular(40),
//                     ),
//                   ),
//                   child: Column(
//                     children: [
//                       SizedBox(height: 60),

//                       // Main Budget Display
//                       ScaleTransition(
//                         scale: _scaleAnimation,
//                         child: Container(
//                           padding: const EdgeInsets.symmetric(
//                             horizontal: 40,
//                             vertical: 30,
//                           ),
//                           margin: const EdgeInsets.symmetric(horizontal: 40),
//                           decoration: BoxDecoration(
//                             gradient: LinearGradient(
//                               colors: [Color(0xFF667eea), Color(0xFF764ba2)],
//                             ),
//                             borderRadius: BorderRadius.circular(30),
//                             boxShadow: [
//                               BoxShadow(
//                                 color: Color(0xFF667eea).withOpacity(0.4),
//                                 blurRadius: 20,
//                                 offset: Offset(0, 10),
//                               ),
//                             ],
//                           ),
//                           child: Column(
//                             children: [
//                               Text(
//                                 "Monthly Budget",
//                                 style: TextStyle(
//                                   fontSize: 16,
//                                   color: Colors.white.withOpacity(0.9),
//                                   fontWeight: FontWeight.w500,
//                                 ),
//                               ),
//                               SizedBox(height: 10),
//                               Text(
//                                 "₹ ${budget.toInt().toString().replaceAllMapped(RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'), (Match m) => '${m[1]},')}",
//                                 style: TextStyle(
//                                   fontSize: 48,
//                                   fontWeight: FontWeight.bold,
//                                   color: Colors.white,
//                                   letterSpacing: 1,
//                                 ),
//                               ),
//                             ],
//                           ),
//                         ),
//                       ),

//                       SizedBox(height: 60),

//                       // Budget Info Cards
//                       Padding(
//                         padding: const EdgeInsets.symmetric(horizontal: 30),
//                         child: Row(
//                           children: [
//                             Expanded(
//                               child: _buildInfoCard(
//                                 "Minimum",
//                                 "₹500",
//                                 Icons.arrow_downward,
//                                 Colors.orange,
//                               ),
//                             ),
//                             SizedBox(width: 15),
//                             Expanded(
//                               child: _buildInfoCard(
//                                 "Maximum",
//                                 "₹20,000",
//                                 Icons.arrow_upward,
//                                 Colors.green,
//                               ),
//                             ),
//                           ],
//                         ),
//                       ),

//                       SizedBox(height: 40),

//                       // Slider Section
//                       Padding(
//                         padding: const EdgeInsets.symmetric(horizontal: 30),
//                         child: Column(
//                           crossAxisAlignment: CrossAxisAlignment.start,
//                           children: [
//                             Text(
//                               "Adjust your budget",
//                               style: TextStyle(
//                                 fontSize: 18,
//                                 fontWeight: FontWeight.w600,
//                                 color: Colors.grey[800],
//                               ),
//                             ),
//                             SizedBox(height: 20),

//                             // Progress Indicator
//                             Container(
//                               height: 8,
//                               decoration: BoxDecoration(
//                                 color: Colors.grey[200],
//                                 borderRadius: BorderRadius.circular(10),
//                               ),
//                               child: FractionallySizedBox(
//                                 alignment: Alignment.centerLeft,
//                                 widthFactor: progress,
//                                 child: Container(
//                                   decoration: BoxDecoration(
//                                     gradient: LinearGradient(
//                                       colors: [
//                                         Color(0xFF667eea),
//                                         Color(0xFF764ba2),
//                                       ],
//                                     ),
//                                     borderRadius: BorderRadius.circular(10),
//                                   ),
//                                 ),
//                               ),
//                             ),

//                             SizedBox(height: 10),

//                             // Custom Slider
//                             SliderTheme(
//                               data: SliderTheme.of(context).copyWith(
//                                 activeTrackColor: Colors.transparent,
//                                 inactiveTrackColor: Colors.transparent,
//                                 thumbColor: Color(0xFF667eea),
//                                 overlayColor: Color(
//                                   0xFF667eea,
//                                 ).withOpacity(0.2),
//                                 thumbShape: RoundSliderThumbShape(
//                                   enabledThumbRadius: 14,
//                                 ),
//                                 overlayShape: RoundSliderOverlayShape(
//                                   overlayRadius: 28,
//                                 ),
//                               ),
//                               child: Slider(
//                                 value: budget,
//                                 min: 500,
//                                 max: 20000,
//                                 onChanged: _onBudgetChanged,
//                               ),
//                             ),

//                             // Min-Max Labels
//                             Row(
//                               mainAxisAlignment: MainAxisAlignment.spaceBetween,
//                               children: [
//                                 Text(
//                                   "₹500",
//                                   style: TextStyle(
//                                     color: Colors.grey[600],
//                                     fontSize: 12,
//                                   ),
//                                 ),
//                                 Text(
//                                   "₹20,000",
//                                   style: TextStyle(
//                                     color: Colors.grey[600],
//                                     fontSize: 12,
//                                   ),
//                                 ),
//                               ],
//                             ),
//                           ],
//                         ),
//                       ),

//                       Spacer(),

//                       // Continue Button
//                       Padding(
//                         padding: const EdgeInsets.all(30),
//                         child: Container(
//                           width: double.infinity,
//                           height: 60,
//                           decoration: BoxDecoration(
//                             gradient: LinearGradient(
//                               colors: [Color(0xFF667eea), Color(0xFF764ba2)],
//                             ),
//                             borderRadius: BorderRadius.circular(30),
//                             boxShadow: [
//                               BoxShadow(
//                                 color: Color(0xFF667eea).withOpacity(0.3),
//                                 blurRadius: 15,
//                                 offset: Offset(0, 8),
//                               ),
//                             ],
//                           ),
//                           child: Material(
//                             color: Colors.transparent,
//                             child: InkWell(
//                               borderRadius: BorderRadius.circular(30),
//                               onTap: () {
//                                 // Handle continue action
//                               },
//                               child: Center(
//                                 child: Text(
//                                   "Continue",
//                                   style: TextStyle(
//                                     color: Colors.white,
//                                     fontSize: 18,
//                                     fontWeight: FontWeight.bold,
//                                   ),
//                                 ),
//                               ),
//                             ),
//                           ),
//                         ),
//                       ),
//                     ],
//                   ),
//                 ),
//               ),
//             ],
//           ),
//         ),
//       ),
//     );
//   }

//   Widget _buildInfoCard(
//     String label,
//     String value,
//     IconData icon,
//     Color color,
//   ) {
//     return Container(
//       padding: const EdgeInsets.all(20),
//       decoration: BoxDecoration(
//         color: color.withOpacity(0.1),
//         borderRadius: BorderRadius.circular(20),
//         border: Border.all(color: color.withOpacity(0.3)),
//       ),
//       child: Column(
//         children: [
//           Icon(icon, color: color, size: 24),
//           SizedBox(height: 8),
//           Text(label, style: TextStyle(fontSize: 12, color: Colors.grey[600])),
//           SizedBox(height: 4),
//           Text(
//             value,
//             style: TextStyle(
//               fontSize: 16,
//               fontWeight: FontWeight.bold,
//               color: color,
//             ),
//           ),
//         ],
//       ),
//     );
//   }
// }
