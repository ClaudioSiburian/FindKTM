import 'package:flutter/material.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/utils/format.dart';
import '../../../core/widgets/app_widgets.dart';
import '../../../models/laporan.dart';

/// Kartu laporan: ikon KTM, nama, NRP, lokasi · tanggal, badge status.
/// Dipakai di Beranda dan Laporan Saya ([footer] untuk tombol aksi).
class LaporanCard extends StatelessWidget {
  const LaporanCard({
    super.key,
    required this.laporan,
    this.onTap,
    this.footer,
  });

  final Laporan laporan;
  final VoidCallback? onTap;
  final Widget? footer;

  @override
  Widget build(BuildContext context) {
    return AppCard(
      onTap: onTap,
      child: Column(
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              KtmIconBox(laporan: laporan),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            laporan.namaPemilik,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                                fontSize: 15, fontWeight: FontWeight.w700),
                          ),
                        ),
                        const SizedBox(width: 8),
                        StatusBadge(laporan: laporan),
                      ],
                    ),
                    const SizedBox(height: 3),
                    Text(laporan.nrpPemilik ?? '-',
                        style: const TextStyle(
                            fontSize: 12.5, color: AppColors.teksSekunder)),
                    const SizedBox(height: 3),
                    Row(
                      children: [
                        const Icon(Icons.location_on_outlined,
                            size: 14, color: AppColors.teksSekunder),
                        const SizedBox(width: 3),
                        Expanded(
                          child: Text(
                            '${laporan.lokasi} · ${formatTanggal(laporan.tanggal)}',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                                fontSize: 12.5, color: AppColors.teksSekunder),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
          if (footer != null) ...[
            const Padding(
              padding: EdgeInsets.symmetric(vertical: 12),
              child: Divider(height: 1, color: AppColors.border),
            ),
            footer!,
          ],
        ],
      ),
    );
  }
}
