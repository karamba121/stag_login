import 'package:material_ui/material_ui.dart';

class StagLoginData {
  const StagLoginData({required this.name, required this.password});
  final String name;
  final String password;
}

class StagSignupData {
  const StagSignupData({required this.name, required this.password});
  final String name;
  final String password;
}

class StagLoginProvider {
  const StagLoginProvider({
    required this.label,
    required this.callback,
    this.icon,
  });
  final String label;
  final Widget? icon;
  final Future<String?> Function() callback;
}

/// Authentication callbacks return null on success or a message on failure.
class StagLogin extends StatefulWidget {
  const StagLogin({
    super.key,
    required this.onLogin,
    this.onSignup,
    this.onRecoverPassword,
    this.onSubmitAnimationCompleted,
    this.userValidator,
    this.passwordValidator,
    this.title = 'STAG',
    this.panel,
    this.providers = const [],
    this.dark = false,
  });

  final Future<String?> Function(StagLoginData) onLogin;
  final Future<String?> Function(StagSignupData)? onSignup;
  final Future<String?> Function(String)? onRecoverPassword;
  final VoidCallback? onSubmitAnimationCompleted;
  final FormFieldValidator<String>? userValidator;
  final FormFieldValidator<String>? passwordValidator;
  final String title;
  final Widget? panel;
  final List<StagLoginProvider> providers;
  final bool dark;

  @override
  State<StagLogin> createState() => _StagLoginState();
}

enum _Mode { login, signup, recover }

class _StagLoginState extends State<StagLogin> {
  final _form = GlobalKey<FormState>();
  final _email = TextEditingController();
  final _password = TextEditingController();
  final _confirm = TextEditingController();
  _Mode _mode = _Mode.login;
  bool _hidden = true;
  bool _loading = false;
  String? _message;

  @override
  void dispose() {
    _email.dispose();
    _password.dispose();
    _confirm.dispose();
    super.dispose();
  }

