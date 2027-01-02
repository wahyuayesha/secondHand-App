import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:get/get.dart';

import '../../domain/entities/activity.dart';
import '../../domain/entities/activity_query.dart';
import '../../domain/usecases/get_activities.dart';

/// Data tab Koleksi, dimuat per halaman saat digulir.
class CollectionController extends GetxController {
  CollectionController(this._getActivities);
  final GetActivities _getActivities;

  static const pageSize = 10;

  final searchField = TextEditingController();
  final items = <Activity>[].obs;
  final search = ''.obs;
  final filter = RxnBool(); // null = semua, false = pembeli, true = penjual
  final isLoading = false.obs;
  final hasMore = true.obs;
  final errorMessage = RxnString();

  // Naik setiap daftar dimulai ulang, supaya respons lama diabaikan.
  int _generation = 0;
  int _offset = 0;
  Timer? _debounce;

  /// Dipanggil saat tab Koleksi dibuka: filter sesuai asal, tanpa kata kunci.
  void open(bool? value) {
    _debounce?.cancel();
    searchField.clear();
    search.value = '';
    filter.value = value;
    items.clear();
    reload();
  }

  /// Ganti filter tanpa membuang kata kunci yang sedang diketik.
  void changeFilter(bool? value) {
    if (filter.value == value) return;
    _debounce?.cancel();
    search.value = searchField.text.trim();
    filter.value = value;
    items.clear();
    reload();
  }

  /// Tunggu pengguna berhenti mengetik sebelum memanggil server.
  void onSearchChanged(String text) {
    _debounce?.cancel();
    _debounce = Timer(const Duration(milliseconds: 400), () {
      final value = text.trim();
      if (value == search.value) return;
      search.value = value;
      items.clear();
      reload();
    });
  }

  void clearSearch() {
    searchField.clear();
    onSearchChanged('');
  }

  /// Mulai lagi dari halaman pertama.
  Future<void> reload() {
    _generation++;
    _offset = 0;
    hasMore.value = true;
    isLoading.value = false;
    errorMessage.value = null;
    return loadMore();
  }

  Future<void> loadMore() async {
    if (isLoading.value || !hasMore.value) return;
    final generation = _generation;
    final offset = _offset;
    isLoading.value = true;
    errorMessage.value = null;

    final result = await _getActivities(
      ActivityQuery(
        isSeller: filter.value,
        search: search.value,
        limit: pageSize,
        offset: offset,
      ),
    );
    if (generation != _generation) return;

    result.fold((failure) => errorMessage.value = failure.message, (page) {
      if (offset == 0) {
        items.assignAll(page);
      } else {
        final ids = {for (final item in items) item.id};
        items.addAll(page.where((item) => !ids.contains(item.id)));
      }
      _offset = offset + page.length;
      hasMore.value = page.length == pageSize;
    });
    isLoading.value = false;
  }

  @override
  void onClose() {
    _debounce?.cancel();
    searchField.dispose();
    super.onClose();
  }
}
