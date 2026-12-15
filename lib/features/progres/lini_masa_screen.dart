import 'package:flutter/material.dart';

import '../../core/theme/app_colors.dart';
import '../../core/utils/format.dart';
import '../../core/widgets/app_widgets.dart';
import '../../models/panduan.dart';

/// Layar 9 · Lini Masa Progres KTM — tampil setelah pembayaran diterima.
/// Tahap diperbarui petugas Dirpendik di tabel `status_pembuatan_ktm`.
class LiniMasaScreen extends StatelessWidget {
  const LiniMasaScreen({super.key, required this.status, this.onRefresh});

  final StatusPanduan status;
  final Future<void> Function()? onRefresh;

  @override
  Widget build(BuildContext context) {
    final bayar = status.pembayaran!;
    final tahapSekarang = status.tahap.keys.fold<int>(1, (a, b) => b > a ? b : a);

    return RefreshIndicator(
      onRefresh: () async => await onRefresh?.call(),
      child: ListView(
        children: [
          ResponsiveBody(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const PageTitle('Progres KTM'),
                const SizedBox(height: 14),
                Container(
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: AppColors.ditemukanTint,
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: Row(
                    children: [
                      Container(
                        width: 32,
                        height: 32,
                        decoration: BoxDecoration(
                          color: AppColors.ditemukan,
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: const Icon(Icons.check,
                            color: Colors.white, size: 20),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text('Pembayaran diterima',
                                style: TextStyle(
                                    fontWeight: FontWeight.w700,
                                    color: AppColors.ditemukan)),
                            Text(
                                '${formatRupiah(bayar.nominal)} · ${bayar.waktuBayar == null ? '-' : formatWaktu(bayar.waktuBayar!)}',
                                style: const TextStyle(
                                    fontSize: 12,
                                    color: AppColors.teksSekunder)),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 18),
                const Text('Lini Masa Pembuatan KTM',
                    style:
                        TextStyle(fontSize: 17, fontWeight: FontWeight.w800)),
                const SizedBox(height: 2),
                const Row(
                  children: [
                    Icon(Icons.schedule,
                        size: 14, color: AppColors.teksSekunder),
                    SizedBox(width: 4),
                    Text('Estimasi maksimal sekitar 2 bulan',
                        style: TextStyle(
                            fontSize: 12, color: AppColors.teksSekunder)),
                  ],
                ),
                const SizedBox(height: 12),
                AppCard(
                  padding: const EdgeInsets.fromLTRB(16, 16, 16, 4),
                  child: Column(
                    children: [
                      for (final t in TahapKtm.semua)
                        _ItemTahap(
                          tahap: t,
                          mulai: status.tahap[t.nomor],
                          sekarang: t.nomor == tahapSekarang,
                          selesai: t.nomor < tahapSekarang,
                          terakhir: t.nomor == TahapKtm.semua.length,
                        ),
                    ],
                  ),
                ),
                const SizedBox(height: 14),
                const NoteBox(
                  child: Text(
                      'Tahap diperbarui oleh petugas Dirpendik. Kamu tidak perlu membayar ulang.'),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _ItemTahap extends StatelessWidget {
  const _ItemTahap({
    required this.tahap,
    required this.mulai,
    required this.sekarang,
    required this.selesai,
    required this.terakhir,
  });

  final TahapKtm tahap;
  final DateTime? mulai;
  final bool sekarang;
  final bool selesai;
  final bool terakhir;

  @override
  Widget build(BuildContext context) {
    final aktif = sekarang || selesai;
    final ket = sekarang
        ? '${terakhir ? tahap.keterangan : 'Sedang berjalan'}${mulai == null ? '' : ' · ${formatTanggalInput(mulai!)}'}'
        : selesai
            ? 'Selesai${mulai == null ? '' : ' · ${formatTanggalInput(mulai!)}'}'
            : tahap.keterangan;

    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SizedBox(
            width: 20,
            child: Column(
              children: [
                Container(
                  width: 18,
                  height: 18,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: aktif ? AppColors.biruIts : AppColors.surface,
                    border: Border.all(
                        color: aktif ? AppColors.biruIts : AppColors.border,
                        width: 2),
                  ),
                  child: selesai
                      ? const Icon(Icons.check, size: 11, color: Colors.white)
                      : null,
                ),
                if (!terakhir)
                  Expanded(
                    child: Container(
                      width: 2,
                      color: selesai ? AppColors.biruIts : AppColors.border,
                    ),
                  ),
              ],
            ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Padding(
              padding: const EdgeInsets.only(bottom: 20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(tahap.nama,
                      style: TextStyle(
                          fontSize: 14.5,
                          fontWeight:
                              aktif ? FontWeight.w700 : FontWeight.w500,
                          color: aktif
                              ? AppColors.biruIts
                              : AppColors.teksRedup)),
                  const SizedBox(height: 2),
                  Text(ket,
                      style: TextStyle(
                          fontSize: 12,
                          color: aktif
                              ? AppColors.teksSekunder
                              : AppColors.teksRedup)),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
