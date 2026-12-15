import 'package:flutter/material.dart';

import '../../core/state/pemuat_data.dart';
import '../../core/widgets/app_widgets.dart';
import '../../models/panduan.dart';
import '../../services/auth_service.dart';
import '../../services/panduan_service.dart';
import '../pembayaran/pembayaran_screen.dart';
import '../progres/lini_masa_screen.dart';
import 'panduan_screen.dart';

/// Isi tab "Panduan KTM" berpindah sesuai tahap pengurusan:
/// checklist (7) → pembayaran QRIS (8) → lini masa progres KTM (9).
class PanduanTab extends StatelessWidget {
  const PanduanTab({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: PemuatData<StatusPanduan>(
          ambil: () => PanduanService.ambilStatus(AuthService.uid),
          dengarkan: [PanduanService.revisi],
          builder: (context, m) {
            final s = m.data;
            if (s == null) {
              if (m.error != null) {
                return ErrorRetry(error: m.error!, onRetry: m.muatUlang);
              }
              return const Center(child: CircularProgressIndicator());
            }
            if (s.lunas) {
              return LiniMasaScreen(status: s, onRefresh: m.muatUlang);
            }
            if (s.semuaSelesai) return PembayaranScreen(status: s);
            return PanduanScreen(status: s);
          },
        ),
      ),
    );
  }
}
