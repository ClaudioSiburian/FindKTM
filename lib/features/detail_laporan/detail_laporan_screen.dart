import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../core/theme/app_colors.dart';
import '../../core/utils/format.dart';
import '../../core/widgets/app_widgets.dart';
import '../../models/laporan.dart';
import '../../services/auth_service.dart';
import 'widgets/ktm_card.dart';

/// Layar 4 · Detail Laporan — kartu KTM, info lokasi, tombol WhatsApp.
class DetailLaporanScreen extends StatelessWidget {
  const DetailLaporanScreen({super.key, required this.laporan});

  final Laporan laporan;

  bool get _milikSendiri => laporan.idPengguna == AuthService.currentUser?.id;

  Future<void> _hubungi(BuildContext context) async {
    final wa = laporan.waPelapor;
    if (wa == null || wa.isEmpty) {
      showSnack(context, 'Nomor WhatsApp pelapor tidak tersedia.',
          error: true);
      return;
    }
    final pesan = laporan.isHilang
        ? 'Halo ${laporan.namaPelapor ?? ''}, saya melihat laporan KTM hilang atas nama ${laporan.namaPemilik} di FindKTM.'
        : 'Halo ${laporan.namaPelapor ?? ''}, saya pemilik KTM atas nama ${laporan.namaPemilik} yang dilaporkan ditemukan di FindKTM.';
    final uri = Uri.parse(
        'https://wa.me/${nomorWaInternasional(wa)}?text=${Uri.encodeComponent(pesan)}');
    final ok = await launchUrl(uri, mode: LaunchMode.externalApplication);
    if (!ok && context.mounted) {
      showSnack(context, 'Tidak bisa membuka WhatsApp.', error: true);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = laporan;
    final info = l.isHilang
        ? [
            InfoRow(
                icon: Icons.location_on_outlined,
                label: 'Perkiraan lokasi hilang',
                value: l.lokasi),
            if (l.jamPerkiraan != null)
              InfoRow(
                  icon: Icons.schedule,
                  label: 'Perkiraan waktu',
                  value: '± ${l.jamPerkiraan!.replaceAll(':', '.')}'),
          ]
        : [
            InfoRow(
                icon: Icons.location_on_outlined,
                label: 'Lokasi ditemukan',
                value: l.lokasi),
            if (l.lokasiDititipkan != null)
              InfoRow(
                  icon: Icons.inventory_2_outlined,
                  label: 'KTM dititipkan di',
                  value: l.lokasiDititipkan!),
          ];
    if (l.keterangan != null && l.keterangan!.trim().isNotEmpty) {
      info.add(InfoRow(
          icon: Icons.description_outlined,
          label: 'Keterangan',
          value: l.keterangan!));
    }

    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: SingleChildScrollView(
                child: ResponsiveBody(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const BackTitle(title: 'Detail Laporan'),
                      const SizedBox(height: 16),
                      KtmCard(laporan: l),
                      const SizedBox(height: 16),
                      Row(
                        children: [
                          StatusBadge(laporan: l),
                          const SizedBox(width: 8),
                          Text(formatTanggal(l.tanggal, panjang: true),
                              style: const TextStyle(
                                  fontSize: 12.5,
                                  color: AppColors.teksSekunder)),
                        ],
                      ),
                      const SizedBox(height: 8),
                      Text('KTM atas nama ${l.namaPemilik}',
                          style: const TextStyle(
                              fontSize: 20, fontWeight: FontWeight.w800)),
                      const SizedBox(height: 14),
                      AppCard(child: Column(children: info)),
                      if (l.namaPelapor != null) ...[
                        const SizedBox(height: 10),
                        Text('Dilaporkan oleh ${l.namaPelapor}',
                            style: const TextStyle(
                                fontSize: 12, color: AppColors.teksSekunder)),
                      ],
                    ],
                  ),
                ),
              ),
            ),
            if (!_milikSendiri && !l.isSelesai)
              ResponsiveBody(
                child: FilledButton.icon(
                  style: FilledButton.styleFrom(
                      backgroundColor: AppColors.whatsapp),
                  onPressed: () => _hubungi(context),
                  icon: const Icon(Icons.chat_bubble_outline, size: 20),
                  label: const Text('Hubungi via WhatsApp'),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
