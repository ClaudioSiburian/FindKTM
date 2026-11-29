import 'package:flutter/material.dart';

import '../../models/laporan.dart';
import '../theme/app_colors.dart';

/// Bungkus isi layar: di HP memenuhi lebar layar, di tablet/web isi
/// tetap di tengah dengan lebar maksimal supaya tidak melar.
class ResponsiveBody extends StatelessWidget {
  const ResponsiveBody({
    super.key,
    required this.child,
    this.maxWidth = 560,
    this.padding = const EdgeInsets.fromLTRB(20, 16, 20, 16),
  });

  final Widget child;
  final double maxWidth;
  final EdgeInsetsGeometry padding;

  @override
  Widget build(BuildContext context) {
    return Align(
      alignment: Alignment.topCenter,
      child: ConstrainedBox(
        constraints: BoxConstraints(maxWidth: maxWidth),
        child: Padding(padding: padding, child: child),
      ),
    );
  }
}

/// Kartu putih bersudut 16 dengan garis tepi tipis.
class AppCard extends StatelessWidget {
  const AppCard({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(14),
    this.color = AppColors.surface,
    this.borderColor = AppColors.border,
    this.onTap,
  });

  final Widget child;
  final EdgeInsetsGeometry padding;
  final Color color;
  final Color borderColor;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final radius = BorderRadius.circular(16);
    return Material(
      color: color,
      shape: RoundedRectangleBorder(
        borderRadius: radius,
        side: BorderSide(color: borderColor),
      ),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(padding: padding, child: child),
      ),
    );
  }
}

/// Label kecil di atas input, mis. "Nama lengkap".
class LabeledField extends StatelessWidget {
  const LabeledField({super.key, required this.label, required this.child});

  final String label;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label,
              style: const TextStyle(
                  fontSize: 12.5, color: AppColors.teksSekunder)),
          const SizedBox(height: 6),
          child,
        ],
      ),
    );
  }
}

/// Header: tombol kembali kotak putih + judul tebal.
class BackTitle extends StatelessWidget {
  const BackTitle({super.key, required this.title, this.onBack});

  final String title;
  final VoidCallback? onBack;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Material(
          color: AppColors.surface,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(10),
            side: const BorderSide(color: AppColors.border),
          ),
          child: InkWell(
            borderRadius: BorderRadius.circular(10),
            onTap: onBack ?? () => Navigator.of(context).maybePop(),
            child: const SizedBox(
              width: 38,
              height: 38,
              child: Icon(Icons.arrow_back, size: 20),
            ),
          ),
        ),
        const SizedBox(width: 14),
        Expanded(
          child: Text(title,
              style:
                  const TextStyle(fontSize: 22, fontWeight: FontWeight.w700)),
        ),
      ],
    );
  }
}

/// Judul halaman tab (tanpa tombol kembali), mis. "Profil".
class PageTitle extends StatelessWidget {
  const PageTitle(this.title, {super.key, this.trailing});

  final String title;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: Text(title,
              style:
                  const TextStyle(fontSize: 22, fontWeight: FontWeight.w700)),
        ),
        ?trailing,
      ],
    );
  }
}

/// Lingkaran inisial nama, mis. "BS" untuk Budi Santoso.
class InitialsAvatar extends StatelessWidget {
  const InitialsAvatar({super.key, required this.name, this.size = 40});

  final String name;
  final double size;

  static String initials(String name) {
    final parts =
        name.trim().split(RegExp(r'\s+')).where((p) => p.isNotEmpty).toList();
    if (parts.isEmpty) return '?';
    if (parts.length == 1) return parts.first[0].toUpperCase();
    return (parts[0][0] + parts[1][0]).toUpperCase();
  }

  @override
  Widget build(BuildContext context) {
    return CircleAvatar(
      radius: size / 2,
      backgroundColor: AppColors.biruIts,
      child: Text(
        initials(name),
        style: TextStyle(
          color: Colors.white,
          fontWeight: FontWeight.w700,
          fontSize: size * 0.34,
        ),
      ),
    );
  }
}

/// Warna (teks, latar) sesuai status laporan.
(Color, Color) warnaLaporan(Laporan l) => l.isSelesai
    ? (AppColors.teksSekunder, AppColors.abuMuda)
    : l.isHilang
        ? (AppColors.hilang, AppColors.hilangTint)
        : (AppColors.ditemukan, AppColors.ditemukanTint);

/// Badge "Hilang" / "Ditemukan" / "Selesai".
class StatusBadge extends StatelessWidget {
  const StatusBadge({super.key, required this.laporan});

  final Laporan laporan;

  @override
  Widget build(BuildContext context) {
    final (fg, bg) = warnaLaporan(laporan);
    final text = laporan.isSelesai
        ? 'Selesai'
        : laporan.isHilang
            ? 'Hilang'
            : 'Ditemukan';
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration:
          BoxDecoration(color: bg, borderRadius: BorderRadius.circular(20)),
      child: Text(text,
          style:
              TextStyle(color: fg, fontSize: 11, fontWeight: FontWeight.w600)),
    );
  }
}

