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

class PedidosScreen extends StatefulWidget {
  const PedidosScreen({super.key});
  @override
  State<PedidosScreen> createState() => _PedidosScreenState();
}

class _PedidosScreenState extends State<PedidosScreen> {
  List<Map<String, dynamic>> _orders = [];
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
          Uri.parse('$_api/orders?email=${Uri.encodeComponent(email)}'));
      if (res.statusCode == 200) {
        final data = jsonDecode(res.body);
        setState(() {
          _orders = (data['orders'] as List).cast<Map<String, dynamic>>();
          _loading = false;
        });
      } else {
        setState(() { _error = 'Erro ao carregar pedidos'; _loading = false; });
      }
    } catch (_) {
      setState(() { _error = 'Sem conexão com o servidor'; _loading = false; });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _bg,
      appBar: _appBar('Meus Pedidos'),
      body: _loading
          ? const Center(child: CircularProgressIndicator(color: _purple))
          : _error != null
              ? _ErrorState(message: _error!, onRetry: () {
                  setState(() { _loading = true; _error = null; });
                  _load();
                })
              : _orders.isEmpty
                  ? _EmptyState(
                      icon: Icons.shopping_bag_outlined,
                      title: 'Nenhum pedido ainda',
                      subtitle: 'Seus pedidos aparecerão aqui após finalizar uma compra.',
                    )
                  : RefreshIndicator(
                      onRefresh: _load, color: _purple,
                      child: ListView.builder(
                        padding: const EdgeInsets.all(16),
                        itemCount: _orders.length,
                        itemBuilder: (_, i) => _OrderCard(order: _orders[i]),
                      ),
                    ),
    );
  }
}

class _OrderCard extends StatefulWidget {
  final Map<String, dynamic> order;
  const _OrderCard({required this.order});
  @override
  State<_OrderCard> createState() => _OrderCardState();
}

class _OrderCardState extends State<_OrderCard> {
  bool _expanded = false;

  static const _statusColors = {
    'pending':   Color(0xFFF59E0B),
    'confirmed': Color(0xFF3B82F6),
    'shipped':   Color(0xFF8B5CF6),
    'delivered': Color(0xFF10B981),
    'cancelled': Color(0xFFEF4444),
  };
  static const _statusLabels = {
    'pending':   'Aguardando',
    'confirmed': 'Confirmado',
    'shipped':   'Enviado',
    'delivered': 'Entregue',
    'cancelled': 'Cancelado',
  };

