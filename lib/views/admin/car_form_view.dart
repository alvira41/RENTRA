import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../controllers/base_controller.dart';
import '../../controllers/katalog_controller.dart';
import '../../core/constants/app_colors.dart';
import '../../core/controllers/app_controllers.dart';
import '../../core/utils/image_picker_helper.dart';
import '../../core/routes/app_routes.dart';
import '../widgets/add_options_dialog.dart';
import '../widgets/admin_bottom_bar.dart';
import '../widgets/rentra_scaffold.dart';

class CarFormView extends StatefulWidget {
  const CarFormView({super.key, this.isEdit = false, this.idMobil});

  final bool isEdit;
  final int? idMobil;

  @override
  State<CarFormView> createState() => _CarFormViewState();
}

class _CarFormViewState extends State<CarFormView> {
  late final KatalogController _katalog;
  late final TextEditingController _namaController;
  late final TextEditingController _stokController;
  late final TextEditingController _priceController;
  late final TextEditingController _dendaController;
  late final TextEditingController _nopolController;

  String? _idKategori;
  String? _idJenis;
  UploadFile? _foto;
  bool _loading = false;

  @override
  void initState() {
    super.initState();
    _katalog = AppControllers.of(context).katalog;
    _namaController = TextEditingController();
    _stokController = TextEditingController(text: '1');
    _priceController = TextEditingController();
    _dendaController = TextEditingController();
    _nopolController = TextEditingController();
    WidgetsBinding.instance.addPostFrameCallback((_) => _muat());
  }

  String? _categoryIdOf(dynamic value) {
    if (value == null) return null;
    if (value is num) return value.toInt().toString();
    final text = value.toString().trim();
    return text.isEmpty ? null : text;
  }

  Future<void> _muat({bool dariTombol = false}) async {
    final categoriesLoaded = await _katalog.loadCategories();
    await _katalog.loadJenisMobil();
    if (!mounted) return;
    if (!categoriesLoaded) {
      _showMessage(_katalog.errorMessage ?? 'Gagal memuat kategori');
    } else if (dariTombol) {
      _showMessage(
        _katalog.categories.isEmpty
            ? 'Tidak ada kategori di tabel category'
            : '${_katalog.categories.length} kategori berhasil dimuat',
      );
    }
    if (widget.isEdit && widget.idMobil != null) {
      final mobil = await _katalog.getKatalogById(widget.idMobil!);
      if (mobil == null || !mounted) return;
      _namaController.text = mobil['nama_mobil']?.toString() ?? '';
      _priceController.text = (mobil['price'] as num?)?.toString() ?? '';
      final denda = mobil['denda_per_jam'] as num?;
      _dendaController.text = denda == null || denda <= 0
          ? ''
          : denda.toString();
      _stokController.text = (mobil['total_stock'] as num?)?.toString() ?? '1';
      _nopolController.text = mobil['no_polisi']?.toString() ?? '';
      _idKategori = _categoryIdOf(mobil['id_category']);
      _idJenis = _categoryIdOf(mobil['id_jenis']);
    }
    final ids = _katalog.categories
        .map(_categoryIdOf)
        .whereType<String>()
        .toList();
    if (_idKategori != null && !ids.contains(_idKategori)) {
      _idKategori = null;
    }
    final jenisIds = _katalog.jenisMobil
        .map(_categoryIdOf)
        .whereType<String>()
        .toList();
    if (_idJenis != null && !jenisIds.contains(_idJenis)) {
      _idJenis = null;
    }
    if (mounted) setState(() {});
  }

  @override
  void dispose() {
    _namaController.dispose();
    _stokController.dispose();
    _priceController.dispose();
    _dendaController.dispose();
    _nopolController.dispose();
    super.dispose();
  }

  void _showMessage(String message) {
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(SnackBar(content: Text(message)));
  }

