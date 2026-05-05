import 'dart:async';
import 'dart:convert';
import 'dart:math';
import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:http/http.dart' as http;
import '../config.dart';

final _apiBase = AppConfig.api;

// ─────────────────────────────────────────────────────────────────────────────
class ForgotPasswordScreen extends StatefulWidget {
  const ForgotPasswordScreen({super.key});

  @override
  State<ForgotPasswordScreen> createState() => _ForgotPasswordScreenState();
}

class _ForgotPasswordScreenState extends State<ForgotPasswordScreen>
    with TickerProviderStateMixin {

  // ── Controllers ─────────────────────────────────────────────────────────────
  final _emailCtrl    = TextEditingController();
  final _codeCtrl     = TextEditingController();
  final _senhaCtrl    = TextEditingController();
  final _confirmCtrl  = TextEditingController();

  // ── Focus nodes ─────────────────────────────────────────────────────────────
  final _emailFocus   = FocusNode();
  final _codeFocus    = FocusNode();
  final _senhaFocus   = FocusNode();
  final _confirmFocus = FocusNode();

  // ── State ────────────────────────────────────────────────────────────────────
  int    _step          = 0;   // 0=email, 1=code, 2=newpass, 3=success
  bool   _loading       = false;
  String _error         = '';
  String _devCode       = '';  // shown in dev mode after sending code
  bool   _senhaVis      = false;
  bool   _confirmVis    = false;
  int    _reenvioSeg    = 0;
  Timer? _reenvioTimer;

  // ── Animations ───────────────────────────────────────────────────────────────
  late AnimationController _bgCtrl;
  late AnimationController _stepCtrl;
  late Animation<double>   _stepFade;
  late Animation<Offset>   _stepSlide;

  @override
  void initState() {
    super.initState();
    _bgCtrl = AnimationController(vsync: this, duration: const Duration(seconds: 10))
      ..repeat(reverse: true);
    _stepCtrl = AnimationController(vsync: this, duration: const Duration(milliseconds: 400));
    _stepFade  = CurvedAnimation(parent: _stepCtrl, curve: Curves.easeOut);
    _stepSlide = Tween<Offset>(begin: const Offset(0.04, 0), end: Offset.zero)
        .animate(CurvedAnimation(parent: _stepCtrl, curve: Curves.easeOut));
    _stepCtrl.forward();
    _senhaCtrl.addListener(() => setState(() {}));
  }

  @override
  void dispose() {
    _emailCtrl.dispose();   _codeCtrl.dispose();
    _senhaCtrl.dispose();   _confirmCtrl.dispose();
    _emailFocus.dispose();  _codeFocus.dispose();
    _senhaFocus.dispose();  _confirmFocus.dispose();
    _bgCtrl.dispose();      _stepCtrl.dispose();
    _reenvioTimer?.cancel();
    super.dispose();
  }

  // ── Step transition ──────────────────────────────────────────────────────────
  void _nextStep(int s) {
    _stepCtrl.reverse().then((_) {
      setState(() { _step = s; _error = ''; });
      _stepCtrl.forward();
    });
  }

  // ── Start reenvio countdown ──────────────────────────────────────────────────
  void _startReenvio() {
    setState(() => _reenvioSeg = 60);
    _reenvioTimer?.cancel();
    _reenvioTimer = Timer.periodic(const Duration(seconds: 1), (t) {
      setState(() => _reenvioSeg--);
      if (_reenvioSeg <= 0) t.cancel();
    });
  }

  // ── API: enviar código ───────────────────────────────────────────────────────
  Future<void> _enviarCodigo() async {
    final email = _emailCtrl.text.trim();
    if (email.isEmpty || !email.contains('@')) {
      setState(() => _error = 'Informe um e-mail válido.');
      return;
    }
    setState(() { _loading = true; _error = ''; });
    try {
      final res = await http.post(
        Uri.parse('$_apiBase/forgot-password'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({'email': email}),
      );
      final data = jsonDecode(res.body) as Map<String, dynamic>;
      if (res.statusCode == 200) {
        final devCode = data['dev_code'] as String? ?? '';
        _startReenvio();
        setState(() => _devCode = devCode);
        _nextStep(1);
      } else {
        setState(() => _error = data['message'] as String? ?? 'Erro ao enviar código.');
      }
    } catch (_) {
      setState(() => _error = 'Não foi possível conectar ao servidor.');
    } finally {
      setState(() => _loading = false);
    }
  }

  // ── API: verificar código ─────────────────────────────────────────────────────
  Future<void> _verificarCodigo() async {
    final code = _codeCtrl.text.trim();
    if (code.length != 6) {
      setState(() => _error = 'Digite o código de 6 dígitos.');
      return;
    }
    setState(() { _loading = true; _error = ''; });
    try {
      final res = await http.post(
        Uri.parse('$_apiBase/verify-code'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({'email': _emailCtrl.text.trim(), 'code': code}),
      );
      final data = jsonDecode(res.body) as Map<String, dynamic>;
      if (res.statusCode == 200) {
        _nextStep(2);
      } else {
        setState(() => _error = data['message'] as String? ?? 'Código inválido.');
      }
    } catch (_) {
      setState(() => _error = 'Não foi possível conectar ao servidor.');
    } finally {
      setState(() => _loading = false);
    }
  }

  // ── API: redefinir senha ──────────────────────────────────────────────────────
  Future<void> _redefinirSenha() async {
    final senha   = _senhaCtrl.text;
    final confirm = _confirmCtrl.text;
    if (senha.length < 6) {
      setState(() => _error = 'A senha deve ter no mínimo 6 caracteres.');
      return;
    }
    if (senha != confirm) {
      setState(() => _error = 'As senhas não coincidem.');
      return;
    }
    setState(() { _loading = true; _error = ''; });
    try {
      final res = await http.post(
        Uri.parse('$_apiBase/reset-password'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({
          'email': _emailCtrl.text.trim(),
          'code':  _codeCtrl.text.trim(),
          'password': senha,
        }),
      );
      final data = jsonDecode(res.body) as Map<String, dynamic>;
      if (res.statusCode == 200) {
        _nextStep(3);
      } else {
        setState(() => _error = data['message'] as String? ?? 'Erro ao redefinir.');
      }
    } catch (_) {
      setState(() => _error = 'Não foi possível conectar ao servidor.');
    } finally {
      setState(() => _loading = false);
    }
  }

  // ─────────────────────────────────────────────────────────────────────────────
  @override
  Widget build(BuildContext context) {
    final size  = MediaQuery.of(context).size;
    final isWide = size.width > 760;

    return Scaffold(
      backgroundColor: const Color(0xFF05050F),
      body: Focus(
        onKeyEvent: (_, event) {
          if (event is KeyDownEvent &&
              event.logicalKey == LogicalKeyboardKey.enter &&
              !_loading) {
            if (_step == 0) { _enviarCodigo(); }
            else if (_step == 1) { _verificarCodigo(); }
            else if (_step == 2) { _redefinirSenha(); }
            return KeyEventResult.handled;
          }
          return KeyEventResult.ignored;
        },
        child: Stack(
          children: [
            AnimatedBuilder(
              animation: _bgCtrl,
              builder: (context2, child2) => CustomPaint(
                size: size,
                painter: _BgPainter(_bgCtrl.value),
              ),
            ),
            Center(
              child: SingleChildScrollView(
                padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 32),
                child: isWide ? _wideCard() : _narrowCard(),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ── Layouts ──────────────────────────────────────────────────────────────────
  Widget _wideCard() => ClipRRect(
    borderRadius: BorderRadius.circular(28),
    child: BackdropFilter(
      filter: ImageFilter.blur(sigmaX: 28, sigmaY: 28),
      child: Container(
        width: 800,
        decoration: BoxDecoration(
          color: const Color(0x14FFFFFF),
          borderRadius: BorderRadius.circular(28),
          border: Border.all(color: const Color(0x22FFFFFF)),
        ),
        child: IntrinsicHeight(
          child: Row(
            children: [
              Expanded(child: _brandPanel()),
              Container(width: 1, color: const Color(0x22FFFFFF)),
              Expanded(child: _formPanel()),
            ],
          ),
        ),
      ),
    ),
  );

  Widget _narrowCard() => ClipRRect(
    borderRadius: BorderRadius.circular(28),
    child: BackdropFilter(
      filter: ImageFilter.blur(sigmaX: 28, sigmaY: 28),
      child: Container(
        constraints: const BoxConstraints(maxWidth: 420),
        decoration: BoxDecoration(
          color: const Color(0x14FFFFFF),
          borderRadius: BorderRadius.circular(28),
          border: Border.all(color: const Color(0x22FFFFFF)),
        ),
        child: _formPanel(),
      ),
    ),
  );

  // ── Brand panel ──────────────────────────────────────────────────────────────
  Widget _brandPanel() => Padding(
    padding: const EdgeInsets.all(44),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Row(mainAxisSize: MainAxisSize.min, children: [
          Container(
            width: 46, height: 46,
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: [Color(0xFF8B5CF6), Color(0xFF4F46E5)],
                begin: Alignment.topLeft, end: Alignment.bottomRight,
              ),
              borderRadius: BorderRadius.circular(13),
              boxShadow: [BoxShadow(
                color: const Color(0xFF6D28D9).withValues(alpha: 0.5),
                blurRadius: 16, offset: const Offset(0, 4),
              )],
            ),
            child: const Icon(Icons.bolt_rounded, color: Colors.white, size: 26),
          ),
          const SizedBox(width: 12),
          const Text('OlysTech',
            style: TextStyle(color: Colors.white, fontSize: 24,
                fontWeight: FontWeight.w800, letterSpacing: -0.5)),
        ]),
        const SizedBox(height: 36),
        // Step indicators
        ..._stepIndicators(),
        const SizedBox(height: 36),
        Text(
          'Encontre os melhores produtos de tecnologia com preços imbatíveis.',
          style: TextStyle(color: Colors.white.withValues(alpha: 0.55),
              fontSize: 13, height: 1.65),
        ),
        const SizedBox(height: 44),
        Text('www.olystech.com.br',
          style: TextStyle(color: Colors.white.withValues(alpha: 0.35),
              fontSize: 13)),
      ],
    ),
  );

  List<Widget> _stepIndicators() {
    final steps = [
      (Icons.email_outlined,    'Informe seu e-mail'),
      (Icons.lock_clock_outlined,'Verifique o código'),
      (Icons.lock_reset_rounded, 'Nova senha'),
      (Icons.check_circle_outline,'Concluído'),
    ];
    return steps.asMap().entries.map((e) {
      final i     = e.key;
      final done  = i < _step;
      final active = i == _step;
      return Padding(
        padding: const EdgeInsets.only(bottom: 12),
        child: Row(children: [
          AnimatedContainer(
            duration: const Duration(milliseconds: 300),
            width: 28, height: 28,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: done
                  ? const Color(0xFF7C3AED)
                  : active
                      ? const Color(0xFF7C3AED).withValues(alpha: 0.25)
                      : Colors.white.withValues(alpha: 0.07),
              border: Border.all(
                color: (done || active)
                    ? const Color(0xFF7C3AED)
                    : Colors.white.withValues(alpha: 0.20),
                width: 1.5,
              ),
            ),
            child: Icon(
              done ? Icons.check_rounded : e.value.$1,
              size: 14,
              color: (done || active) ? Colors.white : Colors.white38,
            ),
          ),
          const SizedBox(width: 10),
          Text(
            e.value.$2,
            style: TextStyle(
              color: active
                  ? Colors.white
                  : done
                      ? Colors.white.withValues(alpha: 0.65)
                      : Colors.white.withValues(alpha: 0.30),
              fontSize: 13,
              fontWeight: active ? FontWeight.w700 : FontWeight.w400,
            ),
          ),
        ]),
      );
    }).toList();
  }

  // ── Form panel ───────────────────────────────────────────────────────────────
  Widget _formPanel() => Padding(
    padding: const EdgeInsets.all(44),
    child: FadeTransition(
      opacity: _stepFade,
      child: SlideTransition(
        position: _stepSlide,
        child: _stepContent(),
      ),
    ),
  );

  Widget _stepContent() {
    return switch (_step) {
      0 => _stepEmail(),
      1 => _stepCodigo(),
      2 => _stepNovaSenha(),
      _ => _stepSucesso(),
    };
  }

  // ── Step 0: e-mail ────────────────────────────────────────────────────────────
  Widget _stepEmail() => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    mainAxisAlignment: MainAxisAlignment.center,
    children: [
      _stepHeader(
        icon: Icons.lock_reset_rounded,
        title: 'Esqueceu a senha?',
        sub:   'Digite seu e-mail e enviaremos\num código de verificação.',
      ),
      const SizedBox(height: 28),
      _GlassField(
        controller: _emailCtrl,
        focusNode:  _emailFocus,
        hint:       'seu@email.com',
        icon:       Icons.email_outlined,
        keyboardType: TextInputType.emailAddress,
        textInputAction: TextInputAction.done,
        onSubmitted: (_) => _loading ? null : _enviarCodigo(),
      ),
      if (_error.isNotEmpty) _errorBox(_error),
      const SizedBox(height: 20),
      _PurpleButton(
        label:     'Enviar código',
        icon:      Icons.send_rounded,
        loading:   _loading,
        onPressed: _enviarCodigo,
      ),
      const SizedBox(height: 16),
      _backToLogin(context),
    ],
  );

  // ── Step 1: código ────────────────────────────────────────────────────────────
  Widget _stepCodigo() => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    mainAxisAlignment: MainAxisAlignment.center,
    children: [
      _stepHeader(
        icon:  Icons.mark_email_read_outlined,
        title: 'Código enviado!',
        sub:   'Verifique sua caixa de entrada em\n${_emailCtrl.text.trim()}',
      ),
      const SizedBox(height: 28),
      // Código 6 dígitos
      TextField(
        controller: _codeCtrl,
        focusNode:  _codeFocus,
        keyboardType: TextInputType.number,
        textAlign: TextAlign.center,
        maxLength:  6,
        inputFormatters: [FilteringTextInputFormatter.digitsOnly],
        style: const TextStyle(
          color: Colors.white,
          fontSize: 28,
          fontWeight: FontWeight.w800,
          letterSpacing: 16,
        ),
        decoration: InputDecoration(
          counterText: '',
          hintText:    '------',
          hintStyle: TextStyle(
            color: Colors.white.withValues(alpha: 0.20),
            fontSize: 28, letterSpacing: 16,
          ),
          filled: true,
          fillColor: const Color(0x0CFFFFFF),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(14),
            borderSide: const BorderSide(color: Color(0x30FFFFFF)),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(14),
            borderSide: const BorderSide(color: Color(0xFF7C3AED), width: 1.5),
          ),
          contentPadding: const EdgeInsets.symmetric(vertical: 18),
        ),
      ),
      const SizedBox(height: 12),
      // Reenviar
      Row(mainAxisAlignment: MainAxisAlignment.center, children: [
        Text('Não recebeu? ',
          style: TextStyle(color: Colors.white.withValues(alpha: 0.50), fontSize: 13)),
        if (_reenvioSeg > 0)
          Text('Reenviar em ${_reenvioSeg}s',
            style: TextStyle(color: Colors.white.withValues(alpha: 0.35), fontSize: 13))
        else
          GestureDetector(
            onTap: _loading ? null : () { _startReenvio(); _enviarCodigo(); },
            child: const Text('Reenviar código',
              style: TextStyle(color: Color(0xFFAB8FFF),
                  fontSize: 13, fontWeight: FontWeight.w700)),
          ),
      ]),
      if (_devCode.isNotEmpty) _devCodeBox(_devCode),
      if (_error.isNotEmpty) _errorBox(_error),
      const SizedBox(height: 20),
      _PurpleButton(
        label:     'Verificar código',
        icon:      Icons.verified_outlined,
        loading:   _loading,
        onPressed: _verificarCodigo,
      ),
      const SizedBox(height: 12),
      _outlineButton('← Voltar', () => _nextStep(0)),
    ],
  );

  // ── Step 2: nova senha ────────────────────────────────────────────────────────
  Widget _stepNovaSenha() => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    mainAxisAlignment: MainAxisAlignment.center,
    children: [
      _stepHeader(
        icon:  Icons.lock_open_rounded,
        title: 'Nova senha',
        sub:   'Escolha uma senha forte com pelo\nmenos 6 caracteres.',
      ),
      const SizedBox(height: 28),
      _GlassField(
        controller: _senhaCtrl,
        focusNode:  _senhaFocus,
        hint:       'Nova senha',
        icon:       Icons.lock_outline_rounded,
        obscureText: !_senhaVis,
        textInputAction: TextInputAction.next,
        onSubmitted: (_) => _confirmFocus.requestFocus(),
        suffixIcon: IconButton(
          icon: Icon(
            _senhaVis ? Icons.visibility_off_rounded : Icons.visibility_rounded,
            color: Colors.white38, size: 20,
          ),
          onPressed: () => setState(() => _senhaVis = !_senhaVis),
        ),
      ),
      const SizedBox(height: 12),
      _GlassField(
        controller: _confirmCtrl,
        focusNode:  _confirmFocus,
        hint:       'Confirmar nova senha',
        icon:       Icons.lock_outline_rounded,
        obscureText: !_confirmVis,
        textInputAction: TextInputAction.done,
        onSubmitted: (_) => _loading ? null : _redefinirSenha(),
        suffixIcon: IconButton(
          icon: Icon(
            _confirmVis ? Icons.visibility_off_rounded : Icons.visibility_rounded,
            color: Colors.white38, size: 20,
          ),
          onPressed: () => setState(() => _confirmVis = !_confirmVis),
        ),
      ),
      // Requisitos
      const SizedBox(height: 12),
      _Requisitos(senha: _senhaCtrl.text),
      if (_error.isNotEmpty) _errorBox(_error),
      const SizedBox(height: 20),
      _PurpleButton(
        label:     'Redefinir senha',
        icon:      Icons.check_circle_outline_rounded,
        loading:   _loading,
        onPressed: _redefinirSenha,
      ),
    ],
  );

  // ── Step 3: sucesso ───────────────────────────────────────────────────────────
  Widget _stepSucesso() => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    mainAxisAlignment: MainAxisAlignment.center,
    children: [
      const SizedBox(height: 16),
      Center(
        child: Container(
          width: 80, height: 80,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            gradient: const LinearGradient(
              colors: [Color(0xFF7C3AED), Color(0xFF4F46E5)],
              begin: Alignment.topLeft, end: Alignment.bottomRight,
            ),
            boxShadow: [BoxShadow(
              color: const Color(0xFF7C3AED).withValues(alpha: 0.45),
              blurRadius: 24, offset: const Offset(0, 8),
            )],
          ),
          child: const Icon(Icons.check_rounded, color: Colors.white, size: 42),
        ),
      ),
      const SizedBox(height: 24),
      const Text('Senha redefinida!',
        textAlign: TextAlign.center,
        style: TextStyle(color: Colors.white, fontSize: 24,
            fontWeight: FontWeight.w800)),
      const SizedBox(height: 10),
      Text('Sua senha foi alterada com sucesso.\nJá pode fazer login com a nova senha.',
        textAlign: TextAlign.center,
        style: TextStyle(color: Colors.white.withValues(alpha: 0.55),
            fontSize: 13, height: 1.6)),
      const SizedBox(height: 32),
      _PurpleButton(
        label:     'Ir para o Login',
        icon:      Icons.login_rounded,
        loading:   false,
        onPressed: () => Navigator.pop(context),
      ),
    ],
  );

  // ── Helpers ───────────────────────────────────────────────────────────────────
  Widget _stepHeader({required IconData icon, required String title, required String sub}) =>
    Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Container(
        width: 48, height: 48,
        decoration: BoxDecoration(
          color: const Color(0xFF7C3AED).withValues(alpha: 0.18),
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: const Color(0xFF7C3AED).withValues(alpha: 0.40)),
        ),
        child: Icon(icon, color: const Color(0xFFAB8FFF), size: 24),
      ),
      const SizedBox(height: 16),
      Text(title,
        style: const TextStyle(color: Colors.white, fontSize: 24,
            fontWeight: FontWeight.w800, letterSpacing: -0.3)),
      const SizedBox(height: 6),
      Text(sub,
        style: TextStyle(color: Colors.white.withValues(alpha: 0.50),
            fontSize: 13, height: 1.55)),
    ]);

  Widget _devCodeBox(String code) => Padding(
    padding: const EdgeInsets.only(top: 12),
    child: Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      decoration: BoxDecoration(
        color: const Color(0xFF7C3AED).withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: const Color(0xFF7C3AED).withValues(alpha: 0.35)),
      ),
      child: Row(children: [
        const Icon(Icons.developer_mode_rounded, color: Color(0xFFAB8FFF), size: 16),
        const SizedBox(width: 8),
        Text('Dev — código: $code',
          style: const TextStyle(color: Color(0xFFAB8FFF), fontSize: 13,
              fontWeight: FontWeight.w700)),
      ]),
    ),
  );

  Widget _errorBox(String msg) => Padding(
    padding: const EdgeInsets.only(top: 12),
    child: Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      decoration: BoxDecoration(
        color: const Color(0xFFEF4444).withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: const Color(0xFFEF4444).withValues(alpha: 0.35)),
      ),
      child: Row(children: [
        const Icon(Icons.error_outline_rounded, color: Color(0xFFEF4444), size: 16),
        const SizedBox(width: 8),
        Expanded(child: Text(msg,
          style: const TextStyle(color: Color(0xFFEF4444), fontSize: 13))),
      ]),
    ),
  );

  Widget _backToLogin(BuildContext context) => Center(
    child: TextButton.icon(
      onPressed: () => Navigator.pop(context),
      icon: const Icon(Icons.arrow_back_rounded, size: 14),
      label: const Text('Voltar ao login'),
      style: TextButton.styleFrom(
        foregroundColor: const Color(0xFFAB8FFF),
        textStyle: const TextStyle(fontSize: 13)),
    ),
  );

  Widget _outlineButton(String label, VoidCallback onTap) => OutlinedButton(
    onPressed: onTap,
    style: OutlinedButton.styleFrom(
      foregroundColor: Colors.white70,
      side: const BorderSide(color: Color(0x30FFFFFF)),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
      minimumSize: const Size.fromHeight(48),
    ),
    child: Text(label, style: const TextStyle(fontSize: 14)),
  );
}

