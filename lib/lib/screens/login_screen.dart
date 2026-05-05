import 'dart:math';
import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import '../providers/auth_provider.dart';
import '../validators/validators.dart';
import 'cadastro_screen.dart';
import 'forgot_password_screen.dart';
import 'products_screen.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> with TickerProviderStateMixin {
  final _formKey = GlobalKey<FormState>();
  final _emailController = TextEditingController();
  final _senhaController = TextEditingController();
  final _emailFocus = FocusNode();
  final _senhaFocus = FocusNode();
  bool _senhaVisivel = false;
  bool _lembrarMe   = false;

  late AnimationController _bgController;
  late AnimationController _cardController;
  late Animation<double> _cardFade;
  late Animation<Offset> _cardSlide;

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
    _cardFade = CurvedAnimation(parent: _cardController, curve: Curves.easeOut);
    _cardSlide = Tween<Offset>(
      begin: const Offset(0, 0.06),
      end: Offset.zero,
    ).animate(CurvedAnimation(parent: _cardController, curve: Curves.easeOut));
    _cardController.forward();
  }

  @override
  void dispose() {
    _emailController.dispose();
    _senhaController.dispose();
    _emailFocus.dispose();
    _senhaFocus.dispose();
    _bgController.dispose();
    _cardController.dispose();
    super.dispose();
  }

  Future<void> _entrar() async {
    if (!_formKey.currentState!.validate()) return;
    final auth = context.read<AuthProvider>();
    final ok = await auth.login(_emailController.text, _senhaController.text);
    if (!mounted) return;
    if (ok) {
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (_) => const ProductsScreen()),
      );
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(auth.errorMessage ?? 'Erro ao fazer login'),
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
    final size = MediaQuery.of(context).size;
    final isWide   = size.width > 760;
    final isMobile = size.width < 480;

    return Scaffold(
      backgroundColor: const Color(0xFF05050F),
      body: Focus(
        onKeyEvent: (_, event) {
          if (event is KeyDownEvent &&
              event.logicalKey == LogicalKeyboardKey.enter &&
              !isLoading) {
            _entrar();
            return KeyEventResult.handled;
          }
          return KeyEventResult.ignored;
        },
        child: Stack(
          children: [
            // Animated background
            AnimatedBuilder(
              animation: _bgController,
              builder: (context2, child2) => CustomPaint(
                size: size,
                painter: _BackgroundPainter(_bgController.value),
              ),
            ),
            // Card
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
                    child: isWide
                        ? _wideCard(isLoading)
                        : _narrowCard(isLoading, isMobile: isMobile),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _wideCard(bool isLoading) {
    return ClipRRect(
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
          constraints: const BoxConstraints(maxWidth: 420),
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

  Widget _brandPanel() {
    return Padding(
      padding: const EdgeInsets.all(44),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          // Logo
          _LogoWidget(),
          const SizedBox(height: 36),
          Text(
            'Encontre os melhores produtos de tecnologia com preços imbatíveis e a melhor experiência de compra.',
            style: TextStyle(
              color: Colors.white.withValues(alpha:0.60),
              fontSize: 14,
              height: 1.65,
            ),
          ),
          const SizedBox(height: 44),
          Text(
            'www.olystech.com.br',
            style: TextStyle(
              color: Colors.white.withValues(alpha:0.38),
              fontSize: 13,
              letterSpacing: 0.2,
            ),
          ),
        ],
      ),
    );
  }

  Widget _formPanel(bool isLoading, {bool isMobile = false}) {
    final pad = isMobile ? 22.0 : 44.0;
    return Padding(
      padding: EdgeInsets.all(pad),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            'Login',
            textAlign: TextAlign.center,
            style: TextStyle(
              color: Colors.white,
              fontSize: isMobile ? 24 : 28,
              fontWeight: FontWeight.w700,
              letterSpacing: -0.5,
            ),
          ),
          SizedBox(height: isMobile ? 24 : 32),
          Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                _GlassField(
                  controller: _emailController,
                  focusNode: _emailFocus,
                  hint: 'Username',
                  icon: Icons.person_outline_rounded,
                  keyboardType: TextInputType.emailAddress,
                  textInputAction: TextInputAction.next,
                  onSubmitted: (_) => _senhaFocus.requestFocus(),
                  validator: Validators.validateEmail,
                ),
                const SizedBox(height: 14),
                _GlassField(
                  controller: _senhaController,
                  focusNode: _senhaFocus,
                  hint: 'Password',
                  icon: Icons.lock_outline_rounded,
                  obscureText: !_senhaVisivel,
                  textInputAction: TextInputAction.done,
                  onSubmitted: (_) { if (!isLoading) _entrar(); },
                  validator: Validators.validateLoginPassword,
                  suffixIcon: IconButton(
                    icon: Icon(
                      _senhaVisivel ? Icons.visibility_off_rounded : Icons.visibility_rounded,
                      color: Colors.white54,
                      size: 20,
                    ),
                    onPressed: () => setState(() => _senhaVisivel = !_senhaVisivel),
                  ),
                ),
                const SizedBox(height: 16),
                // ── Salvar login ─────────────────────────────────────────
                Row(
                  children: [
                    GestureDetector(
                      onTap: () => setState(() => _lembrarMe = !_lembrarMe),
                      child: AnimatedContainer(
                        duration: const Duration(milliseconds: 200),
                        width: 20,
                        height: 20,
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(5),
                          color: _lembrarMe
                              ? const Color(0xFF7C3AED)
                              : Colors.transparent,
                          border: Border.all(
                            color: _lembrarMe
                                ? const Color(0xFF7C3AED)
                                : const Color(0x50FFFFFF),
                            width: 1.5,
                          ),
                        ),
                        child: _lembrarMe
                            ? const Icon(Icons.check_rounded,
                                size: 13, color: Colors.white)
                            : null,
                      ),
                    ),
                    const SizedBox(width: 8),
                    GestureDetector(
                      onTap: () => setState(() => _lembrarMe = !_lembrarMe),
                      child: Text(
                        'Salvar login',
                        style: TextStyle(
                          color: Colors.white.withValues(alpha: 0.70),
                          fontSize: 13,
                        ),
                      ),
                    ),
                    const Spacer(),
                    TextButton(
                      onPressed: () => Navigator.push(
                        context,
                        MaterialPageRoute(
                            builder: (_) => const ForgotPasswordScreen()),
                      ),
                      style: TextButton.styleFrom(
                        foregroundColor: const Color(0xFFAB8FFF),
                        padding: EdgeInsets.zero,
                        tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                      ),
                      child: const Text('Esqueci a senha',
                          style: TextStyle(fontSize: 12)),
                    ),
                  ],
                ),
                const SizedBox(height: 20),
                _LoginButton(onPressed: isLoading ? null : _entrar, isLoading: isLoading),
              ],
            ),
          ),
          const SizedBox(height: 22),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(
                'Não tem conta?',
                style: TextStyle(color: Colors.white.withValues(alpha:0.50), fontSize: 13),
              ),
              TextButton(
                onPressed: () => Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => const CadastroScreen()),
                ),
                style: TextButton.styleFrom(foregroundColor: const Color(0xFFAB8FFF)),
                child: const Text('Criar conta',
                    style: TextStyle(fontSize: 13, fontWeight: FontWeight.w700)),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

