import 'dart:math';
import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/auth_provider.dart';
import '../validators/validators.dart';
import 'products_screen.dart';

class CadastroScreen extends StatefulWidget {
  const CadastroScreen({super.key});

  @override
  State<CadastroScreen> createState() => _CadastroScreenState();
}

class _CadastroScreenState extends State<CadastroScreen>
    with TickerProviderStateMixin {
  final _formKey         = GlobalKey<FormState>();
  final _nomeController  = TextEditingController();
  final _emailController = TextEditingController();
  final _senhaController = TextEditingController();
  final _confirmaController = TextEditingController();
  final _nomeFocus    = FocusNode();
  final _emailFocus   = FocusNode();
  final _senhaFocus   = FocusNode();
  final _confirmaFocus = FocusNode();
  bool _senhaVisivel   = false;
  bool _confirmaVisivel = false;

  late AnimationController _bgController;
  late AnimationController _cardController;
  late Animation<double>   _cardFade;
  late Animation<Offset>   _cardSlide;

  @override
  void initState() {
    super.initState();
    _bgController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 10),
    )..repeat(reverse: true);

    _cardController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 900),
    );
    _cardFade  = CurvedAnimation(parent: _cardController, curve: Curves.easeOut);
    _cardSlide = Tween<Offset>(begin: const Offset(0, 0.06), end: Offset.zero)
        .animate(CurvedAnimation(parent: _cardController, curve: Curves.easeOut));
    _cardController.forward();
  }

  @override
  void dispose() {
    _nomeController.dispose();
    _emailController.dispose();
    _senhaController.dispose();
    _confirmaController.dispose();
    _nomeFocus.dispose();
    _emailFocus.dispose();
    _senhaFocus.dispose();
    _confirmaFocus.dispose();
    _bgController.dispose();
    _cardController.dispose();
    super.dispose();
  }

  Future<void> _cadastrar() async {
    if (!_formKey.currentState!.validate()) return;
    final auth = context.read<AuthProvider>();
    final ok = await auth.register(
      _nomeController.text,
      _emailController.text,
      _senhaController.text,
    );
    if (!mounted) return;
    if (ok) {
      Navigator.pushAndRemoveUntil(
        context,
        MaterialPageRoute(builder: (_) => const ProductsScreen()),
        (_) => false,
      );
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(auth.errorMessage ?? 'Erro ao criar conta'),
          backgroundColor: const Color(0xFFFF453A),
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final isLoading = context.watch<AuthProvider>().status == AuthStatus.loading;
    final size      = MediaQuery.of(context).size;
    final isWide    = size.width > 800;
    final isMobile  = size.width < 480;

    return Scaffold(
      backgroundColor: const Color(0xFF05050F),
      body: Stack(
        children: [
          AnimatedBuilder(
            animation: _bgController,
            builder: (_, child) => CustomPaint(
              size: size,
              painter: _BgPainter(_bgController.value),
            ),
          ),
          Center(
            child: FadeTransition(
              opacity: _cardFade,
              child: SlideTransition(
                position: _cardSlide,
                child: SingleChildScrollView(
                  padding: EdgeInsets.symmetric(
                    horizontal: isMobile ? 12 : 24,
                    vertical: 32,
                  ),
                  child: isWide ? _wideCard(isLoading) : _narrowCard(isLoading, isMobile: isMobile),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  // ── Wide layout ───────────────────────────────────────────────────────────────

  Widget _wideCard(bool isLoading) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(28),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 28, sigmaY: 28),
        child: Container(
          width: 860,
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
                Expanded(child: _formPanel(isLoading)),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _narrowCard(bool isLoading, {bool isMobile = false}) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(isMobile ? 20 : 28),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 28, sigmaY: 28),
        child: Container(
          constraints: const BoxConstraints(maxWidth: 440),
          decoration: BoxDecoration(
            color: const Color(0x14FFFFFF),
            borderRadius: BorderRadius.circular(isMobile ? 20 : 28),
            border: Border.all(color: const Color(0x22FFFFFF)),
          ),
          child: _formPanel(isLoading, isMobile: isMobile),
        ),
      ),
    );
  }

  // ── Brand panel (idêntico ao login) ──────────────────────────────────────────

  Widget _brandPanel() {
    return Padding(
      padding: const EdgeInsets.all(44),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 46, height: 46,
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    colors: [Color(0xFF8B5CF6), Color(0xFF4F46E5)],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  borderRadius: BorderRadius.circular(13),
                  boxShadow: [
                    BoxShadow(
                      color: const Color(0xFF6D28D9).withValues(alpha: 0.5),
                      blurRadius: 16,
                      offset: const Offset(0, 4),
                    ),
                  ],
                ),
                child: const Icon(Icons.bolt_rounded, color: Colors.white, size: 26),
              ),
              const SizedBox(width: 12),
              const Text(
                'OlysTech',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 24,
                  fontWeight: FontWeight.w800,
                  letterSpacing: -0.5,
                ),
              ),
            ],
          ),
          const SizedBox(height: 36),
          Text(
            'Crie sua conta e encontre os melhores produtos de tecnologia com preços imbatíveis.',
            style: TextStyle(
              color: Colors.white.withValues(alpha: 0.60),
              fontSize: 14,
              height: 1.65,
            ),
          ),
          const SizedBox(height: 44),
          Text(
            'www.olystech.com.br',
            style: TextStyle(
              color: Colors.white.withValues(alpha: 0.38),
              fontSize: 13,
              letterSpacing: 0.2,
            ),
          ),
        ],
      ),
    );
  }

  // ── Form panel ────────────────────────────────────────────────────────────────

  Widget _formPanel(bool isLoading, {bool isMobile = false}) {
    final pad = isMobile ? 22.0 : 44.0;
    return Padding(
      padding: EdgeInsets.all(pad),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Back button + title
          Row(
            children: [
              GestureDetector(
                onTap: () => Navigator.pop(context),
                child: Container(
                  width: 34, height: 34,
                  decoration: BoxDecoration(
                    color: const Color(0x0CFFFFFF),
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(color: const Color(0x30FFFFFF)),
                  ),
                  child: const Icon(Icons.arrow_back_ios_new_rounded,
                      size: 14, color: Colors.white70),
                ),
              ),
            ],
          ),
          SizedBox(height: isMobile ? 14 : 20),
          Text(
            'Criar conta',
            textAlign: TextAlign.center,
            style: TextStyle(
              color: Colors.white,
              fontSize: isMobile ? 22 : 28,
              fontWeight: FontWeight.w700,
              letterSpacing: -0.5,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            'Preencha seus dados para começar',
            textAlign: TextAlign.center,
            style: TextStyle(
              color: Colors.white.withValues(alpha: 0.50),
              fontSize: isMobile ? 12 : 13,
            ),
          ),
          SizedBox(height: isMobile ? 20 : 28),
          Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                _GlassField(
                  controller: _nomeController,
                  focusNode: _nomeFocus,
                  hint: 'Nome completo',
                  icon: Icons.person_outline_rounded,
                  textCapitalization: TextCapitalization.words,
                  textInputAction: TextInputAction.next,
                  onSubmitted: (_) => _emailFocus.requestFocus(),
                  validator: Validators.validateName,
                ),
                const SizedBox(height: 14),
                _GlassField(
                  controller: _emailController,
                  focusNode: _emailFocus,
                  hint: 'E-mail',
                  icon: Icons.email_outlined,
                  keyboardType: TextInputType.emailAddress,
                  textInputAction: TextInputAction.next,
                  onSubmitted: (_) => _senhaFocus.requestFocus(),
                  validator: Validators.validateEmail,
                ),
                const SizedBox(height: 14),
                _GlassField(
                  controller: _senhaController,
                  focusNode: _senhaFocus,
                  hint: 'Senha',
                  icon: Icons.lock_outline_rounded,
                  obscureText: !_senhaVisivel,
                  textInputAction: TextInputAction.next,
                  onSubmitted: (_) => _confirmaFocus.requestFocus(),
                  validator: Validators.validatePassword,
                  suffixIcon: IconButton(
                    icon: Icon(
                      _senhaVisivel
                          ? Icons.visibility_off_rounded
                          : Icons.visibility_rounded,
                      color: Colors.white54,
                      size: 20,
                    ),
                    onPressed: () =>
                        setState(() => _senhaVisivel = !_senhaVisivel),
                  ),
                ),
                const SizedBox(height: 14),
                _GlassField(
                  controller: _confirmaController,
                  focusNode: _confirmaFocus,
                  hint: 'Confirmar senha',
                  icon: Icons.lock_outline_rounded,
                  obscureText: !_confirmaVisivel,
                  textInputAction: TextInputAction.done,
                  onSubmitted: (_) { if (!isLoading) _cadastrar(); },
                  validator: (v) =>
                      Validators.validateConfirmPassword(v, _senhaController.text),
                  suffixIcon: IconButton(
                    icon: Icon(
                      _confirmaVisivel
                          ? Icons.visibility_off_rounded
                          : Icons.visibility_rounded,
                      color: Colors.white54,
                      size: 20,
                    ),
                    onPressed: () =>
                        setState(() => _confirmaVisivel = !_confirmaVisivel),
                  ),
                ),
                const SizedBox(height: 24),
                _CadastroButton(
                    onPressed: isLoading ? null : _cadastrar,
                    isLoading: isLoading),
              ],
            ),
          ),
          const SizedBox(height: 22),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(
                'Já tem conta?',
                style: TextStyle(
                    color: Colors.white.withValues(alpha: 0.50), fontSize: 13),
              ),
              TextButton(
                onPressed: () => Navigator.pop(context),
                style: TextButton.styleFrom(
                    foregroundColor: const Color(0xFFAB8FFF)),
                child: const Text('Entrar',
                    style:
                        TextStyle(fontSize: 13, fontWeight: FontWeight.w700)),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

// ── Glass Field ───────────────────────────────────────────────────────────────

class _GlassField extends StatefulWidget {
  final TextEditingController controller;
  final FocusNode focusNode;
  final String hint;
  final IconData icon;
  final bool obscureText;
  final TextInputType keyboardType;
  final TextInputAction textInputAction;
  final TextCapitalization textCapitalization;
  final void Function(String)? onSubmitted;
  final String? Function(String?)? validator;
  final Widget? suffixIcon;

  const _GlassField({
    required this.controller,
    required this.focusNode,
    required this.hint,
    required this.icon,
    this.obscureText = false,
    this.keyboardType = TextInputType.text,
    this.textInputAction = TextInputAction.next,
    this.textCapitalization = TextCapitalization.none,
    this.onSubmitted,
    this.validator,
    this.suffixIcon,
  });

  @override
  State<_GlassField> createState() => _GlassFieldState();
}

class _GlassFieldState extends State<_GlassField> {
  bool _focused = false;

  @override
  void initState() {
    super.initState();
    widget.focusNode.addListener(
        () => setState(() => _focused = widget.focusNode.hasFocus));
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedContainer(
      duration: const Duration(milliseconds: 200),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: _focused
              ? const Color(0xFF7C3AED)
              : const Color(0x30FFFFFF),
          width: _focused ? 1.5 : 1,
        ),
        color: const Color(0x0CFFFFFF),
        boxShadow: _focused
            ? [
                BoxShadow(
                    color: const Color(0xFF7C3AED).withValues(alpha: 0.25),
                    blurRadius: 16)
              ]
            : [],
      ),
      child: TextFormField(
        controller: widget.controller,
        focusNode: widget.focusNode,
        obscureText: widget.obscureText,
        keyboardType: widget.keyboardType,
        textInputAction: widget.textInputAction,
        textCapitalization: widget.textCapitalization,
        onFieldSubmitted: widget.onSubmitted,
        validator: widget.validator,
        style: const TextStyle(color: Colors.white, fontSize: 15),
        decoration: InputDecoration(
          hintText: widget.hint,
          hintStyle: const TextStyle(color: Color(0x70FFFFFF), fontSize: 15),
          prefixIcon:
              Icon(widget.icon, color: const Color(0x80FFFFFF), size: 20),
          suffixIcon: widget.suffixIcon,
          border: InputBorder.none,
          enabledBorder: InputBorder.none,
          focusedBorder: InputBorder.none,
          errorBorder: InputBorder.none,
          focusedErrorBorder: InputBorder.none,
          contentPadding:
              const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
          filled: false,
        ),
      ),
    );
  }
}