// ── Requisitos de senha ───────────────────────────────────────────────────────

class _Requisitos extends StatelessWidget {
  final String senha;
  const _Requisitos({required this.senha});

  @override
  Widget build(BuildContext context) {
    final reqs = [
      ('Mínimo 6 caracteres',      senha.length >= 6),
      ('Pelo menos uma letra',     senha.contains(RegExp(r'[a-zA-Z]'))),
      ('Pelo menos um número',     senha.contains(RegExp(r'[0-9]'))),
    ];
    return Column(
      children: reqs.map((r) => Padding(
        padding: const EdgeInsets.only(bottom: 5),
        child: Row(children: [
          Icon(
            r.$2 ? Icons.check_circle_rounded : Icons.radio_button_unchecked_rounded,
            size: 14,
            color: r.$2 ? const Color(0xFF7C3AED) : Colors.white24,
          ),
          const SizedBox(width: 8),
          Text(r.$1,
            style: TextStyle(
              fontSize: 12,
              color: r.$2 ? Colors.white70 : Colors.white30,
            )),
        ]),
      )).toList(),
    );
  }
}

// ── Purple button ─────────────────────────────────────────────────────────────

class _PurpleButton extends StatelessWidget {
  final String label;
  final IconData icon;
  final bool loading;
  final VoidCallback onPressed;

