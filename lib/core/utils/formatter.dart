/// Helper format tampilan & konversi data. Tanpa package tambahan.
class Formatter {
  /// Relasi Supabase bisa berupa List atau Map tunggal.
  static List<Map<String, dynamic>> rows(dynamic value) {
    if (value is List) {
      return value
          .whereType<Map>()
          .map((e) => Map<String, dynamic>.from(e))
          .toList();
    }
    if (value is Map) return [Map<String, dynamic>.from(value)];
    return <Map<String, dynamic>>[];
  }

  /// Ambil satu baris relasi dari Map atau List.
  static Map<String, dynamic>? map(dynamic value) {
    if (value is Map) return Map<String, dynamic>.from(value);
    if (value is List && value.isNotEmpty && value.first is Map) {
      return Map<String, dynamic>.from(value.first as Map);
    }
    return null;
  }

  /// 1500000 -> "Rp 1.500.000"
  static String rupiah(num? value) {
    final n = (value ?? 0).round();
    final s = n.abs().toString();
    final buf = StringBuffer();
    for (var i = 0; i < s.length; i++) {
      if (i > 0 && (s.length - i) % 3 == 0) buf.write('.');
      buf.write(s[i]);
    }
    return '${n < 0 ? '-' : ''}Rp $buf';
  }

  static const _bulan = [
    'Jan', 'Feb', 'Mar', 'Apr', 'Mei', 'Jun',
    'Jul', 'Agu', 'Sep', 'Okt', 'Nov', 'Des'
  ];

  /// DateTime -> "10 Nov 2026"
  static String tanggal(DateTime? d) =>
      d == null ? '-' : '${d.day} ${_bulan[d.month - 1]} ${d.year}';

  /// DateTime -> "10 Nov 2026, 14:30"
  static String tanggalJam(DateTime? d) {
    if (d == null) return '-';
    final jam = d.hour.toString().padLeft(2, '0');
    final menit = d.minute.toString().padLeft(2, '0');
    return '${tanggal(d)}, $jam:$menit';
  }

  /// "2026-11-10" -> "10 Nov 2026"
  static String tanggalDariString(String? iso) =>
      tanggal(iso == null ? null : DateTime.tryParse(iso));

  /// DateTime -> "2026-11-10" (format yang diterima database)
  static String isoDate(DateTime d) =>
      '${d.year.toString().padLeft(4, '0')}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';

  /// DateTime -> "2026-11-10T14:30:00" (tanggal + jam, tanpa zona waktu).
  static String isoDateTime(DateTime d) {
    final jam = d.hour.toString().padLeft(2, '0');
    final menit = d.minute.toString().padLeft(2, '0');
    final detik = d.second.toString().padLeft(2, '0');
    return '${isoDate(d)}T$jam:$menit:$detik';
  }

  /// Jumlah jam keterlambatan, dibulatkan ke atas (tiap jam berjalan dihitung).
  static int jamTerlambat(DateTime seharusnya, DateTime aktual) {
    final menit = aktual.difference(seharusnya).inMinutes;
    if (menit <= 0) return 0;
    return (menit / 60).ceil();
  }

  /// Jumlah hari sewa (minimal 1) berdasarkan tanggal, abaikan jam.
  static int jumlahHari(DateTime pinjam, DateTime kembali) {
    final a = DateTime(pinjam.year, pinjam.month, pinjam.day);
    final b = DateTime(kembali.year, kembali.month, kembali.day);
    final d = b.difference(a).inDays;
    return d < 1 ? 1 : d;
  }

  /// 'pending' -> 'Menunggu', dst. Untuk label status order.
  static String statusOrder(String? s) => switch (s) {
        'pending' => 'Menunggu',
        'confirmed' => 'Dikonfirmasi',
        'rejected' => 'Ditolak',
        'ongoing' => 'Sedang Disewa',
        'completed' => 'Selesai',
        'cancelled' => 'Dibatalkan',
        _ => s ?? '-',
      };

  static String statusSupply(String? s) => switch (s) {
        'pending' => 'Menunggu',
        'approved' => 'Disetujui',
        'rejected' => 'Ditolak',
        'returned' => 'Dikembalikan',
        _ => s ?? '-',
      };
}