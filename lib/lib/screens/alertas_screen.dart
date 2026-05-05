import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:provider/provider.dart';
import '../config.dart';
import '../providers/auth_provider.dart';

final _api = AppConfig.api;
const _purple = Color(0xFF7C3AED);
const _bg     = Color(0xFFF2F2F7);
const _text   = Color(0xFF1C1C1E);
const _sub    = Color(0xFF6B7280);

class AlertasScreen extends StatefulWidget {
  const AlertasScreen({super.key});
  @override
  State<AlertasScreen> createState() => _AlertasScreenState();
}

class _AlertasScreenState extends State<AlertasScreen> {
  List<Map<String, dynamic>> _alerts = [];
  bool _loading = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final email = context.read<AuthProvider>().currentUser?.email ?? '';
    try {
      final res = await http.get(
          Uri.parse('$_api/price-alerts?email=${Uri.encodeComponent(email)}'));
      if (res.statusCode == 200) {
        setState(() {
          _alerts  = (jsonDecode(res.body)['alerts'] as List)
              .cast<Map<String, dynamic>>();
          _loading = false;
        });
      } else {
        setState(() { _error = 'Erro ao carregar alertas'; _loading = false; });
      }
    } catch (_) {
      setState(() { _error = 'Sem conexão com o servidor'; _loading = false; });
    }
  }

  Future<void> _delete(int id) async {
    await http.delete(Uri.parse('$_api/price-alerts/$id'));
    setState(() => _alerts.removeWhere((a) => a['id'] == id));
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
        content: Text('Alerta removido'),
        backgroundColor: _purple,
        behavior: SnackBarBehavior.floating,
        duration: Duration(seconds: 2),
      ));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _bg,
      appBar: _appBar('Alertas de Preço'),
      body: _loading
          ? const Center(child: CircularProgressIndicator(color: _purple))
          : _error != null
              ? _ErrorState(message: _error!, onRetry: () {
                  setState(() { _loading = true; _error = null; });
                  _load();
                })
              : _alerts.isEmpty
                  ? const _EmptyState()
                  : Column(children: [
                      // ── Info banner ──────────────────────────────────
                      Container(
                        margin: const EdgeInsets.fromLTRB(16, 16, 16, 0),
                        padding: const EdgeInsets.all(14),
                        decoration: BoxDecoration(
                          color: _purple.withValues(alpha: 0.08),
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(
                              color: _purple.withValues(alpha: 0.20)),
                        ),
                        child: Row(children: [
                          const Icon(Icons.notifications_active_rounded,
                              color: _purple, size: 20),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Text(
                              'Você será notificado quando o preço baixar para o valor alvo.',
                              style: TextStyle(
                                  fontSize: 12,
                                  color: _purple.withValues(alpha: 0.85),
                                  height: 1.4),
                            ),
                          ),
                        ]),
                      ),
                      // ── List ─────────────────────────────────────────
                      Expanded(
                        child: RefreshIndicator(
                          onRefresh: _load, color: _purple,
                          child: ListView.builder(
                            padding: const EdgeInsets.all(16),
                            itemCount: _alerts.length,
                            itemBuilder: (_, i) => _AlertCard(
                              alert: _alerts[i],
                              onDelete: () => _delete(
                                  _alerts[i]['id'] as int),
                            ),
                          ),
                        ),
                      ),
                    ]),
    );
  }
}

class _AlertCard extends StatelessWidget {
  final Map<String, dynamic> alert;
  final VoidCallback onDelete;
  const _AlertCard({required this.alert, required this.onDelete});

  String _fmt(num? p) {
    if (p == null) return '–';
    final s = p.toDouble().toStringAsFixed(2);
    final dec = s.substring(s.length - 2);
    var iStr = s.substring(0, s.length - 3);
    final buf = StringBuffer();
    for (var i = 0; i < iStr.length; i++) {
      if (i > 0 && (iStr.length - i) % 3 == 0) buf.write('.');
      buf.write(iStr[i]);
    }
    return 'R\$ ${buf.toString()},$dec';
  }

