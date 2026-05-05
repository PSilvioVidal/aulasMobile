import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../config.dart';
import '../providers/auth_provider.dart';
import '../providers/cart_provider.dart';
import 'login_screen.dart';

const _purple = Color(0xFF7C3AED);
const _bg     = Color(0xFFF2F2F7);
const _text   = Color(0xFF1C1C1E);
const _sub    = Color(0xFF6B7280);

class ConfigScreen extends StatefulWidget {
  const ConfigScreen({super.key});
  @override
  State<ConfigScreen> createState() => _ConfigScreenState();
}

class _ConfigScreenState extends State<ConfigScreen> {
  bool _notifPromos    = true;
  bool _notifPedidos   = true;
  bool _notifAlertas   = true;
  bool _notifNews      = false;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _bg,
      appBar: _appBar('Configurações'),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          // ── Notificações ─────────────────────────────────────────────
          _Section(title: 'Notificações', children: [
            _Toggle(
              icon: Icons.local_offer_rounded, iconColor: const Color(0xFFFF6500),
              label: 'Promoções e ofertas',
              value: _notifPromos,
              onChanged: (v) => setState(() => _notifPromos = v),
            ),
            _Toggle(
              icon: Icons.shopping_bag_outlined, iconColor: const Color(0xFF3B82F6),
              label: 'Atualizações de pedidos',
              value: _notifPedidos,
              onChanged: (v) => setState(() => _notifPedidos = v),
            ),
            _Toggle(
              icon: Icons.notifications_active_rounded, iconColor: _purple,
              label: 'Alertas de preço',
              value: _notifAlertas,
              onChanged: (v) => setState(() => _notifAlertas = v),
            ),
            _Toggle(
              icon: Icons.article_outlined, iconColor: const Color(0xFF10B981),
              label: 'Novidades e dicas',
              value: _notifNews,
              onChanged: (v) => setState(() => _notifNews = v),
            ),
          ]),
          const SizedBox(height: 16),

          // ── Privacidade ──────────────────────────────────────────────
          _Section(title: 'Privacidade', children: [
            _Tile(
              icon: Icons.shield_outlined, iconColor: const Color(0xFF3B82F6),
              label: 'Política de privacidade',
              onTap: () => _infoDialog(context,
                  'Política de Privacidade',
                  'A OlysTech respeita sua privacidade. Seus dados são '
                  'usados apenas para melhorar sua experiência de compra '
                  'e nunca são compartilhados com terceiros sem consentimento.'),
            ),
            _Tile(
              icon: Icons.gavel_rounded, iconColor: const Color(0xFF6B7280),
              label: 'Termos de uso',
              onTap: () => _infoDialog(context,
                  'Termos de Uso',
                  'Ao usar a OlysTech você concorda com nossos termos. '
                  'Comparamos preços de lojas parceiras para oferecer '
                  'a melhor experiência de compra.'),
            ),
            _Tile(
              icon: Icons.cookie_outlined, iconColor: const Color(0xFFF59E0B),
              label: 'Gerenciar cookies',
              onTap: () => _infoDialog(context, 'Cookies',
                  'Usamos cookies essenciais para funcionamento do app '
                  'e cookies analíticos para melhorar a experiência.'),
            ),
          ]),
          const SizedBox(height: 16),

          // ── Sobre ────────────────────────────────────────────────────
          _Section(title: 'Sobre o App', children: [
            _Tile(
              icon: Icons.info_outline_rounded, iconColor: _purple,
              label: 'Sobre a OlysTech',
              onTap: () => _infoDialog(context, 'Sobre a OlysTech',
                  'OlysTech é um comparador de preços e marketplace '
                  'especializado em tecnologia.\n\nEncontramos as melhores '
                  'ofertas em KaBuM!, Pichau, Amazon, Terabyte e muito mais.'),
            ),
            _InfoTile(
              icon: Icons.verified_rounded, iconColor: const Color(0xFF10B981),
              label: 'Versão do app',
              trailing: '1.0.0',
            ),
            _InfoTile(
              icon: Icons.build_outlined, iconColor: const Color(0xFF6B7280),
              label: 'Backend',
              trailing: AppConfig.api.replaceAll('http://', '').replaceAll('https://', ''),
            ),
          ]),
          const SizedBox(height: 16),

          // ── Conta ────────────────────────────────────────────────────
          _Section(title: 'Conta', children: [
            _Tile(
              icon: Icons.logout_rounded,
              iconColor: const Color(0xFFEF4444),
              label: 'Sair da conta',
              labelColor: const Color(0xFFEF4444),
              onTap: () => _confirmLogout(context),
            ),
          ]),
          const SizedBox(height: 40),

