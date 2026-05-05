import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:provider/provider.dart';
import '../config.dart';
import '../providers/auth_provider.dart';
import 'forgot_password_screen.dart';

final _api = AppConfig.api;
const _purple = Color(0xFF7C3AED);
const _bg     = Color(0xFFF2F2F7);
const _text   = Color(0xFF1C1C1E);
const _sub    = Color(0xFF6B7280);

class ContaScreen extends StatefulWidget {
  const ContaScreen({super.key});
  @override
  State<ContaScreen> createState() => _ContaScreenState();
}

class _ContaScreenState extends State<ContaScreen> {
  final _nameCtrl  = TextEditingController();
  final _phoneCtrl = TextEditingController();
  bool _loading = false;
  bool _saved   = false;

  @override
  void initState() {
    super.initState();
    _nameCtrl.text = context.read<AuthProvider>().currentUser?.name ?? '';
    _loadProfile();
  }

  @override
  void dispose() {
    _nameCtrl.dispose();
    _phoneCtrl.dispose();
    super.dispose();
  }

  Future<void> _loadProfile() async {
    final email = context.read<AuthProvider>().currentUser?.email ?? '';
    try {
      final res = await http.get(Uri.parse('$_api/profile?email=$email'));
      if (res.statusCode == 200) {
        final data = jsonDecode(res.body)['user'] as Map<String, dynamic>;
        if (mounted) {
          _nameCtrl.text  = data['name']  as String? ?? _nameCtrl.text;
          _phoneCtrl.text = data['phone'] as String? ?? '';
          setState(() {});
        }
      }
    } catch (_) {}
  }

  Future<void> _save() async {
    final email = context.read<AuthProvider>().currentUser?.email ?? '';
    if (_nameCtrl.text.trim().isEmpty) return;
    setState(() { _loading = true; _saved = false; });
    try {
      await http.put(
        Uri.parse('$_api/profile'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({
          'email': email,
          'name':  _nameCtrl.text.trim(),
          'phone': _phoneCtrl.text.trim(),
        }),
      );
      if (mounted) setState(() => _saved = true);
      Future.delayed(const Duration(seconds: 2), () {
        if (mounted) setState(() => _saved = false);
      });
    } catch (_) {} finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final auth     = context.watch<AuthProvider>();
    final fullName = auth.currentUser?.name ?? '';
    final email    = auth.currentUser?.email ?? '';
    final initials = fullName.trim().split(' ').take(2)
        .map((w) => w.isEmpty ? '' : w[0].toUpperCase()).join();

    return Scaffold(
      backgroundColor: _bg,
      appBar: _appBar('Minha Conta', context),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(children: [
          // ── Avatar ──────────────────────────────────────────────────
          Center(
            child: Column(children: [
              Container(
                width: 90, height: 90,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: const LinearGradient(
                    colors: [Color(0xFF8B5CF6), Color(0xFF4F46E5)],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  boxShadow: [BoxShadow(
                    color: _purple.withValues(alpha: 0.35),
                    blurRadius: 24, offset: const Offset(0, 8),
                  )],
                ),
                child: Center(
                  child: Text(initials,
                    style: const TextStyle(color: Colors.white,
                        fontSize: 30, fontWeight: FontWeight.w800)),
                ),
              ),
              const SizedBox(height: 12),
              Text(fullName,
                style: const TextStyle(fontSize: 20,
                    fontWeight: FontWeight.w800, color: _text)),
              const SizedBox(height: 4),
              Text(email,
                style: const TextStyle(fontSize: 13, color: _sub)),
            ]),
          ),
          const SizedBox(height: 28),
          // ── Dados pessoais ───────────────────────────────────────────
          _Card(
            title: 'Dados Pessoais',
            children: [
              _Field(ctrl: _nameCtrl, label: 'Nome completo',
                  icon: Icons.person_outline_rounded),
              const SizedBox(height: 12),
              _Field(ctrl: _phoneCtrl, label: 'Telefone',
                  icon: Icons.phone_outlined,
                  type: TextInputType.phone, hint: '(00) 00000-0000'),
              const SizedBox(height: 12),
              _Field(ctrl: TextEditingController(text: email),
                  label: 'E-mail', icon: Icons.email_outlined,
                  enabled: false),
            ],
          ),
          const SizedBox(height: 16),
          SizedBox(
            width: double.infinity, height: 52,
            child: ElevatedButton(
              onPressed: _loading ? null : _save,
              style: ElevatedButton.styleFrom(
                backgroundColor: _purple, foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14)),
              ),
              child: _loading
                  ? const SizedBox(width: 22, height: 22,
                      child: CircularProgressIndicator(
                          color: Colors.white, strokeWidth: 2.5))
                  : Row(mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(_saved ? Icons.check_circle_rounded
                            : Icons.save_rounded, size: 20),
                        const SizedBox(width: 8),
                        Text(_saved ? 'Salvo!' : 'Salvar alterações',
                          style: const TextStyle(fontSize: 16,
                              fontWeight: FontWeight.w700)),
                      ]),
            ),
          ),
          const SizedBox(height: 24),
          // ── Segurança ────────────────────────────────────────────────
          _Card(
            title: 'Segurança',
            children: [
              _Tile(
                icon: Icons.lock_outline_rounded, iconColor: _purple,
                label: 'Alterar senha',
                onTap: () => Navigator.push(context,
                  MaterialPageRoute(builder: (_) => const ForgotPasswordScreen())),
              ),
            ],
          ),
          const SizedBox(height: 24),
          // ── Zona de perigo ───────────────────────────────────────────
          _Card(
            title: 'Zona de Perigo',
            children: [
              _Tile(
                icon: Icons.delete_outline_rounded,
                iconColor: const Color(0xFFEF4444),
                label: 'Excluir conta',
                labelColor: const Color(0xFFEF4444),
                onTap: () => _confirmDelete(context),
              ),
            ],
          ),
          const SizedBox(height: 40),
        ]),
      ),
    );
  }

  void _confirmDelete(BuildContext ctx) {
    showDialog(
      context: ctx,
      builder: (_) => AlertDialog(
        title: const Text('Excluir conta'),
        content: const Text(
            'Tem certeza? Esta ação não pode ser desfeita e '
            'todos os seus dados serão removidos.'),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: const Text('Cancelar')),
          TextButton(
              style: TextButton.styleFrom(
                  foregroundColor: const Color(0xFFEF4444)),
              onPressed: () {
                Navigator.pop(ctx);
                context.read<AuthProvider>().logout();
                Navigator.of(ctx).popUntil((r) => r.isFirst);
              },
              child: const Text('Excluir',
                  style: TextStyle(fontWeight: FontWeight.w700))),
        ],
      ),
    );
  }
}

