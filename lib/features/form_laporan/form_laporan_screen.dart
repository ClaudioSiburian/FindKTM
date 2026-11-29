import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';

import '../../core/theme/app_colors.dart';
import '../../core/utils/departemen.dart';
import '../../core/utils/format.dart';
import '../../core/widgets/app_widgets.dart';
import '../../core/widgets/dashed_border.dart';
import '../../models/laporan.dart';
import '../../services/auth_service.dart';
import '../../services/laporan_service.dart';
import '../../services/pengguna_service.dart';
import '../../services/storage_service.dart';

/// Layar 5 · Form Laporan — "Lapor KTM" mode KTM Ditemukan,
/// dan 5b · mode KTM Hilang. Jika [laporan] diisi, form menjadi mode ubah.
class FormLaporanScreen extends StatefulWidget {
  const FormLaporanScreen({super.key, this.laporan});

  final Laporan? laporan;

  @override
  State<FormLaporanScreen> createState() => _FormLaporanScreenState();
}

class _FormLaporanScreenState extends State<FormLaporanScreen> {
  final _form = GlobalKey<FormState>();
  final _nama = TextEditingController();
  final _nrp = TextEditingController();
  final _lokasi = TextEditingController();
  final _dititipkan = TextEditingController();
  final _keterangan = TextEditingController();

  late bool _hilang;
  String? _departemen;
  DateTime _tanggal = DateTime.now();
  TimeOfDay? _jam;
  Uint8List? _fotoBaru;
  String? _namaFotoBaru;
  bool _menyimpan = false;

  bool get _modeUbah => widget.laporan != null;

  @override
  void initState() {
    super.initState();
    final l = widget.laporan;
    _hilang = l?.isHilang ?? false;
    if (l != null) {
      _nama.text = l.namaPemilik;
      _nrp.text = l.nrpPemilik ?? '';
      _lokasi.text = l.lokasi;
      _dititipkan.text = l.lokasiDititipkan ?? '';
      _keterangan.text = l.keterangan ?? '';
      _departemen = l.departemenPemilik;
      _tanggal = l.tanggal;
      if (l.jamPerkiraan != null) {
        final p = l.jamPerkiraan!.split(':');
        _jam = TimeOfDay(hour: int.parse(p[0]), minute: int.parse(p[1]));
      }
    }
  }

  @override
  void dispose() {
    for (final c in [_nama, _nrp, _lokasi, _dititipkan, _keterangan]) {
      c.dispose();
    }
    super.dispose();
  }

  /// Mode KTM Hilang biasanya untuk KTM sendiri → isi otomatis dari profil.
  Future<void> _pilihMode(bool hilang) async {
    setState(() => _hilang = hilang);
    if (hilang && !_modeUbah && _nama.text.isEmpty) {
      final p = await PenggunaService.ambilProfil(AuthService.uid);
      if (p == null || !mounted) return;
      setState(() {
        _nama.text = p.nama;
        _nrp.text = p.nrp;
        if (daftarDepartemen.contains(p.departemen)) {
          _departemen = p.departemen;
        }
      });
    }
  }

  Future<void> _pilihTanggal() async {
    final d = await showDatePicker(
      context: context,
      initialDate: _tanggal,
      firstDate: DateTime(2020),
      lastDate: DateTime.now(),
    );
    if (d != null) setState(() => _tanggal = d);
  }

  Future<void> _pilihJam() async {
    final t = await showTimePicker(
        context: context, initialTime: _jam ?? TimeOfDay.now());
    if (t != null) setState(() => _jam = t);
  }

  Future<void> _pilihFoto() async {
    final f = await ImagePicker()
        .pickImage(source: ImageSource.gallery, maxWidth: 1600);
    if (f == null) return;
    final bytes = await f.readAsBytes();
    setState(() {
      _fotoBaru = bytes;
      _namaFotoBaru = f.name;
    });
  }

  String? _teks(TextEditingController c) =>
      c.text.trim().isEmpty ? null : c.text.trim();

