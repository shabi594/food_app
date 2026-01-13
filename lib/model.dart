class RecipeModel {
  String appurl;
  String appimgUrl;
  String applabel;
  double appcalories;

  RecipeModel({
    required this.appurl,
    required this.appimgUrl,
    required this.applabel,
    required this.appcalories,
  });

  factory RecipeModel.fromMap(Map<String, dynamic> recipe) {
    return RecipeModel(
      appurl: recipe['url'] ?? '',
      appimgUrl: recipe['image'] ?? '',
      applabel: recipe['label'] ?? 'No Title',
      appcalories: recipe['calories'] ?? 0,
    );
  }
}
