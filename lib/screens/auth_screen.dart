import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/auth_provider.dart';

class AuthScreen extends StatefulWidget {
  const AuthScreen({super.key});

  @override
  State<AuthScreen> createState() => _AuthScreenState();
}

class _AuthScreenState extends State<AuthScreen> {
  final _email = TextEditingController();
  final _pass = TextEditingController();
  bool _isLogin = true;
  bool _busy = false;
  String? _error;

  Future<void> _submit() async {
    setState(() { _busy = true; _error = null; });
    final auth = context.read<AuthProvider>();
    String? err;
    if (_isLogin) {
      err = await auth.signIn(_email.text.trim(), _pass.text.trim());
    } else {
      err = await auth.signUp(_email.text.trim(), _pass.text.trim());
    }
    setState(() { _busy = false; _error = err; });
    if (err == null && mounted) Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    final title = _isLogin ? 'Iniciar sesión' : 'Crear cuenta';
    return Scaffold(
      appBar: AppBar(title: Text(title)),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          TextField(
            controller: _email,
            keyboardType: TextInputType.emailAddress,
            decoration: const InputDecoration(labelText: 'Email', prefixIcon: Icon(Icons.email_outlined)),
          ),
          const SizedBox(height: 12),
          TextField(
            controller: _pass,
            obscureText: true,
            decoration: const InputDecoration(labelText: 'Contraseña', prefixIcon: Icon(Icons.lock_outline)),
          ),
          if (_error != null) ...[
            const SizedBox(height: 12),
            Text(_error!, style: TextStyle(color: Theme.of(context).colorScheme.error)),
          ],
          const SizedBox(height: 20),
          FilledButton.icon(
            onPressed: _busy ? null : _submit,
            icon: _busy ? const SizedBox(width: 18, height: 18, child: CircularProgressIndicator(strokeWidth: 2)) : Icon(_isLogin ? Icons.login : Icons.person_add_alt_1),
            label: Text(_isLogin ? 'Entrar' : 'Registrarme'),
          ),
          TextButton(
            onPressed: _busy ? null : () => setState(() => _isLogin = !_isLogin),
            child: Text(_isLogin ? 'Crear una cuenta' : 'Ya tengo cuenta'),
          ),
          const Divider(height: 32),
          OutlinedButton.icon(
            onPressed: _busy ? null : () { context.read<AuthProvider>().continueAsGuest(); Navigator.pop(context); },
            icon: const Icon(Icons.person_outline),
            label: const Text('Continuar como invitado'),
          ),
        ],
      ),
    );
  }
}