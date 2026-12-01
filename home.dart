import 'package:flutter/material.dart';
import 'recipe.dart';
import 'results.dart';

class Home extends StatefulWidget {
  const Home({super.key});

  @override
  State<Home> createState() => _HomeState();
}

class _HomeState extends State<Home> {
  final List<String> ingredients = getAllIngredients();
  final Set<String> selected = {}; // ingredients the user has
  String mealType = 'Any';
  int maxTime = 60;
  bool allowMissing = false; // allow recipes with some missing ingredients

  void updateMealType(String type) {
    setState(() => mealType = type);
  }

  void updateTime(int time) {
    setState(() => maxTime = time);
  }

  void generate() {
    if (selected.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please select at least one ingredient')),
      );
      return;
    }
    // keep only the recipes that fit the meal type, the time and the ingredients
    int minMatch = allowMissing ? 60 : 100;
    List<Recipe> found = recipes.where((r) {
      bool typeOk = mealType == 'Any' || r.mealType == mealType;
      bool timeOk = r.minutes <= maxTime;
      bool matchOk = r.getMatchPercent(selected) >= minMatch;
      return typeOk && timeOk && matchOk;
    }).toList();
    // best match first
    found.sort((a, b) =>
        b.getMatchPercent(selected).compareTo(a.getMatchPercent(selected)));

    Navigator.push(
      context,
      MaterialPageRoute(
          builder: (context) => ResultsPage(recipes: found, selected: selected)),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('FridgeFusion'),
        centerTitle: true,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Column(children: [
          const Text("What's in your fridge?", style: TextStyle(fontSize: 22.0, fontWeight: FontWeight.bold)),
          const SizedBox(height: 10.0),
          Wrap(
            spacing: 8.0,
            children: ingredients.map((item) {
              return FilterChip(
                label: Text(item),
                selected: selected.contains(item),
                onSelected: (bool value) {
                  setState(() {
                    value ? selected.add(item) : selected.remove(item);
                  });
                },
              );
            }).toList(),
          ),
          const SizedBox(height: 20.0),
          const Text('Meal Type', style: TextStyle(fontSize: 18.0)),
          const SizedBox(height: 8.0),
          MealTypeDropdown(updateMealType: updateMealType),
          const SizedBox(height: 20.0),
          const Text('Maximum Cooking Time', style: TextStyle(fontSize: 18.0)),
          TimeWidget(maxTime: maxTime, updateTime: updateTime),
          Row(mainAxisAlignment: MainAxisAlignment.center, children: [
            const Text('Allow missing ingredients', style: TextStyle(fontSize: 16.0)),
            Checkbox(
              value: allowMissing,
              onChanged: (bool? value) {
                setState(() => allowMissing = value as bool);
              },
            ),
          ]),
          const SizedBox(height: 10.0),
          Text('${selected.length} ingredients selected',
              style: const TextStyle(fontSize: 16.0)),
          const SizedBox(height: 10.0),
          ElevatedButton.icon(
            onPressed: generate,
            icon: const Icon(Icons.restaurant_menu),
            label: const Text('Generate Meals', style: TextStyle(fontSize: 18.0)),
          ),
        ]),
      ),
    );
  }
}