          // ── Footer ───────────────────────────────────────────────────
          Center(
            child: Text('OlysTech • Todos os direitos reservados © 2026',
              style: const TextStyle(fontSize: 11, color: _sub)),
          ),
          const SizedBox(height: 20),
        ],
      ),
    );
  }

  void _infoDialog(BuildContext ctx, String title, String body) {
    showDialog(
      context: ctx,
      builder: (_) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
        title: Text(title,
            style: const TextStyle(fontWeight: FontWeight.w800)),
        content: Text(body,
            style: const TextStyle(fontSize: 14, height: 1.55, color: _sub)),
        actions: [
          ElevatedButton(
            onPressed: () => Navigator.pop(ctx),
            style: ElevatedButton.styleFrom(
                backgroundColor: _purple, foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(10))),
            child: const Text('Fechar'),
          ),
        ],
      ),
    );
  }

  void _confirmLogout(BuildContext ctx) {
    showDialog(
      context: ctx,
      builder: (_) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
        title: const Text('Sair da conta',
            style: TextStyle(fontWeight: FontWeight.w800)),
        content: const Text('Tem certeza que deseja sair?',
            style: TextStyle(color: _sub)),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Cancelar',
                style: TextStyle(color: _sub)),
          ),
          ElevatedButton(
            onPressed: () {
              context.read<AuthProvider>().logout();
              context.read<CartProvider>().clear();
              Navigator.of(ctx).pushAndRemoveUntil(
                MaterialPageRoute(builder: (_) => const LoginScreen()),
                (_) => false,
              );
            },
            style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFFEF4444),
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(10))),
            child: const Text('Sair',
                style: TextStyle(fontWeight: FontWeight.w700)),
          ),
        ],
      ),
    );
  }
}

// ── Widgets auxiliares ────────────────────────────────────────────────────────

PreferredSizeWidget _appBar(String title) => AppBar(
  backgroundColor: Colors.transparent,
  flexibleSpace: Container(
    decoration: const BoxDecoration(
      gradient: LinearGradient(
        colors: [Color(0xFF7C3AED), Color(0xFF5B21B6)],
        begin: Alignment.centerLeft, end: Alignment.centerRight,
      ),
    ),
  ),
  foregroundColor: Colors.white,
  title: Text(title,
      style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 18)),
  elevation: 0,
);

class _Section extends StatelessWidget {
  final String title;
  final List<Widget> children;
  const _Section({required this.title, required this.children});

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
        decoration: BoxDecoration(
          color: Colors.white, borderRadius: BorderRadius.circular(16),
          boxShadow: [BoxShadow(
              color: Colors.black.withValues(alpha: 0.05),
              blurRadius: 8, offset: const Offset(0, 2))],
        ),
        child: Column(
          children: children.indexed.map((e) {
            final i = e.$1;
            final w = e.$2;
            return Column(children: [
              w,
              if (i < children.length - 1)
                const Divider(height: 1, thickness: 0.5,
                    indent: 58, endIndent: 16),
            ]);
          }).toList(),
        ),
      ),
    ],
  );
}

class _Toggle extends StatelessWidget {
  final IconData icon;
  final Color iconColor;
  final String label;
  final bool value;
  final ValueChanged<bool> onChanged;
  const _Toggle({required this.icon, required this.iconColor,
      required this.label, required this.value, required this.onChanged});

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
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
          style: const TextStyle(fontSize: 14, color: _text,
              fontWeight: FontWeight.w500))),
      Switch(
        value: value, onChanged: onChanged,
        activeThumbColor: _purple,
        trackColor: WidgetStateProperty.resolveWith(
            (s) => s.contains(WidgetState.selected)
                ? _purple.withValues(alpha: 0.30) : const Color(0xFFE5E7EB)),
      ),
    ]),
  );
}

class _Tile extends StatelessWidget {
  final IconData icon;
  final Color iconColor;
  final String label;
  final Color labelColor;
  final VoidCallback onTap;
  const _Tile({required this.icon, required this.iconColor,
      required this.label, this.labelColor = _text, required this.onTap});

  @override
  Widget build(BuildContext context) => InkWell(
    onTap: onTap,
    borderRadius: BorderRadius.circular(16),
    child: Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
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

class _InfoTile extends StatelessWidget {
  final IconData icon;
  final Color iconColor;
  final String label, trailing;
  const _InfoTile({required this.icon, required this.iconColor,
      required this.label, required this.trailing});

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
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
          style: const TextStyle(fontSize: 14, color: _text,
              fontWeight: FontWeight.w500))),
      Text(trailing,
          style: const TextStyle(fontSize: 13, color: _sub)),
    ]),
  );
}