// ── Cadastro Button ───────────────────────────────────────────────────────────

class _CadastroButton extends StatefulWidget {
  final VoidCallback? onPressed;
  final bool isLoading;

  const _CadastroButton({required this.onPressed, required this.isLoading});

  @override
  State<_CadastroButton> createState() => _CadastroButtonState();
}

class _CadastroButtonState extends State<_CadastroButton>
    with SingleTickerProviderStateMixin {
  late AnimationController _ctrl;
  late Animation<double> _scale;

  @override
  void initState() {
    super.initState();
    _ctrl  = AnimationController(
        vsync: this, duration: const Duration(milliseconds: 100));
    _scale = Tween<double>(begin: 1.0, end: 0.96).animate(
        CurvedAnimation(parent: _ctrl, curve: Curves.easeOut));
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTapDown: (_) => _ctrl.forward(),
      onTapUp: (_) {
        _ctrl.reverse();
        widget.onPressed?.call();
      },
      onTapCancel: () => _ctrl.reverse(),
      child: ScaleTransition(
        scale: _scale,
        child: Container(
          height: 52,
          decoration: BoxDecoration(
            gradient: const LinearGradient(
              colors: [Color(0xFF8B5CF6), Color(0xFF4F46E5)],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
            borderRadius: BorderRadius.circular(14),
            boxShadow: [
              BoxShadow(
                color: const Color(0xFF6D28D9).withValues(alpha: 0.45),
                blurRadius: 20,
                offset: const Offset(0, 6),
              ),
            ],
          ),
          child: Center(
            child: widget.isLoading
                ? const SizedBox(
                    height: 22,
                    width: 22,
                    child: CircularProgressIndicator(
                        color: Colors.white, strokeWidth: 2.5),
                  )
                : const Text(
                    'Criar conta',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 16,
                      fontWeight: FontWeight.w700,
                      letterSpacing: 0.3,
                    ),
                  ),
          ),
        ),
      ),
    );
  }
}

