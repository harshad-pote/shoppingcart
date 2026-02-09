import 'package:cartapp/AI_Recipe.dart';
import 'package:cartapp/Cart_Controller.dart';
import 'package:cartapp/MyCart_Screen.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'dart:async';
import 'package:firebase_database/firebase_database.dart';
import 'package:google_generative_ai/google_generative_ai.dart';
// import 'package:ui_for_iot/AI_recipe.dart';
// import 'package:ui_for_iot/MYCart_Screen.dart';

class Homescreen extends StatefulWidget {
  
   const Homescreen({super.key});

  @override
  State<Homescreen> createState() => _HomescreenState();
}

class _HomescreenState extends State<Homescreen> with SingleTickerProviderStateMixin {
  final PageController _pageController = PageController();
  int _currentPage = 0;
  Timer? _timer;
  late AnimationController _animationController;
  late Animation<double> _fadeAnimation;

  final DatabaseReference _dbRef = FirebaseDatabase.instance.ref("products");

  bool _isBudgetEnabled = false;
  double _setBudget = 2000.0;
  final double _minBudget = 0.0;
  final double _maxBudget = 10000.0;

  List<Map<String, dynamic>> _shoppingCart = [];
  List<Map<String, dynamic>> _healthCart = [];
  List<Map<String, dynamic>> _savedBills = [];

  String _userHealthProfile = ""; 
  final String _geminiApiKey = "AIzaSyAUpZWAlNsPbhZw1ov1oWFoMq_S7z4I3NY"; 

  final List<Map<String, dynamic>> _sliderData = [
    {'image': 'https://images.unsplash.com/photo-1534723328310-e82dad3ee43f?w=800', 'title': 'Fresh Groceries', 'subtitle': 'Up to 50% Off'},
    {'image': 'https://images.unsplash.com/photo-1542838132-92c53300491e?w=800', 'title': 'Daily Essentials', 'subtitle': 'Best Deals Today'},
    {'image': 'https://images.unsplash.com/photo-1588964895597-cfccd6e2dbf9?w=800', 'title': 'Organic Products', 'subtitle': 'Healthy Living'},
  ];

  @override
  void initState() {
    super.initState();
    _animationController = AnimationController(duration: const Duration(milliseconds: 800), vsync: this);
    _fadeAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(CurvedAnimation(parent: _animationController, curve: Curves.easeIn));
    _animationController.forward();
    _startAutoScroll();
    WidgetsBinding.instance.addPostFrameCallback((_) => _showInitialChoiceDialog());
  }

