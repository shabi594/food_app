import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:carousel_slider/carousel_slider.dart';
import 'package:http/http.dart' as http;
import 'category.dart';
import 'model.dart';
import 'Webview.dart';

class Home extends StatefulWidget {
  const Home({super.key});

  @override
  State<Home> createState() => _HomeState();
}

class _HomeState extends State<Home> {
  TextEditingController searchController = TextEditingController();

  final List<Map<String, dynamic>> categories = [
    {"text": "Breakfast", "icon": Icons.breakfast_dining, "color": Colors.green},
    {"text": "Lunch", "icon": Icons.lunch_dining, "color": Colors.green},
    {"text": "Dinner", "icon": Icons.dinner_dining, "color": Colors.green},
    {"text": "Dessert", "icon": Icons.cake, "color": Colors.green},
    {"text": "Snack", "icon": Icons.fastfood, "color": Colors.green},
  ];

  bool isLoading = true;
  List<RecipeModel> recipeList = [];
  List<RecipeModel> fruitRecipeList = [];

  Future<void> getRecipes(String query, {bool isfruite = false}) async {
    if (query.trim().isEmpty) {
      print("Empty query. Skipping request.");
      return;
    }

    final String encodedQuery = Uri.encodeComponent(query.trim());
    final String url =
        'https://api.edamam.com/api/recipes/v2?type=public&q=$encodedQuery&app_id=ebb6041c&app_key=3c33ad913ab23b8554082bfb5fdd78b5';

    print("API Request URL: $url");

    try {
      final response = await http.get(Uri.parse(url));

      if (response.statusCode == 200) {
        Map<String, dynamic> data = jsonDecode(response.body);

        setState(() {
          if (data["hits"] != null) {
            List<RecipeModel> tempRecipeList = [];

            data["hits"].forEach((element) {
              try {
                RecipeModel recipe = RecipeModel.fromMap(element["recipe"]);
                tempRecipeList.add(recipe);
              } catch (e) {
                print("Error parsing recipe: $e");
              }
            });

            if (isfruite) {
              fruitRecipeList = tempRecipeList;
            } else {
              recipeList = tempRecipeList;
            }
          } else {
            print("No recipes found");
          }
        });
      } else {
        print("Failed to fetch recipes: ${response.statusCode}");
      }
    } catch (e) {
      print("Error occurred: $e");
    } finally {
      setState(() {
        isLoading = false;
      });
    }
  }

  @override
  void initState() {
    super.initState();
    getRecipes("food");
    getRecipes("fruit", isfruite: true);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Greeting
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
                child: Row(
                  children: [
                    const Text(
                      "Hello Shabi",
                      style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                    ),
                    const Spacer(),
                    const CircleAvatar(
                      radius: 29,
                      backgroundImage: AssetImage("images/image.jpg"),
                    ),
                  ],
                ),
              ),

              // Search Bar
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: TextField(
                  controller: searchController,
                  textInputAction: TextInputAction.search,
                  onSubmitted: (value) {
                    if (value.trim().isNotEmpty) {
                      Navigator.push(
                        context,
                        MaterialPageRoute(builder: (context) => Category(query: value)),
                      );
                    }
                  },
                  decoration: InputDecoration(
                    hintText: "Search for recipes...",
                    prefixIcon: const Icon(Icons.search, color: Colors.black),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(28),
                      borderSide: const BorderSide(color: Colors.black, width: 2),
                    ),
                  ),
                ),
              ),

              const SizedBox(height: 20),

              // Categories
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text("Categories", style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold)),
                    const SizedBox(height: 10),
                    SizedBox(
                      height: 100,
                      child: ListView.builder(
                        scrollDirection: Axis.horizontal,
                        itemCount: categories.length,
                        itemBuilder: (context, index) {
                          final category = categories[index];
                          return InkWell(
                            onTap: () {
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (context) => Category(query: category['text']),
                                ),
                              );
                            },
                            child: Container(
                              width: 80,
                              margin: const EdgeInsets.symmetric(horizontal: 8),
                              decoration: BoxDecoration(
                                color: category['color'],
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: Column(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Icon(category['icon'], size: 32, color: Colors.white),
                                  const SizedBox(height: 5),
                                  Text(
                                    category['text'],
                                    textAlign: TextAlign.center,
                                    style: const TextStyle(fontSize: 14, color: Colors.white),
                                  ),
                                ],
                              ),
                            ),
                          );
                        },
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 25),

              // Carousel
              const Padding(
                padding: EdgeInsets.symmetric(horizontal: 20),
                child: Text("Recommended Recipes", style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold)),
              ),
              const SizedBox(height: 12),
              CarouselSlider(
                options: CarouselOptions(height: 150, autoPlay: true, enlargeCenterPage: true),
                items: fruitRecipeList.map((recipe) {
                  return Builder(
                    builder: (context) {
                      return InkWell(
                        onTap: () {
                          print("Opening URL: ${recipe.appurl}");
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (context) => WebviewScreen(initialUrl: recipe.appurl),
                            ),
                          );
                        },
                        child: Card(
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                          child: Stack(
                            children: [
                              ClipRRect(
                                borderRadius: BorderRadius.circular(10),
                                child: Image.network(
                                  recipe.appimgUrl,
                                  fit: BoxFit.cover,
                                  height: 250,
                                  width: double.infinity,
                                ),
                              ),
                              Positioned(
                                left: 0,
                                right: 0,
                                bottom: 0,
                                child: Container(
                                  decoration: BoxDecoration(
                                    borderRadius: BorderRadius.circular(10),
                                    gradient: LinearGradient(
                                      colors: [Colors.black12.withOpacity(0), Colors.black],
                                      begin: Alignment.topCenter,
                                      end: Alignment.bottomCenter,
                                    ),
                                  ),
                                  child: Padding(
                                    padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 10),
                                    child: Column(
                                      crossAxisAlignment: CrossAxisAlignment.center,
                                      children: [
                                        Text(
                                          recipe.applabel,
                                          style: const TextStyle(
                                              color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold),
                                        ),
                                        Text(
                                          "${recipe.appcalories.toStringAsFixed(1)} kcal",
                                          style: const TextStyle(color: Colors.white70, fontSize: 14),
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      );
                    },
                  );
                }).toList(),
              ),

              const SizedBox(height: 20),
              const Padding(
                padding: EdgeInsets.symmetric(horizontal: 20),
                child: Text("Recipes", style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold)),
              ),
              const SizedBox(height: 12),
              isLoading
                  ? const Center(
                child: SizedBox(height: 50, width: 50, child: CircularProgressIndicator()),
              )
                  : ListView.builder(
                physics: const BouncingScrollPhysics(),
                shrinkWrap: true,
                itemCount: recipeList.length,
                itemBuilder: (context, index) {
                  final recipe = recipeList[index];
                  return InkWell(
                    onTap: () {
                      print("Opening URL: ${recipe.appurl}");
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => WebviewScreen(initialUrl: recipe.appurl),
                        ),
                      );
                    },
                    child: Card(
                      margin: const EdgeInsets.all(10),
                      child: ListTile(
                        title: Text(recipe.applabel ?? "No Name"),
                        leading: Image.network(recipe.appimgUrl, width: 50, height: 50, fit: BoxFit.cover),
                      ),
                    ),
                  );
                },
              ),
            ],
          ),
        ),
      ),
    );
  }
}
