import 'package:flutter/material.dart';

import '../../core/theme/app_colors.dart';
import '../../core/utils/departemen.dart';
import '../../core/utils/format.dart';
import '../../core/widgets/app_widgets.dart';
import '../../models/pengguna.dart';
import '../../services/pengguna_service.dart';

/// Ubah Profil (dibuka dari tombol "Ubah Profil"). Gaya mengikuti Register.
/// NRP dan email tidak bisa diubah.
class EditProfilScreen extends StatefulWidget {
  const EditProfilScreen({super.key, required this.pengguna});

  final Pengguna pengguna;

  @override
  State<EditProfilScreen> createState() => _EditProfilScreenState();
}

class _EditProfilScreenState extends State<EditProfilScreen> {
  final _form = GlobalKey<FormState>();
  late final _nama = TextEditingController(text: widget.pengguna.nama);
  late final _wa = TextEditingController(text: widget.pengguna.noWhatsapp);
  late String? _departemen = daftarDepartemen.contains(widget.pengguna.departemen)
      ? widget.pengguna.departemen
      : null;
  bool _loading = false;

  @override
  void dispose() {
    _nama.dispose();
    _wa.dispose();
    super.dispose();
  }

  Future<void> _simpan() async {
    if (!_form.currentState!.validate()) return;
    setState(() => _loading = true);
    try {
      await PenggunaService.ubahProfil(widget.pengguna.copyWith(
        nama: _nama.text.trim(),
        departemen: _departemen,
        noWhatsapp: bersihkanNomorWa(_wa.text),
      ));
      if (!mounted) return;
      showSnack(context, 'Profil diperbarui.');
      Navigator.of(context).pop(true);
    } catch (e) {
      if (mounted) showSnack(context, 'Gagal menyimpan: $e', error: true);
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final p = widget.pengguna;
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
                  const BackTitle(title: 'Ubah Profil'),
                  const SizedBox(height: 18),
                  LabeledField(
                    label: 'Nama lengkap',
                    child: TextFormField(
                      controller: _nama,
                      decoration: const InputDecoration(
                          prefixIcon: Icon(Icons.person_outline)),
                      validator: wajib,
                    ),
                  ),
                  LabeledField(
                    label: 'NRP',
                    child: TextFormField(
                      initialValue: p.nrp,
                      enabled: false,
                      decoration: const InputDecoration(
                          prefixIcon: Icon(Icons.badge_outlined)),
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
                      initialValue: p.email,
                      enabled: false,
                      decoration: const InputDecoration(
                          prefixIcon: Icon(Icons.mail_outline)),
                    ),
                  ),
                  LabeledField(
                    label: 'No. WhatsApp',
                    child: TextFormField(
                      controller: _wa,
                      keyboardType: TextInputType.phone,
                      decoration: const InputDecoration(
                          prefixIcon: Icon(Icons.phone_outlined)),
                      validator: validasiWhatsapp,
                    ),
                  ),
                  const SizedBox(height: 4),
                  FilledButton(
                    onPressed: _loading ? null : _simpan,
                    child: _loading
                        ? const SizedBox(
                            width: 20,
                            height: 20,
                            child: CircularProgressIndicator(
                                strokeWidth: 2, color: Colors.white))
                        : const Text('Simpan'),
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
