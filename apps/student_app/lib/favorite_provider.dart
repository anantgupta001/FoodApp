import 'package:flutter/material.dart';
import 'package:cravit_core/models/shop.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

class FavoriteProvider with ChangeNotifier {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final FirebaseAuth _auth = FirebaseAuth.instance;
  List<MenuItem> _favoriteItems = [];

  List<MenuItem> get favoriteItems => _favoriteItems;

  FavoriteProvider() {
    _auth.authStateChanges().listen((User? user) async { // Marked callback as async
      if (user != null) {
        await _loadFavoriteItemsFromFirestore(); // Await the call
      } else {
        _favoriteItems = [];
        notifyListeners();
      }
    });
  }

  Future<void> _loadFavoriteItemsFromFirestore() async {
    final user = _auth.currentUser;
    if (user == null) return;

    try {
      final favoriteDoc = await _firestore.collection('favorites').doc(user.uid).get();
      if (favoriteDoc.exists) {
        final data = favoriteDoc.data();
        if (data != null && data['items'] != null) {
          _favoriteItems = (data['items'] as List)
              .map((itemJson) => MenuItem.fromJson(itemJson))
              .toList();
        } else {
          _favoriteItems = [];
        }
      } else {
        _favoriteItems = [];
      }
      notifyListeners();
    } catch (e) {
      print('Error loading favorite items from Firestore: $e');
    }
  }

  Future<void> _saveFavoriteItemsToFirestore() async {
    final user = _auth.currentUser;
    if (user == null) return;

    try {
      await _firestore.collection('favorites').doc(user.uid).set({
        'items': _favoriteItems.map((item) => item.toJson()).toList(),
      });
    } catch (e) {
      print('Error saving favorite items to Firestore: $e');
    }
  }

  bool isFavorite(MenuItem item) {
    return _favoriteItems.any((favItem) =>
        favItem.name == item.name &&
        favItem.shopName == item.shopName);
  }

  Future<void> toggleFavorite(MenuItem item) async {
    final existingItemIndex = _favoriteItems.indexWhere((favItem) =>
        favItem.name == item.name && favItem.shopName == item.shopName);

    if (existingItemIndex >= 0) {
      _favoriteItems.removeAt(existingItemIndex);
      item.isFavorite = false;
      item.quantity = 0;
    } else {
      final newItem = MenuItem(
        name: item.name,
        price: item.price,
        shopName: item.shopName,
        rating: item.rating,
        isFavorite: true,
        quantity: 1,
      );
      _favoriteItems.add(newItem);
    }
    notifyListeners();
    await _saveFavoriteItemsToFirestore();
  }

  Future<void> incrementFavoriteItem(MenuItem item) async {
    final existingItemIndex = _favoriteItems.indexWhere((favItem) =>
        favItem.name == item.name && favItem.shopName == item.shopName);
    if (existingItemIndex >= 0) {
      _favoriteItems[existingItemIndex].quantity++;
    } else {
      final newItem = MenuItem(
        name: item.name,
        price: item.price,
        shopName: item.shopName,
        rating: item.rating,
        isFavorite: true,
        quantity: 1,
      );
      _favoriteItems.add(newItem);
    }
    notifyListeners();
    await _saveFavoriteItemsToFirestore();
  }

  Future<void> decrementFavoriteItem(MenuItem item) async {
    final existingItemIndex = _favoriteItems.indexWhere((favItem) =>
        favItem.name == item.name && favItem.shopName == item.shopName);
    if (existingItemIndex >= 0) {
      if (_favoriteItems[existingItemIndex].quantity > 1) {
        _favoriteItems[existingItemIndex].quantity--;
      } else {
        _favoriteItems.removeAt(existingItemIndex);
        item.isFavorite = false;
        item.quantity = 0;
      }
      notifyListeners();
      await _saveFavoriteItemsToFirestore();
    }
  }
}