  Future<void> _onSave() async {
    FocusScope.of(context).unfocus();

    final nama = _namaController.text.trim();
    final harga = num.tryParse(_priceController.text.trim());
    final stok = int.tryParse(_stokController.text.trim());
    final kategori = int.tryParse(_idKategori ?? '');
    final jenis = int.tryParse(_idJenis ?? '');
    final nopol = _nopolController.text.trim();
    final dendaInput = _dendaController.text.trim();
    final denda = dendaInput.isEmpty ? null : num.tryParse(dendaInput);

    if (nama.isEmpty ||
        harga == null ||
        harga <= 0 ||
        stok == null ||
        stok < 0) {
      _showMessage('Lengkapi data mobil terlebih dahulu');
      return;
    }
    if (dendaInput.isNotEmpty && (denda == null || denda < 0)) {
      _showMessage('Denda per jam tidak valid');
      return;
    }
    if (kategori == null) {
      _showMessage('Pilih kategori mobil terlebih dahulu');
      return;
    }
    if (jenis == null) {
      _showMessage('Pilih jenis mobil terlebih dahulu');
      return;
    }
    if (nopol.isEmpty) {
      _showMessage('Nomor polisi wajib diisi');
      return;
    }

    setState(() => _loading = true);
    final bool ok;
    if (widget.isEdit && widget.idMobil != null) {
      ok = await _katalog.updateKatalog(
        widget.idMobil!,
        idCategory: kategori,
        idJenis: jenis,
        namaMobil: nama,
        noPolisi: nopol,
        price: harga,
        totalStock: stok,
        dendaPerJam: denda ?? (harga / 24),
        fotoBaru: _foto,
      );
    } else {
      ok = await _katalog.addKatalog(
        idCategory: kategori,
        idJenis: jenis,
        namaMobil: nama,
        noPolisi: nopol,
        price: harga,
        totalStock: stok,
        dendaPerJam: denda ?? (harga / 24),
        foto: _foto,
      );
    }
    if (!mounted) return;
    setState(() => _loading = false);

    if (!ok) {
      _showMessage(_katalog.errorMessage ?? 'Data mobil gagal disimpan');
      return;
    }
    _showMessage(
      widget.isEdit ? 'Data mobil diperbarui' : 'Mobil berhasil ditambahkan',
    );
    Navigator.of(
      context,
    ).pushNamedAndRemoveUntil(AppRoutes.adminDashboard, (route) => false);
  }

  Future<void> _pilihFoto() async {
    final file = await pickUploadFile();
    if (file == null) return;
    setState(() => _foto = file);
  }

  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.of(context).size.width;
    final sidePadding = width * 0.06;
    final kategoriRows = _katalog.categories
        .where((k) => _categoryIdOf(k['id_category']) != null)
        .toList();
    final jenisRows = _katalog.jenisMobil
        .where((j) => _categoryIdOf(j['id_jenis']) != null)
        .toList();

