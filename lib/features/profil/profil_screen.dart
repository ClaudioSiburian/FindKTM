import 'package:flutter/material.dart';

import '../../core/state/pemuat_data.dart';
import '../../core/theme/app_colors.dart';
import '../../core/utils/format.dart';
import '../../core/widgets/app_widgets.dart';
import '../../models/pengguna.dart';
import '../../services/auth_service.dart';
import '../../services/pengguna_service.dart';
import 'edit_profil_screen.dart';

/// Layar 10 · Profil — data diri, Ubah Profil, Logout, Hapus Akun.
class ProfilScreen extends StatefulWidget {
  const ProfilScreen({super.key});

  @override
  State<ProfilScreen> createState() => _ProfilScreenState();
}

class _ProfilScreenState extends State<ProfilScreen> {
  Future<Pengguna?> _muat() => PenggunaService.ambilProfil(AuthService.uid);

  Future<void> _ubah(Pengguna p) async {
    await Navigator.of(context).push<bool>(
        MaterialPageRoute(builder: (_) => EditProfilScreen(pengguna: p)));
    // Jaring pengaman: muat ulang walau notifikasi dari service tidak sampai.
    PenggunaService.picuMuatUlang();
  }

  Future<void> _logout() async {
    final ok = await konfirmasi(context,
        judul: 'Logout?', isi: 'Kamu perlu masuk lagi nanti.', ya: 'Logout');
    if (ok) await AuthService.logout();
  }

  Future<void> _hapusAkun() async {
    final ok = await konfirmasi(context,
        judul: 'Hapus akun?',
        isi:
            'Akun, profil, dan semua laporanmu akan dihapus permanen. Tindakan ini tidak bisa dibatalkan.',
        ya: 'Hapus Akun',
        bahaya: true);
    if (!ok) return;
    try {
      await PenggunaService.hapusAkun();
    } catch (e) {
      if (mounted) showSnack(context, 'Gagal menghapus akun: $e', error: true);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: PemuatData<Pengguna?>(
          ambil: _muat,
          dengarkan: [PenggunaService.revisi],
          builder: (context, m) {
            if (m.error != null && m.data == null) {
              return ErrorRetry(error: m.error!, onRetry: m.muatUlang);
            }
            if (m.pertamaKali) {
              return const Center(child: CircularProgressIndicator());
            }
            final p = m.data;
            if (p == null) {
              return ErrorRetry(
                  error: 'Profil tidak ditemukan.', onRetry: m.muatUlang);
            }
            return Column(
              children: [
                Expanded(
                  child: SingleChildScrollView(
                    child: ResponsiveBody(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          const PageTitle('Profil'),
                          const SizedBox(height: 12),
                          Center(child: InitialsAvatar(name: p.nama, size: 64)),
                          const SizedBox(height: 10),
                          Text(p.nama,
                              textAlign: TextAlign.center,
                              style: const TextStyle(
                                  fontSize: 18, fontWeight: FontWeight.w800)),
                          Text(p.nrp,
                              textAlign: TextAlign.center,
                              style: const TextStyle(
                                  fontSize: 12.5,
                                  color: AppColors.teksSekunder)),
                          const SizedBox(height: 16),
                          AppCard(
                            child: Column(
                              children: [
                                InfoRow(
                                    icon: Icons.person_outline,
                                    label: 'Nama lengkap',
                                    value: p.nama),
                                InfoRow(
                                    icon: Icons.apartment_outlined,
                                    label: 'Departemen',
                                    value: p.departemen),
                                InfoRow(
                                    icon: Icons.mail_outline,
                                    label: 'Email',
                                    value: p.email),
                                InfoRow(
                                    icon: Icons.phone_outlined,
                                    label: 'No. WhatsApp',
                                    value: samarkanNomor(p.noWhatsapp)),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
                ResponsiveBody(
                  child: Column(
                    children: [
                      FilledButton.icon(
                        onPressed: () => _ubah(p),
                        icon: const Icon(Icons.edit_outlined, size: 18),
                        label: const Text('Ubah Profil'),
                      ),
                      const SizedBox(height: 10),
                      Row(
                        children: [
                          Expanded(
                            child: SizedBox(
                              height: 46,
                              child: OutlinedButton.icon(
                                onPressed: _logout,
                                icon: const Icon(Icons.logout, size: 18),
                                label: const Text('Logout'),
                                style: OutlinedButton.styleFrom(
                                  foregroundColor: AppColors.teksUtama,
                                  backgroundColor: AppColors.surface,
                                  side: const BorderSide(
                                      color: AppColors.border),
                                  shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(12)),
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: TintButton(
                              label: 'Hapus Akun',
                              icon: Icons.delete_outline,
                              onPressed: _hapusAkun,
                              foreground: AppColors.hilang,
                              background: AppColors.hilangTint,
                              height: 46,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}
