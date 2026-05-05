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

class FavoritosScreen extends StatefulWidget {
  const FavoritosScreen({super.key});
  @override
  State<FavoritosScreen> createState() => _FavoritosScreenState();
}

class _FavoritosScreenState extends State<FavoritosScreen> {
  List<Map<String, dynamic>> _favs = [];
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
          Uri.parse('$_api/favorites?email=${Uri.encodeComponent(email)}'));
      if (res.statusCode == 200) {
        final data = jsonDecode(res.body);
        setState(() {
          _favs    = (data['favorites'] as List).cast<Map<String, dynamic>>();
          _loading = false;
        });
      } else {
        setState(() { _error = 'Erro ao carregar favoritos'; _loading = false; });
      }
    } catch (_) {
      setState(() { _error = 'Sem conexão com o servidor'; _loading = false; });
    }
  }

  Future<void> _remove(int id) async {
    final email = context.read<AuthProvider>().currentUser?.email ?? '';
    await http.delete(Uri.parse(
        '$_api/favorites/$id?email=${Uri.encodeComponent(email)}'));
    setState(() => _favs.removeWhere((f) => f['id'] == id));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _bg,
      appBar: _appBar('Favoritos', actions: [
        if (_favs.isNotEmpty)
          Padding(
            padding: const EdgeInsets.only(right: 8),
            child: Center(
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.25),
                    borderRadius: BorderRadius.circular(20)),
                child: Text('${_favs.length} ${_favs.length == 1 ? 'item' : 'itens'}',
                    style: const TextStyle(fontSize: 13,
                        color: Colors.white, fontWeight: FontWeight.w600)),
              ),
            ),
          ),
      ]),
      body: _loading
          ? const Center(child: CircularProgressIndicator(color: _purple))
          : _error != null
              ? _ErrorState(message: _error!, onRetry: () {
                  setState(() { _loading = true; _error = null; });
                  _load();
                })
              : _favs.isEmpty
                  ? const _EmptyState()
                  : RefreshIndicator(
                      onRefresh: _load, color: _purple,
                      child: GridView.builder(
                        padding: const EdgeInsets.all(16),
                        gridDelegate:
                            const SliverGridDelegateWithMaxCrossAxisExtent(
                          maxCrossAxisExtent: 220,
                          crossAxisSpacing: 12,
                          mainAxisSpacing: 12,
                          mainAxisExtent: 200,
                        ),
                        itemCount: _favs.length,
                        itemBuilder: (_, i) => _FavCard(
                          fav: _favs[i],
                          onRemove: () => _remove(_favs[i]['id'] as int),
                        ),
                      ),
                    ),
    );
  }
}

class _FavCard extends StatelessWidget {
  final Map<String, dynamic> fav;
  final VoidCallback onRemove;
  const _FavCard({required this.fav, required this.onRemove});

  String _fmtPrice(num? p) {
    if (p == null) return '';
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
    final name  = fav['product_name'] as String? ?? 'Produto';
    final price = fav['price'] as num?;
    final date  = (fav['created_at'] as String? ?? '').substring(0, 10 < (fav['created_at'] as String? ?? '').length ? 10 : (fav['created_at'] as String? ?? '').length);

    return Container(
      decoration: BoxDecoration(
        color: Colors.white, borderRadius: BorderRadius.circular(14),
        boxShadow: [BoxShadow(
            color: Colors.black.withValues(alpha: 0.05),
            blurRadius: 8, offset: const Offset(0, 2))],
      ),
      child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        // ── Image placeholder ────────────────────────────────────────
        Expanded(
          child: ClipRRect(
            borderRadius: const BorderRadius.vertical(top: Radius.circular(14)),
            child: Container(
              color: const Color(0xFFF3F4F6),
              child: Stack(children: [
                const Center(child: Icon(Icons.favorite_rounded,
                    size: 40, color: Color(0xFFE5E7EB))),
                Positioned(
                  top: 8, right: 8,
                  child: GestureDetector(
                    onTap: onRemove,
                    child: Container(
                      width: 30, height: 30,
                      decoration: BoxDecoration(
                          color: Colors.white, shape: BoxShape.circle,
                          boxShadow: [BoxShadow(
                              color: Colors.black.withValues(alpha: 0.1),
                              blurRadius: 4)]),
                      child: const Icon(Icons.close_rounded,
                          size: 16, color: Color(0xFFEF4444)),
                    ),
                  ),
                ),
              ]),
            ),
          ),
        ),
        // ── Info ─────────────────────────────────────────────────────
        Padding(
          padding: const EdgeInsets.fromLTRB(10, 8, 10, 10),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start,
              children: [
            Text(name, maxLines: 2, overflow: TextOverflow.ellipsis,
              style: const TextStyle(fontSize: 12,
                  fontWeight: FontWeight.w600, color: _text, height: 1.35)),
            const SizedBox(height: 4),
            if (price != null)
              Text(_fmtPrice(price),
                style: const TextStyle(fontSize: 14,
                    fontWeight: FontWeight.w900, color: _text)),
            if (date.isNotEmpty)
              Text('Salvo em $date',
                style: const TextStyle(fontSize: 10, color: _sub)),
          ]),
        ),
      ]),
    );
  }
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
          child: const Icon(Icons.favorite_border_rounded,
              size: 40, color: _purple),
        ),
        const SizedBox(height: 20),
        const Text('Nenhum favorito ainda',
          style: TextStyle(fontSize: 18,
              fontWeight: FontWeight.w700, color: _text)),
        const SizedBox(height: 8),
        const Text(
          'Toque no coração ♥ nos cards de produto\npara salvar seus favoritos aqui.',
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

PreferredSizeWidget _appBar(String title,
    {List<Widget> actions = const []}) =>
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
      actions: actions,
      elevation: 0,
    );
