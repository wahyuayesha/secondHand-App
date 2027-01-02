import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:loading_animation_widget/loading_animation_widget.dart';

import '../../../../core/constants/app_colors.dart';
import '../../domain/entities/activity.dart';
import '../controllers/collection_controller.dart';
import '../widgets/status_badge.dart';

/// Isi tab Koleksi: semua aktivitas, bisa difilter dan diurutkan.
class CollectionView extends GetView<CollectionController> {
  const CollectionView({super.key});

  static const _months = [
    'Jan', 'Feb', 'Mar', 'Apr', 'Mei', 'Jun', //
    'Jul', 'Agu', 'Sep', 'Okt', 'Nov', 'Des',
  ];

  String _date(DateTime? d) =>
      d == null ? '' : '${d.day} ${_months[d.month - 1]} ${d.year}';

  @override
  Widget build(BuildContext context) {
    final padding = MediaQuery.paddingOf(context);

    return ColoredBox(
      color: AppColors.surface,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Container(
            padding: EdgeInsets.fromLTRB(24, padding.top + 20, 24, 20),
            decoration: const BoxDecoration(
              color: AppColors.primary,
              borderRadius: BorderRadius.vertical(bottom: Radius.circular(32)),
            ),
            child: const Text(
              'Koleksi',
              textAlign: TextAlign.center,
              style: TextStyle(
                color: AppColors.white,
                fontSize: 22,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 12, 20, 0),
            child: _searchField(),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 8, 20, 0),
            child: Obx(
              () => Wrap(
                spacing: 8,
                children: [
                  _chip('Semua', null, controller.filter.value),
                  _chip('Pembeli', false, controller.filter.value),
                  _chip('Penjual', true, controller.filter.value),
                ],
              ),
            ),
          ),
          Expanded(
            child: RefreshIndicator(
              onRefresh: controller.reload,
              child: Obx(() {
                // salin di sini supaya Obx memantau perubahan daftar
                final items = controller.items.toList();
                final error = controller.errorMessage.value;
                final loading = controller.isLoading.value;
                final hasMore = controller.hasMore.value;

                return ListView.builder(
                  // posisi gulir kembali ke atas saat filter/kata kunci diganti
                  key: ValueKey((
                    controller.filter.value,
                    controller.search.value,
                  )),
                  keyboardDismissBehavior:
                      ScrollViewKeyboardDismissBehavior.onDrag,
                  physics: const AlwaysScrollableScrollPhysics(),
                  padding: EdgeInsets.fromLTRB(
                    20,
                    12,
                    20,
                    130 + padding.bottom,
                  ),
                  itemCount: items.length + 1,
                  itemBuilder: (context, index) => index < items.length
                      ? _tile(items[index])
                      : _footer(
                          isEmpty: items.isEmpty,
                          error: error,
                          loading: loading,
                          hasMore: hasMore,
                        ),
                );
              }),
            ),
          ),
        ],
      ),
    );
  }

  /// Baris terakhir. Saat ikut dibangun (mendekati layar), muat halaman lanjut.
  Widget _footer({
    required bool isEmpty,
    required String? error,
    required bool loading,
    required bool hasMore,
  }) {
    if (error != null) {
      return Column(
        children: [
          Text(error, textAlign: TextAlign.center),
          TextButton(
            onPressed: controller.loadMore,
            child: const Text('Coba lagi'),
          ),
        ],
      );
    }

    if (hasMore) {
      if (!loading) {
        WidgetsBinding.instance.addPostFrameCallback(
          (_) => controller.loadMore(),
        );
      }
      return Padding(
        padding: const EdgeInsets.symmetric(vertical: 12),
        child: Center(
          child: LoadingAnimationWidget.staggeredDotsWave(
            color: AppColors.primary,
            size: 32,
          ),
        ),
      );
    }

    if (isEmpty) {
      return Padding(
        padding: const EdgeInsets.only(top: 48),
        child: Text(
          controller.search.value.isEmpty
              ? 'Belum ada aktivitas'
              : 'Judul tidak ditemukan',
          textAlign: TextAlign.center,
        ),
      );
    }

    return const SizedBox.shrink();
  }

  Widget _chip(String label, bool? value, bool? current) {
    final selected = current == value;

    return ChoiceChip(
      label: Text(label),
      selected: selected,
      showCheckmark: false,
      selectedColor: AppColors.primary,
      backgroundColor: AppColors.white,
      labelStyle: TextStyle(
        fontSize: 12,
        color: selected ? AppColors.white : AppColors.textPrimary,
      ),
      onSelected: (_) => controller.changeFilter(value),
    );
  }

  Widget _searchField() {
    return TextField(
      controller: controller.searchField,
      onChanged: controller.onSearchChanged,
      textInputAction: TextInputAction.search,
      onTapOutside: (_) => FocusManager.instance.primaryFocus?.unfocus(),
      style: const TextStyle(fontSize: 13),
      decoration: InputDecoration(
        hintText: 'Cari judul',
        isDense: true,
        filled: true,
        fillColor: AppColors.white,
        prefixIcon: const Icon(Icons.search, color: AppColors.hint),
        suffixIcon: ValueListenableBuilder(
          valueListenable: controller.searchField,
          builder: (_, value, _) => value.text.isEmpty
              ? const SizedBox.shrink()
              : IconButton(
                  tooltip: 'Hapus pencarian',
                  icon: const Icon(Icons.close, size: 18),
                  onPressed: controller.clearSearch,
                ),
        ),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: BorderSide.none,
        ),
      ),
    );
  }

  Widget _tile(Activity item) {
    const placeholder = ColoredBox(
      color: AppColors.tile,
      child: Icon(Icons.image_outlined, color: AppColors.hint),
    );

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: const [
          BoxShadow(color: AppColors.shadowSoft, blurRadius: 10),
        ],
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(10),
            child: SizedBox.square(
              dimension: 76,
              child: item.imageUrl == null
                  ? placeholder
                  : Image.network(
                      item.imageUrl!,
                      fit: BoxFit.cover,
                      errorBuilder: (_, _, _) => placeholder,
                    ),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  item.title,
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  '${item.isSeller ? 'Penjual' : 'Pembeli'}  •  ${_date(item.createdAt)}',
                  style: const TextStyle(
                    fontSize: 10,
                    color: AppColors.textSecondary,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  item.description,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(fontSize: 11, color: AppColors.hint),
                ),
                const SizedBox(height: 8),
                StatusBadge(isDone: item.isDone),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