  @override
  Widget build(BuildContext context) {
    final name    = alert['product_name'] as String? ?? 'Produto';
    final target  = alert['target_price']  as num?;
    final current = alert['current_price'] as num?;

    final date    = (alert['created_at'] as String? ?? '').length >= 10
        ? (alert['created_at'] as String).substring(0, 10) : '';

    final reached = current != null && target != null &&
        current.toDouble() <= target.toDouble();

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: Colors.white, borderRadius: BorderRadius.circular(16),
        border: reached
            ? Border.all(color: const Color(0xFF10B981), width: 1.5)
            : null,
        boxShadow: [BoxShadow(
            color: Colors.black.withValues(alpha: 0.05),
            blurRadius: 8, offset: const Offset(0, 2))],
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(children: [
          // Icon
          Container(
            width: 46, height: 46,
            decoration: BoxDecoration(
              color: reached
                  ? const Color(0xFF10B981).withValues(alpha: 0.10)
                  : _purple.withValues(alpha: 0.08),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(
              reached
                  ? Icons.check_circle_outline_rounded
                  : Icons.notifications_outlined,
              color: reached ? const Color(0xFF10B981) : _purple,
              size: 22,
            ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(crossAxisAlignment: CrossAxisAlignment.start,
                children: [
              Text(name, maxLines: 2, overflow: TextOverflow.ellipsis,
                style: const TextStyle(fontSize: 13,
                    fontWeight: FontWeight.w700, color: _text)),
              const SizedBox(height: 6),
              Row(children: [
                _PriceChip(
                  label: 'Alvo',
                  value: _fmt(target),
                  color: _purple,
                ),
                if (current != null) ...[
                  const SizedBox(width: 8),
                  _PriceChip(
                    label: 'Atual',
                    value: _fmt(current),
                    color: reached
                        ? const Color(0xFF10B981)
                        : const Color(0xFFEF4444),
                  ),
                ],
              ]),
              if (date.isNotEmpty) ...[
                const SizedBox(height: 4),
                Text('Criado em $date',
                  style: const TextStyle(fontSize: 10, color: _sub)),
              ],
              if (reached) ...[
                const SizedBox(height: 6),
                Container(
                  padding: const EdgeInsets.symmetric(
                      horizontal: 8, vertical: 3),
                  decoration: BoxDecoration(
                    color: const Color(0xFF10B981).withValues(alpha: 0.10),
                    borderRadius: BorderRadius.circular(6)),
                  child: const Text('🎉 Meta atingida!',
                    style: TextStyle(fontSize: 11,
                        color: Color(0xFF10B981),
                        fontWeight: FontWeight.w700)),
                ),
              ],
            ]),
          ),
          const SizedBox(width: 8),
          // Delete button
          GestureDetector(
            onTap: onDelete,
            child: Container(
              width: 34, height: 34,
              decoration: BoxDecoration(
                color: const Color(0xFFFEE2E2),
                borderRadius: BorderRadius.circular(8)),
              child: const Icon(Icons.delete_outline_rounded,
                  size: 18, color: Color(0xFFEF4444)),
            ),
          ),
        ]),
      ),
    );
  }
}

class _PriceChip extends StatelessWidget {
  final String label, value;
  final Color color;
  const _PriceChip({required this.label, required this.value,
      required this.color});

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
    decoration: BoxDecoration(
        color: color.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(6)),
    child: RichText(
      text: TextSpan(children: [
        TextSpan(text: '$label  ',
          style: TextStyle(fontSize: 10, color: color.withValues(alpha: 0.7),
              fontWeight: FontWeight.w500)),
        TextSpan(text: value,
          style: TextStyle(fontSize: 11, color: color,
              fontWeight: FontWeight.w800)),
      ]),
    ),
  );
}

class _EmptyState extends StatelessWidget {
  const _EmptyState();

  @override
  Widget build(BuildContext context) => Center(
    child: Padding(
      padding: const EdgeInsets.all(40),
      child: Column(mainAxisSize: MainAxisSize.min, children: [
        Container(
          width: 80, height: 80,
          decoration: BoxDecoration(
              color: _purple.withValues(alpha: 0.08), shape: BoxShape.circle),
          child: const Icon(Icons.notifications_none_rounded,
              size: 40, color: _purple),
        ),
        const SizedBox(height: 20),
        const Text('Nenhum alerta ativo',
          style: TextStyle(fontSize: 18,
              fontWeight: FontWeight.w700, color: _text)),
        const SizedBox(height: 8),
        const Text(
          'Crie alertas de preço nos produtos\ne seja notificado quando o preço baixar.',
          textAlign: TextAlign.center,
          style: TextStyle(fontSize: 14, color: _sub, height: 1.5)),
        const SizedBox(height: 24),
        ElevatedButton.icon(
          onPressed: () => Navigator.pop(context),
          icon: const Icon(Icons.search_rounded, size: 18),
          label: const Text('Ver produtos'),
          style: ElevatedButton.styleFrom(
              backgroundColor: _purple, foregroundColor: Colors.white,
              padding: const EdgeInsets.symmetric(
                  horizontal: 24, vertical: 12),
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12))),
        ),
      ]),
    ),
  );
}

class _ErrorState extends StatelessWidget {
  final String message;
  final VoidCallback onRetry;
  const _ErrorState({required this.message, required this.onRetry});

  @override
  Widget build(BuildContext context) => Center(
    child: Column(mainAxisSize: MainAxisSize.min, children: [
      const Icon(Icons.wifi_off_rounded, size: 56, color: _sub),
      const SizedBox(height: 16),
      Text(message, style: const TextStyle(fontSize: 15, color: _sub)),
      const SizedBox(height: 20),
      ElevatedButton.icon(
        onPressed: onRetry,
        icon: const Icon(Icons.refresh_rounded, size: 18),
        label: const Text('Tentar novamente'),
        style: ElevatedButton.styleFrom(
            backgroundColor: _purple, foregroundColor: Colors.white),
      ),
    ]),
  );
}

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
