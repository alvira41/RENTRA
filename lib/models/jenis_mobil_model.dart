class JenisMobilModel {
  final int idJenis;
  final String namaJenis;
  final int? idCategory;
  final String? namaCategory;

  JenisMobilModel({
    required this.idJenis,
    required this.namaJenis,
    this.idCategory,
    this.namaCategory,
  });

  factory JenisMobilModel.fromJson(Map<String, dynamic> json) {
    final categoryData = json['category'];

    String? categoryName;
    if (categoryData is Map<String, dynamic>) {
      categoryName = categoryData['nama']?.toString();
    } else if (categoryData is List && categoryData.isNotEmpty) {
      categoryName = categoryData.first['nama']?.toString();
    }

    return JenisMobilModel(
      idJenis: (json['id_jenis'] as num).toInt(),
      namaJenis: json['nama_jenis']?.toString() ?? '',
      idCategory: (json['id_category'] as num?)?.toInt(),
      namaCategory: categoryName,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id_jenis': idJenis,
      'nama_jenis': namaJenis,
      'id_category': idCategory,
    };
  }
}
