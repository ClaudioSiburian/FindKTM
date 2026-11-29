import 'package:flutter/material.dart';

import '../../core/widgets/app_widgets.dart';
import '../../models/panduan.dart';
import '../../services/auth_service.dart';
import '../../services/panduan_service.dart';
import '../pembayaran/pembayaran_screen.dart';
import '../progres/lini_masa_screen.dart';
import 'panduan_screen.dart';

/// Isi tab "Panduan KTM" berpindah sesuai tahap pengurusan:
/// checklist (7) → pembayaran QRIS (8) → lini masa progres KTM (9).
class PanduanTab extends StatefulWidget {
  const PanduanTab({super.key});

  @override
  State<PanduanTab> createState() => _PanduanTabState();
}

class _PanduanTabState extends State<PanduanTab> {
  late Future<StatusPanduan> _data;

  @override
  void initState() {
    super.initState();
    _data = PanduanService.ambilStatus(AuthService.uid);
    PanduanService.revisi.addListener(_reload);
  }

  @override
  void dispose() {
    PanduanService.revisi.removeListener(_reload);
    super.dispose();
  }

  void _reload() =>
      setState(() => _data = PanduanService.ambilStatus(AuthService.uid));

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: FutureBuilder<StatusPanduan>(
          future: _data,
          builder: (context, snap) {
            if (snap.hasError) {
              return ErrorRetry(error: snap.error!, onRetry: _reload);
            }
            final s = snap.data;
            if (s == null) {
              return const Center(child: CircularProgressIndicator());
            }
            if (s.lunas) return LiniMasaScreen(status: s, onRefresh: _reload);
            if (s.semuaSelesai) return PembayaranScreen(status: s);
            return PanduanScreen(status: s);
          },
        ),
      ),
    );
  }
}
