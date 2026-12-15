import 'package:flutter/material.dart';

import '../../core/state/pemuat_data.dart';
import '../../core/theme/app_colors.dart';
import '../../core/widgets/app_widgets.dart';
import '../../models/laporan.dart';
import '../../models/pengguna.dart';
import '../../services/auth_service.dart';
import '../../services/laporan_service.dart';
import '../../services/pengguna_service.dart';
import '../detail_laporan/detail_laporan_screen.dart';
import '../form_laporan/form_laporan_screen.dart';
import 'widgets/laporan_card.dart';

/// Layar 3 · Beranda — sapaan, cari, filter, daftar laporan aktif, tombol +.
class BerandaScreen extends StatefulWidget {
  const BerandaScreen({super.key, this.onBukaProfil});

  final VoidCallback? onBukaProfil;

  @override
  State<BerandaScreen> createState() => _BerandaScreenState();
}

enum _Filter { semua, hilang, ditemukan }

class _BerandaScreenState extends State<BerandaScreen> {
  String _cari = '';
  _Filter _filter = _Filter.semua;

  /// Buka form lapor, lalu muat ulang saat kembali. Pemuatan ulang lewat
  /// `LaporanService.revisi` biasanya sudah jalan duluan; ini jaring pengaman
  /// kalau penyimpanan terjadi di luar jalur itu.
  Future<void> _bukaForm() async {
    await Navigator.of(context).push(
        MaterialPageRoute(builder: (_) => const FormLaporanScreen()));
    LaporanService.picuMuatUlang();
  }

  Future<(Pengguna?, List<Laporan>)> _muat() async {
    final hasil = await Future.wait([
      PenggunaService.ambilProfil(AuthService.uid),
      LaporanService.ambilLaporanAktif(),
    ]);
    return (hasil[0] as Pengguna?, hasil[1] as List<Laporan>);
  }

  List<Laporan> _saring(List<Laporan> semua) {
    final q = _cari.trim().toLowerCase();
    return semua.where((l) {
      final cocokFilter = switch (_filter) {
        _Filter.semua => true,
        _Filter.hilang => l.isHilang,
        _Filter.ditemukan => !l.isHilang,
      };
      final cocokCari = q.isEmpty ||
          l.namaPemilik.toLowerCase().contains(q) ||
          (l.nrpPemilik ?? '').contains(q);
      return cocokFilter && cocokCari;
    }).toList();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      floatingActionButton: FloatingActionButton(
        backgroundColor: AppColors.biruIts,
        foregroundColor: Colors.white,
        shape: const CircleBorder(),
        onPressed: _bukaForm,
        child: const Icon(Icons.add, size: 28),
      ),
      body: SafeArea(
        child: PemuatData<(Pengguna?, List<Laporan>)>(
          ambil: _muat,
          dengarkan: [LaporanService.revisi, PenggunaService.revisi],
          builder: (context, m) {
            if (m.error != null && m.data == null) {
              return ErrorRetry(error: m.error!, onRetry: m.muatUlang);
            }
            final pengguna = m.data?.$1;
            final daftar = _saring(m.data?.$2 ?? const []);
            return RefreshIndicator(
              onRefresh: m.muatUlang,
              child: ListView(
                children: [
                  ResponsiveBody(
                    maxWidth: 760,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        _Sapaan(
                            nama: pengguna?.nama ?? '',
                            onTapAvatar: widget.onBukaProfil),
                        const SizedBox(height: 16),
                        TextField(
                          onChanged: (v) => setState(() => _cari = v),
                          decoration: const InputDecoration(
                            hintText: 'Cari nama atau NRP',
                            prefixIcon: Icon(Icons.search),
                          ),
                        ),
                        const SizedBox(height: 14),
                        Wrap(
                          spacing: 8,
                          children: [
                            for (final f in _Filter.values)
                              _FilterChip(
                                label: switch (f) {
                                  _Filter.semua => 'Semua',
                                  _Filter.hilang => 'Hilang',
                                  _Filter.ditemukan => 'Ditemukan',
                                },
                                aktif: _filter == f,
                                onTap: () => setState(() => _filter = f),
                              ),
                          ],
                        ),
                        const SizedBox(height: 16),
                        const Text('Laporan Terbaru',
                            style: TextStyle(
                                fontSize: 16, fontWeight: FontWeight.w700)),
                        const SizedBox(height: 12),
                        if (m.pertamaKali)
                          const Padding(
                            padding: EdgeInsets.all(32),
                            child: Center(child: CircularProgressIndicator()),
                          )
                        else if (daftar.isEmpty)
                          const Padding(
                            padding: EdgeInsets.all(32),
                            child: Text('Belum ada laporan.',
                                textAlign: TextAlign.center,
                                style:
                                    TextStyle(color: AppColors.teksSekunder)),
                          )
                        else
                          _GridLaporan(daftar: daftar),
                        const SizedBox(height: 80),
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

/// 1 kolom di HP, 2 kolom di layar lebar.
class _GridLaporan extends StatelessWidget {
  const _GridLaporan({required this.daftar});

  final List<Laporan> daftar;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(builder: (context, c) {
      final kolom = c.maxWidth >= 640 ? 2 : 1;
      final lebar = (c.maxWidth - (kolom - 1) * 12) / kolom;
      return Wrap(
        spacing: 12,
        runSpacing: 12,
        children: [
          for (final l in daftar)
            SizedBox(
              width: lebar,
              child: LaporanCard(
                laporan: l,
                onTap: () => Navigator.of(context).push(MaterialPageRoute(
                    builder: (_) => DetailLaporanScreen(laporan: l))),
              ),
            ),
        ],
      );
    });
  }
}

class _Sapaan extends StatelessWidget {
  const _Sapaan({required this.nama, this.onTapAvatar});

  final String nama;
  final VoidCallback? onTapAvatar;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text('Selamat datang,',
                  style: TextStyle(color: AppColors.teksSekunder)),
              Text(nama.isEmpty ? '...' : nama,
                  style: const TextStyle(
                      fontSize: 22, fontWeight: FontWeight.w800)),
            ],
          ),
        ),
        GestureDetector(
          onTap: onTapAvatar,
          child: InitialsAvatar(name: nama, size: 42),
        ),
      ],
    );
  }
}

class _FilterChip extends StatelessWidget {
  const _FilterChip(
      {required this.label, required this.aktif, required this.onTap});

  final String label;
  final bool aktif;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: aktif ? AppColors.biruIts : AppColors.surface,
      shape: StadiumBorder(
          side: BorderSide(
              color: aktif ? AppColors.biruIts : AppColors.border)),
      child: InkWell(
        customBorder: const StadiumBorder(),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          child: Text(label,
              style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                  color: aktif ? Colors.white : AppColors.teksSekunder)),
        ),
      ),
    );
  }
}