  Future<void> _run(
    Future<String?> Function() action, {
    bool recover = false,
  }) async {
    if (_loading) return;
    setState(() {
      _loading = true;
      _message = null;
    });
    try {
      final result = await action();
      if (!mounted) return;
      if (result == null) {
        if (recover) {
          setState(() => _message = 'Solicitação enviada.');
        } else {
          widget.onSubmitAnimationCompleted?.call();
        }
      } else {
        setState(() => _message = result);
      }
    } catch (_) {
      if (mounted) {
        setState(
          () => _message = 'Não foi possível concluir. Tente novamente.',
        );
      }
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  void _submit() {
    if (_loading || !_form.currentState!.validate()) return;
    final name = _email.text.trim();
    final password = _password.text;
    switch (_mode) {
      case _Mode.login:
        _run(
          () => widget.onLogin(StagLoginData(name: name, password: password)),
        );
      case _Mode.signup:
        _run(
          () =>
              widget.onSignup!(StagSignupData(name: name, password: password)),
        );
      case _Mode.recover:
        _run(() => widget.onRecoverPassword!(name), recover: true);
    }
  }

  void _switch(_Mode mode) {
    setState(() {
      _mode = mode;
      _message = null;
      _password.clear();
      _confirm.clear();
      _form.currentState?.reset();
    });
  }

  @override
  Widget build(BuildContext context) {
    final dark = widget.dark;
    final surface = dark ? const Color(0xFF111322) : const Color(0xFFF8FCFD);
    final text = dark ? Colors.white : const Color(0xFF193743);
    final accent = dark ? const Color(0xFF52C9D7) : const Color(0xFF087487);
    final border = dark ? const Color(0xFF2B4654) : const Color(0xFFD0E2E6);
    final duration = MediaQuery.disableAnimationsOf(context)
        ? Duration.zero
        : const Duration(milliseconds: 250);
    final theme = Theme.of(context);
    return Theme(
      data: theme.copyWith(
        colorScheme: theme.colorScheme.copyWith(
          primary: accent,
          surface: surface,
          onSurface: text,
        ),
        textTheme: theme.textTheme.apply(bodyColor: text, displayColor: text),
      ),
      child: Builder(
        builder: (context) => Material(
          color: dark ? const Color(0xFF0C101A) : const Color(0xFFEDF5F6),
          child: SafeArea(
            child: Center(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(20),
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 1100),
                  child: Container(
                    padding: const EdgeInsets.all(24),
                    decoration: BoxDecoration(
                      color: surface,
                      borderRadius: BorderRadius.circular(28),
                      border: Border.all(color: border),
                      boxShadow: const [
                        BoxShadow(
                          color: Color(0x220C2531),
                          blurRadius: 24,
                          offset: Offset(0, 12),
                        ),
                      ],
                    ),
                    child: LayoutBuilder(
                      builder: (context, constraints) {
                        final wide = constraints.maxWidth >= 760;
                        return Row(
                          children: [
                            Expanded(
                              child: Center(
                                child: ConstrainedBox(
                                  constraints: const BoxConstraints(
                                    maxWidth: 380,
                                  ),
                                  child: Padding(
                                    padding: const EdgeInsets.symmetric(
                                      vertical: 24,
                                    ),
                                    child: _buildForm(
                                      context,
                                      accent,
                                      duration,
                                    ),
                                  ),
                                ),
                              ),
                            ),
                            if (wide) ...[
                              const SizedBox(width: 48),
                              Expanded(
                                child: ClipPath(
                                  clipper: _PanelClipper(),
                                  child: SizedBox(
                                    height: 620,
                                    child: widget.panel ?? _buildPanel(),
                                  ),
                                ),
                              ),
                            ],
                          ],
                        );
                      },
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildPanel() => Container(
    padding: const EdgeInsets.all(40),
    decoration: const BoxDecoration(
      gradient: LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [Color(0xFF43C893), Color(0xFF31BDE4)],
      ),
    ),
    child: const Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisAlignment: MainAxisAlignment.end,
      children: [
        Icon(Icons.auto_awesome_rounded, color: Colors.white, size: 48),
        SizedBox(height: 24),
        Text(
          'Bem-vindo ao seu espaço.',
          style: TextStyle(
            color: Colors.white,
            fontSize: 32,
            fontWeight: FontWeight.bold,
          ),
        ),
        SizedBox(height: 12),
        Text(
          'Tudo o que você precisa, em um só lugar.',
          style: TextStyle(color: Colors.white, fontSize: 16),
        ),
      ],
    ),
  );

  Widget _buildForm(BuildContext context, Color accent, Duration duration) {
    final heading = switch (_mode) {
      _Mode.login => 'Bem-vindo de volta',
      _Mode.signup => 'Crie sua conta',
      _Mode.recover => 'Recuperar senha',
    };
    return Form(
      key: _form,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(Icons.auto_awesome_rounded, color: accent, size: 30),
              const SizedBox(width: 10),
              Flexible(
                child: Text(
                  widget.title,
                  style: const TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 32),
          AnimatedSwitcher(
            duration: duration,
            child: Text(
              heading,
              key: ValueKey(heading),
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.headlineSmall
                  ?.copyWith(fontWeight: FontWeight.bold),
            ),
          ),
          const SizedBox(height: 8),
          Text(
            _mode == _Mode.recover
                ? 'Informe seu e-mail para continuar.'
                : 'Acesse seu espaço com segurança.',
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 24),
          if (_mode == _Mode.login && widget.providers.isNotEmpty) ...[
            ...widget.providers.map(
              (provider) => Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: OutlinedButton.icon(
                  onPressed: _loading ? null : () => _run(provider.callback),
                  icon: provider.icon ?? const Icon(Icons.login),
                  label: Text(provider.label),
                ),
              ),
            ),
            const Row(
              children: [
                Expanded(child: Divider()),
                Padding(
                  padding: EdgeInsets.symmetric(horizontal: 12),
                  child: Text('ou'),
                ),
                Expanded(child: Divider()),
              ],
            ),
            const SizedBox(height: 16),
          ],
          TextFormField(
            controller: _email,
            enabled: !_loading,
            keyboardType: TextInputType.emailAddress,
            autofillHints: const [AutofillHints.email],
            textInputAction: TextInputAction.next,
            decoration: const InputDecoration(
              labelText: 'E-mail',
              border: OutlineInputBorder(),
            ),
            validator:
                widget.userValidator ??
                (value) =>
                    RegExp(r'^[^\s@]+@[^\s@]+\.[^\s@]+$')
                        .hasMatch(value?.trim() ?? '')
                    ? null
                    : 'Informe um e-mail válido.',
          ),
          if (_mode != _Mode.recover) ...[
            const SizedBox(height: 12),
            TextFormField(
              controller: _password,
              enabled: !_loading,
              obscureText: _hidden,
              autofillHints: [
                _mode == _Mode.signup
                    ? AutofillHints.newPassword
                    : AutofillHints.password,
              ],
              decoration: InputDecoration(
                labelText: 'Senha',
                border: const OutlineInputBorder(),
                suffixIcon: IconButton(
                  tooltip: _hidden ? 'Mostrar senha' : 'Ocultar senha',
                  onPressed: () => setState(() => _hidden = !_hidden),
                  icon: Icon(
                    _hidden
                        ? Icons.visibility_outlined
                        : Icons.visibility_off_outlined,
                  ),
                ),
              ),
              validator:
                  widget.passwordValidator ??
                  (value) =>
                      (value ?? '').isEmpty ? 'Informe sua senha.' : null,
              onFieldSubmitted: (_) {
                if (_mode == _Mode.login) _submit();
              },
            ),
          ],
          if (_mode == _Mode.signup) ...[
            const SizedBox(height: 12),
            TextFormField(
              controller: _confirm,
              enabled: !_loading,
              obscureText: _hidden,
              decoration: const InputDecoration(
                labelText: 'Confirmar senha',
                border: OutlineInputBorder(),
              ),
              validator: (value) =>
                  value != _password.text ? 'As senhas não coincidem.' : null,
              onFieldSubmitted: (_) => _submit(),
            ),
          ],
          if (_mode == _Mode.login && widget.onRecoverPassword != null)
            Align(
              alignment: AlignmentDirectional.centerEnd,
              child: TextButton(
                onPressed: _loading ? null : () => _switch(_Mode.recover),
                child: const Text('Esqueceu a senha?'),
              ),
            ),
          if (_message != null)
            Padding(
              padding: const EdgeInsets.only(top: 12),
              child: Semantics(liveRegion: true, child: Text(_message!)),
            ),
          const SizedBox(height: 20),
          FilledButton(
            onPressed: _loading ? null : _submit,
            style: FilledButton.styleFrom(minimumSize: const Size(0, 52)),
            child: _loading
                ? const SizedBox(
                    width: 22,
                    height: 22,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                : Text(switch (_mode) {
                    _Mode.login => 'Entrar',
                    _Mode.signup => 'Cadastrar',
                    _Mode.recover => 'Enviar',
                  }),
          ),
          const SizedBox(height: 8),
          if (_mode != _Mode.login || widget.onSignup != null)
            TextButton(
              onPressed: _loading
                  ? null
                  : () => _switch(
                      _mode == _Mode.login ? _Mode.signup : _Mode.login,
                    ),
              child: Text(
                _mode == _Mode.login
                    ? 'Não tem uma conta? Cadastre-se'
                    : 'Voltar para entrar',
              ),
            ),
        ],
      ),
    );
  }
}

class _PanelClipper extends CustomClipper<Path> {
  @override
  Path getClip(Size size) {
    final unit = (size.width < size.height ? size.width : size.height) * 0.08;
    final w = size.width;
    final h = size.height;
    return Path()
      ..moveTo(unit * 3, 0)
      ..lineTo(w - unit, 0)
      ..quadraticBezierTo(w, 0, w, unit)
      ..lineTo(w, h - unit * 3)
      ..quadraticBezierTo(w, h - unit * 2, w - unit, h - unit * 2)
      ..quadraticBezierTo(w - unit * 2, h - unit * 2, w - unit * 2, h - unit)
      ..quadraticBezierTo(w - unit * 2, h, w - unit * 3, h)
      ..lineTo(unit, h)
      ..quadraticBezierTo(0, h, 0, h - unit)
      ..lineTo(0, unit * 3)
      ..quadraticBezierTo(0, unit * 2, unit, unit * 2)
      ..quadraticBezierTo(unit * 2, unit * 2, unit * 2, unit)
      ..quadraticBezierTo(unit * 2, 0, unit * 3, 0)
      ..close();
  }

  @override
  bool shouldReclip(covariant CustomClipper<Path> oldClipper) => false;
}
