import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'dart:convert';
import '../models/favorite_route.dart';
import '../models/bus_line.dart';

class FavoritesProvider extends ChangeNotifier {
  List<FavoriteRoute> _favorites = [];
  List<FavoriteRoute> get favorites => List.unmodifiable(_favorites);

  FavoritesProvider() {
    _load();
  }

  Future<void> _load() async {
    final p = await SharedPreferences.getInstance();
    final raw = p.getString('favorites');
    if (raw != null) {
      final list = jsonDecode(raw) as List;
      _favorites = list.map((e) => FavoriteRoute.fromMap(e)).toList();
      notifyListeners();
    }
  }

  Future<void> _save() async {
    final p = await SharedPreferences.getInstance();
    await p.setString('favorites', jsonEncode(_favorites.map((e) => e.toMap()).toList()));
  }

  bool isFavorite(String id) => _favorites.any((f) => f.id == id);

  Future<void> toggleFavorite(BusLine line) async {
    if (isFavorite(line.id)) {
      _favorites.removeWhere((f) => f.id == line.id);
    } else {
      _favorites.add(FavoriteRoute(
        id: line.id, lineNumber: line.lineNumber,
        origin: line.origin, destination: line.destination,
        estimatedTime: line.estimatedTime,
        hasWheelchairAccess: line.hasWheelchairAccess,
      ));
    }
    await _save();
    notifyListeners();
  }

  Future<void> removeFavorite(String id) async {
    _favorites.removeWhere((f) => f.id == id);
    await _save();
    notifyListeners();
  }
}