  void _startAutoScroll() {
    _timer = Timer.periodic(const Duration(seconds: 4), (timer) {
      if (_currentPage < _sliderData.length - 1) { _currentPage++; } else { _currentPage = 0; }
      if (_pageController.hasClients) {
        _pageController.animateToPage(_currentPage, duration: const Duration(milliseconds: 400), curve: Curves.easeInOut);
      }
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    _pageController.dispose();
    _animationController.dispose();
    super.dispose();
  }

  // --- GEMINI BUDGET SUGGESTION LOGIC ---

  Future<String> _getGeminiBudgetSuggestion(double total, double budget, List<Map<String, dynamic>> cart) async {
    try {
      final model = GenerativeModel(model: 'gemini-1.5-flash', apiKey: _geminiApiKey);
      final itemsInfo = cart.map((item) => "${item['name']} (${item['weight']}, Price: ₹${item['price']})").join(", ");
      
      final prompt = """
      The user's total is ₹$total, but their budget is ₹$budget. 
      Current Cart: $itemsInfo.
      
      The user wants ALL these items but needs to fit the budget.
      Suggest specific adjustments like:
      - Changing weight (e.g., 'Instead of 35g Popcorn, buy 20g to save ₹15')
      - Changing quantity or size.
      
      Keep the response very short (max 40 words) and provide a concrete logic to reach the budget.
      """;

      final content = [Content.text(prompt)];
      final response = await model.generateContent(content);
      return response.text ?? "Try reducing quantities of the most expensive items.";
    } catch (e) {
      return "Budget exceeded by ₹${total - budget}. Consider smaller pack sizes for expensive items.";
    }
  }

  // --- HEALTH ANALYSIS LOGIC ---

  void _showHealthProfileDialog() {
    TextEditingController healthInputController = TextEditingController(text: _userHealthProfile);
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
        title: Text("Health Profile", style: GoogleFonts.quicksand(fontWeight: FontWeight.bold)),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text("Do you have any Diabetes, Lactose intolerance, or Allergies?"),
            const SizedBox(height: 15),
            TextField(
              controller: healthInputController,
              decoration: InputDecoration(
                hintText: "e.g. Type 2 Diabetes, Nut allergy",
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
                filled: true,
                fillColor: Colors.grey.shade50,
              ),
              maxLines: 2,
            ),
          ],
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text("Cancel")),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: Colors.blue.shade400),
            onPressed: () {
              setState(() => _userHealthProfile = healthInputController.text);
              Navigator.pop(context);
              _showProductsList("Health Check");
            },
            child: const Text("Continue", style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );
  }

  Future<void> _runGeminiHealthAnalysis() async {
    if (_healthCart.isEmpty) return;

    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => const Center(child: CircularProgressIndicator()),
    );

    try {
      final model = GenerativeModel(model: 'gemini-2.5-flash', apiKey: _geminiApiKey);
      final productNames = _healthCart.map((item) => "${item['name']} (${item['weight']})").join(", ");
      
      final prompt = """
      User Health Conditions: $_userHealthProfile
      Shopping List: $productNames

      As a health assistant, analyze this list. Identify specific items that are harmful or risky for the user's conditions. 
      Format: List the harmful items and briefly explain why. 
      If everything is safe, say "Your selection looks safe for your profile."
      Keep the tone helpful and the response concise (max 80 words).
      """;

      final content = [Content.text(prompt)];
      final response = await model.generateContent(content);

      Navigator.pop(context); 
      _showAnalysisResult(response.text ?? "Unable to analyze list.");
    } catch (e) {
      Navigator.pop(context);
      _showAnalysisResult("Error connecting to Gemini AI. Please check your API key.");
    }
  }

  void _showAnalysisResult(String message) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
        title: Text("AI Health Analysis", style: GoogleFonts.quicksand(fontWeight: FontWeight.bold)),
        content: SingleChildScrollView(child: Text(message)),
        actions: [
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: Colors.blue.shade400),
            onPressed: () {
              Navigator.pop(context);
              List<Map<String, dynamic>> itemsToProcess = List.from(_healthCart);
              if (_isBudgetEnabled) {
                setState(() => _shoppingCart = itemsToProcess);
                _checkBudgetAndConfirm("Scan & Shop"); 
              } else {
                _finalizeBill(itemsToProcess, "Health-Checked Bill");
              }
              setState(() => _healthCart.clear());
            }, 
            child: const Text("Proceed to Checkout", style: TextStyle(color: Colors.white))
          ),
        ],
      ),
    );
  }

  // --- REVISED BUDGET LOGIC WITH GEMINI ---

  void _finalizeBill(List<Map<String, dynamic>> items, String title) {
    double total = items.fold(0, (sum, item) => sum + (double.tryParse(item['price'].toString()) ?? 0.0));
    setState(() {
      _savedBills.add({
        'title': title,
        'date': DateTime.now().toString().substring(0, 16),
        'total': total,
        'items': List.from(items),
      });
      _shoppingCart.clear();
    });
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: const Text("Bill added to Smart List!"), backgroundColor: Colors.green.shade400));
  }

  void _showSmartList() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(20.0))),
      builder: (context) {
        return Container(
          padding: const EdgeInsets.all(20),
          height: MediaQuery.of(context).size.height * 0.7,
          child: Column(
            children: [
              Text("Smart List (Recent Lists)", style: GoogleFonts.quicksand(fontSize: 18, fontWeight: FontWeight.bold)),
              const SizedBox(height: 5),
              Text("Tap a list to see items", style: TextStyle(fontSize: 12, color: Colors.grey.shade500)),
              const Divider(height: 30),
              _savedBills.isEmpty 
              ? const Expanded(child: Center(child: Text("No saved lists found.")))
              : Expanded(
                  child: ListView.builder(
                    itemCount: _savedBills.length,
                    itemBuilder: (context, index) {
                      final bill = _savedBills.reversed.toList()[index];
                      final List items = bill['items'] ?? [];
                      return ExpansionTile(
                        leading: const Icon(Icons.receipt_long, color: Colors.black87),
                        title: Text(bill['title'], style: const TextStyle(fontWeight: FontWeight.bold)),
                        subtitle: Text(bill['date'], style: const TextStyle(fontSize: 12)),
                        trailing: Text("₹${bill['total'].toInt()}", style: const TextStyle(fontWeight: FontWeight.bold, color: Colors.blue)),
                        children: items.map<Widget>((item) => ListTile(
                          dense: true,
                          title: Text(item['name'], style: const TextStyle(fontSize: 14)),
                          trailing: Text("₹${item['price']}", style: const TextStyle(color: Colors.grey, fontWeight: FontWeight.w500)),
                        )).toList(),
                      );
                    },
                  ),
                ),
              const SizedBox(height: 10),
              SizedBox(
                width: double.infinity,
                height: 50,
                child: ElevatedButton(
                  onPressed: () {
                    if (_savedBills.isEmpty) {
                      Navigator.pop(context);
                      _showProductsList("Scan & Shop");
                    }
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.black,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                  ),
                  child: const Text("Start Shopping", style: TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.bold)),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  void _checkBudgetAndConfirm(String mode) async {
    if (mode == "Health Check") {
      _runGeminiHealthAnalysis(); 
      return;
    }

    double totalCost = _shoppingCart.fold(0, (sum, item) => sum + (double.tryParse(item['price'].toString()) ?? 0.0));
    
    if (!_isBudgetEnabled || totalCost <= _setBudget) {
      _finalizeBill(_shoppingCart, "Store Bill");
      return;
    }

    // Budget Exceeded: Call Gemini for smart adjustment suggestions
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => const Center(child: CircularProgressIndicator()),
    );

    String aiSuggestion = await _getGeminiBudgetSuggestion(totalCost, _setBudget, _shoppingCart);
    Navigator.pop(context); // Close loading

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        title: Row(
          children: [
            const Icon(Icons.auto_awesome, color: Colors.blue, size: 20),
            const SizedBox(width: 8),
            Text("Smart Budget Adjust", style: GoogleFonts.quicksand(fontWeight: FontWeight.bold)),
          ],
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text("Total ₹${totalCost.toInt()} exceeds your ₹${_setBudget.toInt()} budget.", style: const TextStyle(fontWeight: FontWeight.w500)),
            const SizedBox(height: 12),
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(color: Colors.blue.shade50, borderRadius: BorderRadius.circular(8)),
              child: Text(aiSuggestion, style: const TextStyle(fontSize: 13, fontStyle: FontStyle.italic)),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.pop(context);
              _finalizeBill(_shoppingCart, "Full Purchase");
            },
            child: const Text("Proceed Anyway", style: TextStyle(color: Colors.grey)),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: Colors.blue.shade400, elevation: 0),
            onPressed: () {
              Navigator.pop(context);
              // In a real app, this would trigger a re-selection UI.
              // For now, we allow them to go back and manually adjust based on AI tip.
              ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("Please adjust weights in the cart to match AI suggestion.")));
              _showProductsList("Scan & Shop");
            },
            child: const Text("Adjust Items", style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );
  }

  void _showProductsList(String sectionTitle) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(20.0))),
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setModalState) {
            List<Map<String, dynamic>> activeList = (sectionTitle == "Scan & Shop") ? _shoppingCart : _healthCart;
            Color activeColor = (sectionTitle == "Scan & Shop") ? Colors.orange.shade300 : Colors.blue.shade300;

            return Container(
              height: MediaQuery.of(context).size.height * 0.8,
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 20),
              child: Column(
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(sectionTitle, style: GoogleFonts.quicksand(fontSize: 20, fontWeight: FontWeight.bold)),
                      IconButton(onPressed: () => Navigator.pop(context), icon: const Icon(Icons.close, size: 20))
                    ],
                  ),
                  const Divider(height: 30),
                  Expanded(
                    child: StreamBuilder(
                      stream: _dbRef.onValue,
                      builder: (context, AsyncSnapshot<DatabaseEvent> snapshot) {
                        if (snapshot.hasData && snapshot.data!.snapshot.value != null) {
                          Map<dynamic, dynamic> values = snapshot.data!.snapshot.value as Map<dynamic, dynamic>;
                          List<dynamic> items = values.values.toList();

                          return ListView.separated(
                            itemCount: items.length,
                            separatorBuilder: (context, index) => Divider(height: 1, color: Colors.grey.shade100),
                            itemBuilder: (context, index) {
                              var item = Map<String, dynamic>.from(items[index]);
                              bool isSelected = activeList.any((e) => e['name'] == item['name']);
                              
                              return ListTile(
                                contentPadding: const EdgeInsets.symmetric(horizontal: 10),
                                tileColor: isSelected ? activeColor.withOpacity(0.1) : Colors.transparent,
                                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                                onTap: () {
                                  setModalState(() {
                                    setState(() {
                                      if (!isSelected) { activeList.add(item); } 
                                      else { activeList.removeWhere((e) => e['name'] == item['name']); }
                                    });
                                  });
                                },
                                title: Text("${item['name']}", style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w500)),
                                subtitle: Text("${item['weight']}", style: TextStyle(fontSize: 12, color: Colors.grey.shade500)),
                                trailing: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Text("₹${item['price']}", style: const TextStyle(fontWeight: FontWeight.bold)),
                                    const SizedBox(width: 10),
                                    Icon(
                                      isSelected ? Icons.check_circle : Icons.circle_outlined,
                                      color: isSelected ? activeColor : Colors.grey.shade300,
                                    ),
                                  ],
                                ),
                              );
                            },
                          );
                        }
                        return const Center(child: CircularProgressIndicator(strokeWidth: 2));
                      },
                    ),
                  ),
                  const SizedBox(height: 15),
                  SizedBox(
                    width: double.infinity,
                    height: 48,
                    child: ElevatedButton(
                      onPressed: () {
                        Navigator.pop(context);
                        _checkBudgetAndConfirm(sectionTitle);
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.black87,
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                        elevation: 0,
                      ),
                      child: const Text("Confirm Selection", style: TextStyle(color: Colors.white)),
                    ),
                  )
                ],
              ),
            );
          }
        );
      },
    );
  }

  void _showInitialChoiceDialog() {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (BuildContext context) {
        return AlertDialog(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          title: Text('Welcome', style: GoogleFonts.quicksand(fontWeight: FontWeight.bold)),
          content: const Text('Would you like to set a shopping budget? If you skip, all items will be processed normally.'),
          actions: [
            TextButton(
              onPressed: () { 
                setState(() => _isBudgetEnabled = false); 
                Navigator.pop(context); 
              }, 
              child: Text('Skip', style: TextStyle(color: Colors.grey.shade600))
            ),
            ElevatedButton(
              style: ElevatedButton.styleFrom(backgroundColor: Colors.blue.shade400, elevation: 0),
              onPressed: () { 
                setState(() => _isBudgetEnabled = true); 
                Navigator.pop(context); 
              },
              child: const Text('Set Budget', style: TextStyle(color: Colors.white)),
            ),
          ],
        );
      },
    );
  }