// ── Widgets auxiliares ────────────────────────────────────────────────────────

PreferredSizeWidget _appBar(String title, BuildContext context) =>
    AppBar(
      backgroundColor: Colors.transparent,
      flexibleSpace: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            colors: [Color(0xFF7C3AED), Color(0xFF5B21B6)],
            begin: Alignment.centerLeft,
            end: Alignment.centerRight,
          ),
        ),
      ),
      foregroundColor: Colors.white,
      title: Text(title,
          style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 18)),
      elevation: 0,
    );

class _Card extends StatelessWidget {
  final String title;
  final List<Widget> children;
  const _Card({required this.title, required this.children});

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Padding(
        padding: const EdgeInsets.only(left: 4, bottom: 8),
        child: Text(title.toUpperCase(),
          style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w700,
              color: _sub, letterSpacing: 0.8)),
      ),
      Container(
        width: double.infinity,
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.white, borderRadius: BorderRadius.circular(16),
          boxShadow: [BoxShadow(
              color: Colors.black.withValues(alpha: 0.05),
              blurRadius: 8, offset: const Offset(0, 2))],
        ),
        child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: children),
      ),
    ],
  );
}

class _Field extends StatelessWidget {
  final TextEditingController ctrl;
  final String label;
  final IconData icon;
  final TextInputType type;
  final String? hint;
  final bool enabled;
  const _Field({
    required this.ctrl, required this.label, required this.icon,
    this.type = TextInputType.text, this.hint, this.enabled = true,
  });

  @override
  Widget build(BuildContext context) => TextField(
    controller: ctrl,
    enabled: enabled,
    keyboardType: type,
    style: const TextStyle(fontSize: 14, color: _text),
    decoration: InputDecoration(
      labelText: label, hintText: hint,
      prefixIcon: Icon(icon, size: 20, color: _sub),
      filled: true,
      fillColor: enabled ? const Color(0xFFF9FAFB) : const Color(0xFFF3F4F6),
      labelStyle: const TextStyle(color: _sub, fontSize: 13),
      border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: const BorderSide(color: Color(0xFFE5E7EB))),
      enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: const BorderSide(color: Color(0xFFE5E7EB))),
      focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: const BorderSide(color: _purple, width: 1.5)),
      disabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: const BorderSide(color: Color(0xFFE5E7EB))),
      contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
    ),
  );
}

class _Tile extends StatelessWidget {
  final IconData icon;
  final Color iconColor;
  final String label;
  final Color labelColor;
  final VoidCallback onTap;
  const _Tile({
    required this.icon, required this.iconColor,
    required this.label, this.labelColor = _text, required this.onTap,
  });

  @override
  Widget build(BuildContext context) => InkWell(
    onTap: onTap,
    borderRadius: BorderRadius.circular(10),
    child: Padding(
      padding: const EdgeInsets.symmetric(vertical: 10),
      child: Row(children: [
        Container(
          width: 36, height: 36,
          decoration: BoxDecoration(
            color: iconColor.withValues(alpha: 0.10),
            borderRadius: BorderRadius.circular(9)),
          child: Icon(icon, size: 18, color: iconColor),
        ),
        const SizedBox(width: 14),
        Expanded(child: Text(label,
            style: TextStyle(fontSize: 14, color: labelColor,
                fontWeight: FontWeight.w500))),
        const Icon(Icons.chevron_right_rounded,
            size: 20, color: Color(0xFFD1D5DB)),
      ]),
    ),
  );
}
