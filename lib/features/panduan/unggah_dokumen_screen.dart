import 'dart:typed_data';

import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';

import '../../core/theme/app_colors.dart';
import '../../core/utils/format.dart';
import '../../core/widgets/app_widgets.dart';
import '../../core/widgets/dashed_border.dart';
import '../../models/panduan.dart';
import '../../services/auth_service.dart';
import '../../services/panduan_service.dart';

/// Layar 7b · Unggah Dokumen (dibuka dari langkah 3, 5, atau 6 di Panduan).
class UnggahDokumenScreen extends StatefulWidget {
  const UnggahDokumenScreen({super.key, required this.langkah, this.dokumen});

  final LangkahPanduan langkah;
  final DokumenPanduan? dokumen;

  @override
  State<UnggahDokumenScreen> createState() => _UnggahDokumenScreenState();
}

class _UnggahDokumenScreenState extends State<UnggahDokumenScreen> {
  static const _maksKb = 5 * 1024;

  DokumenPanduan? _dokumen;
  String? _namaUpload; // file yang sedang diunggah
  bool _sibuk = false;

  @override
  void initState() {
    super.initState();
    _dokumen = widget.dokumen;
  }

  Future<void> _pilihFile() async {
    final PlatformFile f;
    final Uint8List bytes;
    try {
      final dipilih = await FilePicker.pickFile(
        type: FileType.custom,
        allowedExtensions: const ['pdf', 'jpg', 'jpeg', 'png'],
      );
      if (dipilih == null) return; // dibatalkan
      f = dipilih;
      bytes = await f.readAsBytes();
    } catch (e) {
      // Sebelumnya error di sini tidak tertangkap sehingga tidak ada apa-apa
      // yang terjadi. Contoh: plugin belum terdaftar (perlu full restart).
      if (mounted) showSnack(context, 'Gagal membuka file: $e', error: true);
      return;
    }
    if (bytes.length > _maksKb * 1024) {
      if (mounted) showSnack(context, 'Ukuran file maksimal 5 MB.', error: true);
      return;
    }
    setState(() {
      _sibuk = true;
      _namaUpload = f.name;
    });
    try {
      await PanduanService.unggahDokumen(
        uid: AuthService.uid,
        langkah: widget.langkah,
        bytes: bytes,
        namaFile: f.name,
        lama: _dokumen,
      );
      final status = await PanduanService.ambilStatus(AuthService.uid);
      if (!mounted) return;
      setState(() => _dokumen = status.dokumen[widget.langkah.nomor]);
      showSnack(context,
          'Berhasil diunggah. Langkah ${widget.langkah.nomor} tercentang.');
    } catch (e) {
      if (mounted) showSnack(context, 'Gagal mengunggah: $e', error: true);
    } finally {
      if (mounted) {
        setState(() {
          _sibuk = false;
          _namaUpload = null;
        });
      }
    }
  }

