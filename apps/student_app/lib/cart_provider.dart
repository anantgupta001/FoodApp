import 'package:flutter/material.dart';
import 'package:cravit_core/models/shop.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

class CartItem {
  final MenuItem menuItem;
  final String shopName;
  int quantity;

  CartItem({required this.menuItem, required this.shopName, this.quantity = 1});

  Map<String, dynamic> toJson() {
    return {
      'menuItem': menuItem.toJson(),
      'shopName': shopName,
      'quantity': quantity,
    };
  }

  factory CartItem.fromJson(Map<String, dynamic> json) {
    return CartItem(
      menuItem: MenuItem.fromJson(json['menuItem']),
      shopName: json['shopName'] as String,
      quantity: json['quantity'] as int,
    );
  }
}

class CartProvider with ChangeNotifier {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final FirebaseAuth _auth = FirebaseAuth.instance;
  List<CartItem> _items = [];

  List<CartItem> get items => _items;

  CartProvider() {
    _auth.authStateChanges().listen((User? user) async { // Marked callback as async
      if (user != null) {
        await _loadCartFromFirestore(); // Await the call
      } else {
        _items = [];
        notifyListeners();
      }
    });
  }

  Future<void> _loadCartFromFirestore() async {
    final user = _auth.currentUser;
    if (user == null) return;

    try {
      final cartDoc = await _firestore.collection('carts').doc(user.uid).get();
      if (cartDoc.exists) {
        final data = cartDoc.data();
        if (data != null && data['items'] != null) {
          _items = (data['items'] as List)
              .map((itemJson) => CartItem.fromJson(itemJson))
              .toList();
        } else {
          _items = [];
        }
      } else {
        _items = [];
      }
      notifyListeners();
    } catch (e) {
      print('Error loading cart from Firestore: $e');
    }
  }

  Future<void> _saveCartToFirestore() async {
    final user = _auth.currentUser;
    if (user == null) return;

    try {
      await _firestore.collection('carts').doc(user.uid).set({
        'items': _items.map((item) => item.toJson()).toList(),
      });
    } catch (e) {
      print('Error saving cart to Firestore: $e');
    }
  }

  Future<void> addItem(MenuItem menuItem, String shopName) async {
    final existingItemIndex = _items.indexWhere(
        (item) => item.menuItem.name == menuItem.name && item.shopName == shopName);

    if (existingItemIndex >= 0) {
      _items[existingItemIndex].quantity++;
    } else {
      _items.add(CartItem(menuItem: menuItem, shopName: shopName));
    }
    notifyListeners();
    await _saveCartToFirestore();
  }

  Future<void> decrementItem(String itemName, String shopName) async {
    final existingItemIndex = _items.indexWhere(
        (item) => item.menuItem.name == itemName && item.shopName == shopName);

    if (existingItemIndex >= 0) {
      if (_items[existingItemIndex].quantity > 1) {
        _items[existingItemIndex].quantity--;
      } else {
        _items.removeAt(existingItemIndex);
      }
      notifyListeners();
      await _saveCartToFirestore();
    }
  }

  Future<void> removeItem(String itemName, String shopName) async {
    _items.removeWhere(
        (item) => item.menuItem.name == itemName && item.shopName == shopName);
    notifyListeners();
    await _saveCartToFirestore();
  }

  double get totalAmount {
    double total = 0.0;
    for (var item in _items) {
      total += item.menuItem.price * item.quantity;
    }
    return total;
  }

  int get itemCount {
    int count = 0;
    for (var item in _items) {
      count += item.quantity;
    }
    return count;
  }

  Future<void> clearCart() async {
    _items.clear();
    notifyListeners();
    await _saveCartToFirestore();
  }
}