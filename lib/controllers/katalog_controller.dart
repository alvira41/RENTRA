import '../services/katalog_service.dart';
import '../services/storage_service.dart';
import 'auth_controller.dart';
import 'base_controller.dart';

/// Kategori, katalog mobil, dan katalog mitra.
class KatalogController extends BaseController {
  final KatalogService _service;
  final StorageService _storage;
  final AuthController _auth;
  KatalogController({
    KatalogService? service,
    StorageService? storage,
    AuthController? auth,
  }) : _service = service ?? KatalogService(),
       _storage = storage ?? StorageService(),
       _auth = auth ?? AuthController();

  List<Map<String, dynamic>> categories = [];
  List<Map<String, dynamic>> jenisMobil = [];
  List<Map<String, dynamic>> katalog = [];
  List<Map<String, dynamic>> katalogMitra = [];

  // ---------- JENIS MOBIL ----------
  Future<bool> loadJenisMobil({int? idCategory}) => run(
    () async =>
        jenisMobil = await _service.getJenisMobil(idCategory: idCategory),
  );

  Future<bool> addJenisMobil(String name, {int? idCategory}) {
    if (name.trim().isEmpty)
      return Future.value(setError('Nama jenis mobil wajib diisi'));
    if (idCategory == null)
      return Future.value(setError('Kategori jenis mobil wajib dipilih'));
    return run(() async {
      await _service.addJenisMobil(name, idCategory: idCategory);
      jenisMobil = await _service.getJenisMobil();
    });
  }

  Future<bool> updateJenisMobil(int idJenis, String name, {int? idCategory}) {
    if (name.trim().isEmpty)
      return Future.value(setError('Nama jenis mobil wajib diisi'));
    if (idCategory == null)
      return Future.value(setError('Kategori jenis mobil wajib dipilih'));
    return run(() async {
      await _service.updateJenisMobil(idJenis, name, idCategory: idCategory);
      jenisMobil = await _service.getJenisMobil();
    });
  }

  Future<bool> deleteJenisMobil(int idJenis) => run(() async {
    await _service.deleteJenisMobil(idJenis);
    jenisMobil = await _service.getJenisMobil();
  });

  // ---------- CATEGORY ----------
  Future<bool> loadCategories() =>
      run(() async => categories = await _service.getCategories());

  Future<bool> addCategory(String name) {
    if (name.trim().isEmpty)
      return Future.value(setError('Nama kategori wajib diisi'));
    return run(() async {
      await _service.addCategory(name);
      categories = await _service.getCategories();
    });
  }

  Future<bool> updateCategory(int idCategory, String name) {
    if (name.trim().isEmpty)
      return Future.value(setError('Nama kategori wajib diisi'));
    return run(() async {
      await _service.updateCategory(idCategory, name);
      categories = await _service.getCategories();
    });
  }

  Future<bool> deleteCategory(int idCategory) => run(() async {
    await _service.deleteCategory(idCategory);
    categories = await _service.getCategories();
  });

  // ---------- KATALOG ----------
  /// Semua role boleh (termasuk sebelum login). Filter opsional.
  Future<bool> loadKatalog({int? idCategory, int? idJenis, String? search}) =>
      run(
        () async => katalog = await _service.getKatalog(
          idCategory: idCategory,
          idJenis: idJenis,
          search: search,
        ),
      );

  /// Satu mobil untuk halaman detail.
  Future<Map<String, dynamic>?> getKatalogById(int idMobil) async {
    Map<String, dynamic>? result;
    await run(() async => result = await _service.getKatalogById(idMobil));
    return result;
  }

  /// Admin: tambah mobil. [foto] opsional; kalau ada akan diunggah dulu.
  Future<bool> addKatalog({
    required int idCategory,
    required String namaMobil,
    required num price,
    required int totalStock,
    int? idJenis,
    String? noPolisi,
    num? dendaPerJam,
    UploadFile? foto,
  }) {
    if (namaMobil.trim().isEmpty)
      return Future.value(setError('Nama mobil wajib diisi'));
    if (price <= 0) return Future.value(setError('Harga harus lebih dari 0'));
    if (totalStock < 0)
      return Future.value(setError('Stok tidak boleh negatif'));
    if (dendaPerJam != null && dendaPerJam < 0) {
      return Future.value(setError('Denda per jam tidak boleh negatif'));
    }
    return run(() async {
      final nopol = noPolisi?.trim() ?? '';
      if (nopol.isNotEmpty && await _service.isNoPolisiUsed(nopol)) {
        throw AppException('Nomor polisi $nopol sudah terdaftar');
      }
      final url = foto == null
          ? null
          : await _storage.uploadKatalogImage(foto.bytes, foto.name);
      await _service.addKatalog(
        idCategory: idCategory,
        namaMobil: namaMobil,
        price: price,
        totalStock: totalStock,
        idJenis: idJenis,
        noPolisi: noPolisi,
        dendaPerJam: dendaPerJam,
        image: url,
      );
      katalog = await _service.getKatalog();
    });
  }

