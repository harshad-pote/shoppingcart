// import 'package:cartapp/Budget_Screen.dart';
// import 'package:cartapp/viewCartList.dart';
// import 'package:flutter/material.dart';
// import 'package:google_fonts/google_fonts.dart';
// import 'dart:async';

// class Homescreen extends StatefulWidget {
//   const Homescreen({super.key});

//   @override
//   State<Homescreen> createState() => _HomescreenState();
// }

// class _HomescreenState extends State<Homescreen>
//     with SingleTickerProviderStateMixin {
//   final PageController _pageController = PageController();
//   int _currentPage = 0;
//   Timer? _timer;
//   late AnimationController _animationController;
//   late Animation<double> _fadeAnimation;
  
//   // Budget state variables
//   double _setBudget = 0.0;
//   final double _minBudget = 0.0;
//   final double _maxBudget = 10000.0;
//   final double _budgetIncrement = 500.0;

//   final List<Map<String, dynamic>> _sliderData = [
//     {
//       'image':
//           'https://images.unsplash.com/photo-1534723328310-e82dad3ee43f?w=800',
//       'title': 'Fresh Groceries',
//       'subtitle': 'Up to 50% Off',
//       'color': Color(0xFFFF6B6B),
//     },
//     {
//       'image':
//           'https://images.unsplash.com/photo-1542838132-92c53300491e?w=800',
//       'title': 'Daily Essentials',
//       'subtitle': 'Best Deals Today',
//       'color': Color(0xFF4ECDC4),
//     },
//     {
//       'image':
//           'https://images.unsplash.com/photo-1588964895597-cfccd6e2dbf9?w=800',
//       'title': 'Organic Products',
//       'subtitle': 'Healthy Living',
//       'color': Color(0xFF95E1D3),
//     },
//   ];

//   @override
//   void initState() {
//     super.initState();
//     _animationController = AnimationController(
//       duration: const Duration(milliseconds: 800),
//       vsync: this,
//     );
//     _fadeAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
//       CurvedAnimation(parent: _animationController, curve: Curves.easeIn),
//     );
//     _animationController.forward();
//     _startAutoScroll();
//   }

//   void _startAutoScroll() {
//     _timer = Timer.periodic(const Duration(seconds: 4), (timer) {
//       if (_currentPage < _sliderData.length - 1) {
//         _currentPage++;
//       } else {
//         _currentPage = 0;
//       }

//       _pageController.animateToPage(
//         _currentPage,
//         duration: const Duration(milliseconds: 400),
//         curve: Curves.easeInOut,
//       );
//     });
//   }

//   @override
//   void dispose() {
//     _timer?.cancel();
//     _pageController.dispose();
//     _animationController.dispose();
//     super.dispose();
//   }

//   void _showBudgetDialog(BuildContext context) {
//     showDialog(
//       context: context,
//       barrierDismissible: false,
//       builder: (BuildContext context) {
//         return AlertDialog(
//           title: const Text(
//             'Set Budget',
//             style: TextStyle(fontWeight: FontWeight.bold),
//           ),
//           content: const Text(
//             'Do you want to set your budget?',
//             style: TextStyle(fontSize: 16),
//           ),
//           actions: [
//             TextButton(
//               onPressed: () {
//                 Navigator.of(context).push(
//                   MaterialPageRoute(
//                     builder: (context) {
//                       return CardlistScreen();
//                     },
//                   ),
//                 );
//               },
//               child: const Text('No', style: TextStyle(color: Colors.red)),
//             ),
//             ElevatedButton(
//               onPressed: () {
//                 Navigator.of(context).push(
//                   MaterialPageRoute(
//                     builder: (context) {
//                       return BudgetSetScreen();
//                     },
//                   ),
//                 );
//               },
//               child: const Text('Yes'),
//             ),
//           ],
//         );
//       },
//     );
//   }