// void showBottomSnackBar(BuildContext context, String message) {
//   ScaffoldMessenger.of(context).showSnackBar(
//     SnackBar(
//       content: Text(message),
//       duration: const Duration(seconds: 2),
//       behavior: SnackBarBehavior.fixed, // stays at bottom
//     ),
//   );
// }


  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      
      appBar: AppBar(
        elevation: 0,
        backgroundColor: Colors.white,
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text("Deliver to", style: TextStyle(fontSize: 11, color: Colors.grey)),
            Row(
              children: [
                const Icon(Icons.location_on, color: Colors.redAccent, size: 14),
                const SizedBox(width: 4),
                Text("Mart Location", style: GoogleFonts.quicksand(fontSize: 15, fontWeight: FontWeight.bold, color: Colors.black)),
              ],
            ),
          ],
        ),
        actions: [
          IconButton(
            onPressed: () {
              // showBottomSnackBar(context,"ha ");
              Navigator.of(context).push(MaterialPageRoute(builder: (context){
                return MycartScreen();
              }));
            },
            icon: const Icon(Icons.shopping_cart_checkout),
          )
        ],
      ),
      body: FadeTransition(
        opacity: _fadeAnimation,
        child: SingleChildScrollView(
          child: Column(
            children: [
              _buildConnectivityBar(),
              if (_isBudgetEnabled) _buildBudgetSlider(),
              const SizedBox(height: 12),
              _buildAutoImageSlider(),
              const SizedBox(height: 20),
              _buildActionGrid(),
              const SizedBox(height: 30),
            ],
          ),
        ),
      ),
      floatingActionButton: FloatingActionButton(
  backgroundColor: Colors.transparent,
  elevation: 0,
  child: Container(
    height: 100,
    width: 100,
    decoration: BoxDecoration(
      borderRadius: BorderRadius.circular(20),
      boxShadow: [
        BoxShadow(
          color: Colors.black.withOpacity(0.2),
          spreadRadius: 1,
          blurRadius: 8,
          offset: Offset(0, 4),
        ),
        BoxShadow(
          color: Colors.black.withOpacity(0.1),
          spreadRadius: 3,
          blurRadius: 15,
          offset: Offset(0, 8),
        ),
      ],
      image: DecorationImage(
        image: NetworkImage(
          "https://encrypted-tbn0.gstatic.com/images?q=tbn:ANd9GcQebwyhsl920YGLdKyiGrS6VYp5WbZI7eblcQ&s",
        ),
        fit: BoxFit.cover,
      ),
    ),
  ),
  onPressed: () {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => Esp32CarControlScreen(),
      ),
    );
  },
),
    );
  }

  Widget _buildConnectivityBar() {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
      decoration: BoxDecoration(
        color: Colors.green.withOpacity(0.05),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: Colors.green.withOpacity(0.1)),
      ),
      child: Row(children: [
        const Icon(Icons.wifi, color: Colors.green, size: 18),
        const SizedBox(width: 10),
        Text("Smart Cart Active", style: GoogleFonts.quicksand(fontWeight: FontWeight.w600, color: Colors.green.shade700, fontSize: 13)),
        const Spacer(),
        Text("ID: SMART01", style: TextStyle(fontSize: 11, color: Colors.green.shade700)),
      ]),
    );
  }

  Widget _buildBudgetSlider() {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.blue.withOpacity(0.03),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.blue.withOpacity(0.1)),
      ),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text('Shopping Budget', style: TextStyle(fontSize: 13, fontWeight: FontWeight.w500)),
              Text('₹${_setBudget.toInt()}', style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16, color: Colors.blue)),
            ],
          ),
          SliderTheme(
            data: const SliderThemeData(trackHeight: 2, thumbShape: RoundSliderThumbShape(enabledThumbRadius: 6)),
            child: Slider(
              value: _setBudget,
              min: _minBudget,
              max: _maxBudget,
              activeColor: Colors.blue.shade300,
              inactiveColor: Colors.blue.shade100,
              divisions: 20,
              onChanged: (value) => setState(() => _setBudget = value),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildAutoImageSlider() {
    return SizedBox(
      height: 150,
      child: PageView.builder(
        controller: _pageController,
        itemCount: _sliderData.length,
        itemBuilder: (context, index) {
          return Container(
            margin: const EdgeInsets.symmetric(horizontal: 16),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(12),
              image: DecorationImage(image: NetworkImage(_sliderData[index]['image']), fit: BoxFit.cover),
            ),
            child: Container(
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(12),
                color: Colors.black.withOpacity(0.2), 
              ),
              padding: const EdgeInsets.all(16),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.end,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(_sliderData[index]['title'], style: const TextStyle(color: Colors.white, fontSize: 17, fontWeight: FontWeight.bold)),
                  Text(_sliderData[index]['subtitle'], style: const TextStyle(color: Colors.white, fontSize: 11)),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildActionGrid() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16.0),
      child: _isBudgetEnabled 
        ? GridView.count(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            crossAxisCount: 2,
            crossAxisSpacing: 12,
            mainAxisSpacing: 12,
            childAspectRatio: 1.3,
            children: [
              _buildMenuCard("Scan & Shop", Icons.qr_code_scanner, Colors.orange.shade300),
              _buildMenuCard("Health Check", Icons.health_and_safety, Colors.blue.shade300),
              _buildMenuCard("Recipe Book", Icons.menu_book, Colors.green.shade300),
              _buildMenuCard("Smart List", Icons.list_alt, Colors.red.shade300),
            ],
          )
        : Row(
            children: [
              Expanded(child: _buildMenuCard("AI Suggestion", Icons.auto_awesome, Colors.deepPurple.shade300)),
              const SizedBox(width: 12),
              Expanded(child: _buildMenuCard("Health Check", Icons.health_and_safety, Colors.blue.shade300)),
            ],
          ),
    );
  }

  Widget _buildMenuCard(String title, IconData icon, Color color) {
  return InkWell(
    onTap: () {
      if (title == "Scan & Shop") {
        _showProductsList(title);
      } else if (title == "Health Check") {
        _showHealthProfileDialog();
      } else if (title == "Smart List") {
        _showSmartList();
      } else if (title == "Recipe Book" || title == "AI Suggestion") {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) => const AIRecipePage(),
          ),
        );
      }
    },
      borderRadius: BorderRadius.circular(12),
      child: Container(
        height: _isBudgetEnabled ? null : 100, 
        decoration: BoxDecoration(
          color: color.withOpacity(0.05),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: color.withOpacity(0.2)),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, size: 28, color: color),
            const SizedBox(height: 8),
            Text(title, style: GoogleFonts.quicksand(fontSize: 13, fontWeight: FontWeight.bold)),
          ],
        ),
      ),
    );
  }
}