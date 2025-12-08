import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'dart:convert';
import 'package:cravit_core/models/shop.dart'; // Import MenuItem

class FavoriteProvider with ChangeNotifier {
  List<MenuItem> _favoriteItems = [];

  // Public constructor for uninitialized instance (e.g., as a fallback)
  FavoriteProvider();

  // Factory constructor for async initialization
  static Future<FavoriteProvider> create() async {
    final provider = FavoriteProvider();
    await provider._loadFavoriteItems();
    return provider;
  }

  List<MenuItem> get favoriteItems => _favoriteItems;

  Future<void> _loadFavoriteItems() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final favoriteItemsString = prefs.getStringList('favoriteItems');

      if (favoriteItemsString != null) {
        _favoriteItems = favoriteItemsString.map((itemString) {
          final Map<String, dynamic> itemMap = json.decode(itemString);
          return MenuItem.fromJson(itemMap);
        }).toList();
        notifyListeners();
      }
    } catch (e) {
      print('Error loading favorite items from SharedPreferences: $e');
      // Continue with an empty list or current state if loading fails
      _favoriteItems = [];
      notifyListeners();
    }
  }

  Future<void> _saveFavoriteItems() async {
    final prefs = await SharedPreferences.getInstance();
    final favoriteItemsString = _favoriteItems.map((item) => json.encode(item.toJson())).toList();
    prefs.setStringList('favoriteItems', favoriteItemsString);
  }

  bool isFavorite(MenuItem item) {
    return _favoriteItems.any((favItem) => favItem.name == item.name && favItem.price == item.price);
  }

  Future<void> toggleFavorite(MenuItem item) async {
    if (isFavorite(item)) {
      _favoriteItems.removeWhere((favItem) => favItem.name == item.name && favItem.price == item.price);
      item.isFavorite = false; // Reintroducing the assignment
    } else {
      item.isFavorite = true; // Reintroducing the assignment
      _favoriteItems.add(item);
    }
    await _saveFavoriteItems(); // Await the save operation
    notifyListeners();
  }
}
