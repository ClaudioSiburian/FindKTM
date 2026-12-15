import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../core/theme/app_colors.dart';
import '../../core/utils/format.dart';
import '../../core/widgets/app_widgets.dart';
import '../../models/panduan.dart';
import '../../services/auth_service.dart';
import '../../services/panduan_service.dart';
import 'unggah_dokumen_screen.dart';

/// Layar 7 · Panduan Urus KTM — checklist 6 langkah berurutan.
class PanduanScreen extends StatefulWidget {
  const PanduanScreen({super.key, required this.status});

  final StatusPanduan status;

  @override
  State<PanduanScreen> createState() => _PanduanScreenState();
}

class _PanduanScreenState extends State<PanduanScreen> {
  int? _sedangDiproses;

  /// Salinan lokal agar centang langsung terlihat tanpa menunggu muat ulang.
  StatusPanduan? _lokal;

  StatusPanduan get s => _lokal ?? widget.status;

  @override
  void didUpdateWidget(PanduanScreen old) {
    super.didUpdateWidget(old);
    // Data baru dari server datang → buang salinan lokal.
    if (!identical(old.status, widget.status)) _lokal = null;
  }

  StatusPanduan _denganLangkah(int nomor, bool nilai) => StatusPanduan(
        selesai: {...s.selesai.where((n) => n != nomor), if (nilai) nomor},
        dokumen: s.dokumen,
        pembayaran: s.pembayaran,
        tahap: s.tahap,
      );

  /// Langkah pertama yang belum selesai = langkah aktif.
  int get _aktif => LangkahPanduan.semua
      .firstWhere((l) => !s.selesai.contains(l.nomor),
          orElse: () => LangkahPanduan.semua.last)
      .nomor;

  Future<void> _centang(LangkahPanduan l, bool nilai) async {
    // Langkah unggah dicentang otomatis setelah file diunggah.
    if (l.dokumen != null) return _bukaUnggah(l);
    // Hapus centang hanya jika langkah setelahnya belum selesai.
    if (!nilai && s.selesai.contains(l.nomor + 1)) {
      showSnack(context, 'Hapus centang langkah setelahnya terlebih dahulu.');
      return;
    }
    final sebelum = _lokal;
    setState(() {
      _sedangDiproses = l.nomor;
      _lokal = _denganLangkah(l.nomor, nilai);
    });
    try {
      await PanduanService.setLangkah(AuthService.uid, l.nomor, nilai);
    } catch (e) {
      if (mounted) {
        setState(() => _lokal = sebelum);
        showSnack(context, 'Gagal menyimpan: $e', error: true);
      }
    } finally {
      if (mounted) setState(() => _sedangDiproses = null);
    }
  }

  Future<void> _bukaUnggah(LangkahPanduan l) async {
    await Navigator.of(context).push(MaterialPageRoute(
        builder: (_) =>
            UnggahDokumenScreen(langkah: l, dokumen: s.dokumen[l.nomor])));
    // Jaring pengaman: ambil status terbaru begitu kembali dari layar unggah.
    PanduanService.picuMuatUlang();
  }

