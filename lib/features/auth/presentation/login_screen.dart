import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/widgets/actions.dart';
import '../data/auth_repository.dart';

enum _Mode { signIn, signUp, forgot, reset }

class LoginScreen extends ConsumerStatefulWidget {
  const LoginScreen({super.key});

  @override
  ConsumerState<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends ConsumerState<LoginScreen> {
  final _formKey = GlobalKey<FormState>();
  final _name = TextEditingController();
  final _email = TextEditingController();
  final _password = TextEditingController();
  final _code = TextEditingController();
  _Mode _mode = _Mode.signIn;
  bool _obscure = true;

  @override
  void dispose() {
    for (final c in [_name, _email, _password, _code]) {
      c.dispose();
    }
    super.dispose();
  }

  void _go(_Mode mode) {
    _formKey.currentState?.reset();
    _password.clear();
    _code.clear();
    setState(() => _mode = mode);
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    final repo = ref.read(authRepositoryProvider);
    final form = ref.read(formControllerProvider.notifier);
    final email = _email.text.trim();
    try {
      await form.submit(() async {
        switch (_mode) {
          case _Mode.signIn:
            await repo.signIn(email, _password.text);
          case _Mode.signUp:
            final needsConfirm = await repo.signUp(
                _name.text.trim(), email, _password.text);
            if (needsConfirm && mounted) {
              showMessage(context,
                  'Cek email Anda untuk konfirmasi akun, lalu masuk.');
              _go(_Mode.signIn);
            }
          case _Mode.forgot:
            await repo.sendResetCode(email);
            if (mounted) {
              showMessage(context, 'Kode sudah dikirim ke email Anda.');
              _go(_Mode.reset);
            }
          case _Mode.reset:
            await repo.resetPassword(email, _code.text.trim(), _password.text);
        }
      });
      // Setelah masuk, router otomatis pindah ke Beranda.
    } catch (e) {
      if (mounted) showMessage(context, e.toString());
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final busy = ref.watch(formControllerProvider);
    final label = switch (_mode) {
      _Mode.signIn => 'Masuk',
      _Mode.signUp => 'Daftar',
      _Mode.forgot => 'Kirim kode',
      _Mode.reset => 'Simpan password baru',
    };
    return Scaffold(
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 420),
              child: Form(
                key: _formKey,
                child: AutofillGroup(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Icon(Icons.apartment_rounded,
                          size: 56, color: theme.colorScheme.primary),
                      const SizedBox(height: 16),
                      Text('KostKu',
                          textAlign: TextAlign.center,
                          style: theme.textTheme.headlineMedium
                              ?.copyWith(fontWeight: FontWeight.w700)),
                      const SizedBox(height: 4),
                      Text('Kelola kost dan kontrakan dengan mudah',
                          textAlign: TextAlign.center,
                          style: theme.textTheme.bodyMedium),
                      const SizedBox(height: 32),
                      if (_mode == _Mode.signUp) ...[
                        TextFormField(
                          key: const Key('name'),
                          controller: _name,
                          textCapitalization: TextCapitalization.words,
                          decoration:
                              const InputDecoration(labelText: 'Nama'),
                          validator: (v) =>
                              (v ?? '').trim().isEmpty ? 'Wajib diisi' : null,
                        ),
                        const SizedBox(height: 16),
                      ],
                      TextFormField(
                        key: const Key('email'),
                        controller: _email,
                        enabled: _mode != _Mode.reset,
                        keyboardType: TextInputType.emailAddress,
                        autofillHints: const [AutofillHints.email],
                        decoration: const InputDecoration(labelText: 'Email'),
                        validator: (v) => (v == null || !v.contains('@'))
                            ? 'Masukkan email yang valid'
                            : null,
                      ),
                      if (_mode == _Mode.reset) ...[
                        const SizedBox(height: 16),
                        TextFormField(
                          key: const Key('code'),
                          controller: _code,
                          keyboardType: TextInputType.number,
                          decoration: const InputDecoration(
                              labelText: 'Kode dari email'),
                          validator: (v) =>
                              (v ?? '').trim().isEmpty ? 'Wajib diisi' : null,
                        ),
                      ],
                      if (_mode != _Mode.forgot) ...[
                        const SizedBox(height: 16),
                        TextFormField(
                          key: const Key('password'),
                          controller: _password,
                          obscureText: _obscure,
                          decoration: InputDecoration(
                            labelText: _mode == _Mode.reset
                                ? 'Password baru'
                                : 'Password',
                            suffixIcon: IconButton(
                              icon: Icon(_obscure
                                  ? Icons.visibility_outlined
                                  : Icons.visibility_off_outlined),
                              onPressed: () =>
                                  setState(() => _obscure = !_obscure),
                            ),
                          ),
                          validator: (v) => (v == null || v.length < 8)
                              ? 'Minimal 8 karakter'
                              : null,
                        ),
                      ],
                      const SizedBox(height: 24),
                      FilledButton(
                        onPressed: busy ? null : _submit,
                        child: busy
                            ? const SizedBox.square(
                                dimension: 20,
                                child: CircularProgressIndicator(
                                    strokeWidth: 2))
                            : Text(label),
                      ),
                      const SizedBox(height: 8),
                      if (_mode == _Mode.signIn) ...[
                        TextButton(
                            onPressed: () => _go(_Mode.signUp),
                            child: const Text('Belum punya akun? Daftar')),
                        TextButton(
                            onPressed: () => _go(_Mode.forgot),
                            child: const Text('Lupa password?')),
                      ] else
                        TextButton(
                            onPressed: () => _go(_Mode.signIn),
                            child: const Text('Kembali ke halaman masuk')),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
