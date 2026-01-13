import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:food_app/model.dart';
import 'package:http/http.dart' as http;
import 'Webview.dart';

class Category extends StatefulWidget {
  final String query;
  const Category({super.key, required this.query});

  @override
  State<Category> createState() => _CategoryState();
}

class _CategoryState extends State<Category> {
  bool isLoading = true;
  List<RecipeModel> recipeList = [];

  // Fetch recipes dynamically for a category
  Future<void> fetchRecipes(String query) async {
    final String url =
        'https://api.edamam.com/api/recipes/v2?type=public&q=$query&app_id=ebb6041c&app_key=3c33ad913ab23b8554082bfb5fdd78b5';
    try {
      final response = await http.get(Uri.parse(url));
      if (response.statusCode == 200) {
        Map<String, dynamic> data = jsonDecode(response.body);

        setState(() {
          if (data["hits"] != null) {
            recipeList = (data["hits"] as List)
                .map((element) => RecipeModel.fromMap(element["recipe"]))
                .toList();

          } else {
            print("No recipes found for $query");
          }
        });
      } else {
        print("Failed to fetch recipes for $query, Status Code: ${response.statusCode}");
      }
    } catch (e) {
      print("Error occurred while fetching recipes for $query: $e");
    } finally {
      setState(() {
        isLoading = false;
      });
    }
  }

  @override
  void initState() {
    super.initState();
    //fetchRecipes("breakfast");
    fetchRecipes(widget.query);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: RichText(
          text: const TextSpan(
            children: [
              TextSpan(
                text: "Food",
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 25,
                  fontWeight: FontWeight.bold,
                ),
              ),
              TextSpan(
                text: " App",
                style: TextStyle(
                  color: Colors.black,
                  fontSize: 25,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
        ),
        backgroundColor: Colors.green,
        centerTitle: true,
      ),
      body: SingleChildScrollView(
        child: isLoading
            ? Container(child: CircularProgressIndicator(),margin: EdgeInsets.fromLTRB(170,20,0,0),)
            : ListView.builder(
          physics: const NeverScrollableScrollPhysics(),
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
                margin: const EdgeInsets.all(20),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10),
                ),
                elevation: 0.0,
                child: Stack(
                  children: [
                    // Recipe Image
                    ClipRRect(
                      borderRadius: BorderRadius.circular(10.0),
                      child: Image.network(
                        recipe.appimgUrl,
                        fit: BoxFit.cover,
                        width: double.infinity,
                        height: 200,
                      ),
                    ),
                    // Recipe Label (Bottom Positioned)
                    Positioned(
                      left: 0,
                      right: 0,
                      bottom: 0,
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                            vertical: 5, horizontal: 10),
                        decoration: const BoxDecoration(color: Colors.black26),
                        child: Text(
                          recipe.applabel,
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 20,
                          ),
                        ),
                      ),
                    ),
                    // Calories Info (Top Right Positioned)
                    Positioned(
                      right: 0,
                      height: 40,
                      width: 80,
                      child: Container(
                        decoration: const BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.only(
                            topRight: Radius.circular(10),
                            bottomLeft: Radius.circular(10),
                          ),
                        ),
                        child: Center(
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              const Icon(Icons.local_fire_department, size: 15),
                              Text(
                                recipe.appcalories
                                    .toString()
                                    .substring(0, 6),
                              ),
                            ],
                          ),
                        ),
                      ),
                    )
                  ],
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}


