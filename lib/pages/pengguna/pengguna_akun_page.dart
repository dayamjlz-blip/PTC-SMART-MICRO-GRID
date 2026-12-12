import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import 'package:smart_mikro_grid/pages/catatan/notes_page.dart';
import 'package:smart_mikro_grid/state/account_state.dart';

class PenggunaAkunPage extends StatefulWidget {
  final String nama;
  final String email;

  const PenggunaAkunPage({
    super.key,
    this.nama = 'Andi Pratama',
    this.email = 'andi.pratama@ith.ac.id',
  });

  @override
  State<PenggunaAkunPage> createState() => _PenggunaAkunPageState();
}

class _PenggunaAkunPageState extends State<PenggunaAkunPage> {
  late TextEditingController _namaController;
  late String _nama;

  static const Color navy = Color(0xFF20345F);

  // GANTI dengan email customer service Anda yang asli (tanpa spasi, ada @).
  static const String _emailCs = 'cs.smartmicrogrid@gmail.com';

  @override
  void initState() {
    super.initState();
    _nama = widget.nama;
    _namaController = TextEditingController(text: _nama);
  }

  @override
  void dispose() {
    _namaController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      height: double.infinity,
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            Color(0xFFE7EDF9),
            Color(0xFF9DB2DA),
            Color(0xFF5774B0),
          ],
          stops: [0.0, 0.55, 1.0],
        ),
      ),
      child: SafeArea(
        child: CustomScrollView(
          physics: const ClampingScrollPhysics(),
          slivers: [
            SliverFillRemaining(
              hasScrollBody: false,
              child: Padding(
                padding: const EdgeInsets.fromLTRB(20, 20, 20, 20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Profil Pengguna',
                      style: TextStyle(
                        fontSize: 24,
                        fontWeight: FontWeight.w800,
                        color: navy,
                        letterSpacing: -0.3,
                      ),
                    ),
                    const SizedBox(height: 20),

                    _card(
                      child: Row(
                        children: [
                          Container(
                            padding: const EdgeInsets.all(3),
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              border: Border.all(
                                color: navy.withValues(alpha: 0.18),
                                width: 2,
                              ),
                            ),
                            child: CircleAvatar(
                              radius: 30,
                              backgroundColor: navy,
                              child: Text(
                                _nama.isNotEmpty ? _nama[0].toUpperCase() : 'U',
                                style: const TextStyle(
                                  fontSize: 26,
                                  color: Colors.white,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(width: 16),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  _nama,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: const TextStyle(
                                    fontSize: 18,
                                    fontWeight: FontWeight.bold,
                                    color: navy,
                                  ),
                                ),
                                const SizedBox(height: 3),
                                Text(
                                  widget.email,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: const TextStyle(
                                    fontSize: 13,
                                    color: Color(0xFF5B6475),
                                  ),
                                ),
                                const SizedBox(height: 10),
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 11,
                                    vertical: 4,
                                  ),
                                  decoration: BoxDecoration(
                                    color: navy.withValues(alpha: 0.1),
                                    borderRadius: BorderRadius.circular(20),
                                  ),
                                  child: const Text(
                                    'User',
                                    style: TextStyle(
                                      fontSize: 11.5,
                                      color: navy,
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),

                    const SizedBox(height: 22),

                    _group([
                      _menuItem(
                        icon: Icons.edit_rounded,
                        title: 'Edit nama profil',
                        onTap: _editNama,
                      ),
                      _menuItem(
                        icon: Icons.lock_rounded,
                        title: 'Ganti kata sandi',
                        onTap: _gantiPassword,
                      ),
                      _menuItem(
                        icon: Icons.sticky_note_2_rounded,
                        title: 'Catatan Cloud',
                        onTap: () => Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => const NotesPage(),
                          ),
                        ),
                      ),
                      _menuItem(
                        icon: Icons.support_agent_rounded,
                        title: 'Bantuan',
                        onTap: _bantuan,
                      ),
                    ]),

                    const SizedBox(height: 14),

                    _group([
                      _menuItem(
                        icon: Icons.logout_rounded,
                        title: 'Keluar',
                        iconColor: const Color(0xFFD32F2F),
                        textColor: const Color(0xFFD32F2F),
                        onTap: _konfirmasiKeluar,
                      ),
                    ]),

                    const Spacer(),
                    const SizedBox(height: 24),

                    const Center(
                      child: Text(
                        'Energi bersih, masa depan lebih baik',
                        style: TextStyle(
                          fontSize: 12.5,
                          color: Colors.white,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _card({required Widget child}) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.96),
        borderRadius: BorderRadius.circular(22),
        boxShadow: [
          BoxShadow(
            color: navy.withValues(alpha: 0.12),
            blurRadius: 18,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: child,
    );
  }

  Widget _group(List<Widget> items) {
    final children = <Widget>[];
    for (var i = 0; i < items.length; i++) {
      children.add(items[i]);
      if (i != items.length - 1) {
        children.add(
          Divider(
            height: 1,
            thickness: 1,
            indent: 68,
            endIndent: 16,
            color: navy.withValues(alpha: 0.07),
          ),
        );
      }
    }

    return Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: navy.withValues(alpha: 0.08),
            blurRadius: 14,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Material(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        clipBehavior: Clip.antiAlias,
        child: Column(children: children),
      ),
    );
  }

  Widget _menuItem({
    required IconData icon,
    required String title,
    required VoidCallback onTap,
    Color iconColor = navy,
    Color textColor = navy,
  }) {
    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        child: Row(
          children: [
            Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                color: iconColor.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(icon, size: 20, color: iconColor),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Text(
                title,
                style: TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w500,
                  color: textColor,
                ),
              ),
            ),
            Icon(
              Icons.chevron_right_rounded,
              color: textColor.withValues(alpha: 0.45),
              size: 22,
            ),
          ],
        ),
      ),
    );
  }

  void _snack(String pesan) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(pesan)),
    );
  }

  // ---------------------------------------------------------------- EDIT NAMA
  void _editNama() {
    _namaController.text = _nama;

    showDialog(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: const Text('Edit nama profil'),
          content: TextField(
            controller: _namaController,
            autofocus: true,
            decoration: const InputDecoration(
              labelText: 'Nama pengguna',
              border: OutlineInputBorder(),
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext),
              child: const Text('Batal'),
            ),
            ElevatedButton(
              onPressed: () {
                final namaBaru = _namaController.text.trim();
                if (namaBaru.isEmpty) return;

                setState(() => _nama = namaBaru);
                context.read<AccountState>().updateName(namaBaru);
                Navigator.pop(dialogContext);
                _snack('Nama profil diperbarui');
              },
              child: const Text('Simpan'),
            ),
          ],
        );
      },
    );
  }

  // ------------------------------------------------------------ GANTI PASSWORD
  void _gantiPassword() {
    final passwordController = TextEditingController();
    final konfirmasiController = TextEditingController();
    String? pesanError;

    showDialog(
      context: context,
      builder: (dialogContext) {
        return StatefulBuilder(
          builder: (context, setDialogState) {
            return AlertDialog(
              title: const Text('Ganti kata sandi'),
              content: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  TextField(
                    controller: passwordController,
                    obscureText: true,
                    decoration: const InputDecoration(
                      labelText: 'Kata sandi baru (min. 8 karakter)',
                    ),
                  ),
                  const SizedBox(height: 10),
                  TextField(
                    controller: konfirmasiController,
                    obscureText: true,
                    decoration: InputDecoration(
                      labelText: 'Konfirmasi kata sandi',
                      errorText: pesanError,
                    ),
                  ),
                ],
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(dialogContext),
                  child: const Text('Batal'),
                ),
                ElevatedButton(
                  onPressed: () {
                    if (passwordController.text.length < 8) {
                      setDialogState(
                        () => pesanError = 'Kata sandi minimal 8 karakter',
                      );
                      return;
                    }
                    if (passwordController.text !=
                        konfirmasiController.text) {
                      setDialogState(
                        () => pesanError = 'Konfirmasi kata sandi tidak cocok',
                      );
                      return;
                    }

                    // TODO: panggil API/Firebase untuk mengubah kata sandi
                    Navigator.pop(dialogContext);
                    _snack('Fitur perubahan kata sandi belum terhubung.');
                  },
                  child: const Text('Simpan'),
                ),
              ],
            );
          },
        );
      },
    ).then((_) {
      passwordController.dispose();
      konfirmasiController.dispose();
    });
  }

  // ------------------------------------------------------------------ BANTUAN
  void _bantuan() {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(22)),
      ),
      builder: (sheetContext) {
        return Padding(
          padding: const EdgeInsets.fromLTRB(20, 14, 20, 26),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Center(
                child: Container(
                  width: 40,
                  height: 4,
                  decoration: BoxDecoration(
                    color: const Color(0xFFC5CDE0),
                    borderRadius: BorderRadius.circular(9),
                  ),
                ),
              ),
              const SizedBox(height: 16),
              const Row(
                children: [
                  Icon(Icons.support_agent, color: navy),
                  SizedBox(width: 10),
                  Text(
                    'Bantuan · Customer Service',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      color: navy,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              const Text(
                'Jika Anda memiliki kendala, silakan konfirmasi ke email kami.',
                style: TextStyle(
                  fontSize: 13,
                  height: 1.5,
                  color: Colors.black54,
                ),
              ),
              const SizedBox(height: 14),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
                decoration: BoxDecoration(
                  color: const Color(0xFFF5F7FB),
                  borderRadius: BorderRadius.circular(13),
                ),
                child: Row(
                  children: [
                    const Icon(Icons.email_outlined, size: 18, color: navy),
                    const SizedBox(width: 10),
                    const Expanded(
                      child: SelectableText(
                        _emailCs,
                        style: TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w600,
                          color: navy,
                        ),
                      ),
                    ),
                    IconButton(
                      tooltip: 'Salin email',
                      icon: const Icon(Icons.copy, size: 18),
                      onPressed: () async {
                        await Clipboard.setData(
                          const ClipboardData(text: _emailCs),
                        );
                        if (sheetContext.mounted) Navigator.pop(sheetContext);
                        if (!mounted) return;
                        _snack('Email disalin');
                      },
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 10),
              const Text(
                'Sertakan nama akun dan penjelasan singkat kendala Anda '
                'agar lebih cepat ditangani.',
                style: TextStyle(
                  fontSize: 11.5,
                  height: 1.5,
                  color: Colors.black54,
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  // -------------------------------------------------------------------- KELUAR
  void _konfirmasiKeluar() {
    showDialog(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: const Text('Keluar akun'),
          content: const Text('Apakah kamu yakin ingin keluar dari akun?'),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext),
              child: const Text('Batal'),
            ),
            ElevatedButton(
              onPressed: () {
                Navigator.pop(dialogContext);

                // signOut; AuthGate otomatis menampilkan halaman Welcome.
                context.read<AccountState>().logout();
              },
              child: const Text('Keluar'),
            ),
          ],
        );
      },
    );
  }
}