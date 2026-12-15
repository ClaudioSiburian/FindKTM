import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';

/// Hasil pemuatan satu sumber data.
class Muatan<T> {
  const Muatan({
    required this.data,
    required this.error,
    required this.memuat,
    required this.muatUlang,
  });

  /// Data terakhir yang berhasil dimuat. Tetap terisi selagi memuat ulang,
  /// supaya layar tidak berkedip jadi spinner tiap ada perubahan.
  final T? data;

  final Object? error;

  /// Sedang mengambil data dari server (pertama kali atau memuat ulang).
  final bool memuat;

  /// Paksa muat ulang (dipakai RefreshIndicator & tombol coba lagi).
  final Future<void> Function() muatUlang;

  /// Belum pernah ada data sama sekali → tampilkan spinner penuh.
  bool get pertamaKali => data == null && memuat;
}

/// Memuat data lewat [ambil], lalu memuat ulang otomatis setiap salah satu
/// [dengarkan] memberi notifikasi (mis. `LaporanService.revisi`).
///
/// Berbeda dengan `FutureBuilder` yang dipakai sebelumnya:
/// * data lama tetap ditampilkan selagi data baru diambil,
/// * hasil permintaan yang sudah basi diabaikan (tidak menimpa data baru),
/// * langganan notifikasi hidup selama widget ini ada, jadi perubahan dari
///   layar lain langsung terlihat tanpa perlu me-refresh halaman.
class PemuatData<T> extends StatefulWidget {
  const PemuatData({
    super.key,
    required this.ambil,
    required this.builder,
    this.dengarkan = const <Listenable>[],
  });

  final Future<T> Function() ambil;
  final List<Listenable> dengarkan;
  final Widget Function(BuildContext context, Muatan<T> muatan) builder;

  @override
  State<PemuatData<T>> createState() => _PemuatDataState<T>();
}

class _PemuatDataState<T> extends State<PemuatData<T>> {
  T? _data;
  Object? _error;
  bool _memuat = true;

  /// Nomor permintaan terakhir; hasil dengan nomor lama diabaikan.
  int _permintaan = 0;

  @override
  void initState() {
    super.initState();
    _pasangPendengar(widget.dengarkan);
    _muat();
  }

  @override
  void didUpdateWidget(PemuatData<T> old) {
    super.didUpdateWidget(old);
    if (!listEquals(old.dengarkan, widget.dengarkan)) {
      _lepasPendengar(old.dengarkan);
      _pasangPendengar(widget.dengarkan);
    }
  }

  @override
  void dispose() {
    _lepasPendengar(widget.dengarkan);
    super.dispose();
  }

  void _pasangPendengar(List<Listenable> daftar) {
    for (final l in daftar) {
      l.addListener(_muat);
    }
  }

  void _lepasPendengar(List<Listenable> daftar) {
    for (final l in daftar) {
      l.removeListener(_muat);
    }
  }

  Future<void> _muat() async {
    final id = ++_permintaan;
    _memuat = true;
    _error = null;
    // Permintaan pertama dipicu dari initState; build pertama belum terjadi.
    if (id > 1) setState(() {});
    try {
      final hasil = await widget.ambil();
      if (!mounted || id != _permintaan) return; // sudah ada permintaan baru
      setState(() {
        _data = hasil;
        _memuat = false;
      });
    } catch (e) {
      if (!mounted || id != _permintaan) return;
      setState(() {
        _error = e;
        _memuat = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return widget.builder(
      context,
      Muatan<T>(
        data: _data,
        error: _error,
        memuat: _memuat,
        muatUlang: _muat,
      ),
    );
  }
}