//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       backgroundColor: Color(0xFFF8F9FA),
//       appBar: AppBar(
//         elevation: 0,
//         backgroundColor: Colors.white,
//         title: Row(
//           children: [
//             Container(
//               padding: EdgeInsets.all(8),
//               decoration: BoxDecoration(
//                 color: Color(0xFFFF6B6B).withOpacity(0.1),
//                 borderRadius: BorderRadius.circular(12),
//               ),
//               child: Icon(
//                 Icons.location_on,
//                 color: Color(0xFFFF6B6B),
//                 size: 24,
//               ),
//             ),
//             SizedBox(width: 12),
//             Column(
//               crossAxisAlignment: CrossAxisAlignment.start,
//               children: [
//                 Text(
//                   "Deliver to",
//                   style: TextStyle(
//                     fontSize: 12,
//                     color: Colors.grey[600],
//                     fontWeight: FontWeight.w400,
//                   ),
//                 ),
//                 Text(
//                   "Mart Location",
//                   style: TextStyle(
//                     fontSize: 18,
//                     fontWeight: FontWeight.bold,
//                     color: Colors.black87,
//                   ),
//                 ),
//               ],
//             ),
//           ],
//         ),
//       ),
//       body: FadeTransition(
//         opacity: _fadeAnimation,
//         child: SingleChildScrollView(
//           child: Column(
//             crossAxisAlignment: CrossAxisAlignment.start,
//             children: [
//               SizedBox(height: 16),

//               Padding(
//                 padding: const EdgeInsets.all(8.0),
//                 child: Container(
//                   alignment: Alignment.center,
//                   height: 40,
//                   width: 400,
//                   decoration: BoxDecoration(
//                     borderRadius: BorderRadius.circular(20),
//                     color: const Color.fromARGB(255, 200, 247, 202),
//                     border: Border.all(width: 1),
//                     boxShadow: [
//                       BoxShadow(
//                         color: Colors.black.withOpacity(0.5),
//                         blurRadius: 1,
//                         offset: Offset(0, 4),
//                       ),
//                     ],
//                   ),
//                   child: Row(
//                     children: [
//                       SizedBox(width: 10),
//                       Icon(Icons.shopping_cart),
//                       SizedBox(width: 10),
//                       Text(
//                         "Connected",
//                         style: GoogleFonts.quicksand(
//                           fontSize: 22,
//                           fontWeight: FontWeight.bold,
//                           color: const Color.fromARGB(255, 0, 201, 7),
//                         ),
//                       ),
//                       Spacer(),
//                       Text(
//                         "1234",
//                         style: GoogleFonts.quicksand(
//                           fontSize: 22,
//                           fontWeight: FontWeight.bold,
//                         ),
//                       ),
//                       SizedBox(width: 20),
//                     ],
//                   ),
//                 ),
//               ),

//               SizedBox(height: 15),