  Future<void> _simpan() async {
    if (!_form.currentState!.validate()) return;
    setState(() => _menyimpan = true);
    try {
      final uid = AuthService.uid;
      var foto = _hilang ? null : widget.laporan?.foto;
      if (!_hilang && _fotoBaru != null) {
        foto = await StorageService.uploadFotoKtm(
            _fotoBaru!, _namaFotoBaru ?? 'foto.jpg', uid);
      }
      final l = Laporan(
        idPengguna: uid,
        jenis: _hilang ? 'hilang' : 'ditemukan',
        status: widget.laporan?.status ?? 'aktif',
        namaPemilik: _nama.text.trim(),
        nrpPemilik: _teks(_nrp),
        departemenPemilik: _hilang ? _departemen : null,
        tanggal: _tanggal,
        jamPerkiraan: _hilang && _jam != null
            ? '${_jam!.hour.toString().padLeft(2, '0')}:${_jam!.minute.toString().padLeft(2, '0')}'
            : null,
        lokasi: _lokasi.text.trim(),
        lokasiDititipkan: _hilang ? null : _teks(_dititipkan),
        keterangan: _hilang ? _teks(_keterangan) : widget.laporan?.keterangan,
        foto: foto,
      );
      if (_modeUbah) {
        await LaporanService.ubah(widget.laporan!.idLaporan!, l);
      } else {
        await LaporanService.tambah(l);
      }
      if (!mounted) return;
      showSnack(context, _modeUbah ? 'Laporan diperbarui.' : 'Laporan disimpan.');
      Navigator.of(context).pop(true);
    } catch (e) {
      if (mounted) showSnack(context, 'Gagal menyimpan: $e', error: true);
    } finally {
      if (mounted) setState(() => _menyimpan = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: SingleChildScrollView(
                child: ResponsiveBody(
                  child: Form(
                    key: _form,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        BackTitle(
                            title: _modeUbah ? 'Ubah Laporan' : 'Lapor KTM'),
                        const SizedBox(height: 16),
                        _ToggleJenis(
                          hilang: _hilang,
                          onChanged: _modeUbah ? null : _pilihMode,
                        ),
                        const SizedBox(height: 16),
                        LabeledField(
                          label: 'Nama pemilik KTM',
                          child: TextFormField(
                            controller: _nama,
                            textCapitalization: TextCapitalization.words,
                            decoration: const InputDecoration(
                                hintText: 'Nama yang tertera di KTM',
                                prefixIcon: Icon(Icons.person_outline)),
                            validator: wajib,
                          ),
                        ),
                        ..._hilang ? _isianHilang() : _isianDitemukan(),
                      ],
                    ),
                  ),
                ),
              ),
            ),
            ResponsiveBody(
              child: FilledButton(
                onPressed: _menyimpan ? null : _simpan,
                child: _menyimpan
                    ? const SizedBox(
                        width: 20,
                        height: 20,
                        child: CircularProgressIndicator(
                            strokeWidth: 2, color: Colors.white))
                    : const Text('Simpan Laporan'),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _inputTanggal() => _KotakPilih(
        teks: formatTanggalInput(_tanggal),
        ikon: Icons.calendar_today_outlined,
        onTap: _pilihTanggal,
      );

  List<Widget> _isianDitemukan() => [
        _DuaKolom(
          kiri: LabeledField(
            label: 'NRP pemilik KTM',
            child: TextFormField(
              controller: _nrp,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(hintText: '5026231xxx'),
              validator: (v) =>
                  (v == null || v.trim().isEmpty) ? null : validasiNrp(v),
            ),
          ),
          kanan: LabeledField(label: 'Tanggal', child: _inputTanggal()),
        ),
        LabeledField(
          label: 'Lokasi ditemukan',
          child: TextFormField(
            controller: _lokasi,
            decoration: const InputDecoration(
                hintText: 'Contoh: Perpustakaan ITS',
                prefixIcon: Icon(Icons.location_on_outlined)),
            validator: wajib,
          ),
        ),
        LabeledField(
          label: 'KTM dititipkan di',
          child: TextFormField(
            controller: _dititipkan,
            decoration: const InputDecoration(
                hintText: 'Contoh: Resepsionis Perpustakaan',
                prefixIcon: Icon(Icons.apartment_outlined)),
          ),
        ),
        LabeledField(
          label: 'Foto KTM',
          child: _UnggahFoto(
            bytes: _fotoBaru,
            adaFotoLama: widget.laporan?.foto != null,
            onTap: _pilihFoto,
          ),
        ),
      ];

  List<Widget> _isianHilang() => [
        _DuaKolom(
          kiri: LabeledField(
            label: 'NRP',
            child: TextFormField(
              controller: _nrp,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(hintText: '5026231xxx'),
              validator: validasiNrp,
            ),
          ),
          kanan: LabeledField(
            label: 'Departemen',
            child: DropdownButtonFormField<String>(
              initialValue: _departemen,
              isExpanded: true,
              style: const TextStyle(fontSize: 14, color: AppColors.teksUtama),
              hint: const Text('Pilih'),
              items: [
                for (final d in daftarDepartemen)
                  DropdownMenuItem(
                      value: d,
                      child: Text(d, overflow: TextOverflow.ellipsis)),
              ],
              onChanged: (v) => setState(() => _departemen = v),
            ),
          ),
        ),
        LabeledField(
          label: 'Perkiraan lokasi hilang',
          child: TextFormField(
            controller: _lokasi,
            decoration: const InputDecoration(
                hintText: 'Contoh: Taman Alumni',
                prefixIcon: Icon(Icons.location_on_outlined)),
            validator: wajib,
          ),
        ),
        _DuaKolom(
          kiri:
              LabeledField(label: 'Perkiraan tanggal', child: _inputTanggal()),
          kanan: LabeledField(
            label: 'Perkiraan jam',
            child: _KotakPilih(
              teks: _jam == null ? 'Pilih jam' : formatJam(_jam!),
              redup: _jam == null,
              ikon: Icons.schedule,
              onTap: _pilihJam,
            ),
          ),
        ),
        LabeledField(
          label: 'Keterangan (opsional)',
          child: TextFormField(
            controller: _keterangan,
            minLines: 3,
            maxLines: 5,
            decoration: const InputDecoration(
                hintText: 'Ceritakan singkat kronologi KTM hilang'),
          ),
        ),
      ];
}

/// Tombol segmen "KTM Hilang | KTM Ditemukan".
class _ToggleJenis extends StatelessWidget {
  const _ToggleJenis({required this.hilang, this.onChanged});

  final bool hilang;
  final ValueChanged<bool>? onChanged;

  @override
  Widget build(BuildContext context) {
    Widget tombol(String label, bool nilai) {
      final aktif = hilang == nilai;
      return Expanded(
        child: Material(
          color: aktif ? AppColors.biruIts : Colors.transparent,
          borderRadius: BorderRadius.circular(10),
          child: InkWell(
            borderRadius: BorderRadius.circular(10),
            onTap: onChanged == null ? null : () => onChanged!(nilai),
            child: SizedBox(
              height: 40,
              child: Center(
                child: Text(label,
                    style: TextStyle(
                        fontWeight: FontWeight.w600,
                        color: aktif ? Colors.white : AppColors.teksUtama)),
              ),
            ),
          ),
        ),
      );
    }

    return Container(
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.border),
      ),
      child: Row(children: [
        tombol('KTM Hilang', true),
        tombol('KTM Ditemukan', false),
      ]),
    );
  }
}