// ── Logo Widget ───────────────────────────────────────────────────────────────

class _LogoWidget extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 46,
          height: 46,
          decoration: BoxDecoration(
            gradient: const LinearGradient(
              colors: [Color(0xFF8B5CF6), Color(0xFF4F46E5)],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
            borderRadius: BorderRadius.circular(13),
            boxShadow: [
              BoxShadow(
                color: const Color(0xFF6D28D9).withValues(alpha:0.5),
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
    );
  }
}

// ── Glass Text Field ──────────────────────────────────────────────────────────

class _GlassField extends StatefulWidget {
  final TextEditingController controller;
  final FocusNode focusNode;
  final String hint;
  final IconData icon;
  final bool obscureText;
  final TextInputType keyboardType;
  final TextInputAction textInputAction;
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
    widget.focusNode.addListener(() => setState(() => _focused = widget.focusNode.hasFocus));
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
            ? [BoxShadow(color: const Color(0xFF7C3AED).withValues(alpha:0.25), blurRadius: 16)]
            : [],
      ),
      child: TextFormField(
        controller: widget.controller,
        focusNode: widget.focusNode,
        obscureText: widget.obscureText,
        keyboardType: widget.keyboardType,
        textInputAction: widget.textInputAction,
        onFieldSubmitted: widget.onSubmitted,
        validator: widget.validator,
        style: const TextStyle(color: Colors.white, fontSize: 15),
        decoration: InputDecoration(
          hintText: widget.hint,
          hintStyle: const TextStyle(color: Color(0x70FFFFFF), fontSize: 15),
          prefixIcon: Icon(widget.icon, color: const Color(0x80FFFFFF), size: 20),
          suffixIcon: widget.suffixIcon,
          border: InputBorder.none,
          enabledBorder: InputBorder.none,
          focusedBorder: InputBorder.none,
          errorBorder: InputBorder.none,
          focusedErrorBorder: InputBorder.none,
          contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
          filled: false,
        ),
      ),
    );
  }
}