//               // Budget Slider Section
//               Padding(
//                 padding: const EdgeInsets.symmetric(horizontal: 16),
//                 child: Container(
//                   padding: EdgeInsets.all(20),
//                   decoration: BoxDecoration(
//                     gradient: LinearGradient(
//                       colors: [
//                         Color(0xFF4ECDC4).withOpacity(0.1),
//                         Color(0xFF44A08D).withOpacity(0.1),
//                       ],
//                     ),
//                     borderRadius: BorderRadius.circular(20),
//                     border: Border.all(
//                       color: Color(0xFF4ECDC4).withOpacity(0.3),
//                       width: 2,
//                     ),
//                   ),
//                   child: Column(
//                     crossAxisAlignment: CrossAxisAlignment.start,
//                     children: [
//                       Row(
//                         mainAxisAlignment: MainAxisAlignment.spaceBetween,
//                         children: [
//                           Text(
//                             'Set Your Budget',
//                             style: GoogleFonts.quicksand(
//                               fontSize: 18,
//                               fontWeight: FontWeight.bold,
//                               color: Colors.black87,
//                             ),
//                           ),
//                           Container(
//                             padding: EdgeInsets.symmetric(
//                               horizontal: 16,
//                               vertical: 8,
//                             ),
//                             decoration: BoxDecoration(
//                               color: Color(0xFF4ECDC4),
//                               borderRadius: BorderRadius.circular(12),
//                               boxShadow: [
//                                 BoxShadow(
//                                   color: Color(0xFF4ECDC4).withOpacity(0.3),
//                                   blurRadius: 8,
//                                   offset: Offset(0, 4),
//                                 ),
//                               ],
//                             ),
//                             child: Text(
//                               '₹${_setBudget.toInt()}',
//                               style: GoogleFonts.quicksand(
//                                 fontSize: 24,
//                                 fontWeight: FontWeight.bold,
//                                 color: Colors.white,
//                               ),
//                             ),
//                           ),
//                         ],
//                       ),
//                       SizedBox(height: 20),
//                       SliderTheme(
//                         data: SliderTheme.of(context).copyWith(
//                           activeTrackColor: Color(0xFF4ECDC4),
//                           inactiveTrackColor: Colors.grey[300],
//                           thumbColor: Color(0xFF4ECDC4),
//                           overlayColor: Color(0xFF4ECDC4).withOpacity(0.2),
//                           thumbShape: RoundSliderThumbShape(
//                             enabledThumbRadius: 14,
//                           ),
//                           overlayShape: RoundSliderOverlayShape(
//                             overlayRadius: 24,
//                           ),
//                           trackHeight: 6,
//                         ),
//                         child: Slider(
//                           value: _setBudget,
//                           min: _minBudget,
//                           max: _maxBudget,
//                           divisions: (_maxBudget / _budgetIncrement).toInt(),
//                           label: '₹${_setBudget.toInt()}',
//                           onChanged: (value) {
//                             setState(() {
//                               _setBudget = value;
//                             });
//                           },
//                         ),
//                       ),
//                       Row(
//                         mainAxisAlignment: MainAxisAlignment.spaceBetween,
//                         children: [
//                           Text(
//                             '₹${_minBudget.toInt()}',
//                             style: TextStyle(
//                               color: Colors.grey[600],
//                               fontSize: 12,
//                               fontWeight: FontWeight.w600,
//                             ),
//                           ),
//                           Text(
//                             '₹${_maxBudget.toInt()}',
//                             style: TextStyle(
//                               color: Colors.grey[600],
//                               fontSize: 12,
//                               fontWeight: FontWeight.w600,
//                             ),
//                           ),
//                         ],
//                       ),
//                     ],
//                   ),
//                 ),
//               ),

//               SizedBox(height: 20),

//               // Auto Image Slider
//               SizedBox(
//                 height: 200,
//                 child: Stack(
//                   children: [
//                     PageView.builder(
//                       controller: _pageController,
//                       onPageChanged: (index) {
//                         setState(() {
//                           _currentPage = index;
//                         });
//                       },
//                       itemCount: _sliderData.length,
//                       itemBuilder: (context, index) {
//                         return Container(
//                           margin: const EdgeInsets.symmetric(horizontal: 16),
//                           decoration: BoxDecoration(
//                             borderRadius: BorderRadius.circular(24),
//                             boxShadow: [
//                               BoxShadow(
//                                 color: _sliderData[index]['color'].withOpacity(
//                                   0.3,
//                                 ),
//                                 blurRadius: 20,
//                                 offset: Offset(0, 10),
//                               ),
//                             ],
//                           ),
//                           child: ClipRRect(
//                             borderRadius: BorderRadius.circular(24),
//                             child: Stack(
//                               fit: StackFit.expand,
//                               children: [
//                                 Image.network(
//                                   _sliderData[index]['image'],
//                                   fit: BoxFit.cover,
//                                   errorBuilder: (context, error, stackTrace) {
//                                     return Container(
//                                       color: _sliderData[index]['color'],
//                                     );
//                                   },
//                                 ),
//                                 Container(
//                                   decoration: BoxDecoration(
//                                     gradient: LinearGradient(
//                                       begin: Alignment.topCenter,
//                                       end: Alignment.bottomCenter,
//                                       colors: [
//                                         Colors.transparent,
//                                         Colors.black.withOpacity(0.7),
//                                       ],
//                                     ),
//                                   ),
//                                 ),
//                                 Positioned(
//                                   bottom: 30,
//                                   left: 24,
//                                   child: Column(
//                                     crossAxisAlignment:
//                                         CrossAxisAlignment.start,
//                                     children: [
//                                       Text(
//                                         _sliderData[index]['title'],
//                                         style: TextStyle(
//                                           color: Colors.white,
//                                           fontSize: 28,
//                                           fontWeight: FontWeight.bold,
//                                         ),
//                                       ),
//                                       SizedBox(height: 4),
//                                       Text(
//                                         _sliderData[index]['subtitle'],
//                                         style: TextStyle(
//                                           color: Colors.white.withOpacity(0.9),
//                                           fontSize: 16,
//                                         ),
//                                       ),
//                                     ],
//                                   ),
//                                 ),
//                               ],
//                             ),
//                           ),
//                         );
//                       },
//                     ),
//                     // Indicator dots
//                     Positioned(
//                       bottom: 16,
//                       left: 0,
//                       right: 0,
//                       child: Row(
//                         mainAxisAlignment: MainAxisAlignment.center,
//                         children: List.generate(
//                           _sliderData.length,
//                           (index) => AnimatedContainer(
//                             duration: Duration(milliseconds: 300),
//                             margin: const EdgeInsets.symmetric(horizontal: 4),
//                             width: _currentPage == index ? 24 : 8,
//                             height: 8,
//                             decoration: BoxDecoration(
//                               borderRadius: BorderRadius.circular(4),
//                               color:
//                                   _currentPage == index
//                                       ? Colors.white
//                                       : Colors.white.withOpacity(0.4),
//                             ),
//                           ),
//                         ),
//                       ),
//                     ),
//                   ],
//                 ),
//               ),