  Future<void> _unduh(String namaFile) async {
    try {
      final url = await PanduanService.urlTemplate(namaFile);
      await launchUrl(Uri.parse(url), mode: LaunchMode.externalApplication);
    } catch (_) {
      if (mounted) {
        showSnack(context, 'Template $namaFile belum tersedia di server.',
            error: true);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final total = LangkahPanduan.semua.length;
    return ListView(
      children: [
        ResponsiveBody(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const PageTitle('Panduan Urus KTM'),
              const SizedBox(height: 14),
              AppCard(
                child: Column(
                  children: [
                    Row(
                      children: [
                        const Expanded(
                          child: Text('Progres pengurusan',
                              style: TextStyle(
                                  fontSize: 13,
                                  color: AppColors.teksSekunder)),
                        ),
                        Text('${s.jumlahSelesai} dari $total langkah selesai',
                            style: const TextStyle(
                                fontSize: 13,
                                fontWeight: FontWeight.w700,
                                color: AppColors.biruIts)),
                      ],
                    ),
                    const SizedBox(height: 10),
                    ClipRRect(
                      borderRadius: BorderRadius.circular(4),
                      child: LinearProgressIndicator(
                        value: s.jumlahSelesai / total,
                        minHeight: 7,
                        color: AppColors.biruIts,
                        backgroundColor: AppColors.border,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 12),
              for (final l in LangkahPanduan.semua)
                Padding(
                  padding: const EdgeInsets.only(bottom: 10),
                  child: _KartuLangkah(
                    langkah: l,
                    selesai: s.selesai.contains(l.nomor),
                    terkunci: s.terkunci(l.nomor),
                    aktif: l.nomor == _aktif,
                    memuat: _sedangDiproses == l.nomor,
                    dokumen: s.dokumen[l.nomor],
                    onCentang: (v) => _centang(l, v),
                    onUnggah: () => _bukaUnggah(l),
                    onUnduh: _unduh,
                  ),
                ),
              const SizedBox(height: 4),
              const Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Icon(Icons.info_outline,
                      size: 16, color: AppColors.teksSekunder),
                  SizedBox(width: 6),
                  Expanded(
                    child: Text(
                        'Langkah berikutnya terbuka setelah langkah sebelumnya selesai.',
                        style: TextStyle(
                            fontSize: 12, color: AppColors.teksSekunder)),
                  ),
                ],
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _KartuLangkah extends StatelessWidget {
  const _KartuLangkah({
    required this.langkah,
    required this.selesai,
    required this.terkunci,
    required this.aktif,
    required this.memuat,
    required this.dokumen,
    required this.onCentang,
    required this.onUnggah,
    required this.onUnduh,
  });

  final LangkahPanduan langkah;
  final bool selesai;
  final bool terkunci;
  final bool aktif;
  final bool memuat;
  final DokumenPanduan? dokumen;
  final ValueChanged<bool> onCentang;
  final VoidCallback onUnggah;
  final ValueChanged<String> onUnduh;

  @override
  Widget build(BuildContext context) {
    final judul = '${langkah.nomor}. ${langkah.judul}';

    if (terkunci) {
      return Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
        decoration: BoxDecoration(
          color: AppColors.abuMuda,
          borderRadius: BorderRadius.circular(14),
        ),
        child: Row(
          children: [
            const Icon(Icons.lock_outline,
                size: 18, color: AppColors.teksRedup),
            const SizedBox(width: 12),
            Expanded(
              child: Text(judul,
                  style: const TextStyle(color: AppColors.teksRedup)),
            ),
          ],
        ),
      );
    }

    final tampilDetail = aktif && !selesai;
    return AppCard(
      borderColor: tampilDetail ? AppColors.biruIts : AppColors.border,
      padding: const EdgeInsets.fromLTRB(4, 4, 14, 4),
      onTap: tampilDetail && langkah.dokumen != null ? onUnggah : null,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              SizedBox(
                width: 44,
                height: 44,
                child: memuat
                    ? const Padding(
                        padding: EdgeInsets.all(12),
                        child: CircularProgressIndicator(strokeWidth: 2))
                    : Checkbox(
                        value: selesai,
                        activeColor: AppColors.biruIts,
                        onChanged: (v) => onCentang(v ?? false),
                      ),
              ),
              Expanded(
                child: Text(judul,
                    style: TextStyle(
                        fontSize: 14.5,
                        fontWeight:
                            tampilDetail ? FontWeight.w700 : FontWeight.w500)),
              ),
            ],
          ),
          if (dokumen != null)
            Padding(
              padding: const EdgeInsets.fromLTRB(40, 0, 0, 10),
              child: _ChipFile(dokumen: dokumen!, onGanti: onUnggah),
            ),
          if (tampilDetail) ...[
            if (langkah.keterangan != null)
              Padding(
                padding: const EdgeInsets.fromLTRB(40, 0, 0, 10),
                child: Text(langkah.keterangan!,
                    style: const TextStyle(
                        fontSize: 12.5, color: AppColors.teksSekunder)),
              ),
            for (final (label, file) in langkah.templateUnduhan)
              Padding(
                padding: const EdgeInsets.fromLTRB(40, 0, 0, 10),
                child: SizedBox(
                  width: double.infinity,
                  child: TintButton(
                      label: label,
                      icon: Icons.download_outlined,
                      onPressed: () => onUnduh(file)),
                ),
              ),
            if (langkah.dokumen != null && dokumen == null)
              Padding(
                padding: const EdgeInsets.fromLTRB(40, 0, 0, 10),
                child: SizedBox(
                  width: double.infinity,
                  child: TintButton(
                      label: 'Unggah ${langkah.dokumen!.label}',
                      icon: Icons.upload_outlined,
                      onPressed: onUnggah),
                ),
              ),
          ],
        ],
      ),
    );
  }
}

/// "surat_polisi.pdf · 1,2 MB   Ganti"
class _ChipFile extends StatelessWidget {
  const _ChipFile({required this.dokumen, required this.onGanti});

  final DokumenPanduan dokumen;
  final VoidCallback onGanti;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
            decoration: BoxDecoration(
              color: AppColors.background,
              borderRadius: BorderRadius.circular(8),
              border: Border.all(color: AppColors.border),
            ),
            child: Row(
              children: [
                const Icon(Icons.insert_drive_file_outlined,
                    size: 16, color: AppColors.teksSekunder),
                const SizedBox(width: 6),
                Expanded(
                  child: Text(
                    '${dokumen.namaFile} · ${formatUkuran(dokumen.ukuranKb)}',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                        fontSize: 12, color: AppColors.teksSekunder),
                  ),
                ),
              ],
            ),
          ),
        ),
        TextButton(
          onPressed: onGanti,
          child: const Text('Ganti',
              style: TextStyle(fontWeight: FontWeight.w700)),
        ),
      ],
    );
  }
}