  const _PurpleButton({
    required this.label, required this.icon,
    required this.loading, required this.onPressed,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: loading ? null : onPressed,
      child: Container(
        height: 52,
        decoration: BoxDecoration(
          gradient: const LinearGradient(
            colors: [Color(0xFF8B5CF6), Color(0xFF4F46E5)],
            begin: Alignment.topLeft, end: Alignment.bottomRight,
          ),
          borderRadius: BorderRadius.circular(14),
          boxShadow: [BoxShadow(
            color: const Color(0xFF6D28D9).withValues(alpha: 0.45),
            blurRadius: 20, offset: const Offset(0, 6),
          )],
        ),
        child: Center(
          child: loading
              ? const SizedBox(width: 22, height: 22,
                  child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2.5))
              : Row(mainAxisSize: MainAxisSize.min, children: [
                  Icon(icon, color: Colors.white, size: 18),
                  const SizedBox(width: 8),
                  Text(label, style: const TextStyle(
                    color: Colors.white, fontSize: 15, fontWeight: FontWeight.w700)),
                ]),
        ),
      ),
    );
  }
}

// ── Glass field (reutilizado do login) ────────────────────────────────────────

class _GlassField extends StatefulWidget {
  final TextEditingController controller;
  final FocusNode focusNode;
  final String hint;
  final IconData icon;
  final bool obscureText;
  final TextInputType keyboardType;
  final TextInputAction textInputAction;
  final void Function(String)? onSubmitted;
  final Widget? suffixIcon;