    return Scaffold(
      backgroundColor: AppColors.background,
      bottomNavigationBar: AdminBottomBar(
        currentIndex: widget.isEdit ? -1 : 2,
        onAddTap: () => showAddOptionsDialog(context),
      ),
      body: RentraBackground(
        child: SafeArea(
          bottom: false,
          child: Padding(
            padding: EdgeInsets.fromLTRB(sidePadding, 16, sidePadding, 12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Image.asset(
                      'assets/images/logo.png',
                      width: width * 0.3,
                      fit: BoxFit.contain,
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 14,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: const Color(0xFF1D3157),
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(color: const Color(0xFF4F6FB8)),
                      ),
                      child: const Text(
                        'Admin',
                        style: TextStyle(
                          color: AppColors.textPrimary,
                          fontSize: 10,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 18),
                Row(
                  children: [
                    GestureDetector(
                      onTap: () => Navigator.maybePop(context),
                      child: const Padding(
                        padding: EdgeInsets.only(right: 10),
                        child: Icon(
                          Icons.arrow_back_ios_new,
                          color: AppColors.textPrimary,
                          size: 16,
                        ),
                      ),
                    ),
                    Text(
                      widget.isEdit ? 'Edit Data Mobil' : 'TAMBAH MOBIL BARU',
                      style: const TextStyle(
                        color: AppColors.textPrimary,
                        fontSize: 16,
                        fontWeight: FontWeight.w700,
                        letterSpacing: 0.3,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                Expanded(
                  child: SingleChildScrollView(
                    child: GlassCard(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const SizedBox(height: 4),
                          const _SectionTitle('Unggah Foto Mobil'),
                          const SizedBox(height: 6),
                          Center(
                            child: GestureDetector(
                              onTap: _pilihFoto,
                              child: Container(
                                width: 84,
                                height: 64,
                                decoration: BoxDecoration(
                                  color: const Color(0x14FFFFFF),
                                  borderRadius: BorderRadius.circular(6),
                                  border: Border.all(
                                    color: const Color(0x4DFFFFFF),
                                  ),
                                ),
                                child: _foto == null
                                    ? const Icon(
                                        Icons.add_photo_alternate_outlined,
                                        color: AppColors.textPrimary,
                                        size: 28,
                                      )
                                    : Padding(
                                        padding: const EdgeInsets.all(6),
                                        child: Center(
                                          child: Text(
                                            _foto!.name,
                                            maxLines: 3,
                                            overflow: TextOverflow.ellipsis,
                                            textAlign: TextAlign.center,
                                            style: const TextStyle(
                                              color: AppColors.textPrimary,
                                              fontSize: 9,
                                            ),
                                          ),
                                        ),
                                      ),
                              ),
                            ),
                          ),
                          const SizedBox(height: 16),
                          const _SectionTitle('Informasi Mobil'),
                          const SizedBox(height: 8),
                          _LabeledField(
                            label: 'Nama Mobil',
                            child: _FormInput(controller: _namaController),
                          ),
                          const SizedBox(height: 12),
                          _LabeledField(
                            label: 'Nomor Polisi',
                            child: _FormInput(controller: _nopolController),
                          ),
                          const SizedBox(height: 12),
                          _LabeledField(
                            label: 'Jenis Mobil',
                            child: _DropdownBox(
                              value: _idJenis,
                              items: [
                                for (final j in jenisRows)
                                  _categoryIdOf(j['id_jenis'])!,
                              ],
                              labels: {
                                for (final j in jenisRows)
                                  _categoryIdOf(j['id_jenis'])!:
                                      j['nama_jenis']?.toString() ?? '-',
                              },
                              onChanged: (v) => setState(() => _idJenis = v),
                              onRefresh: () => _muat(dariTombol: true),
                              emptyText: 'Belum ada jenis mobil',
                              hintText: 'Pilih jenis mobil',
                            ),
                          ),
                          const SizedBox(height: 12),
                          _LabeledField(
                            label: 'Kategori',
                            child: _DropdownBox(
                              value: _idKategori,
                              items: [
                                for (final k in kategoriRows)
                                  _categoryIdOf(k['id_category'])!,
                              ],
                              labels: {
                                for (final k in kategoriRows)
                                  _categoryIdOf(k['id_category'])!:
                                      k['nama']?.toString() ?? '-',
                              },
                              onChanged: (v) => setState(() => _idKategori = v),
                              onRefresh: () => _muat(dariTombol: true),
                            ),
                          ),
                          const SizedBox(height: 16),
                          const _SectionTitle('Harga dan Stok'),
                          const SizedBox(height: 8),
                          Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Expanded(
                                child: _LabeledField(
                                  label: 'Harga Sewa / Hari',
                                  child: _FormInput(
                                    controller: _priceController,
                                    keyboardType: TextInputType.number,
                                    formatters: [
                                      FilteringTextInputFormatter.digitsOnly,
                                    ],
                                    prefixText: 'Rp ',
                                  ),
                                ),
                              ),
                              const SizedBox(width: 10),
                              Expanded(
                                child: _LabeledField(
                                  label: 'Total Stok',
                                  child: _FormInput(
                                    controller: _stokController,
                                    keyboardType: TextInputType.number,
                                    formatters: [
                                      FilteringTextInputFormatter.digitsOnly,
                                    ],
                                  ),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 12),
                          _LabeledField(
                            label: 'Denda / Jam (kosong = harga sewa / 24)',
                            child: _FormInput(
                              controller: _dendaController,
                              keyboardType: TextInputType.number,
                              formatters: [
                                FilteringTextInputFormatter.digitsOnly,
                              ],
                              prefixText: 'Rp ',
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 10),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    _PillButton(
                      label: 'Cancel',
                      fill: const Color(0x32EF4444),
                      border: const Color(0xFFEF4444),
                      textColor: AppColors.textPrimary,
                      onTap: () => Navigator.of(context).pop(),
                    ),
                    _PillButton(
                      label: _loading ? 'Menyimpan...' : 'Save',
                      fill: const Color(0x324F6FB8),
                      border: const Color(0xFF4F6FB8),
                      textColor: AppColors.textPrimary,
                      onTap: _loading ? null : _onSave,
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _SectionTitle extends StatelessWidget {
  const _SectionTitle(this.text);

  final String text;

  @override
  Widget build(BuildContext context) {
    return Text(
      text,
      style: const TextStyle(
        color: AppColors.textPrimary,
        fontSize: 11,
        fontWeight: FontWeight.w700,
      ),
    );
  }
}

class _FieldLabel extends StatelessWidget {
  const _FieldLabel(this.text);

  final String text;

  @override
  Widget build(BuildContext context) {
    return Text(
      text,
      style: const TextStyle(color: AppColors.textSecondary, fontSize: 10),
    );
  }
}

class _LabeledField extends StatelessWidget {
  const _LabeledField({required this.label, required this.child});

  final String label;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [_FieldLabel(label), const SizedBox(height: 4), child],
    );
  }
}

class _FormInput extends StatelessWidget {
  const _FormInput({
    required this.controller,
    this.keyboardType,
    this.formatters,
    this.prefixText,
  });

  final TextEditingController controller;
  final TextInputType? keyboardType;
  final List<TextInputFormatter>? formatters;
  final String? prefixText;

  @override
  Widget build(BuildContext context) {
    final border = OutlineInputBorder(
      borderRadius: BorderRadius.circular(4),
      borderSide: const BorderSide(color: Color(0x4DFFFFFF)),
    );

    return TextField(
      controller: controller,
      keyboardType: keyboardType,
      inputFormatters: formatters,
      maxLines: 1,
      style: const TextStyle(color: AppColors.textPrimary, fontSize: 11),
      decoration: InputDecoration(
        isDense: true,
        filled: true,
        fillColor: const Color(0x14FFFFFF),
        prefixText: prefixText,
        prefixStyle: const TextStyle(
          color: AppColors.textPrimary,
          fontSize: 11,
        ),
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 10,
          vertical: 10,
        ),
        border: border,
        enabledBorder: border,
        focusedBorder: border.copyWith(
          borderSide: const BorderSide(color: Color(0xFFFFFFFF)),
        ),
      ),
    );
  }
}

class _DropdownBox extends StatelessWidget {
  const _DropdownBox({
    required this.value,
    required this.items,
    required this.onChanged,
    this.labels,
    this.onRefresh,
    this.emptyText = 'Belum ada kategori',
    this.hintText = 'Pilih kategori',
  });

  final String? value;
  final List<String> items;
  final Map<String, String>? labels;
  final ValueChanged<String?> onChanged;
  final Future<void> Function()? onRefresh;
  final String emptyText;
  final String hintText;

  @override
  Widget build(BuildContext context) {
    final decoration = BoxDecoration(
      color: const Color(0x14FFFFFF),
      borderRadius: BorderRadius.circular(4),
      border: Border.all(color: const Color(0x4DFFFFFF)),
    );

    if (items.isEmpty) {
      return Container(
        height: 38,
        padding: const EdgeInsets.symmetric(horizontal: 10),
        decoration: decoration,
        child: Row(
          children: [
            Expanded(
              child: Text(
                emptyText,
                style: const TextStyle(
                  color: AppColors.textSecondary,
                  fontSize: 11,
                ),
              ),
            ),
            if (onRefresh != null)
              IconButton(
                icon: const Icon(
                  Icons.refresh,
                  color: AppColors.textPrimary,
                  size: 16,
                ),
                onPressed: () => onRefresh!(),
                padding: EdgeInsets.zero,
                constraints: const BoxConstraints(minWidth: 32, minHeight: 38),
                tooltip: 'Muat ulang kategori',
              ),
          ],
        ),
      );
    }

    return Container(
      height: 38,
      padding: const EdgeInsets.symmetric(horizontal: 10),
      decoration: decoration,
      child: Row(
        children: [
          Expanded(
            child: DropdownButtonHideUnderline(
              child: DropdownButton<String>(
                value: value,
                isExpanded: true,
                hint: Text(
                  hintText,
                  style: const TextStyle(
                    color: AppColors.textSecondary,
                    fontSize: 11,
                  ),
                ),
                dropdownColor: const Color(0xFF111B2E),
                icon: const Icon(
                  Icons.keyboard_arrow_down_rounded,
                  color: AppColors.textPrimary,
                  size: 18,
                ),
                style: const TextStyle(
                  color: AppColors.textPrimary,
                  fontSize: 11,
                ),
                items: items
                    .map(
                      (item) => DropdownMenuItem<String>(
                        value: item,
                        child: Text(labels?[item] ?? item),
                      ),
                    )
                    .toList(),
                onChanged: onChanged,
              ),
            ),
          ),
          if (onRefresh != null)
            IconButton(
              icon: const Icon(
                Icons.refresh,
                color: AppColors.textPrimary,
                size: 16,
              ),
              onPressed: () => onRefresh!(),
              padding: EdgeInsets.zero,
              constraints: const BoxConstraints(minWidth: 32, minHeight: 38),
              tooltip: 'Muat ulang kategori',
            ),
        ],
      ),
    );
  }
}

class _PillButton extends StatelessWidget {
  const _PillButton({
    required this.label,
    required this.fill,
    required this.border,
    required this.textColor,
    required this.onTap,
  });

  final String label;
  final Color fill;
  final Color border;
  final Color textColor;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Opacity(
        opacity: onTap == null ? 0.4 : 1,
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
          decoration: BoxDecoration(
            color: fill,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: border),
          ),
          child: Text(
            label,
            style: TextStyle(
              color: textColor,
              fontSize: 10,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
      ),
    );
  }
}
