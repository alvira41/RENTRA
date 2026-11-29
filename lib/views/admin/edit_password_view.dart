import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../../core/config/supabase_config.dart';
import '../../core/constants/app_colors.dart';
import '../widgets/rentra_scaffold.dart';

class EditPasswordView extends StatefulWidget {
  const EditPasswordView({super.key});
  @override
  State<EditPasswordView> createState() => _EditPasswordViewState();
}

class _EditPasswordViewState extends State<EditPasswordView> {
  final _formKey = GlobalKey<FormState>();
  final _lamaC = TextEditingController();
  final _baruC = TextEditingController();
  final _konfirmC = TextEditingController();
  bool _hideLama = true, _hideBaru = true, _hideKonfirm = true;
  bool _loading = false;

  @override
  void dispose() {
    _lamaC.dispose();
    _baruC.dispose();
    _konfirmC.dispose();
    super.dispose();
  }

  Future<void> _confirm() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _loading = true);
    try {
      final auth = SupabaseConfig.client.auth;
      final email = auth.currentUser?.email;
      if (email == null) {
        throw const AuthException('Sesi login tidak ditemukan');
      }

      await auth.signInWithPassword(email: email, password: _lamaC.text.trim());
      await auth.updateUser(UserAttributes(password: _baruC.text.trim()));
      await auth.signOut();
      await auth.signInWithPassword(email: email, password: _baruC.text.trim());

      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Password $email berhasil diubah')),
      );
      Navigator.pop(context);
    } on AuthException catch (e) {
      if (!mounted) return;
      final pesan =
          e.message.toLowerCase().contains('invalid login') ||
              e.message.toLowerCase().contains('invalid credentials')
          ? 'Password lama salah'
          : e.message;
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('Gagal: $pesan')));
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('Gagal: $e')));
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  Widget _field({
    required String hint,
    required TextEditingController controller,
    required bool hidden,
    required VoidCallback onToggle,
    String? Function(String?)? validator,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: TextFormField(
        controller: controller,
        obscureText: hidden,
        validator: validator,
        style: const TextStyle(color: AppColors.buttonText, fontSize: 12),
        decoration: InputDecoration(
          hintText: hint,
          hintStyle: const TextStyle(color: AppColors.buttonText, fontSize: 12),
          isDense: true,
          filled: true,
          fillColor: const Color(0xFFD3D6E0),
          contentPadding: const EdgeInsets.symmetric(
            horizontal: 10,
            vertical: 10,
          ),
          errorStyle: const TextStyle(fontSize: 10),
          border: const OutlineInputBorder(
            borderRadius: BorderRadius.all(Radius.circular(6)),
            borderSide: BorderSide.none,
          ),
          enabledBorder: const OutlineInputBorder(
            borderRadius: BorderRadius.all(Radius.circular(6)),
            borderSide: BorderSide.none,
          ),
          focusedBorder: const OutlineInputBorder(
            borderRadius: BorderRadius.all(Radius.circular(6)),
            borderSide: BorderSide.none,
          ),
          suffixIcon: GestureDetector(
            onTap: onToggle,
            child: Icon(
              hidden ? Icons.visibility_off : Icons.visibility,
              color: AppColors.buttonText,
              size: 14,
            ),
          ),
        ),
      ),
    );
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
                    const Text(
                      'EDIT PASSWORD',
                      style: TextStyle(
                        color: AppColors.textPrimary,
                        fontSize: 16,
                        fontWeight: FontWeight.w700,
                        letterSpacing: 0.3,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 14),
                Expanded(
                  child: Align(
                    alignment: Alignment.topCenter,
                    child: GlassCard(
                      padding: const EdgeInsets.all(10),
                      child: Form(
                        key: _formKey,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text(
                              'Masukkan password lama, lalu buat password baru.',
                              style: TextStyle(
                                color: AppColors.textPrimary,
                                fontSize: 11,
                              ),
                            ),
                            const SizedBox(height: 14),
                            _field(
                              hint: 'Password Lama',
                              controller: _lamaC,
                              hidden: _hideLama,
                              onToggle: () =>
                                  setState(() => _hideLama = !_hideLama),
                              validator: (v) => (v == null || v.isEmpty)
                                  ? 'Wajib diisi'
                                  : null,
                            ),
                            _field(
                              hint: 'Password Baru',
                              controller: _baruC,
                              hidden: _hideBaru,
                              onToggle: () =>
                                  setState(() => _hideBaru = !_hideBaru),
                              validator: (v) => (v == null || v.length < 6)
                                  ? 'Minimal 6 karakter'
                                  : null,
                            ),
                            _field(
                              hint: 'Konfirmasi Password Baru',
                              controller: _konfirmC,
                              hidden: _hideKonfirm,
                              onToggle: () =>
                                  setState(() => _hideKonfirm = !_hideKonfirm),
                              validator: (v) => v != _baruC.text
                                  ? 'Password tidak sama'
                                  : null,
                            ),
                            const SizedBox(height: 6),
                            Align(
                              alignment: Alignment.centerRight,
                              child: SizedBox(
                                height: 34,
                                child: OutlinedButton(
                                  onPressed: _loading ? null : _confirm,
                                  style: OutlinedButton.styleFrom(
                                    backgroundColor: const Color(
                                      0xFF4F6FB8,
                                    ).withAlpha(50),
                                    side: const BorderSide(
                                      color: Color(0xFF4F6FB8),
                                    ),
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 14,
                                    ),
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(16),
                                    ),
                                  ),
                                  child: _loading
                                      ? const SizedBox(
                                          width: 10,
                                          height: 10,
                                          child: CircularProgressIndicator(
                                            strokeWidth: 1.5,
                                          ),
                                        )
                                      : const Text(
                                          'Confirm',
                                          style: TextStyle(
                                            color: Color(0xFF4F6FB8),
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
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