  const _GlassField({
    required this.controller, required this.focusNode,
    required this.hint, required this.icon,
    this.obscureText = false,
    this.keyboardType = TextInputType.text,
    this.textInputAction = TextInputAction.next,
    this.onSubmitted, this.suffixIcon,
  });

  @override
  State<_GlassField> createState() => _GlassFieldState();
}

class _GlassFieldState extends State<_GlassField> {
  bool _focused = false;

  @override
  void initState() {
    super.initState();
    widget.focusNode.addListener(() =>
        setState(() => _focused = widget.focusNode.hasFocus));
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedContainer(
      duration: const Duration(milliseconds: 200),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: _focused ? const Color(0xFF7C3AED) : const Color(0x30FFFFFF),
          width: _focused ? 1.5 : 1,
        ),
        color: const Color(0x0CFFFFFF),
        boxShadow: _focused
            ? [BoxShadow(color: const Color(0xFF7C3AED).withValues(alpha: 0.25), blurRadius: 16)]
            : [],
      ),
      child: TextField(
        controller: widget.controller,
        focusNode: widget.focusNode,
        obscureText: widget.obscureText,
        keyboardType: widget.keyboardType,
        textInputAction: widget.textInputAction,
        onSubmitted: widget.onSubmitted,
        style: const TextStyle(color: Colors.white, fontSize: 15),
        decoration: InputDecoration(
          hintText: widget.hint,
          hintStyle: const TextStyle(color: Color(0x70FFFFFF), fontSize: 15),
          prefixIcon: Icon(widget.icon, color: const Color(0x80FFFFFF), size: 20),
          suffixIcon: widget.suffixIcon,
          border: InputBorder.none, enabledBorder: InputBorder.none,
          focusedBorder: InputBorder.none, errorBorder: InputBorder.none,
          focusedErrorBorder: InputBorder.none,
          contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
          filled: false,
        ),
      ),
    );
  }
}

