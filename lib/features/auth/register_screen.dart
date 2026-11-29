import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../core/theme/app_colors.dart';
import '../../core/utils/departemen.dart';
import '../../core/utils/format.dart';
import '../../core/widgets/app_widgets.dart';
import '../../services/auth_service.dart';

/// Layar 2 · Register — "Buat Akun".
class RegisterScreen extends StatefulWidget {
  const RegisterScreen({super.key});

  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  final _form = GlobalKey<FormState>();
  final _nama = TextEditingController();
  final _nrp = TextEditingController();
  final _email = TextEditingController();
  final _wa = TextEditingController();
  final _password = TextEditingController();
  String? _departemen;
  bool _loading = false;

  @override
  void dispose() {
    for (final c in [_nama, _nrp, _email, _wa, _password]) {
      c.dispose();
    }
    super.dispose();
  }

  Future<void> _daftar() async {
    if (!_form.currentState!.validate()) return;
    setState(() => _loading = true);
    try {
      final langsungMasuk = await AuthService.daftar(
        nama: _nama.text,
        nrp: _nrp.text,
        departemen: _departemen!,
        email: _email.text,
        noWhatsapp: bersihkanNomorWa(_wa.text),
        password: _password.text,
      );
      if (!mounted) return;
      if (langsungMasuk) {
        Navigator.of(context).popUntil((r) => r.isFirst);
      } else {
        showSnack(context,
            'Akun dibuat. Cek email untuk konfirmasi, lalu masuk.');
        Navigator.of(context).pop();
      }
    } on AuthException catch (e) {
      if (mounted) showSnack(context, e.message, error: true);
    } catch (e) {
      if (mounted) showSnack(context, 'Gagal mendaftar: $e', error: true);
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: SingleChildScrollView(
          child: ResponsiveBody(
            maxWidth: 480,
            child: Form(
              key: _form,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const BackTitle(title: 'Buat Akun'),
                  const SizedBox(height: 14),
                  const Text(
                    'Daftar untuk melapor dan mengurus KTM di lingkungan kampus.',
                    style: TextStyle(color: AppColors.teksSekunder, height: 1.4),
                  ),
                  const SizedBox(height: 16),
                  LabeledField(
                    label: 'Nama lengkap',
                    child: TextFormField(
                      controller: _nama,
                      textCapitalization: TextCapitalization.words,
                      decoration: const InputDecoration(
                          hintText: 'Nama sesuai KTM',
                          prefixIcon: Icon(Icons.person_outline)),
                      validator: wajib,
                    ),
                  ),
                  LabeledField(
                    label: 'NRP',
                    child: TextFormField(
                      controller: _nrp,
                      keyboardType: TextInputType.number,
                      decoration: const InputDecoration(
                          hintText: '5026231xxx',
                          prefixIcon: Icon(Icons.badge_outlined)),
                      validator: validasiNrp,
                    ),
                  ),
                  LabeledField(
                    label: 'Departemen',
                    child: DropdownButtonFormField<String>(
                      initialValue: _departemen,
                      isExpanded: true,
                      style: const TextStyle(fontSize: 14, color: AppColors.teksUtama),
                      hint: const Text('Pilih departemen'),
                      items: [
                        for (final d in daftarDepartemen)
                          DropdownMenuItem(value: d, child: Text(d)),
                      ],
                      onChanged: (v) => setState(() => _departemen = v),
                      validator: (v) => v == null ? 'Pilih departemen' : null,
                    ),
                  ),
                  LabeledField(
                    label: 'Email',
                    child: TextFormField(
                      controller: _email,
                      keyboardType: TextInputType.emailAddress,
                      decoration: const InputDecoration(
                          hintText: 'nama@email.com',
                          prefixIcon: Icon(Icons.mail_outline)),
                      validator: validasiEmail,
                    ),
                  ),
                  LabeledField(
                    label: 'No. WhatsApp',
                    child: TextFormField(
                      controller: _wa,
                      keyboardType: TextInputType.phone,
                      decoration: const InputDecoration(
                          hintText: '08xxxxxxxxxx',
                          prefixIcon: Icon(Icons.phone_outlined)),
                      validator: validasiWhatsapp,
                    ),
                  ),
                  LabeledField(
                    label: 'Password',
                    child: TextFormField(
                      controller: _password,
                      obscureText: true,
                      decoration: const InputDecoration(
                          hintText: 'Minimal 8 karakter',
                          prefixIcon: Icon(Icons.lock_outline)),
                      validator: (v) => (v == null || v.length < 8)
                          ? 'Minimal 8 karakter'
                          : null,
                    ),
                  ),
                  const SizedBox(height: 4),
                  FilledButton(
                    onPressed: _loading ? null : _daftar,
                    child: _loading
                        ? const SizedBox(
                            width: 20,
                            height: 20,
                            child: CircularProgressIndicator(
                                strokeWidth: 2, color: Colors.white))
                        : const Text('Daftar'),
                  ),
                  const SizedBox(height: 16),
                  Center(
                    child: Wrap(
                      children: [
                        const Text('Sudah punya akun? ',
                            style: TextStyle(color: AppColors.teksSekunder)),
                        GestureDetector(
                          onTap: () => Navigator.of(context).pop(),
                          child: const Text('Masuk',
                              style: TextStyle(
                                  color: AppColors.biruIts,
                                  fontWeight: FontWeight.w700)),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
