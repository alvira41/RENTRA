import 'package:flutter/material.dart';
import '../../controllers/base_controller.dart';
import '../../core/constants/app_colors.dart';
import '../../core/utils/image_picker_helper.dart';
import '../widgets/mitra_mobil_card.dart';
import '../widgets/rentra_scaffold.dart';

class PaymentView extends StatefulWidget {
  const PaymentView({super.key});

  @override
  State<PaymentView> createState() => _PaymentViewState();
}

class _PaymentViewState extends State<PaymentView> {
  UploadFile? _bukti;

  Future<void> _pilihBukti() async {
    final file = await pickUploadFile();
    if (file == null) return;
    setState(() => _bukti = file);
  }

  void _confirm() {
    if (_bukti == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Unggah bukti pembayaran dulu')),
      );
      return;
    }
    Navigator.pop(context, _bukti);
  }

  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.of(context).size.width;
    final side = width * 0.06;

    return Scaffold(
      backgroundColor: AppColors.background,
      body: RentraBackground(
        child: SafeArea(
          child: Padding(
            padding: EdgeInsets.fromLTRB(side, 16, side, 16),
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
                        'User',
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
                    const Text(
                      'PAYMENT',
                      style: TextStyle(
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
                    child: Column(
                      children: [
                        const SizedBox(height: 16),
                        Container(
                          padding: const EdgeInsets.all(10),
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(14),
                          ),
                          child: SizedBox(
                            width: width * 0.5,
                            height: width * 0.5,
                            child: Image.asset(
                              'assets/images/qris.png',
                              fit: BoxFit.contain,
                            ),
                          ),
                        ),
                        const SizedBox(height: 8),
                        const Text(
                          'Scan QR Code untuk melakukan pembayaran',
                          style: TextStyle(
                            color: AppColors.textSecondary,
                            fontSize: 9,
                          ),
                        ),
                        const SizedBox(height: 28),
                        const Text(
                          'Upload Bukti Pembayaran',
                          style: TextStyle(
                            color: AppColors.textPrimary,
                            fontSize: 11,
                            fontWeight: FontWeight.w700,
                            letterSpacing: 0.3,
                          ),
                        ),
                        const SizedBox(height: 12),
                        GestureDetector(
                          onTap: _pilihBukti,
                          child: Container(
                            width: double.infinity,
                            height: 120,
                            decoration: BoxDecoration(
                              color: const Color(0x26FFFFFF),
                              borderRadius: BorderRadius.circular(14),
                              border: Border.all(
                                color: _bukti != null
                                    ? const Color(0xFF4ADE80)
                                    : const Color(0x80FFFFFF),
                              ),
                            ),
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Icon(
                                  _bukti != null
                                      ? Icons.check_circle_outline
                                      : Icons.add_a_photo_outlined,
                                  size: 38,
                                  color: _bukti != null
                                      ? const Color(0xFF4ADE80)
                                      : AppColors.textPrimary,
                                ),
                                const SizedBox(height: 6),
                                Text(
                                  _bukti?.name ?? 'Klik untuk unggah foto',
                                  style: const TextStyle(
                                    color: AppColors.textPrimary,
                                    fontSize: 10,
                                  ),
                                ),
                                if (_bukti != null)
                                  const Padding(
                                    padding: EdgeInsets.only(top: 2),
                                    child: Text(
                                      'Ketuk untuk mengganti',
                                      style: TextStyle(
                                        color: AppColors.textSecondary,
                                        fontSize: 8,
                                      ),
                                    ),
                                  ),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 10),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    SmallButton(
                      label: 'Cancel',
                      color: const Color(0xFFEF4444),
                      onTap: () => Navigator.pop(context, false),
                    ),
                    SmallButton(label: 'Confirm', onTap: _confirm),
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
