import 'package:cartapp/Cart_Controller.dart';
import 'package:flutter/material.dart';
import 'package:google_generative_ai/google_generative_ai.dart';

class AIRecipePage extends StatefulWidget {
  const AIRecipePage({super.key});

  @override
  State<AIRecipePage> createState() => _AIRecipePageState();
}

class _AIRecipePageState extends State<AIRecipePage> {
  final TextEditingController _recipeController = TextEditingController();

  bool _isAnalyzing = false;
  bool _hasSearched = false;

  List<Map<String, String>> _aiSuggestedIngredients = [];

  // ⚠️ Move this to ENV or backend in production
  final String _apiKey = "AIzaSyAUpZWAlNsPbhZw1ov1oWFoMq_S7z4I3NY";

  @override
  void dispose() {
    _recipeController.dispose();
    super.dispose();
  }

  Future<void> _generateIngredientsWithGemini() async {
    final dish = _recipeController.text.trim();
    if (dish.isEmpty) return;

    setState(() {
      _isAnalyzing = true;
      _hasSearched = true;
      _aiSuggestedIngredients.clear();
    });

    try {
      final model = GenerativeModel(
        model: 'gemini-2.5-flash', // Updated to a stable version tag
        apiKey: _apiKey,
      );

      final prompt = '''
I want to cook "$dish".
Give 5 to 8 essential ingredients with quantities.
Format strictly like this (no bullets, no numbering):

Ingredient : Quantity
''';

      final response = await model.generateContent(
        [Content.text(prompt)],
      );

      final text = response.text ?? '';

      final lines = text.split('\n');
      final List<Map<String, String>> parsed = [];

      for (final line in lines) {
        final index = line.indexOf(':');
        if (index != -1) {
          parsed.add({
            'item': line.substring(0, index).trim(),
            'qty': line.substring(index + 1).trim(),
          });
        }
      }

      setState(() {
        _aiSuggestedIngredients = parsed;
      });
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Error: $e")),
      );
    } finally {
      setState(() {
        _isAnalyzing = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          "AI Kitchen",
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        centerTitle: true,
      ),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            _buildSearchBar(),
            const SizedBox(height: 20),
            Expanded(child: _buildBody()),
          ],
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

  Widget _buildBody() {
    if (_isAnalyzing) {
      return _buildLoadingState();
    }

    if (_aiSuggestedIngredients.isNotEmpty) {
      return _buildIngredientList();
    }

    if (_hasSearched) {
      return _buildEmptyState();
    }

    return const Center(
      child: Text(
        "Search for a dish to get AI ingredients 🍳",
        style: TextStyle(color: Colors.grey),
      ),
    );
  }

  Widget _buildSearchBar() {
    return TextField(
      controller: _recipeController,
      textInputAction: TextInputAction.search,
      decoration: InputDecoration(
        hintText: "Enter dish name (Pizza, Sushi...)",
        prefixIcon: const Icon(Icons.auto_awesome),
        suffixIcon: IconButton(
          icon: const Icon(Icons.send_rounded),
          onPressed: _generateIngredientsWithGemini,
        ),
        filled: true,
        fillColor: Colors.grey.shade100,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: BorderSide.none,
        ),
      ),
      onSubmitted: (_) => _generateIngredientsWithGemini(),
    );
  }

  Widget _buildLoadingState() {
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: const [
        CircularProgressIndicator(),
        SizedBox(height: 16),
        Text("Gemini is cooking ideas..."),
      ],
    );
  }

  Widget _buildIngredientList() {
    return Column(
      children: [
        Expanded(
          child: ListView.builder(
            itemCount: _aiSuggestedIngredients.length,
            itemBuilder: (context, index) {
              final item = _aiSuggestedIngredients[index];
              return Card(
                margin: const EdgeInsets.only(bottom: 12),
                child: ListTile(
                  title: Text(
                    item['item']!,
                    style: const TextStyle(fontWeight: FontWeight.bold),
                  ),
                  trailing: Text(
                    item['qty']!,
                    style: const TextStyle(color: Colors.deepPurple),
                  ),
                ),
              );
            },
          ),
        ),
        SizedBox(
          width: double.infinity,
          height: 52,
          child: ElevatedButton(
            onPressed: () {},
            child: const Text("ADD TO SHOPPING CART"),
          ),
        ),
      ],
    );
  }

  Widget _buildEmptyState() {
    return const Center(
      child: Text(
        "No ingredients found.\nTry another dish.",
        textAlign: TextAlign.center,
        style: TextStyle(color: Colors.grey),
      ),
    );
  }
  

}


