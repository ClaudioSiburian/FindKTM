/// Satu baris tabel `pengguna` (id_pengguna = auth.users.id).
class Pengguna {
  Pengguna({
    required this.idPengguna,
    required this.nama,
    required this.nrp,
    required this.departemen,
    required this.email,
    required this.noWhatsapp,
  });

  final String idPengguna;
  final String nama;
  final String nrp;
  final String departemen;
  final String email;
  final String noWhatsapp;

  factory Pengguna.fromMap(Map<String, dynamic> m) => Pengguna(
        idPengguna: m['id_pengguna'] as String,
        nama: (m['nama'] as String?) ?? '',
        nrp: (m['nrp'] as String?) ?? '',
        departemen: (m['departemen'] as String?) ?? '',
        email: (m['email'] as String?) ?? '',
        noWhatsapp: (m['no_whatsapp'] as String?) ?? '',
      );

  Pengguna copyWith({String? nama, String? departemen, String? noWhatsapp}) =>
      Pengguna(
        idPengguna: idPengguna,
        nama: nama ?? this.nama,
        nrp: nrp,
        departemen: departemen ?? this.departemen,
        email: email,
        noWhatsapp: noWhatsapp ?? this.noWhatsapp,
      );
}