//               SizedBox(height: 32),

//               Column(
//                 children: [
//                   Row(
//                     mainAxisAlignment: MainAxisAlignment.center,
//                     children: [
//                       Column(
//                         children: [
//                           GestureDetector(
//                             onTap: () {
//                               _showBudgetDialog(context);
//                             },
//                             child: Container(
//                               alignment: Alignment.center,
//                               height: 160,
//                               width: 160,
//                               decoration: BoxDecoration(
//                                 borderRadius: BorderRadius.circular(20),
//                                 color: const Color.fromARGB(210, 232, 149, 23),
//                               ),
//                               child: Image.network(
//                                 "https://play-lh.googleusercontent.com/a0hzhQeeekxNDpKpKarot8-yUppjvnoPXF4HqZyQB8txjJMFRAYn_ya4aosgLIi5XYdy",
//                                 fit: BoxFit.cover,
//                               ),
//                             ),
//                           ),
//                           SizedBox(height: 10),
//                           Text(
//                             "Scan & Shop",
//                             style: GoogleFonts.quicksand(
//                               fontSize: 22,
//                               fontWeight: FontWeight.bold,
//                             ),
//                           ),
//                         ],
//                       ),
//                       SizedBox(width: 20),
//                       Column(
//                         children: [
//                           Container(
//                             alignment: Alignment.center,
//                             height: 160,
//                             width: 160,
//                             decoration: BoxDecoration(
//                               borderRadius: BorderRadius.circular(20),
//                               color: const Color.fromARGB(210, 232, 149, 23),
//                             ),
//                             child: ClipRRect(
//                               borderRadius: BorderRadius.circular(20),
//                               child: Image.network(
//                                 "https://foodcare.in/cdn/shop/files/GHealth_pack.png?v=1759752522",
//                                 fit: BoxFit.cover,
//                               ),
//                             ),
//                           ),
//                           SizedBox(height: 10),
//                           Text(
//                             "Health & Wealth",
//                             style: GoogleFonts.quicksand(
//                               fontSize: 20,
//                               fontWeight: FontWeight.bold,
//                             ),
//                           ),
//                         ],
//                       ),
//                     ],
//                   ),
//                   SizedBox(height: 20),
//                   Row(
//                     mainAxisAlignment: MainAxisAlignment.center,
//                     children: [
//                       Column(
//                         children: [
//                           Container(
//                             alignment: Alignment.center,
//                             height: 160,
//                             width: 160,
//                             decoration: BoxDecoration(
//                               borderRadius: BorderRadius.circular(20),
//                               color: const Color.fromARGB(210, 232, 149, 23),
//                             ),
//                             child: ClipRRect(
//                               borderRadius: BorderRadius.circular(20),
//                               child: Image.network(
//                                 "https://img.freepik.com/premium-vector/recipe-notebook-with-fresh-vegetables-kitchen-knife-cooking-inspiration-meal-preparation-ideas-vector-illustration_126712-64640.jpg?semt=ais_hybrid&w=740&q=80",
//                                 fit: BoxFit.cover,
//                               ),
//                             ),
//                           ),
//                           SizedBox(height: 10),
//                           Text(
//                             "Recipe & Budget",
//                             style: GoogleFonts.quicksand(
//                               fontSize: 22,
//                               fontWeight: FontWeight.bold,
//                             ),
//                           ),
//                         ],
//                       ),
//                       SizedBox(width: 20),
//                       Column(
//                         children: [
//                           Container(
//                             alignment: Alignment.center,
//                             height: 160,
//                             width: 160,
//                             decoration: BoxDecoration(
//                               borderRadius: BorderRadius.circular(20),
//                               color: const Color.fromARGB(210, 232, 149, 23),
//                             ),
//                             child: ClipRRect(
//                               borderRadius: BorderRadius.circular(20),
//                               child: Image.network(
//                                 "https://foodcare.in/cdn/shop/files/GHealth_pack.png?v=1759752522",
//                                 fit: BoxFit.cover,
//                               ),
//                             ),
//                           ),
//                           SizedBox(height: 10),
//                           Text(
//                             "Scan & Shop",
//                             style: GoogleFonts.quicksand(
//                               fontSize: 22,
//                               fontWeight: FontWeight.bold,
//                             ),
//                           ),
//                         ],
//                       ),
//                     ],
//                   ),
//                 ],
//               ),

