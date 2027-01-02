/// Kata kunci dan halaman yang diminta ke server.
class ActivityQuery {
  const ActivityQuery({
    this.isSeller,
    this.search = '',
    this.limit = 10,
    this.offset = 0,
  });

  /// null = semua, false = pembeli, true = penjual.
  final bool? isSeller;

  /// Potongan judul yang dicari; kosong = tanpa pencarian.
  final String search;
  final int limit;
  final int offset;
}