  @override
  Widget build(BuildContext context) {
    final o       = widget.order;
    final status  = o['status'] as String? ?? 'pending';
    final color   = _statusColors[status] ?? _sub;
    final label   = _statusLabels[status] ?? status;
    final total   = (o['total'] as num?)?.toDouble() ?? 0.0;
    final rawDate = o['created_at'] as String? ?? '';
    final date    = rawDate.length >= 10 ? rawDate.substring(0, 10) : rawDate;
    final items   = (o['items'] as List?)?.cast<Map<String, dynamic>>() ?? [];

    return Container(
      margin: const EdgeInsets.only(bottom: 14),
      decoration: BoxDecoration(
        color: Colors.white, borderRadius: BorderRadius.circular(16),
        boxShadow: [BoxShadow(
            color: Colors.black.withValues(alpha: 0.05),
            blurRadius: 8, offset: const Offset(0, 2))],
      ),
      child: Column(children: [
        // ── Header ──────────────────────────────────────────────────
        InkWell(
          onTap: () => setState(() => _expanded = !_expanded),
          borderRadius: const BorderRadius.vertical(top: Radius.circular(16)),
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Row(children: [
              Container(
                width: 44, height: 44,
                decoration: BoxDecoration(
                  color: color.withValues(alpha: 0.10),
                  borderRadius: BorderRadius.circular(11)),
                child: Icon(
                  status == 'delivered'
                      ? Icons.check_circle_outline_rounded
                      : status == 'shipped'
                          ? Icons.local_shipping_outlined
                          : Icons.receipt_long_outlined,
                  color: color, size: 22),
              ),
              const SizedBox(width: 12),
              Expanded(child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Pedido #${o['id']}',
                    style: const TextStyle(fontSize: 15,
                        fontWeight: FontWeight.w700, color: _text)),
                  const SizedBox(height: 2),
                  Text(date,
                    style: const TextStyle(fontSize: 12, color: _sub)),
                ],
              )),
              Column(crossAxisAlignment: CrossAxisAlignment.end, children: [
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(
                    color: color.withValues(alpha: 0.12),
                    borderRadius: BorderRadius.circular(20)),
                  child: Text(label,
                    style: TextStyle(fontSize: 11, color: color,
                        fontWeight: FontWeight.w700)),
                ),
                const SizedBox(height: 6),
                Text(_fmtPrice(total),
                  style: const TextStyle(fontSize: 15,
                      fontWeight: FontWeight.w900, color: _text)),
              ]),
            ]),
          ),
        ),
        // ── Items (expandable) ───────────────────────────────────────
        if (_expanded) ...[
          const Divider(height: 1, thickness: 0.5,
              indent: 16, endIndent: 16),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 16),
            child: Column(children: [
              ...items.map((item) => Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: Row(children: [
                  Container(
                    width: 36, height: 36,
                    decoration: BoxDecoration(
                      color: const Color(0xFFF3F4F6),
                      borderRadius: BorderRadius.circular(8)),
                    child: const Icon(Icons.inventory_2_outlined,
                        size: 18, color: _sub),
                  ),
                  const SizedBox(width: 10),
                  Expanded(child: Text(
                    item['product_name'] as String? ?? 'Produto',
                    maxLines: 1, overflow: TextOverflow.ellipsis,
                    style: const TextStyle(fontSize: 13, color: _text))),
                  const SizedBox(width: 8),
                  Text('${item['quantity']}×  ${_fmtPrice((item['price'] as num?)?.toDouble() ?? 0)}',
                    style: const TextStyle(fontSize: 12, color: _sub)),
                ]),
              )),
              if (items.isEmpty)
                const Text('Sem detalhes de itens.',
                    style: TextStyle(fontSize: 13, color: _sub)),
            ]),
          ),
        ],
        // ── Expand toggle ────────────────────────────────────────────
        if (items.isNotEmpty)
          InkWell(
            onTap: () => setState(() => _expanded = !_expanded),
            borderRadius: const BorderRadius.vertical(
                bottom: Radius.circular(16)),
            child: Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(vertical: 10),
              decoration: const BoxDecoration(
                color: Color(0xFFF9FAFB),
                borderRadius: BorderRadius.vertical(
                    bottom: Radius.circular(16))),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(_expanded ? 'Ocultar itens' : 'Ver ${items.length} ${items.length == 1 ? 'item' : 'itens'}',
                      style: const TextStyle(fontSize: 13,
                          color: _purple, fontWeight: FontWeight.w600)),
                  const SizedBox(width: 4),
                  Icon(
                    _expanded ? Icons.expand_less_rounded
                        : Icons.expand_more_rounded,
                    size: 18, color: _purple),
                ],
              ),
            ),
          ),
      ]),
    );
  }
}

String _fmtPrice(double p) {
  final s   = p.toStringAsFixed(2);
  final dec = s.substring(s.length - 2);
  var   int = s.substring(0, s.length - 3);
  final buf = StringBuffer();
  for (var i = 0; i < int.length; i++) {
    if (i > 0 && (int.length - i) % 3 == 0) buf.write('.');
    buf.write(int[i]);
  }
  return 'R\$ ${buf.toString()},$dec';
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

class _EmptyState extends StatelessWidget {
  final IconData icon;
  final String title, subtitle;
  const _EmptyState({required this.icon, required this.title, required this.subtitle});

  @override
  Widget build(BuildContext context) => Center(
    child: Padding(
      padding: const EdgeInsets.all(40),
      child: Column(mainAxisSize: MainAxisSize.min, children: [
        Container(
          width: 80, height: 80,
          decoration: BoxDecoration(
              color: _purple.withValues(alpha: 0.08), shape: BoxShape.circle),
          child: Icon(icon, size: 40, color: _purple),
        ),
        const SizedBox(height: 20),
        Text(title,
            style: const TextStyle(fontSize: 18,
                fontWeight: FontWeight.w700, color: _text)),
        const SizedBox(height: 8),
        Text(subtitle,
            textAlign: TextAlign.center,
            style: const TextStyle(fontSize: 14, color: _sub, height: 1.5)),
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
      Text(message,
          style: const TextStyle(fontSize: 15, color: _sub)),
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
