class DendaModel {
  final int idDenda;
  final int idOrderDetails;
  final DateTime tanggalKembaliSeharusnya;
  final DateTime? tanggalKembaliAktual;
  final int keterlambatanJam;
  final double dendaPerJam;
  final double totalDenda;

  DendaModel({
    required this.idDenda,
    required this.idOrderDetails,
    required this.tanggalKembaliSeharusnya,
    this.tanggalKembaliAktual,
    required this.keterlambatanJam,
    required this.dendaPerJam,
    required this.totalDenda,
  });

  factory DendaModel.fromJson(Map<String, dynamic> json) {
    final jam = json['keterlambatan_jam'] as num?;
    final perJam = json['denda_per_jam'] as num?;
    final hari = json['keterlambatan_hari'] as num?;
    final perHari = json['denda_per_hari'] as num?;
    return DendaModel(
      idDenda: json['id_denda'],
      idOrderDetails: json['id_order_details'],
      tanggalKembaliSeharusnya:
          DateTime.parse(json['tanggal_kembali_seharusnya']),
      tanggalKembaliAktual:
          json['tanggal_kembali_aktual'] != null
              ? DateTime.parse(json['tanggal_kembali_aktual'])
              : null,
      keterlambatanJam: jam?.toInt() ?? ((hari?.toInt() ?? 0) * 24),
      dendaPerJam: perJam?.toDouble() ?? ((perHari?.toDouble() ?? 0) / 24),
      totalDenda: (json['total_denda'] as num).toDouble(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id_denda': idDenda,
      'id_order_details': idOrderDetails,
      'tanggal_kembali_seharusnya':
          tanggalKembaliSeharusnya.toIso8601String(),
      'tanggal_kembali_aktual':
          tanggalKembaliAktual?.toIso8601String(),
      'keterlambatan_jam': keterlambatanJam,
      'denda_per_jam': dendaPerJam,
      'total_denda': totalDenda,
    };
  }
}