//               SizedBox(height: 32),

//               // Offers Section
//               Padding(
//                 padding: const EdgeInsets.symmetric(horizontal: 16),
//                 child: Column(
//                   crossAxisAlignment: CrossAxisAlignment.start,
//                   children: [
//                     Text(
//                       'Special Offers',
//                       style: TextStyle(
//                         fontSize: 22,
//                         fontWeight: FontWeight.bold,
//                         color: Colors.black87,
//                       ),
//                     ),
//                     SizedBox(height: 16),
//                     Container(
//                       padding: EdgeInsets.all(20),
//                       decoration: BoxDecoration(
//                         gradient: LinearGradient(
//                           colors: [Color(0xFFFF6B6B), Color(0xFFFF8E53)],
//                         ),
//                         borderRadius: BorderRadius.circular(20),
//                         boxShadow: [
//                           BoxShadow(
//                             color: Color(0xFFFF6B6B).withOpacity(0.4),
//                             blurRadius: 20,
//                             offset: Offset(0, 10),
//                           ),
//                         ],
//                       ),
//                       child: Row(
//                         children: [
//                           Expanded(
//                             child: Column(
//                               crossAxisAlignment: CrossAxisAlignment.start,
//                               children: [
//                                 Text(
//                                   '🎉 Weekend Sale',
//                                   style: TextStyle(
//                                     color: Colors.white,
//                                     fontSize: 24,
//                                     fontWeight: FontWeight.bold,
//                                   ),
//                                 ),
//                                 SizedBox(height: 8),
//                                 Text(
//                                   'Get up to 60% off on all items',
//                                   style: TextStyle(
//                                     color: Colors.white.withOpacity(0.9),
//                                     fontSize: 14,
//                                   ),
//                                 ),
//                                 SizedBox(height: 16),
//                                 ElevatedButton(
//                                   onPressed: () {},
//                                   style: ElevatedButton.styleFrom(
//                                     backgroundColor: Colors.white,
//                                     foregroundColor: Color(0xFFFF6B6B),
//                                     padding: EdgeInsets.symmetric(
//                                       horizontal: 24,
//                                       vertical: 12,
//                                     ),
//                                     shape: RoundedRectangleBorder(
//                                       borderRadius: BorderRadius.circular(12),
//                                     ),
//                                   ),
//                                   child: Text(
//                                     'Shop Now',
//                                     style: TextStyle(
//                                       fontWeight: FontWeight.bold,
//                                     ),
//                                   ),
//                                 ),
//                               ],
//                             ),
//                           ),
//                           Icon(
//                             Icons.shopping_bag_outlined,
//                             size: 80,
//                             color: Colors.white.withOpacity(0.3),
//                           ),
//                         ],
//                       ),
//                     ),
//                   ],
//                 ),
//               ),

//               SizedBox(height: 32),
//             ],
//           ),
//         ),
//       ),
//     );
//   }
// }