// ── Login Button ──────────────────────────────────────────────────────────────

class _LoginButton extends StatefulWidget {
  final VoidCallback? onPressed;
  final bool isLoading;

  const _LoginButton({required this.onPressed, required this.isLoading});

  @override
  State<_LoginButton> createState() => _LoginButtonState();
}

class _LoginButtonState extends State<_LoginButton> with SingleTickerProviderStateMixin {
  late AnimationController _ctrl;
  late Animation<double> _scale;

  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(vsync: this, duration: const Duration(milliseconds: 100));
    _scale = Tween<double>(begin: 1.0, end: 0.96).animate(
      CurvedAnimation(parent: _ctrl, curve: Curves.easeOut),
    );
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
      onTapUp: (_) { _ctrl.reverse(); widget.onPressed?.call(); },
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
                color: const Color(0xFF6D28D9).withValues(alpha:0.45),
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
                    child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2.5),
                  )
                : const Text(
                    'Login',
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

// ── Background Painter ────────────────────────────────────────────────────────

class _BackgroundPainter extends CustomPainter {
  final double t;
  _BackgroundPainter(this.t);

  @override
  void paint(Canvas canvas, Size size) {
    canvas.drawRect(Offset.zero & size, Paint()..color = const Color(0xFF05050F));

    _drawGlow(canvas, size,
      center: Offset(size.width * 0.78 + 60 * sin(t * pi), size.height * 0.28 + 40 * cos(t * pi)),
      radius: 320,
      color: const Color(0x504F46E5),
    );
    _drawGlow(canvas, size,
      center: Offset(size.width * 0.22 + 40 * cos(t * pi), size.height * 0.72 + 30 * sin(t * pi)),
      radius: 260,
      color: const Color(0x407C3AED),
    );
    _drawGlow(canvas, size,
      center: Offset(size.width * 0.88 + 20 * sin(t * pi * 0.7), size.height * 0.85),
      radius: 200,
      color: const Color(0x305B21B6),
    );
    _drawGlow(canvas, size,
      center: Offset(size.width * 0.1, size.height * 0.15 + 25 * cos(t * pi * 0.9)),
      radius: 180,
      color: const Color(0x284338CA),
    );

    _drawWaves(canvas, size);
  }

  void _drawGlow(Canvas canvas, Size size,
      {required Offset center, required double radius, required Color color}) {
    final paint = Paint()
      ..shader = RadialGradient(
        colors: [color, Colors.transparent],
      ).createShader(Rect.fromCircle(center: center, radius: radius));
    canvas.drawCircle(center, radius, paint);
  }

  void _drawWaves(Canvas canvas, Size size) {
    final paint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 0.8;

    for (int i = 0; i < 12; i++) {
      final progress = i / 12.0;
      final opacity = (0.08 + 0.08 * sin((t + progress) * pi)).clamp(0.0, 1.0);
      final c = Color.lerp(const Color(0xFF8B5CF6), const Color(0xFF3B82F6), progress)!;
      paint.color = c.withValues(alpha:opacity);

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
  bool shouldRepaint(_BackgroundPainter old) => old.t != t;
}
