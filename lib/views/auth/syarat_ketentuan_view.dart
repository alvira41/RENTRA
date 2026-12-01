import 'package:flutter/material.dart';
import '../../core/constants/app_colors.dart';
import '../widgets/rentra_scaffold.dart';
import 'register_view.dart';

class SyaratKetentuanView extends StatefulWidget {
  const SyaratKetentuanView({super.key});

  @override
  State<SyaratKetentuanView> createState() => _SyaratKetentuanViewState();
}

class _SyaratKetentuanViewState extends State<SyaratKetentuanView> {
  bool _setuju = false;

  void _konfirmasi() {
    if (!_setuju) return;
    Navigator.of(context).pushReplacement(
      MaterialPageRoute(builder: (_) => const RegisterView()),
    );
  }

  @override
  Widget build(BuildContext context) {
    return RentraScaffold(
      title: 'SYARAT & KETENTUAN',
      bottom: _aksi(),
      child: _isi(),
    );
  }

  Widget _isi() {
    return SingleChildScrollView(
      padding: const EdgeInsets.only(bottom: 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'PERSETUJUAN DAN SYARAT KETENTUAN PENGGUNA RENTRA',
            style: TextStyle(
              color: AppColors.textPrimary,
              fontSize: 13,
              fontWeight: FontWeight.w700,
              height: 1.4,
            ),
          ),
          const SizedBox(height: 8),
          const Text(
            'Sebelum melakukan registrasi dan menggunakan layanan RENTRA, '
            'pengguna diwajibkan membaca serta menyetujui ketentuan berikut:',
            style: TextStyle(
              color: AppColors.textSecondary,
              fontSize: 10,
              height: 1.5,
            ),
          ),
          const SizedBox(height: 14),
          _bagian('1. Identitas dan Verifikasi Pengguna', const [
            'Pengguna bersedia mengunggah identitas pribadi yang masih berlaku (KTP/SIM) untuk keperluan verifikasi data.',
            'Pengguna wajib memberikan informasi pribadi yang benar, lengkap, dan dapat dipertanggungjawabkan.',
            'Pengguna bertanggung jawab atas keamanan akun dan tidak diperkenankan menyalahgunakan akun untuk kepentingan pihak lain.',
          ]),
          _bagian('2. Pembayaran Sewa', const [
            'Pengguna bersedia melakukan pembayaran di muka melalui metode QRIS yang tersedia di aplikasi.',
            'Pengguna wajib memastikan nominal pembayaran sesuai dengan total biaya sewa yang ditampilkan.',
            'Pemesanan hanya dapat diproses setelah pembayaran berhasil diverifikasi oleh pihak RENTRA.',
            'Pengguna wajib menyimpan bukti pembayaran apabila diperlukan untuk proses verifikasi.',
          ]),
          _bagian('3. Keterlambatan Pengembalian', const [
            'Pengguna wajib mengembalikan kendaraan sesuai tanggal dan waktu yang telah disepakati.',
            'Apabila terjadi keterlambatan pengembalian, pengguna bersedia membayar denda sesuai ketentuan tarif keterlambatan yang berlaku.',
            'Pengguna wajib menghubungi pihak RENTRA apabila terdapat kendala yang menyebabkan keterlambatan pengembalian.',
          ]),
          _bagian('4. Tanggung Jawab Penggunaan Kendaraan', const [
            'Pengguna bertanggung jawab menjaga kondisi kendaraan selama masa penyewaan.',
            'Pengguna wajib mengembalikan kendaraan dalam kondisi yang sesuai dengan kondisi awal saat kendaraan diterima, dengan memperhatikan pemakaian normal.',
            'Pengguna bertanggung jawab atas kerusakan kendaraan yang disebabkan oleh kelalaian atau penyalahgunaan selama masa penyewaan.',
            'Pengguna dilarang menggunakan kendaraan untuk tindakan melanggar hukum atau kegiatan yang membahayakan.',
          ]),
          _bagian('5. Pembatalan dan Pengembalian Dana', const [
            'Pengguna memahami bahwa pembatalan pesanan mengikuti kebijakan pembatalan yang berlaku di RENTRA.',
            'Pengembalian dana, apabila memenuhi ketentuan, akan diproses sesuai kebijakan yang berlaku.',
            'Pengguna wajib memastikan kembali detail pemesanan sebelum melakukan pembayaran.',
          ]),
          _bagian('6. Ketentuan Tambahan', const [
            'Pengguna wajib menggunakan kendaraan sesuai peruntukannya dan tidak diperkenankan memindahtangankan kendaraan kepada pihak lain tanpa persetujuan RENTRA.',
            'Pengguna wajib memiliki SIM yang masih berlaku dan sesuai dengan jenis kendaraan yang disewa.',
            'Pengguna bersedia mengikuti seluruh prosedur pengambilan dan pengembalian kendaraan yang ditetapkan oleh RENTRA.',
            'RENTRA berhak menolak atau membatalkan pemesanan apabila ditemukan data yang tidak valid atau indikasi penyalahgunaan layanan.',
          ]),
          _bagian('7. Pernyataan Persetujuan', const [
            'Saya telah membaca dan memahami seluruh syarat dan ketentuan RENTRA.',
            'Saya bersedia mematuhi seluruh ketentuan yang telah ditetapkan.',
            'Saya memahami bahwa pelanggaran terhadap ketentuan dapat mengakibatkan pembatalan pesanan atau konsekuensi sesuai kebijakan RENTRA.',
          ], pembuka: 'Dengan mencentang kotak persetujuan, pengguna menyatakan bahwa:'),
          const SizedBox(height: 4),
          const Text(
            'Persetujuan ini menjadi bagian dari proses registrasi dan penggunaan layanan RENTRA.',
            style: TextStyle(
              color: AppColors.textSecondary,
              fontSize: 10,
              fontStyle: FontStyle.italic,
              height: 1.5,
            ),
          ),
        ],
      ),
    );
  }

  Widget _aksi() {
    return SizedBox(
      width: double.infinity,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: () => setState(() => _setuju = !_setuju),
            child: Row(
              children: [
                Container(
                  width: 20,
                  height: 20,
                  decoration: BoxDecoration(
                    color: _setuju ? AppColors.button : Colors.transparent,
                    borderRadius: BorderRadius.circular(4),
                    border: Border.all(
                      color: _setuju
                          ? AppColors.button
                          : const Color(0x80FFFFFF),
                    ),
                  ),
                  child: _setuju
                      ? const Icon(
                          Icons.check,
                          size: 14,
                          color: AppColors.buttonText,
                        )
                      : null,
                ),
                const SizedBox(width: 10),
                const Expanded(
                  child: Text(
                    'Saya telah membaca dan menyetujui Syarat & Ketentuan RENTRA',
                    style: TextStyle(
                      color: AppColors.textPrimary,
                      fontSize: 10,
                      height: 1.3,
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: SizedBox(
                  height: 38,
                  child: OutlinedButton(
                    onPressed: () => Navigator.of(context).maybePop(),
                    style: OutlinedButton.styleFrom(
                      foregroundColor: const Color(0xFFEF4444),
                      side: const BorderSide(color: Color(0xFFEF4444)),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(10),
                      ),
                    ),
                    child: const Text('Cancel'),
                  ),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: SizedBox(
                  height: 38,
                  child: ElevatedButton(
                    onPressed: _setuju ? _konfirmasi : null,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.textPrimary,
                      foregroundColor: AppColors.buttonText,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(10),
                      ),
                    ),
                    child: const Text('Confirm'),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _bagian(String judul, List<String> isi, {String? pembuka}) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            judul,
            style: const TextStyle(
              color: AppColors.textPrimary,
              fontSize: 11,
              fontWeight: FontWeight.w700,
            ),
          ),
          if (pembuka != null) ...[
            const SizedBox(height: 4),
            Text(
              pembuka,
              style: const TextStyle(
                color: AppColors.textSecondary,
                fontSize: 10,
                height: 1.5,
              ),
            ),
          ],
          const SizedBox(height: 4),
          for (final teks in isi)
            Padding(
              padding: const EdgeInsets.only(bottom: 4),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    '•  ',
                    style: TextStyle(
                      color: AppColors.textSecondary,
                      fontSize: 10,
                      height: 1.5,
                    ),
                  ),
                  Expanded(
                    child: Text(
                      teks,
                      style: const TextStyle(
                        color: AppColors.textSecondary,
                        fontSize: 10,
                        height: 1.5,
                      ),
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
