import 'package:flutter/foundation.dart';
import 'package:medicare_app/core/api/api_error.dart';
import 'package:medicare_app/core/api/paged.dart';

class PagedController<T> extends ChangeNotifier {
  PagedController(this._fetch);

  final Future<Paged<T>> Function(int page) _fetch;
  final List<T> items = [];
  int total = 0;
  bool hasMore = false;
  bool loading = true;
  bool loadingMore = false;
  String? error;
  int _page = 0;
  int _seq = 0;
  bool _disposed = false;

  Future<void> reload() async {
    final seq = ++_seq;
    loading = true;
    error = null;
    _notify();
    try {
      final page = await _fetch(0);
      if (seq != _seq) return;
      items
        ..clear()
        ..addAll(page.content);
      total = page.totalElements;
      hasMore = page.hasMore;
      _page = 0;
    } on ApiError catch (e) {
      if (seq != _seq) return;
      items.clear();
      error = e.message;
    }
    loading = false;
    _notify();
  }

  Future<void> loadMore() async {
    if (loadingMore || !hasMore) return;
    final seq = _seq;
    loadingMore = true;
    _notify();
    try {
      final page = await _fetch(_page + 1);
      if (seq == _seq) {
        items.addAll(page.content);
        hasMore = page.hasMore;
        _page = page.page;
      }
    } finally {
      loadingMore = false;
      _notify();
    }
  }

  void _notify() {
    if (!_disposed) notifyListeners();
  }

  @override
  void dispose() {
    _disposed = true;
    super.dispose();
  }
}