class _DuaKolom extends StatelessWidget {
  const _DuaKolom({required this.kiri, required this.kanan});

  final Widget kiri;
  final Widget kanan;

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(child: kiri),
        const SizedBox(width: 10),
        Expanded(child: kanan),
      ],
    );
  }
}

/// Kotak seperti input, untuk memilih tanggal/jam.
class _KotakPilih extends StatelessWidget {
  const _KotakPilih({
    required this.teks,
    required this.ikon,
    required this.onTap,
    this.redup = false,
  });

  final String teks;
  final IconData ikon;
  final VoidCallback onTap;
  final bool redup;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      borderRadius: BorderRadius.circular(12),
      onTap: onTap,
      child: InputDecorator(
        decoration: InputDecoration(
            suffixIcon: Icon(ikon, size: 20),
            contentPadding:
                const EdgeInsets.symmetric(horizontal: 14, vertical: 14)),
        child: Text(teks,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
                color: redup ? AppColors.teksRedup : AppColors.teksUtama)),
      ),
    );
  }
}

/// Area putus-putus "Ketuk untuk unggah foto KTM".
class _UnggahFoto extends StatelessWidget {
  const _UnggahFoto(
      {this.bytes, required this.adaFotoLama, required this.onTap});

  final Uint8List? bytes;
  final bool adaFotoLama;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      borderRadius: BorderRadius.circular(12),
      onTap: onTap,
      child: CustomPaint(
        painter: DashedBorderPainter(),
        child: SizedBox(
          height: 110,
          width: double.infinity,
          child: bytes != null
              ? ClipRRect(
                  borderRadius: BorderRadius.circular(12),
                  child: Image.memory(bytes!, fit: BoxFit.cover))
              : Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Icon(Icons.photo_camera_outlined,
                        color: AppColors.biruIts),
                    const SizedBox(height: 8),
                    Text(
                        adaFotoLama
                            ? 'Foto sudah ada · ketuk untuk mengganti'
                            : 'Ketuk untuk unggah foto KTM',
                        style: const TextStyle(
                            fontSize: 13, color: AppColors.teksSekunder)),
                  ],
                ),
        ),
      ),
    );
  }
}