  /// Admin: ubah mobil. Isi hanya field yang berubah.
  Future<bool> updateKatalog(
    int idMobil, {
    int? idCategory,
    String? namaMobil,
    num? price,
    int? totalStock,
    int? idJenis,
    String? noPolisi,
    num? dendaPerJam,
    UploadFile? fotoBaru,
  }) {
    if (dendaPerJam != null && dendaPerJam < 0) {
      return Future.value(setError('Denda per jam tidak boleh negatif'));
    }
    return run(() async {
      final nopol = noPolisi?.trim() ?? '';
      if (nopol.isNotEmpty &&
          await _service.isNoPolisiUsed(nopol, excludeIdMobil: idMobil)) {
        throw AppException('Nomor polisi $nopol sudah terdaftar');
      }
      final data = <String, dynamic>{
        'id_category': ?idCategory,
        'id_jenis': ?idJenis,
        'nama_mobil': ?namaMobil?.trim(),
        'no_polisi': ?noPolisi?.trim().toUpperCase(),
        'price': ?price,
        'denda_per_jam': ?dendaPerJam,
        'total_stock': ?totalStock,
        if (fotoBaru != null)
          'image': await _storage.uploadKatalogImage(
            fotoBaru.bytes,
            fotoBaru.name,
          ),
      };
      if (data.isNotEmpty) await _service.updateKatalog(idMobil, data);
      katalog = await _service.getKatalog();
    });
  }

  Future<bool> deleteKatalog(int idMobil) => run(() async {
    await _service.deleteKatalog(idMobil);
    katalog = await _service.getKatalog();
  });

  // ---------- KATALOG MITRA ----------
  String get _idMitraSaya {
    final id = _auth.idMitra;
    if (id == null) throw AppException('Profil mitra belum tersedia');
    return id;
  }

  /// Admin: kosongkan [idMitra] untuk semua mitra. Mitra: otomatis hanya miliknya.
  Future<bool> loadKatalogMitra({String? idMitra}) {
    final filter = idMitra ?? (_auth.isMitra ? _auth.idMitra : null);
    return run(
      () async =>
          katalogMitra = await _service.getKatalogMitra(idMitra: filter),
    );
  }

  /// Mitra menambah mobilnya sendiri.
  Future<bool> addKatalogMitra({
    required String namaMobilMitra,
    required int totalStockMitra,
    int? idCategoryMitra,
    String? noPolisiMitra,
    UploadFile? foto,
  }) {
    if (namaMobilMitra.trim().isEmpty)
      return Future.value(setError('Nama mobil wajib diisi'));
    return run(() async {
      final uid = _auth.uid!;
      final idMitra = _idMitraSaya;
      final nopol = noPolisiMitra?.trim() ?? '';
      if (nopol.isNotEmpty && await _service.isNoPolisiUsed(nopol)) {
        throw AppException('Nomor polisi $nopol sudah terdaftar');
      }
      final url = foto == null
          ? null
          : await _storage.uploadKatalogMitraImage(uid, foto.bytes, foto.name);
      await _service.addKatalogMitra(
        idMitra: idMitra,
        namaMobilMitra: namaMobilMitra,
        totalStockMitra: totalStockMitra,
        idCategoryMitra: idCategoryMitra,
        noPolisiMitra: noPolisiMitra,
        imageMitra: url,
      );
      katalogMitra = await _service.getKatalogMitra(idMitra: idMitra);
    });
  }

  Future<bool> updateKatalogMitra(
    int idMobilMitra, {
    String? namaMobilMitra,
    int? totalStockMitra,
    int? idCategoryMitra,
    String? noPolisiMitra,
    UploadFile? fotoBaru,
  }) => run(() async {
    final uid = _auth.uid!;
    final idMitra = _idMitraSaya;
    final nopol = noPolisiMitra?.trim() ?? '';
    if (nopol.isNotEmpty &&
        await _service.isNoPolisiUsed(
          nopol,
          excludeIdMobilMitra: idMobilMitra,
        )) {
      throw AppException('Nomor polisi $nopol sudah terdaftar');
    }
    final data = <String, dynamic>{
      'nama_mobil_mitra': ?namaMobilMitra?.trim(),
      'no_polisi_mitra': ?noPolisiMitra?.trim().toUpperCase(),
      'total_stock_mitra': ?totalStockMitra,
      'id_category_mitra': ?idCategoryMitra,
      if (fotoBaru != null)
        'image_mitra': await _storage.uploadKatalogMitraImage(
          uid,
          fotoBaru.bytes,
          fotoBaru.name,
        ),
    };
    if (data.isNotEmpty) await _service.updateKatalogMitra(idMobilMitra, data);
    katalogMitra = await _service.getKatalogMitra(idMitra: idMitra);
  });

  Future<bool> deleteKatalogMitra(int idMobilMitra) => run(() async {
    await _service.deleteKatalogMitra(idMobilMitra);
    katalogMitra = await _service.getKatalogMitra(idMitra: _idMitraSaya);
  });
}