// ── Background Painter (igual ao login) ──────────────────────────────────────

class _BgPainter extends CustomPainter {
  final double t;
  _BgPainter(this.t);

  @override
  void paint(Canvas canvas, Size size) {
    canvas.drawRect(
        Offset.zero & size, Paint()..color = const Color(0xFF05050F));

    _glow(canvas, size,
        center: Offset(size.width * 0.78 + 60 * sin(t * pi),
            size.height * 0.28 + 40 * cos(t * pi)),
        radius: 320,
        color: const Color(0x504F46E5));
    _glow(canvas, size,
        center: Offset(size.width * 0.22 + 40 * cos(t * pi),
            size.height * 0.72 + 30 * sin(t * pi)),
        radius: 260,
        color: const Color(0x407C3AED));
    _glow(canvas, size,
        center: Offset(size.width * 0.88 + 20 * sin(t * pi * 0.7),
            size.height * 0.85),
        radius: 200,
        color: const Color(0x305B21B6));
    _glow(canvas, size,
        center: Offset(
            size.width * 0.1, size.height * 0.15 + 25 * cos(t * pi * 0.9)),
        radius: 180,
        color: const Color(0x284338CA));

    _waves(canvas, size);
  }

  void _glow(Canvas canvas, Size size,
      {required Offset center,
      required double radius,
      required Color color}) {
    canvas.drawCircle(
      center,
      radius,
      Paint()
        ..shader = RadialGradient(colors: [color, Colors.transparent])
            .createShader(Rect.fromCircle(center: center, radius: radius)),
    );
  }

  void _waves(Canvas canvas, Size size) {
    final paint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 0.8;

    for (int i = 0; i < 12; i++) {
      final progress = i / 12.0;
      final opacity =
          (0.08 + 0.08 * sin((t + progress) * pi)).clamp(0.0, 1.0);
      final c =
          Color.lerp(const Color(0xFF8B5CF6), const Color(0xFF3B82F6), progress)!;
      paint.color = c.withValues(alpha: opacity);

      final path = Path();
      bool first = true;
      for (double x = 0; x <= size.width; x += 3) {
        final nx = x / size.width;
        final y = size.height * (0.15 + progress * 0.70) +
            28 * sin(nx * 3 * pi + t * 2 * pi + i * 0.6) +
            14 * cos(nx * 5 * pi + t * pi + i * 0.3);
        if (first) {
          path.moveTo(x, y);
          first = false;
        } else {
          path.lineTo(x, y);
        }
      }
      canvas.drawPath(path, paint);
    }
  }

  @override
  bool shouldRepaint(_BgPainter old) => old.t != t;
}