// ── Background painter (mesmo do login) ───────────────────────────────────────

class _BgPainter extends CustomPainter {
  final double t;
  _BgPainter(this.t);

  @override
  void paint(Canvas canvas, Size size) {
    canvas.drawRect(Offset.zero & size, Paint()..color = const Color(0xFF05050F));
    _glow(canvas, Offset(size.width * 0.78 + 60 * sin(t * pi), size.height * 0.28 + 40 * cos(t * pi)), 320, const Color(0x504F46E5));
    _glow(canvas, Offset(size.width * 0.22 + 40 * cos(t * pi), size.height * 0.72 + 30 * sin(t * pi)), 260, const Color(0x407C3AED));
    _glow(canvas, Offset(size.width * 0.88, size.height * 0.85 + 50 * sin(t * pi * 0.7)), 200, const Color(0x305B21B6));
    _waves(canvas, size);
  }

  void _glow(Canvas canvas, Offset center, double r, Color c) {
    canvas.drawCircle(center, r, Paint()
      ..shader = RadialGradient(colors: [c, Colors.transparent])
          .createShader(Rect.fromCircle(center: center, radius: r)));
  }

  void _waves(Canvas canvas, Size size) {
    final p = Paint()..style = PaintingStyle.stroke..strokeWidth = 0.8;
    for (int i = 0; i < 12; i++) {
      final prog = i / 12.0;
      p.color = Color.lerp(const Color(0xFF8B5CF6), const Color(0xFF3B82F6), prog)!
          .withValues(alpha: (0.08 + 0.07 * sin((t + prog) * pi)).clamp(0.0, 1.0));
      final path = Path();
      bool first = true;
      for (double x = 0; x <= size.width; x += 3) {
        final nx = x / size.width;
        final y  = size.height * (0.15 + prog * 0.70)
            + 28 * sin(nx * 3 * pi + t * 2 * pi + i * 0.6)
            + 14 * cos(nx * 5 * pi + t * pi + i * 0.3);
        if (first) { path.moveTo(x, y); first = false; }
        else { path.lineTo(x, y); }
      }
      canvas.drawPath(path, p);
    }
  }

  @override
  bool shouldRepaint(_BgPainter o) => o.t != t;
}
