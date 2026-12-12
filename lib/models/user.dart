/// Profil pengguna. Kata sandi TIDAK disimpan di sini:
/// kata sandi dikelola sepenuhnya oleh Firebase Authentication.
class User {
  final String name;
  final String email;
  final String role; // 'Admin' atau 'Pengguna'

  const User({
    required this.name,
    required this.email,
    required this.role,
  });

  User copyWith({String? name, String? role}) {
    return User(
      name: name ?? this.name,
      email: email,
      role: role ?? this.role,
    );
  }

  Map<String, Object?> toMap() => {
        'name': name,
        'email': email,
        'role': role,
      };

  /// Tahan terhadap data lama: field `nama` (selain `name`) dan role
  /// huruf kecil ('admin' / 'pengguna') dinormalkan ke 'Admin' / 'Pengguna'.
  factory User.fromMap(Map<String, Object?> map) {
    final rawRole = (map['role'] as String?)?.trim().toLowerCase();
    return User(
      name: ((map['name'] ?? map['nama']) as String?) ?? '-',
      email: (map['email'] as String?) ?? '-',
      role: rawRole == 'admin' ? 'Admin' : 'Pengguna',
    );
  }
}
