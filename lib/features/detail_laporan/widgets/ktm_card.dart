import 'package:flutter/material.dart';

import '../../../core/config/supabase_config.dart';
import '../../../core/theme/app_colors.dart';
import '../../../models/laporan.dart';
import '../../../services/storage_service.dart';

/// Kartu "KARTU TANDA MAHASISWA" berwarna biru ITS dengan aksen lingkaran
/// biru muda (kanan atas) dan kuning (kiri bawah), seperti di Figma.
class KtmCard extends StatelessWidget {
  const KtmCard({super.key, required this.laporan});

  final Laporan laporan;

  @override
  Widget build(BuildContext context) {
    return AspectRatio(
      aspectRatio: 1.75,
      child: ClipRRect(
        borderRadius: BorderRadius.circular(16),
        child: LayoutBuilder(builder: (context, c) {
          final w = c.maxWidth;
          return Container(
            color: AppColors.biruIts,
            child: Stack(
              children: [
                Positioned(
                  right: -w * 0.12,
                  top: -w * 0.14,
                  child: _Lingkaran(w * 0.42, AppColors.biruMuda),
                ),
                Positioned(
                  left: -w * 0.1,
                  bottom: -w * 0.12,
                  child: _Lingkaran(w * 0.26, AppColors.kuningIts),
                ),
                Padding(
                  padding: EdgeInsets.all(w * 0.05),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text('KARTU TANDA MAHASISWA',
                          style: TextStyle(
                              color: Colors.white,
                              fontSize: 12,
                              fontWeight: FontWeight.w800)),
                      const Text('Institut Teknologi Sepuluh Nopember',
                          style:
                              TextStyle(color: Colors.white70, fontSize: 9.5)),
                      SizedBox(height: w * 0.05),
                      Expanded(
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            AspectRatio(
                              aspectRatio: 0.82,
                              child: _Foto(path: laporan.foto),
                            ),
                            SizedBox(width: w * 0.05),
                            Expanded(
                              child: Padding(
                                padding: const EdgeInsets.only(top: 6),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(laporan.namaPemilik.toUpperCase(),
                                        maxLines: 2,
                                        overflow: TextOverflow.ellipsis,
                                        style: const TextStyle(
                                            color: Colors.white,
                                            fontSize: 14,
                                            fontWeight: FontWeight.w800)),
                                    const SizedBox(height: 4),
                                    Text(laporan.nrpPemilik ?? '-',
                                        style: const TextStyle(
                                            color: Colors.white,
                                            fontSize: 12.5)),
                                    if (laporan.departemen != null) ...[
                                      const SizedBox(height: 4),
                                      Text(
                                          'Departemen ${laporan.departemen}',
                                          maxLines: 2,
                                          style: const TextStyle(
                                              color: Colors.white70,
                                              fontSize: 11)),
                                    ],
                                  ],
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          );
        }),
      ),
    );
  }
}

class _Lingkaran extends StatelessWidget {
  const _Lingkaran(this.size, this.color);

  final double size;
  final Color color;

  @override
  Widget build(BuildContext context) => Container(
        width: size,
        height: size,
        decoration: BoxDecoration(color: color, shape: BoxShape.circle),
      );
}

/// Foto KTM dari bucket privat; ikon orang jika tidak ada foto.
class _Foto extends StatelessWidget {
  const _Foto({this.path});

  final String? path;

  @override
  Widget build(BuildContext context) {
    const kosong = Center(
        child: Icon(Icons.person_outline, color: AppColors.biruMuda, size: 40));
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(8),
      ),
      clipBehavior: Clip.antiAlias,
      child: path == null
          ? kosong
          : FutureBuilder<String>(
              future: StorageService.urlSementara(
                  SupabaseConfig.bucketFotoKtm, path!),
              builder: (context, snap) => snap.hasData
                  ? Image.network(snap.data!,
                      fit: BoxFit.cover,
                      errorBuilder: (_, _, _) => kosong)
                  : kosong,
            ),
    );
  }
}