  Future<void> _hapus() async {
    final d = _dokumen;
    if (d == null) return;
    final ok = await konfirmasi(context,
        judul: 'Hapus file?',
        isi: 'Centang langkah ${widget.langkah.nomor} juga akan dihapus.',
        ya: 'Hapus',
        bahaya: true);
    if (!ok) return;
    setState(() => _sibuk = true);
    try {
      await PanduanService.hapusDokumen(AuthService.uid, d);
      if (mounted) setState(() => _dokumen = null);
    } catch (e) {
      if (mounted) showSnack(context, 'Gagal menghapus: $e', error: true);
    } finally {
      if (mounted) setState(() => _sibuk = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = widget.langkah;
    return Scaffold(
      body: SafeArea(
        child: SingleChildScrollView(
          child: ResponsiveBody(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const BackTitle(title: 'Unggah Dokumen'),
                const SizedBox(height: 18),
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                  decoration: BoxDecoration(
                    color: AppColors.biruTint,
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(
                      'Langkah ${l.nomor} dari ${LangkahPanduan.semua.length}',
                      style: const TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w600,
                          color: AppColors.biruIts)),
                ),
                const SizedBox(height: 8),
                Text('Unggah ${l.dokumen!.label}',
                    style: const TextStyle(
                        fontSize: 20, fontWeight: FontWeight.w800)),
                const SizedBox(height: 4),
                Text(
                    l.keterangan ??
                        'Foto atau pindai dokumen, lalu unggah di sini.',
                    style: const TextStyle(
                        fontSize: 13, color: AppColors.teksSekunder)),
                const SizedBox(height: 16),
                InkWell(
                  borderRadius: BorderRadius.circular(12),
                  onTap: _sibuk ? null : _pilihFile,
                  child: CustomPaint(
                    painter: DashedBorderPainter(),
                    child: const SizedBox(
                      height: 130,
                      width: double.infinity,
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          CircleAvatar(
                            radius: 20,
                            backgroundColor: AppColors.biruTint,
                            child: Icon(Icons.upload_outlined,
                                color: AppColors.biruIts),
                          ),
                          SizedBox(height: 10),
                          Text('Ketuk untuk memilih file',
                              style: TextStyle(fontWeight: FontWeight.w700)),
                          SizedBox(height: 2),
                          Text('PDF, JPG, atau PNG · maks 5 MB',
                              style: TextStyle(
                                  fontSize: 12,
                                  color: AppColors.teksSekunder)),
                        ],
                      ),
                    ),
                  ),
                ),
                if (_dokumen != null || _namaUpload != null) ...[
                  const SizedBox(height: 16),
                  const Text('File terunggah',
                      style: TextStyle(
                          fontSize: 12.5, color: AppColors.teksSekunder)),
                  const SizedBox(height: 8),
                  _KartuFile(
                    nama: _namaUpload ?? _dokumen!.namaFile,
                    tipe: (_namaUpload ?? _dokumen!.namaFile)
                        .split('.')
                        .last
                        .toUpperCase(),
                    ukuranKb: _namaUpload == null ? _dokumen!.ukuranKb : null,
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      Expanded(
                        child: SizedBox(
                          height: 46,
                          child: OutlinedButton.icon(
                            onPressed: _sibuk ? null : _pilihFile,
                            icon: const Icon(Icons.sync, size: 18),
                            label: const Text('Ganti File'),
                            style: OutlinedButton.styleFrom(
                              foregroundColor: AppColors.biruIts,
                              backgroundColor: AppColors.surface,
                              side: const BorderSide(color: AppColors.border),
                              shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(12)),
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: TintButton(
                          label: 'Hapus',
                          icon: Icons.delete_outline,
                          onPressed:
                              _sibuk || _dokumen == null ? null : _hapus,
                          foreground: AppColors.hilang,
                          background: AppColors.hilangTint,
                          height: 46,
                        ),
                      ),
                    ],
                  ),
                ],
                const SizedBox(height: 16),
                NoteBox(
                  icon: Icons.check,
                  child: Text.rich(TextSpan(children: [
                    TextSpan(
                        text: 'Langkah ${l.nomor} otomatis tercentang\n',
                        style: const TextStyle(
                            fontWeight: FontWeight.w700,
                            color: AppColors.biruIts)),
                    const TextSpan(
                        text:
                            'setelah file berhasil diunggah. File dikunci setelah pembayaran.'),
                  ])),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _KartuFile extends StatelessWidget {
  const _KartuFile({required this.nama, required this.tipe, this.ukuranKb});

  final String nama;
  final String tipe;
  final int? ukuranKb; // null = sedang diunggah

  @override
  Widget build(BuildContext context) {
    final selesai = ukuranKb != null;
    return AppCard(
      child: Column(
        children: [
          Row(
            children: [
              Container(
                width: 38,
                height: 38,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: AppColors.hilangTint,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(tipe == 'JPEG' ? 'JPG' : tipe,
                    style: const TextStyle(
                        fontSize: 10,
                        fontWeight: FontWeight.w800,
                        color: AppColors.hilang)),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(nama,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(fontWeight: FontWeight.w700)),
                    Text(
                        selesai
                            ? '${formatUkuran(ukuranKb!)} · Berhasil diunggah'
                            : 'Mengunggah...',
                        style: TextStyle(
                            fontSize: 12,
                            color: selesai
                                ? AppColors.ditemukan
                                : AppColors.teksSekunder)),
                  ],
                ),
              ),
              if (selesai)
                const CircleAvatar(
                  radius: 11,
                  backgroundColor: AppColors.ditemukan,
                  child: Icon(Icons.check, size: 14, color: Colors.white),
                ),
            ],
          ),
          const SizedBox(height: 10),
          ClipRRect(
            borderRadius: BorderRadius.circular(4),
            child: LinearProgressIndicator(
              value: selesai ? 1 : null,
              minHeight: 5,
              color: AppColors.ditemukan,
              backgroundColor: AppColors.border,
            ),
          ),
        ],
      ),
    );
  }
}