/// Kotak ikon KTM berwarna (hijau = ditemukan, merah = hilang, abu = selesai).
class KtmIconBox extends StatelessWidget {
  const KtmIconBox({super.key, required this.laporan, this.size = 48});

  final Laporan laporan;
  final double size;

  @override
  Widget build(BuildContext context) {
    final (fg, bg) = warnaLaporan(laporan);
    return Container(
      width: size,
      height: size,
      decoration:
          BoxDecoration(color: bg, borderRadius: BorderRadius.circular(12)),
      child: Icon(Icons.badge_outlined, color: fg),
    );
  }
}

/// Kotak ikon kecil berlatar biru tint (dipakai di Detail & Profil).
class IconTile extends StatelessWidget {
  const IconTile(this.icon, {super.key});

  final IconData icon;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 32,
      height: 32,
      decoration: BoxDecoration(
        color: AppColors.biruTint,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Icon(icon, size: 18, color: AppColors.biruIts),
    );
  }
}

/// Baris info: ikon + label kecil + nilai (Detail Laporan & Profil).
class InfoRow extends StatelessWidget {
  const InfoRow(
      {super.key, required this.icon, required this.label, required this.value});

  final IconData icon;
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          IconTile(icon),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(label,
                    style: const TextStyle(
                        fontSize: 11, color: AppColors.teksSekunder)),
                const SizedBox(height: 2),
                Text(value, style: const TextStyle(fontSize: 14.5)),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// Kotak catatan berwarna (info biru muda / peringatan kuning).
class NoteBox extends StatelessWidget {
  const NoteBox({
    super.key,
    required this.child,
    this.icon = Icons.info_outline,
    this.color = AppColors.biruMudaTint,
    this.iconColor = AppColors.biruIts,
  });

  const NoteBox.warning({super.key, required this.child})
      : icon = Icons.info_outline,
        color = AppColors.kuningTint,
        iconColor = const Color(0xFF8A7A00);

  final Widget child;
  final IconData icon;
  final Color color;
  final Color iconColor;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(14),
      decoration:
          BoxDecoration(color: color, borderRadius: BorderRadius.circular(12)),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 18, color: iconColor),
          const SizedBox(width: 10),
          Expanded(
            child: DefaultTextStyle.merge(
              style: const TextStyle(
                  fontSize: 12.5, color: AppColors.teksUtama, height: 1.4),
              child: child,
            ),
          ),
        ],
      ),
    );
  }
}

/// Tombol sekunder berlatar tint (Ubah, Unduh, Ganti File, Hapus).
class TintButton extends StatelessWidget {
  const TintButton({
    super.key,
    required this.label,
    required this.icon,
    required this.onPressed,
    this.foreground = AppColors.biruIts,
    this.background = AppColors.biruTint,
    this.height = 44,
  });

  final String label;
  final IconData icon;
  final VoidCallback? onPressed;
  final Color foreground;
  final Color background;
  final double height;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: height,
      child: TextButton.icon(
        onPressed: onPressed,
        icon: Icon(icon, size: 18),
        label: Text(label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(fontWeight: FontWeight.w600)),
        style: TextButton.styleFrom(
          foregroundColor: foreground,
          backgroundColor: background,
          padding: const EdgeInsets.symmetric(horizontal: 8),
          shape:
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
        ),
      ),
    );
  }
}

/// Tampilan saat gagal memuat data, dengan tombol coba lagi.
class ErrorRetry extends StatelessWidget {
  const ErrorRetry({super.key, required this.error, required this.onRetry});

  final Object error;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.cloud_off, size: 48, color: AppColors.teksRedup),
            const SizedBox(height: 12),
            Text('Gagal memuat data.\n$error',
                textAlign: TextAlign.center,
                style: const TextStyle(color: AppColors.teksSekunder)),
            TextButton(onPressed: onRetry, child: const Text('Coba lagi')),
          ],
        ),
      ),
    );
  }
}

void showSnack(BuildContext context, String message, {bool error = false}) {
  ScaffoldMessenger.of(context)
    ..hideCurrentSnackBar()
    ..showSnackBar(SnackBar(
      content: Text(message),
      backgroundColor: error ? AppColors.hilang : AppColors.teksUtama,
    ));
}

/// Dialog konfirmasi ya/tidak. Mengembalikan true jika dikonfirmasi.
Future<bool> konfirmasi(
  BuildContext context, {
  required String judul,
  required String isi,
  String ya = 'Ya',
  bool bahaya = false,
}) async {
  final hasil = await showDialog<bool>(
    context: context,
    builder: (ctx) => AlertDialog(
      title: Text(judul),
      content: Text(isi),
      actions: [
        TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Batal')),
        TextButton(
          onPressed: () => Navigator.pop(ctx, true),
          style: TextButton.styleFrom(
              foregroundColor: bahaya ? AppColors.hilang : AppColors.biruIts),
          child: Text(ya),
        ),
      ],
    ),
  );
  return hasil ?? false;
}
