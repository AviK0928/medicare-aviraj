import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

class CartLine {
  CartLine({
    required this.medicineId,
    required this.name,
    required this.price,
    required this.qty,
  });

  factory CartLine.fromJson(Map<String, dynamic> json) => CartLine(
    medicineId: json['medicineId'] as int,
    name: json['name'] as String,
    price: (json['price'] as num).toDouble(),
    qty: json['qty'] as int,
  );

  final int medicineId;
  final String name;
  final double price;
  int qty;

  double get lineTotal => price * qty;

  Map<String, dynamic> toJson() => {
    'medicineId': medicineId,
    'name': name,
    'price': price,
    'qty': qty,
  };
}

class CartProvider extends ChangeNotifier {
  static const maxQty = 100;

  int? _userId;
  final List<CartLine> _lines = [];
  int? _prescriptionId;

  List<CartLine> get lines => List.unmodifiable(_lines);
  int? get prescriptionId => _prescriptionId;
  bool get isEmpty => _lines.isEmpty;
  int get count => _lines.fold(0, (sum, l) => sum + l.qty);
  double get total => _lines.fold(0.0, (sum, l) => sum + l.lineTotal);

  int qtyOf(int medicineId) => _find(medicineId)?.qty ?? 0;

  Future<void> bind(int? userId) async {
    if (userId == _userId) return;
    _userId = userId;
    _lines.clear();
    _prescriptionId = null;
    notifyListeners();
    if (userId == null) return;
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_key(userId));
    if (raw == null || userId != _userId) return;
    try {
      final data = jsonDecode(raw) as Map<String, dynamic>;
      _prescriptionId = data['prescriptionId'] as int?;
      _lines.addAll([
        for (final e in data['lines'] as List)
          CartLine.fromJson(e as Map<String, dynamic>),
      ]);
    } catch (_) {
      _lines.clear();
      _prescriptionId = null;
    }
    notifyListeners();
  }

  void add(int medicineId, String name, double price) {
    final line = _find(medicineId);
    if (line == null) {
      _lines.add(
        CartLine(medicineId: medicineId, name: name, price: price, qty: 1),
      );
    } else if (line.qty < maxQty) {
      line.qty++;
    }
    _changed();
  }

  void setQty(int medicineId, int qty) {
    if (qty <= 0) return remove(medicineId);
    final line = _find(medicineId);
    if (line == null) return;
    line.qty = qty.clamp(1, maxQty);
    _changed();
  }

  void remove(int medicineId) {
    _lines.removeWhere((l) => l.medicineId == medicineId);
    if (_lines.isEmpty) _prescriptionId = null;
    _changed();
  }

  void replaceWith(List<CartLine> lines, {int? prescriptionId}) {
    _lines
      ..clear()
      ..addAll(lines);
    _prescriptionId = prescriptionId;
    _changed();
  }

  void unlinkPrescription() {
    _prescriptionId = null;
    _changed();
  }

  void clear() {
    _lines.clear();
    _prescriptionId = null;
    _changed();
  }

  CartLine? _find(int medicineId) {
    for (final l in _lines) {
      if (l.medicineId == medicineId) return l;
    }
    return null;
  }

  void _changed() {
    notifyListeners();
    _save();
  }

  Future<void> _save() async {
    final id = _userId;
    if (id == null) return;
    final prefs = await SharedPreferences.getInstance();
    if (_lines.isEmpty) {
      await prefs.remove(_key(id));
      return;
    }
    await prefs.setString(
      _key(id),
      jsonEncode({
        'prescriptionId': _prescriptionId,
        'lines': [for (final l in _lines) l.toJson()],
      }),
    );
  }

  static String _key(int userId) => 'cart_$userId';
}
