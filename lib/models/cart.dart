// Copyright 2019 The Flutter team. All rights reserved.
// Use of this source code is governed by a BSD-style license that can be
// found in the LICENSE file.

import 'package:flutter/foundation.dart';
import 'package:teori6/models/catalog.dart';
import 'package:shared_preferences/shared_preferences.dart';

class CartModel extends ChangeNotifier {
  static const _cartItemsKey = 'cart_items';

  /// The private field backing [catalog].
  late CatalogModel _catalog;

  /// Internal, private state of the cart. Stores the ids of each item.
  final List<int> _itemIds = [];

  bool _isLoaded = false;

  /// The current catalog. Used to construct items from numeric ids.
  CatalogModel get catalog => _catalog;

  bool get isLoaded => _isLoaded;

  set catalog(CatalogModel newCatalog) {
    _catalog = newCatalog;
    // Notify listeners, in case the new catalog provides information
    // different from the previous one. For example, availability of an item
    // might have changed.
    notifyListeners();
  }

  /// List of items in the cart.
  List<Item> get items =>
      _itemIds.map((id) => _catalog.getById(id)).toList();

  /// The current total price of all items.
  int get totalPrice =>
      items.fold(0, (total, current) => total + current.price);

  /// Adds [item] to cart. This is the only way to modify the cart from outside.
  void add(Item item) {
    _itemIds.add(item.id);
    _saveCartToPrefs();
    // This line tells [Model] that it should rebuild the widgets that
    // depend on it.
    notifyListeners();
  }

  void remove(Item item) {
    _itemIds.remove(item.id);
    _saveCartToPrefs();
    // Don't forget to tell dependent widgets to rebuild _every time_
    // you change the model.
    notifyListeners();
  }

  Future<void> _saveCartToPrefs() async {
    final prefs = await SharedPreferences.getInstance();
    final itemIdsAsString = _itemIds.map((id) => id.toString()).toList();
    await prefs.setStringList(_cartItemsKey, itemIdsAsString);
  }

  Future<void> loadCartFromPrefs() async {
    final prefs = await SharedPreferences.getInstance();
    final itemIdsAsString = prefs.getStringList(_cartItemsKey);

    if (itemIdsAsString != null) {
      _itemIds.clear();
      _itemIds.addAll(itemIdsAsString.map((id) => int.parse(id)));
    }

    _isLoaded = true;
    notifyListeners();
  }
}