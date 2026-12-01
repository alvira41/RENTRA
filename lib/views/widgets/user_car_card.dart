import 'package:flutter/material.dart';
import '../../core/constants/app_colors.dart';
import 'mitra_mobil_card.dart';
import 'rentra_scaffold.dart';

class UserCarCard extends StatelessWidget {
  const UserCarCard({super.key, required this.mobil, required this.onPesan});

  final MitraMobilData mobil;
  final VoidCallback? onPesan;

  Widget _line(String label, String value) {
    final isi = value.trim();
    if (isi.isEmpty || isi == '-') return const SizedBox.shrink();
    return Text(
      '$label : $isi',
      maxLines: 1,
      overflow: TextOverflow.ellipsis,
      style: const TextStyle(
        color: AppColors.textPrimary,
        fontSize: 9,
        height: 1.4,
      ),
    );
  }

  Widget _gambarCadangan() => Image.asset(
        'assets/images/car1.png',
        fit: BoxFit.cover,
        errorBuilder: (context, error, stackTrace) =>
            Container(color: const Color(0xFF1F2937)),
      );

  @override
  Widget build(BuildContext context) {
    final imageWidth = MediaQuery.of(context).size.width * 0.26;

    return GlassCard(
      padding: const EdgeInsets.all(10),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: imageWidth,
            child: Column(
              children: [
                ClipRRect(
                  borderRadius: BorderRadius.circular(8),
                  child: AspectRatio(
                    aspectRatio: 1.5,
                    child: (mobil.foto == null || mobil.foto!.isEmpty)
                        ? _gambarCadangan()
                        : Image.network(
                            mobil.foto!,
                            fit: BoxFit.cover,
                            errorBuilder: (context, error, stackTrace) =>
                                _gambarCadangan(),
                          ),
                  ),
                ),
                const SizedBox(height: 6),
                StatusBadge(mobil.status, expand: true),
                const SizedBox(height: 6),
                GestureDetector(
                  onTap: onPesan,
                  child: Opacity(
                    opacity: onPesan == null ? 0.4 : 1,
                    child: Container(
                      width: double.infinity,
                      padding: const EdgeInsets.symmetric(
                        horizontal: 14,
                        vertical: 6,
                      ),
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        color: const Color(0xFF4F6FB8).withAlpha(50),
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(color: const Color(0xFF4F6FB8)),
                      ),
                      child: const Text(
                        'Pesan',
                        style: TextStyle(
                          color: AppColors.textPrimary,
                          fontSize: 10,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  mobil.nama,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    color: AppColors.textPrimary,
                    fontSize: 11,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 4),
                _line('Jenis Mobil', mobil.jenis),
                _line('Nomor Polisi', mobil.nopol),
                _line('Kategori', mobil.kategori),
                const SizedBox(height: 4),
                const Text(
                  'Harga tidak termasuk BBM',
                  style: TextStyle(color: AppColors.textSecondary, fontSize: 8),
                ),
                Text(
                  '${rupiah(mobil.harga)} / hari',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    color: AppColors.textPrimary,
                    fontSize: 11,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
