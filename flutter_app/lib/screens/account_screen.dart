import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

class AccountScreen extends StatefulWidget {
  const AccountScreen({
    super.key,
    required this.firebaseReady,
    required this.onProfileChanged,
  });
  final bool firebaseReady;
  final Future<void> Function() onProfileChanged;

  @override
  State<AccountScreen> createState() => _AccountScreenState();
}

class _AccountScreenState extends State<AccountScreen> {
  final _email = TextEditingController();
  final _password = TextEditingController();
  bool _register = false;
  bool _busy = false;
  String? _error;

  @override
  void dispose() {
    _email.dispose();
    _password.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    setState(() { _busy = true; _error = null; });
    try {
      final auth = FirebaseAuth.instance;
      UserCredential result;
      if (_register) {
        result = await auth.createUserWithEmailAndPassword(
          email: _email.text.trim(),
          password: _password.text,
        );
      } else {
        result = await auth.signInWithEmailAndPassword(
          email: _email.text.trim(),
          password: _password.text,
        );
      }
      final user = result.user;
      if (user != null) await _ensureDefaultProfile(user);
    } on FirebaseAuthException catch (e) {
      setState(() => _error = _authMessage(e.code));
    } catch (_) {
      setState(() => _error = 'No se pudo completar la operación. Inténtalo de nuevo.');
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  String _authMessage(String code) => switch (code) {
    'email-already-in-use' => 'Ese correo ya tiene una cuenta.',
    'invalid-email' => 'Escribe un correo válido.',
    'weak-password' => 'La contraseña debe tener al menos 6 caracteres.',
    'user-not-found' || 'wrong-password' || 'invalid-credential' => 'Correo o contraseña incorrectos.',
    'network-request-failed' => 'Revisa tu conexión a internet.',
    _ => 'No se pudo iniciar sesión. Revisa los datos e inténtalo otra vez.',
  };

  Future<void> _ensureDefaultProfile(User user) async {
    final ref = FirebaseFirestore.instance
        .collection('users').doc(user.uid).collection('profiles').doc('main');
    final doc = await ref.get();
    if (!doc.exists) {
      await ref.set({
        'name': 'Mi perfil',
        'avatar': 0,
        'createdAt': FieldValue.serverTimestamp(),
      });
    }
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('lenflix_active_profile_${user.uid}', 'main');
  }

  Future<void> _sendReset() async {
    if (_email.text.trim().isEmpty) {
      setState(() => _error = 'Escribe tu correo para enviarte el enlace.');
      return;
    }
    try {
      await FirebaseAuth.instance.sendPasswordResetEmail(email: _email.text.trim());
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Si el correo está registrado, recibirás el enlace de recuperación.')),
      );
    } on FirebaseAuthException catch (e) {
      setState(() => _error = _authMessage(e.code));
    }
  }

  @override
  Widget build(BuildContext context) {
    if (!widget.firebaseReady) return _firebaseSetup();
    return StreamBuilder<User?>(
      stream: FirebaseAuth.instance.authStateChanges(),
      builder: (context, snapshot) {
        final user = snapshot.data;
        if (snapshot.connectionState == ConnectionState.waiting && !snapshot.hasData) {
          return const Center(child: CircularProgressIndicator(color: Color(0xFFE50914)));
        }
        if (user == null) return _authForm();
        return _signedIn(user);
      },
    );
  }

  Widget _firebaseSetup() => Center(
    child: Padding(
      padding: const EdgeInsets.all(28),
      child: Column(mainAxisSize: MainAxisSize.min, children: [
        const Icon(Icons.cloud_off, size: 54, color: Color(0xFFE50914)),
        const SizedBox(height: 14),
        const Text('Cuenta LenFlix', style: TextStyle(fontSize: 26, fontWeight: FontWeight.bold)),
        const SizedBox(height: 10),
        const Text(
          'La aplicación funciona en modo local. Para activar registro, perfiles y sincronización, el propietario debe conectar un proyecto Firebase.',
          textAlign: TextAlign.center, style: TextStyle(color: Colors.white70, height: 1.5),
        ),
        const SizedBox(height: 14),
        const Text('Consulta flutter_app/README.md para completar la configuración segura.',
          textAlign: TextAlign.center, style: TextStyle(color: Colors.white54, fontSize: 12)),
      ]),
    ),
  );

  Widget _authForm() => Center(
    child: SingleChildScrollView(
      padding: const EdgeInsets.all(24),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 420),
        child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          const Icon(Icons.movie_creation_outlined, size: 54, color: Color(0xFFE50914)),
          const SizedBox(height: 12),
          Text(_register ? 'Crear cuenta' : 'Iniciar sesión',
            textAlign: TextAlign.center, style: const TextStyle(fontSize: 27, fontWeight: FontWeight.w900)),
          const SizedBox(height: 22),
          TextField(controller: _email, keyboardType: TextInputType.emailAddress,
            decoration: const InputDecoration(labelText: 'Correo electrónico', prefixIcon: Icon(Icons.email_outlined))),
          const SizedBox(height: 12),
          TextField(controller: _password, obscureText: true,
            decoration: const InputDecoration(labelText: 'Contraseña', prefixIcon: Icon(Icons.lock_outline))),
          if (_error != null) Padding(padding: const EdgeInsets.only(top: 12),
            child: Text(_error!, style: const TextStyle(color: Colors.redAccent))),
          const SizedBox(height: 18),
          FilledButton(
            onPressed: _busy ? null : _submit,
            style: FilledButton.styleFrom(backgroundColor: const Color(0xFFE50914), padding: const EdgeInsets.symmetric(vertical: 14)),
            child: _busy ? const SizedBox(height: 20, width: 20, child: CircularProgressIndicator(strokeWidth: 2))
              : Text(_register ? 'CREAR CUENTA' : 'ENTRAR'),
          ),
          TextButton(onPressed: () => setState(() { _register = !_register; _error = null; }),
            child: Text(_register ? 'Ya tengo una cuenta' : 'Crear una cuenta')),
          if (!_register) TextButton(onPressed: _sendReset, child: const Text('¿Olvidaste tu contraseña?')),
        ]),
      ),
    ),
  );

  Widget _signedIn(User user) {
    final profiles = FirebaseFirestore.instance
      .collection('users').doc(user.uid).collection('profiles').orderBy('createdAt');
    return Padding(
      padding: const EdgeInsets.all(20),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        const Text('¿Quién está viendo?', style: TextStyle(fontSize: 27, fontWeight: FontWeight.w900)),
        const SizedBox(height: 6),
        Text(user.email ?? 'Cuenta LenFlix', style: const TextStyle(color: Colors.white60)),
        const SizedBox(height: 18),
        Expanded(child: StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
          stream: profiles.snapshots(),
          builder: (context, snapshot) {
            if (snapshot.hasError) return const Center(child: Text('No se pudieron cargar los perfiles.'));
            if (!snapshot.hasData) return const Center(child: CircularProgressIndicator(color: Color(0xFFE50914)));
            final docs = snapshot.data!.docs;
            return GridView.builder(
              gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
                maxCrossAxisExtent: 150, mainAxisExtent: 150, crossAxisSpacing: 14, mainAxisSpacing: 14),
              itemCount: docs.length + 1,
              itemBuilder: (context, index) {
                if (index == docs.length) return _profileTile(
                  name: 'Agregar perfil', icon: Icons.add, onTap: _createProfile);
                final doc = docs[index];
                final name = (doc.data()['name'] as String?) ?? 'Perfil';
                final avatar = (doc.data()['avatar'] as int?) ?? 0;
                return _profileTile(name: name, icon: _avatarIcon(avatar),
                  onTap: () => _selectProfile(user.uid, doc.id, name));
              },
            );
          },
        )),
        Center(child: TextButton.icon(
          onPressed: () => FirebaseAuth.instance.signOut(),
          icon: const Icon(Icons.logout), label: const Text('Cerrar sesión'),
        )),
        const Padding(
          padding: EdgeInsets.only(top: 12, bottom: 8),
          child: Text(
            'Este producto utiliza la API de TMDB, pero no está respaldado ni certificado por TMDB.',
            textAlign: TextAlign.center,
            style: TextStyle(color: Colors.white38, fontSize: 10),
          ),
        ),
      ]),
    );
  }

  Widget _profileTile({required String name, required IconData icon, required VoidCallback onTap}) =>
    InkWell(onTap: onTap, borderRadius: BorderRadius.circular(12), child: Column(
      children: [
        Expanded(child: Container(width: double.infinity,
          decoration: BoxDecoration(color: const Color(0xFF242424), borderRadius: BorderRadius.circular(12)),
          child: Icon(icon, size: 58, color: const Color(0xFFE50914)))),
        const SizedBox(height: 7),
        Text(name, maxLines: 1, overflow: TextOverflow.ellipsis,
          style: const TextStyle(color: Colors.white70, fontWeight: FontWeight.w600)),
      ],
    ));

  IconData _avatarIcon(int index) => [
    Icons.person, Icons.face, Icons.pets, Icons.rocket_launch, Icons.star,
  ][index % 5];

  Future<void> _createProfile() async {
    final controller = TextEditingController();
    final name = await showDialog<String>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Nuevo perfil'),
        content: TextField(controller: controller, autofocus: true, maxLength: 20,
          decoration: const InputDecoration(hintText: 'Nombre del perfil')),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancelar')),
          FilledButton(onPressed: () => Navigator.pop(context, controller.text.trim()),
            child: const Text('Crear')),
        ],
      ),
    );
    controller.dispose();
    if (name == null || name.isEmpty) return;
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) return;
    final ref = FirebaseFirestore.instance.collection('users').doc(user.uid).collection('profiles');
    await ref.add({'name': name, 'avatar': DateTime.now().millisecond % 5, 'createdAt': FieldValue.serverTimestamp()});
  }

  Future<void> _selectProfile(String uid, String id, String name) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('lenflix_active_profile_$uid', id);
    await widget.onProfileChanged();
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Perfil activo: $name')));
  }
}
