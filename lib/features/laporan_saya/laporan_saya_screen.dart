import 'package:flutter/material.dart';

import '../../core/theme/app_colors.dart';
import '../../core/widgets/app_widgets.dart';
import '../../models/laporan.dart';
import '../../services/auth_service.dart';
import '../../services/laporan_service.dart';
import '../beranda/widgets/laporan_card.dart';
import '../detail_laporan/detail_laporan_screen.dart';
import '../form_laporan/form_laporan_screen.dart';

/// Layar 6 · Laporan Saya — daftar laporan milik sendiri + Ubah,
/// Tandai Selesai, Hapus.
class LaporanSayaScreen extends StatefulWidget {
  const LaporanSayaScreen({super.key});

  @override
  State<LaporanSayaScreen> createState() => _LaporanSayaScreenState();
}

class _LaporanSayaScreenState extends State<LaporanSayaScreen> {
  late Future<List<Laporan>> _data;

  @override
  void initState() {
    super.initState();
    _data = LaporanService.ambilLaporanSaya(AuthService.uid);
    LaporanService.revisi.addListener(_reload);
  }

  @override
  void dispose() {
    LaporanService.revisi.removeListener(_reload);
    super.dispose();
  }

  void _reload() => setState(
      () => _data = LaporanService.ambilLaporanSaya(AuthService.uid));

  Future<void> _jalankan(Future<void> Function() aksi, String berhasil) async {
    try {
      await aksi();
      if (mounted) showSnack(context, berhasil);
    } catch (e) {
      if (mounted) showSnack(context, 'Gagal: $e', error: true);
    }
  }

  Future<void> _selesai(Laporan l) async {
    final ok = await konfirmasi(context,
        judul: 'Tandai selesai?',
        isi: 'Laporan tidak akan tampil lagi di Beranda.',
        ya: 'Tandai Selesai');
    if (ok) {
      await _jalankan(() => LaporanService.tandaiSelesai(l.idLaporan!),
          'Laporan ditandai selesai.');
    }
  }

  Future<void> _hapus(Laporan l) async {
    final ok = await konfirmasi(context,
        judul: 'Hapus laporan?',
        isi: 'Laporan atas nama ${l.namaPemilik} akan dihapus permanen.',
        ya: 'Hapus',
        bahaya: true);
    if (ok) {
      await _jalankan(
          () => LaporanService.hapus(l.idLaporan!), 'Laporan dihapus.');
    }
  }

  void _tambah() => Navigator.of(context)
      .push(MaterialPageRoute(builder: (_) => const FormLaporanScreen()));

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: FutureBuilder<List<Laporan>>(
          future: _data,
          builder: (context, snap) {
            if (snap.hasError) {
              return ErrorRetry(error: snap.error!, onRetry: _reload);
            }
            final daftar = snap.data ?? [];
            return RefreshIndicator(
              onRefresh: () async {
                _reload();
                await _data;
              },
              child: ListView(
                children: [
                  ResponsiveBody(
                    maxWidth: 760,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        PageTitle(
                          'Laporan Saya',
                          trailing: FilledButton.icon(
                            style: FilledButton.styleFrom(
                              minimumSize: const Size(0, 40),
                              shape: const StadiumBorder(),
                              padding:
                                  const EdgeInsets.symmetric(horizontal: 16),
                            ),
                            onPressed: _tambah,
                            icon: const Icon(Icons.add, size: 18),
                            label: const Text('Tambah'),
                          ),
                        ),
                        const SizedBox(height: 6),
                        Text('${daftar.length} laporan milikmu',
                            style: const TextStyle(
                                fontSize: 12.5,
                                color: AppColors.teksSekunder)),
                        const SizedBox(height: 14),
                        if (snap.connectionState != ConnectionState.done)
                          const Padding(
                            padding: EdgeInsets.all(32),
                            child: Center(child: CircularProgressIndicator()),
                          )
                        else if (daftar.isEmpty)
                          const Padding(
                            padding: EdgeInsets.all(32),
                            child: Text(
                                'Kamu belum membuat laporan.\nKetuk "Tambah" untuk melapor.',
                                textAlign: TextAlign.center,
                                style:
                                    TextStyle(color: AppColors.teksSekunder)),
                          )
                        else
                          for (final l in daftar)
                            Padding(
                              padding: const EdgeInsets.only(bottom: 12),
                              child: LaporanCard(
                                laporan: l,
                                onTap: () => Navigator.of(context).push(
                                    MaterialPageRoute(
                                        builder: (_) =>
                                            DetailLaporanScreen(laporan: l))),
                                footer: _Aksi(
                                  laporan: l,
                                  onUbah: () => Navigator.of(context).push(
                                      MaterialPageRoute(
                                          builder: (_) =>
                                              FormLaporanScreen(laporan: l))),
                                  onSelesai: () => _selesai(l),
                                  onHapus: () => _hapus(l),
                                ),
                              ),
                            ),
                      ],
                    ),
                  ),
                ],
              ),
            );
          },
        ),
      ),
    );
  }
}

class _Aksi extends StatelessWidget {
  const _Aksi({
    required this.laporan,
    required this.onUbah,
    required this.onSelesai,
    required this.onHapus,
  });

  final Laporan laporan;
  final VoidCallback onUbah;
  final VoidCallback onSelesai;
  final VoidCallback onHapus;

  @override
  Widget build(BuildContext context) {
    final hapus = TintButton(
      label: 'Hapus',
      icon: Icons.delete_outline,
      onPressed: onHapus,
      foreground: AppColors.hilang,
      background: AppColors.hilangTint,
      height: 40,
    );
    if (laporan.isSelesai) return SizedBox(width: double.infinity, child: hapus);
    return Row(
      children: [
        Expanded(
          flex: 2,
          child: TintButton(
              label: 'Ubah',
              icon: Icons.edit_outlined,
              onPressed: onUbah,
              height: 40),
        ),
        const SizedBox(width: 8),
        Expanded(
          flex: 3,
          child: TintButton(
            label: 'Tandai Selesai',
            icon: Icons.check,
            onPressed: onSelesai,
            foreground: AppColors.ditemukan,
            background: AppColors.ditemukanTint,
            height: 40,
          ),
        ),
        const SizedBox(width: 8),
        Expanded(flex: 2, child: hapus),
      ],
    );
  }
}
