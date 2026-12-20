import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../providers/auth_provider.dart';
import '../services/auth_service.dart';
import '../theme.dart';

enum _Mode { signIn, register, reset }

/// Sign in, register or ask for a new password.
class LoginModal extends ConsumerStatefulWidget {
  const LoginModal({super.key});

  @override
  ConsumerState<LoginModal> createState() => _LoginModalState();
}

class _LoginModalState extends ConsumerState<LoginModal> {
  final _form = GlobalKey<FormState>();
  final _email = TextEditingController();
  final _password = TextEditingController();

  var _mode = _Mode.signIn;
  var _busy = false;
  var _hidden = true;
  String? _problem;

  /// Set once an email is on its way. It replaces the form.
  String? _sent;

  @override
  void dispose() {
    _email.dispose();
    _password.dispose();
    super.dispose();
  }

  void _switchTo(_Mode mode) => setState(() {
    _mode = mode;
    _problem = null;
  });

  Future<void> _submit() async {
    if (_busy || !_form.currentState!.validate()) return;
    setState(() {
      _busy = true;
      _problem = null;
    });
    final auth = ref.read(authServiceProvider)!;
    final email = _email.text.trim();
    try {
      switch (_mode) {
        case _Mode.signIn:
          await auth.signIn(email, _password.text);
          TextInput.finishAutofillContext();
          if (mounted) Navigator.pop(context);
        case _Mode.register:
          await auth.register(email, _password.text);
          TextInput.finishAutofillContext();
          _sent =
              'Akun untuk $email sudah dibuat. Klik tautan di email verifikasinya, lalu masuk di sini.';
        case _Mode.reset:
          await auth.resetPassword(email);
          _sent =
              'Kalau $email terdaftar, tautan untuk mengganti password sudah dikirim ke sana.';
      }
    } on AuthProblem catch (problem) {
      _problem = problem.message;
    }
    if (mounted) setState(() => _busy = false);
  }

  @override
  Widget build(BuildContext context) => Dialog(
    child: ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: 420),
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(24, 16, 24, 24),
        child: _sent == null ? _fields() : _done(_sent!),
      ),
    ),
  );

  Widget _heading(String text) => Row(
    children: [
      Expanded(
        child: Semantics(header: true, child: Text(text, style: display(30))),
      ),
      IconButton(
        onPressed: () => Navigator.pop(context),
        icon: const Icon(Icons.close),
        tooltip: 'Tutup',
      ),
    ],
  );

  Widget _done(String message) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    mainAxisSize: MainAxisSize.min,
    spacing: 20,
    children: [
      _heading('Cek emailmu'),
      Semantics(liveRegion: true, child: Text(message)),
      FilledButton(
        onPressed: () {
          _sent = null;
          _switchTo(_Mode.signIn);
        },
        child: const Text('Masuk'),
      ),
    ],
  );

  Widget _fields() {
    final (title, button) = switch (_mode) {
      _Mode.signIn => ('Masuk', 'Masuk'),
      _Mode.register => ('Buat akun', 'Daftar'),
      _Mode.reset => ('Ganti password', 'Kirim tautan'),
    };
    return Form(
      key: _form,
      child: AutofillGroup(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          mainAxisSize: MainAxisSize.min,
          spacing: 16,
          children: [
            _heading(title),
            Text(
              _mode == _Mode.reset ? 'Tautannya dikirim ke email akunmu.' : 'Favoritmu ikut tersimpan di akun, jadi bisa dibuka di perangkat lain.',
              style: const TextStyle(color: Palette.muted),
            ),
            TextFormField(
              controller: _email,
              autofocus: true,
              keyboardType: TextInputType.emailAddress,
              autofillHints: const [AutofillHints.email],
              textInputAction: _mode == _Mode.reset
                  ? TextInputAction.done
                  : TextInputAction.next,
              onFieldSubmitted: _mode == _Mode.reset ? (_) => _submit() : null,
              decoration: const InputDecoration(labelText: 'Email'),
              validator: (text) =>
                  RegExp(r'^\S+@\S+\.\S+$').hasMatch(text!.trim())
                  ? null
                  : 'Isi alamat emailmu.',
            ),
            if (_mode != _Mode.reset)
              TextFormField(
                controller: _password,
                obscureText: _hidden,
                autofillHints: [
                  _mode == _Mode.register
                      ? AutofillHints.newPassword
                      : AutofillHints.password,
                ],
                onFieldSubmitted: (_) => _submit(),
                decoration: InputDecoration(
                  labelText: 'Password',
                  suffixIcon: IconButton(
                    onPressed: () => setState(() => _hidden = !_hidden),
                    icon: Icon(
                      _hidden ? Icons.visibility : Icons.visibility_off,
                    ),
                    tooltip: _hidden
                        ? 'Lihat password'
                        : 'Sembunyikan password',
                  ),
                ),
                validator: (text) => switch (text!) {
                  '' => 'Isi passwordmu.',
                  _ when _mode == _Mode.register && text.length < 8 =>
                    'Password minimal 8 karakter.',
                  _ => null,
                },
              ),
            if (_problem case final problem?)
              Semantics(
                liveRegion: true,
                child: Text(
                  problem,
                  style: TextStyle(color: Theme.of(context).colorScheme.error),
                ),
              ),
            FilledButton(
              onPressed: _busy ? null : _submit,
              child: Text(_busy ? 'Sebentar…' : button),
            ),
            Wrap(
              alignment: WrapAlignment.spaceBetween,
              children: [
                if (_mode == _Mode.signIn) ...[
                  TextButton(
                    onPressed: () => _switchTo(_Mode.register),
                    child: const Text('Buat akun'),
                  ),
                  TextButton(
                    onPressed: () => _switchTo(_Mode.reset),
                    child: const Text('Lupa password?'),
                  ),
                ] else
                  TextButton(
                    onPressed: () => _switchTo(_Mode.signIn),
                    child: const Text('Sudah punya akun'),
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
