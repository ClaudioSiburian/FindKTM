import 'dart:math';

import 'package:flutter/material.dart';

import '../../core/theme/app_colors.dart';
import '../../core/utils/format.dart';
import '../../core/widgets/app_widgets.dart';
import '../../models/panduan.dart';
import '../../services/auth_service.dart';
import '../../services/panduan_service.dart';

/// Layar 8 · Pembayaran QRIS (simulasi) dan 8b · Memeriksa pembayaran.
class PembayaranScreen extends StatefulWidget {
  const PembayaranScreen({super.key, required this.status});

  final StatusPanduan status;

  static const int nominal = 50000;

  @override
  State<PembayaranScreen> createState() => _PembayaranScreenState();
}

class _PembayaranScreenState extends State<PembayaranScreen> {
  bool _memeriksa = false;

  Future<void> _sudahBayar() async {
    setState(() => _memeriksa = true);
    try {
      // jeda 3 detik sesuai desain 8b, sambil mencatat pembayaran
      await Future.wait([
        Future<void>.delayed(const Duration(seconds: 3)),
        PanduanService.bayar(AuthService.uid),
      ]);
      // PanduanTab otomatis pindah ke Lini Masa lewat PanduanService.revisi
    } catch (e) {
      if (!mounted) return;
      setState(() => _memeriksa = false);
      showSnack(context, 'Pembayaran gagal dicatat: $e', error: true);
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_memeriksa) return const _Memeriksa();
    return Column(
      children: [
        Expanded(
          child: SingleChildScrollView(
            child: ResponsiveBody(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const PageTitle('Pembayaran'),
                  const SizedBox(height: 6),
                  const Row(
                    children: [
                      Icon(Icons.check_circle_outline,
                          size: 16, color: AppColors.ditemukan),
                      SizedBox(width: 6),
                      Text('Semua langkah sudah selesai',
                          style: TextStyle(
                              fontSize: 12.5, color: AppColors.ditemukan)),
                    ],
                  ),
                  const SizedBox(height: 2),
                  const Text('Bayar Biaya Admin',
                      style:
                          TextStyle(fontSize: 20, fontWeight: FontWeight.w800)),
                  const SizedBox(height: 12),
                  const _KartuQris(),
                  const SizedBox(height: 12),
                  AppCard(
                    child: Column(
                      children: [
                        _Baris('Nominal', formatRupiah(PembayaranScreen.nominal),
                            besar: true),
                        const SizedBox(height: 8),
                        const _Baris('Penerima', 'Dirpendik ITS'),
                      ],
                    ),
                  ),
                  const SizedBox(height: 12),
                  const NoteBox.warning(
                    child: Text(
                        'Kode ini hanya contoh dan tidak bisa dipindai untuk membayar.'),
                  ),
                ],
              ),
            ),
          ),
        ),
        ResponsiveBody(
          child: FilledButton(
            onPressed: _sudahBayar,
            child: const Text('Saya Sudah Membayar'),
          ),
        ),
      ],
    );
  }
}

class _Baris extends StatelessWidget {
  const _Baris(this.label, this.nilai, {this.besar = false});

  final String label;
  final String nilai;
  final bool besar;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: Text(label,
              style: const TextStyle(
                  fontSize: 13, color: AppColors.teksSekunder)),
        ),
        Text(nilai,
            style: TextStyle(
                fontSize: besar ? 18 : 13.5,
                fontWeight: besar ? FontWeight.w800 : FontWeight.w600)),
      ],
    );
  }
}

class _KartuQris extends StatelessWidget {
  const _KartuQris();

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.border),
      ),
      clipBehavior: Clip.antiAlias,
      child: Column(
        children: [
          Container(
            width: double.infinity,
            color: AppColors.biruIts,
            padding: const EdgeInsets.symmetric(vertical: 8),
            child: const Text.rich(
              TextSpan(children: [
                TextSpan(
                    text: 'QRIS',
                    style: TextStyle(
                        color: AppColors.kuningIts,
                        fontWeight: FontWeight.w900)),
                TextSpan(
                    text: '  ·  Dirpendik ITS',
                    style: TextStyle(
                        color: Colors.white, fontWeight: FontWeight.w600)),
              ]),
              textAlign: TextAlign.center,
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              children: [
                const SizedBox(
                  width: 150,
                  height: 150,
                  child: CustomPaint(painter: _QrDummyPainter()),
                ),
                const SizedBox(height: 12),
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(
                    color: AppColors.kuningTint,
                    borderRadius: BorderRadius.circular(6),
                  ),
                  child: const Text('KODE DUMMY · SIMULASI',
                      style: TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w700,
                          color: Color(0xFF6B6000))),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// Gambar kode mirip QR (acak tetap) — bukan QR asli.
class _QrDummyPainter extends CustomPainter {
  const _QrDummyPainter();

  @override
  void paint(Canvas canvas, Size size) {
    const n = 25;
    final s = size.width / n;
    final hitam = Paint()..color = const Color(0xFF111111);
    final putih = Paint()..color = Colors.white;
    final rnd = Random(42);

    bool diPenanda(int x, int y) =>
        (x < 8 && y < 8) || (x >= n - 8 && y < 8) || (x < 8 && y >= n - 8);

    for (var y = 0; y < n; y++) {
      for (var x = 0; x < n; x++) {
        if (!diPenanda(x, y) && rnd.nextBool()) {
          canvas.drawRect(Rect.fromLTWH(x * s, y * s, s, s), hitam);
        }
      }
    }
    for (final (ox, oy) in [(0, 0), (n - 7, 0), (0, n - 7)]) {
      canvas.drawRect(Rect.fromLTWH(ox * s, oy * s, 7 * s, 7 * s), hitam);
      canvas.drawRect(
          Rect.fromLTWH((ox + 1) * s, (oy + 1) * s, 5 * s, 5 * s), putih);
      canvas.drawRect(
          Rect.fromLTWH((ox + 2) * s, (oy + 2) * s, 3 * s, 3 * s), hitam);
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

/// 8b · "Memeriksa pembayaran..." selama sekitar 3 detik.
class _Memeriksa extends StatelessWidget {
  const _Memeriksa();

  @override
  Widget build(BuildContext context) {
    return ResponsiveBody(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const PageTitle('Pembayaran'),
          Expanded(
            child: Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const SizedBox(
                    width: 64,
                    height: 64,
                    child: CircularProgressIndicator(
                      strokeWidth: 5,
                      color: AppColors.biruIts,
                      backgroundColor: AppColors.biruTint,
                    ),
                  ),
                  const SizedBox(height: 24),
                  const Text('Memeriksa pembayaran...',
                      style:
                          TextStyle(fontSize: 16, fontWeight: FontWeight.w700)),
                  const SizedBox(height: 8),
                  const Text('Mohon tunggu sekitar 3 detik',
                      style: TextStyle(
                          fontSize: 13, color: AppColors.teksSekunder)),
                  const SizedBox(height: 12),
                  SizedBox(
                    width: 160,
                    child: TweenAnimationBuilder<double>(
                      tween: Tween(begin: 0, end: 1),
                      duration: const Duration(seconds: 3),
                      builder: (_, v, _) => ClipRRect(
                        borderRadius: BorderRadius.circular(4),
                        child: LinearProgressIndicator(
                          value: v,
                          minHeight: 5,
                          color: AppColors.biruMuda,
                          backgroundColor: AppColors.border,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
