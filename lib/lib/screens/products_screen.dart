import 'dart:async';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:url_launcher/url_launcher.dart';
import '../models/product.dart';
import '../providers/auth_provider.dart';
import '../providers/cart_provider.dart';
import '../providers/products_provider.dart';
import '../widgets/product_card.dart';
import 'alertas_screen.dart';
import 'cart_screen.dart';
import 'config_screen.dart';
import 'conta_screen.dart';
import 'favoritos_screen.dart';
import 'login_screen.dart';
import 'pedidos_screen.dart';

// ── Palette ───────────────────────────────────────────────────────────────────
const _kPurple  = Color(0xFF7C3AED);
const _kPurple2 = Color(0xFF5B21B6);
const _kNavy    = Color(0xFF1E1B4B);
const _kBg      = Color(0xFFF2F2F7);
const _kText    = Color(0xFF1C1C1E);
const _kSub     = Color(0xFF6B7280);
const _kCard    = Color(0xFFFFFFFF);

const _storeColors = {
  'KaBuM!':   Color(0xFFFF6500),
  'Pichau':   Color(0xFF0066FF),
  'Amazon':   Color(0xFFFF9900),
  'Terabyte': Color(0xFF00AA55),
};
Color storeColor(String s) => _storeColors[s] ?? _kPurple;

String _fmtPrice(double price) {
  final str  = price.toStringAsFixed(2);
  final dec  = str.substring(str.length - 2);
  var   iStr = str.substring(0, str.length - 3);
  final buf  = StringBuffer();
  for (int i = 0; i < iStr.length; i++) {
    if (i > 0 && (iStr.length - i) % 3 == 0) buf.write('.');
    buf.write(iStr[i]);
  }
  return 'R\$ ${buf.toString()},$dec';
}

// ── Static content data ───────────────────────────────────────────────────────

class _Art {
  final String img, title, date;
  const _Art(this.img, this.title, this.date);
}

const _blogArts = [
  _Art('https://images.unsplash.com/photo-1511707171634-5f897ff02aa9?w=400&q=80',
       'Samsung Galaxy A57 vs A56: qual vale mais a pena comprar?', 'Mai/26'),
  _Art('https://images.unsplash.com/photo-1593359677879-a4bb92f4834c?w=400&q=80',
       'Melhor TV 8K em 2026: 8 modelos referência em imagem', 'Mai/26'),
  _Art('https://images.unsplash.com/photo-1496181133206-80ce9b88a853?w=400&q=80',
       'Melhores notebooks leves e potentes de 2026', 'Mai/26'),
  _Art('https://images.unsplash.com/photo-1629654291663-b91ad427698f?w=400&q=80',
       'Notebook para programar: os 5 melhores de 2026', 'Mai/26'),
];

class _Tip {
  final String img, cat, title, excerpt, author, date;
  const _Tip(this.img, this.cat, this.title, this.excerpt, this.author, this.date);
}

const _tipArts = [
  _Tip('https://images.unsplash.com/photo-1593359677879-a4bb92f4834c?w=600&q=80',
       'tv', 'Melhor TV de 50 polegadas: os principais modelos em 2026',
       'Em busca da melhor TV 50 pol? Veja opções da Samsung, LG, Philco e TCL',
       'Camila Defendi', '04/26'),
  _Tip('https://images.unsplash.com/photo-1580910051074-3eb694886505?w=600&q=80',
       'celular', 'Últimos lançamentos Motorola: os modelos mais recentes de 2026',
       'Veja quais são os últimos lançamentos de celular Motorola em 2026',
       'Lucas Moreira', '04/26'),
  _Tip('https://images.unsplash.com/photo-1615874694520-474822394e73?w=600&q=80',
       'ar-condicionado', 'Melhor ar-condicionado de janela: 8 modelos em 2026',
       'Encontre o melhor ar-condicionado de janela entre os modelos Midea e Gree',
       'Natalia Salvador', '03/26'),
  _Tip('https://images.unsplash.com/photo-1505740420928-5e560c06d30e?w=600&q=80',
       'Fone de Ouvido', 'Fone Bluetooth: os 10 melhores em 2025',
       'Fique por dentro das melhores opções de fone de ouvido Bluetooth do mercado!',
       'Mariana Rios', '02/26'),
  _Tip('https://images.unsplash.com/photo-1544244015-0df4b3ffc6b0?w=600&q=80',
       'tablet', 'Galaxy Tab S10 FE+: o tablet gigante da Samsung',
       'Veja os principais destaques do tablet custo-benefício da Samsung',
       'Mayumi Sato', '12/25'),
];

// ── Promo banner cards (Zoom multi-card style) ────────────────────────────────
class _Promo {
  final Color bg1, bg2, accent;
  final String tag, title, sub, btn, img, cat;
  const _Promo({
    required this.bg1, required this.bg2, required this.accent,
    required this.tag, required this.title, required this.sub,
    required this.btn, required this.img, required this.cat,
  });
}

const _promos = [
  _Promo(
    bg1: Color(0xFF6B21A8), bg2: Color(0xFF4C1D95),
    accent: Color(0xFFBEF264),
    tag: '🔥 OFERTA DO DIA',
    title: 'GPUs com\naté 40% OFF',
    sub: 'RTX 4090, 4080 e mais\npelo menor preço do Brasil',
    btn: 'Ver ofertas',
    img: 'https://images.unsplash.com/photo-1587202372775-e229f172b9d7?w=500&q=80',
    cat: 'Placas de vídeo',
  ),
  _Promo(
    bg1: Color(0xFF0C0C1A), bg2: Color(0xFF1A1040),
    accent: Color(0xFFFF6500),
    tag: '🎮 GAMING WEEK',
    title: 'KaBuM! Gaming\nAté 45% OFF',
    sub: 'Periféricos, headsets\ne cadeiras gamer',
    btn: 'Confira',
    img: 'https://images.unsplash.com/photo-1593640408182-31c228c5c169?w=500&q=80',
    cat: 'Periféricos',
  ),
  _Promo(
    bg1: Color(0xFF065F46), bg2: Color(0xFF064E3B),
    accent: Color(0xFFD9F99D),
    tag: '📦 AMAZON BR',
    title: 'Amazon Brasil\nCom até 60% OFF',
    sub: 'Frete grátis em\nmilhares de produtos',
    btn: 'Comprar agora',
    img: 'https://images.unsplash.com/photo-1496181133206-80ce9b88a853?w=500&q=80',
    cat: 'Todos',
  ),
  _Promo(
    bg1: Color(0xFF1E3A8A), bg2: Color(0xFF1E40AF),
    accent: Color(0xFFFBBF24),
    tag: '💻 NOTEBOOKS',
    title: 'Melhores\nNotebooks 2026',
    sub: 'RTX 4060 a partir\nde R\$ 3.499',
    btn: 'Ver modelos',
    img: 'https://images.unsplash.com/photo-1593642632559-0c6d3fc62b89?w=500&q=80',
    cat: 'Notebooks',
  ),
  _Promo(
    bg1: Color(0xFF7F1D1D), bg2: Color(0xFF991B1B),
    accent: Color(0xFFFED7AA),
    tag: '⚡ RELÂMPAGO',
    title: 'iPhone 16\nR\$ 4.599',
    sub: 'Quantidade limitada!\n10x sem juros',
    btn: 'Aproveitar',
    img: 'https://images.unsplash.com/photo-1592750475338-74b7b21085ab?w=500&q=80',
    cat: 'Celular',
  ),
  _Promo(
    bg1: Color(0xFF134E4A), bg2: Color(0xFF0F766E),
    accent: Color(0xFF99F6E4),
    tag: '🖥 MONITORES',
    title: 'QHD 165Hz\nAté 35% OFF',
    sub: 'Asus, LG e Samsung\npelos melhores preços',
    btn: 'Ver promoções',
    img: 'https://images.unsplash.com/photo-1527814050087-3793815479db?w=500&q=80',
    cat: 'Monitores',
  ),
];

// ─────────────────────────────────────────────────────────────────────────────
// ROOT SCREEN
// ─────────────────────────────────────────────────────────────────────────────

class ProductsScreen extends StatefulWidget {
  const ProductsScreen({super.key});

  @override
  State<ProductsScreen> createState() => _ProductsScreenState();
}

class _ProductsScreenState extends State<ProductsScreen> {
  final _searchCtrl  = TextEditingController();
  final _pageCtrl    = PageController(viewportFraction: 0.52);
  final _scrollCtrl  = ScrollController();
  int   _bannerPage  = 0;
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    _timer = Timer.periodic(const Duration(seconds: 5), (_) {
      final next = (_bannerPage + 1) % _promos.length;
      setState(() => _bannerPage = next);
      if (_pageCtrl.hasClients) {
        _pageCtrl.animateToPage(next,
            duration: const Duration(milliseconds: 450), curve: Curves.easeInOut);
      }
    });
  }

  void _goHome(ProductsProvider prods) {
    prods.clearFilters();
    _searchCtrl.clear();
    if (_scrollCtrl.hasClients) {
      _scrollCtrl.animateTo(0,
          duration: const Duration(milliseconds: 400), curve: Curves.easeOut);
    }
  }

  @override
  void dispose() {
    _searchCtrl.dispose();
    _pageCtrl.dispose();
    _scrollCtrl.dispose();
    _timer?.cancel();
    super.dispose();
  }

  List<Widget> _buildProductSlivers(ProductsProvider prods) {
    const gridDelegate = SliverGridDelegateWithMaxCrossAxisExtent(
      maxCrossAxisExtent: 300,
      crossAxisSpacing: 12,
      mainAxisSpacing: 12,
      mainAxisExtent: 320,
    );

    final shouldGroup = prods.sortMode == SortMode.brandAZ &&
        prods.selectedBrand.isEmpty &&
        prods.searchQuery.isEmpty;

    if (shouldGroup && prods.products.isNotEmpty) {
      final grouped = <String, List<Product>>{};
      for (final p in prods.products) {
        grouped.putIfAbsent(p.brand, () => []).add(p);
      }
      final brands = grouped.keys.toList()..sort();
      return [
        for (final brand in brands) ...[
          SliverToBoxAdapter(
            child: _BrandHeader(brand: brand, count: grouped[brand]!.length),
          ),
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
            sliver: SliverGrid(
              delegate: SliverChildBuilderDelegate(
                (_, i) => ProductCard(product: grouped[brand]![i]),
                childCount: grouped[brand]!.length,
              ),
              gridDelegate: gridDelegate,
            ),
          ),
        ],
        const SliverToBoxAdapter(child: SizedBox(height: 48)),
      ];
    }

    return [
      SliverPadding(
        padding: const EdgeInsets.fromLTRB(16, 0, 16, 48),
        sliver: SliverGrid(
          delegate: SliverChildBuilderDelegate(
            (_, i) => ProductCard(product: prods.products[i]),
            childCount: prods.products.length,
          ),
          gridDelegate: gridDelegate,
        ),
      ),
    ];
  }

  @override
  Widget build(BuildContext context) {
    final auth     = context.watch<AuthProvider>();
    final prods    = context.watch<ProductsProvider>();
    final cart     = context.watch<CartProvider>();
    final filtered = prods.selectedCategory != 'Todos' || prods.searchQuery.isNotEmpty;

    final celulares = prods.allProducts.where((p) => p.category == 'Celular').toList();
    final notebooks = prods.allProducts.where((p) => p.category == 'Notebooks').toList();
    final monitores = prods.allProducts.where((p) => p.category == 'Monitores').toList();

    return Scaffold(
      backgroundColor: _kBg,
      body: Column(
        children: [
          _Header(auth: auth, cart: cart, ctrl: _searchCtrl, onSearch: prods.setSearch, onLogoTap: () => _goHome(prods)),
          _NavBar(prods: prods),
          const _StoreRow(),
          Expanded(
            child: (prods.products.isEmpty && filtered)
                ? _EmptyState(onClear: () {
                    prods.clearFilters();
                    _searchCtrl.clear();
                  })
                : CustomScrollView(
                    controller: _scrollCtrl,
                    slivers: [
                      if (!filtered) ...[
                        SliverToBoxAdapter(
                          child: _Banner(
                            ctrl: _pageCtrl,
                            page: _bannerPage,
                            onChanged: (i) => setState(() => _bannerPage = i),
                          ),
                        ),
                        const SliverToBoxAdapter(child: _KabumSection()),
                        if (celulares.isNotEmpty)
                          SliverToBoxAdapter(
                            child: _HSection(
                              title: 'Encontre os melhores celulares com nosso Alerta de Preço!',
                              items: celulares,
                            ),
                          ),
                        const SliverToBoxAdapter(child: _BlogRow()),
                        const SliverToBoxAdapter(child: _TipsSection()),
                        if (notebooks.isNotEmpty)
                          SliverToBoxAdapter(
                            child: _HSection(
                              title: 'Encontre os melhores notebooks com nosso Alerta de Preço!',
                              items: notebooks,
                            ),
                          ),
                        if (monitores.isNotEmpty)
                          SliverToBoxAdapter(
                            child: _HSection(
                              title: 'Encontre os melhores monitores com nosso Alerta de Preço!',
                              items: monitores,
                            ),
                          ),
                        SliverToBoxAdapter(
                          child: _GridTitle(
                              label: '📦 Todos os Produtos',
                              count: prods.products.length),
                        ),
                      ] else ...[
                        SliverToBoxAdapter(
                          child: _GridTitle(
                            label: prods.selectedCategory != 'Todos'
                                ? prods.selectedCategory
                                : 'Resultados para "${prods.searchQuery}"',
                            count: prods.products.length,
                          ),
                        ),
                      ],
                      SliverToBoxAdapter(
                        child: _SortFilterBar(prods: prods),
                      ),
                      ..._buildProductSlivers(prods),
                    ],
                  ),
          ),
        ],
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// HEADER
// ─────────────────────────────────────────────────────────────────────────────

class _Header extends StatelessWidget {
  final AuthProvider auth;
  final CartProvider cart;
  final TextEditingController ctrl;
  final ValueChanged<String> onSearch;
  final VoidCallback? onLogoTap;

  const _Header(
      {required this.auth,
      required this.cart,
      required this.ctrl,
      required this.onSearch,
      this.onLogoTap});

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          colors: [_kPurple, _kPurple2],
          begin: Alignment.centerLeft,
          end: Alignment.centerRight,
        ),
      ),
      child: SafeArea(
        bottom: false,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
          child: Row(
            children: [
              MouseRegion(
                cursor: SystemMouseCursors.click,
                child: GestureDetector(
                  onTap: onLogoTap,
                  child: _HeaderLogo(),
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Container(
                  height: 36,
                  constraints: const BoxConstraints(maxWidth: 520),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(8),
                    boxShadow: [
                      BoxShadow(
                          color: Colors.black.withValues(alpha: 0.15),
                          blurRadius: 6,
                          offset: const Offset(0, 2)),
                    ],
                  ),
                  child: TextField(
                    controller: ctrl,
                    onChanged: onSearch,
                    style: const TextStyle(fontSize: 13, color: _kText),
                    decoration: InputDecoration(
                      hintText: 'Buscar produto ou marca...',
                      hintStyle: TextStyle(
                          fontSize: 13,
                          color: _kSub.withValues(alpha: 0.7)),
                      prefixIcon: const Icon(Icons.search_rounded,
                          size: 18, color: _kSub),
                      suffixIcon: ctrl.text.isNotEmpty
                          ? IconButton(
                              icon: const Icon(Icons.close_rounded,
                                  size: 16, color: _kSub),
                              onPressed: () {
                                ctrl.clear();
                                onSearch('');
                              },
                            )
                          : null,
                      border: InputBorder.none,
                      enabledBorder: InputBorder.none,
                      focusedBorder: InputBorder.none,
                      contentPadding:
                          const EdgeInsets.symmetric(vertical: 6),
                      filled: false,
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 12),
              _AlertasButton(),
              const SizedBox(width: 8),
              _CartButton(cart: cart),
              const SizedBox(width: 8),
              _UserButton(auth: auth),
            ],
          ),
        ),
      ),
    );
  }
}

class _HeaderLogo extends StatefulWidget {
  @override
  State<_HeaderLogo> createState() => _HeaderLogoState();
}

class _HeaderLogoState extends State<_HeaderLogo>
    with SingleTickerProviderStateMixin {
  late AnimationController _ac;
  late Animation<double> _pulse;

  @override
  void initState() {
    super.initState();
    _ac = AnimationController(
        vsync: this, duration: const Duration(milliseconds: 1800))
      ..repeat(reverse: true);
    _pulse = Tween<double>(begin: 0.4, end: 1.0)
        .animate(CurvedAnimation(parent: _ac, curve: Curves.easeInOut));
  }

  @override
  void dispose() {
    _ac.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        AnimatedBuilder(
          animation: _pulse,
          builder: (_, child) => Container(
            width: 34,
            height: 34,
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: [Color(0xFF8B5CF6), Color(0xFF4F46E5)],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              borderRadius: BorderRadius.circular(10),
              boxShadow: [
                BoxShadow(
                  color: const Color(0xFF8B5CF6)
                      .withValues(alpha: _pulse.value * 0.70),
                  blurRadius: 10 + _pulse.value * 10,
                  spreadRadius: _pulse.value * 2,
                ),
              ],
            ),
            child: const Icon(Icons.bolt_rounded,
                color: Colors.white, size: 20),
          ),
        ),
        const SizedBox(width: 10),
        RichText(
          text: const TextSpan(
            style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.w900,
                letterSpacing: -0.5),
            children: [
              TextSpan(
                  text: 'Olys', style: TextStyle(color: Colors.white)),
              TextSpan(
                  text: 'Tec',
                  style: TextStyle(color: Color(0xFFD8B4FE))),
              TextSpan(
                  text: 'h', style: TextStyle(color: Colors.white)),
            ],
          ),
        ),
      ],
    );
  }
}

class _AlertasButton extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: () => Navigator.push(
          context, MaterialPageRoute(builder: (_) => const AlertasScreen())),
      borderRadius: BorderRadius.circular(8),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 4),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: const [
            Icon(Icons.notifications_none_rounded,
                color: Colors.white, size: 22),
            SizedBox(width: 5),
            Text('Alertas',
                style: TextStyle(
                    color: Colors.white,
                    fontSize: 13,
                    fontWeight: FontWeight.w500)),
          ],
        ),
      ),
    );
  }
}

class _CartButton extends StatelessWidget {
  final CartProvider cart;
  const _CartButton({required this.cart});

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: () => Navigator.push(
          context, MaterialPageRoute(builder: (_) => const CartScreen())),
      borderRadius: BorderRadius.circular(8),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 4),
        child: Stack(clipBehavior: Clip.none, children: [
          const Icon(Icons.shopping_bag_outlined,
              color: Colors.white, size: 22),
          if (cart.itemCount > 0)
            Positioned(
              top: -4,
              right: -4,
              child: Container(
                padding: const EdgeInsets.all(3),
                decoration: const BoxDecoration(
                    color: Color(0xFFEF4444), shape: BoxShape.circle),
                child: Text('${cart.itemCount}',
                    style: const TextStyle(
                        color: Colors.white,
                        fontSize: 8,
                        fontWeight: FontWeight.w900)),
              ),
            ),
        ]),
      ),
    );
  }
}

class _UserButton extends StatelessWidget {
  final AuthProvider auth;
  const _UserButton({required this.auth});

  @override
  Widget build(BuildContext context) {
    final fullName = auth.currentUser?.name ?? '';
    final email    = auth.currentUser?.email ?? '';
    final isLogged = auth.currentUser != null;
    final name     = fullName.split(' ').first;
    final initials = isLogged && fullName.isNotEmpty
        ? fullName.trim().split(' ').take(2).map((w) => w[0].toUpperCase()).join()
        : '';

    return PopupMenuButton<String>(
      color: Colors.white,
      elevation: 8,
      position: PopupMenuPosition.under,
      constraints: const BoxConstraints(minWidth: 240, maxWidth: 260),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(14),
        side: const BorderSide(color: Color(0xFFE5E7EB)),
      ),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        decoration: BoxDecoration(
          color: Colors.white.withValues(alpha: 0.18),
          borderRadius: BorderRadius.circular(30),
        ),
        child: Row(mainAxisSize: MainAxisSize.min, children: [
          Container(
            width: 32,
            height: 32,
            decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: Colors.white.withValues(alpha: 0.25)),
            child: Center(
              child: isLogged
                  ? Text(initials,
                      style: const TextStyle(
                          color: Colors.white,
                          fontSize: 12,
                          fontWeight: FontWeight.w800))
                  : const Icon(Icons.person_rounded,
                      color: Colors.white, size: 18),
            ),
          ),
          const SizedBox(width: 10),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(isLogged ? name : 'Entrar',
                  style: const TextStyle(
                      color: Colors.white,
                      fontSize: 13,
                      fontWeight: FontWeight.w700,
                      height: 1.2)),
              Text(isLogged ? 'Minha conta' : 'Ativar cashback',
                  style: TextStyle(
                      color: Colors.white.withValues(alpha: 0.72),
                      fontSize: 11,
                      height: 1.2)),
            ],
          ),
          const SizedBox(width: 6),
          const Icon(Icons.chevron_right_rounded,
              color: Colors.white, size: 20),
        ]),
      ),
      itemBuilder: (_) => [
        if (isLogged)
          PopupMenuItem<String>(
            enabled: false,
            padding: EdgeInsets.zero,
            child: Container(
              width: double.infinity,
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 14),
              decoration: const BoxDecoration(
                color: Color(0xFFF9FAFB),
                borderRadius:
                    BorderRadius.vertical(top: Radius.circular(14)),
              ),
              child: Row(children: [
                Container(
                  width: 44,
                  height: 44,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    gradient: const LinearGradient(
                        colors: [Color(0xFF7C3AED), Color(0xFF4F46E5)],
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight),
                    boxShadow: [
                      BoxShadow(
                          color:
                              const Color(0xFF7C3AED).withValues(alpha: 0.35),
                          blurRadius: 8,
                          offset: const Offset(0, 2)),
                    ],
                  ),
                  child: Center(
                    child: Text(initials,
                        style: const TextStyle(
                            color: Colors.white,
                            fontSize: 15,
                            fontWeight: FontWeight.w800)),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(fullName,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.w700,
                              color: _kText)),
                      const SizedBox(height: 2),
                      Text(email,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style:
                              const TextStyle(fontSize: 12, color: _kSub)),
                    ],
                  ),
                ),
              ]),
            ),
          ),
        if (isLogged) const PopupMenuDivider(height: 1),
        _menuItem(Icons.person_outline_rounded, 'Minha Conta', 'conta'),
        _menuItem(Icons.shopping_bag_outlined, 'Meus Pedidos', 'pedidos'),
        _menuItem(Icons.favorite_border_rounded, 'Favoritos', 'favoritos'),
        _menuItem(Icons.notifications_none_rounded, 'Alertas de Preço', 'alertas'),
        _menuItem(Icons.settings_outlined, 'Configurações', 'config'),
        const PopupMenuDivider(height: 1),
        PopupMenuItem<String>(
          value: 'logout',
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
          child: Row(children: [
            Container(
              width: 32,
              height: 32,
              decoration: BoxDecoration(
                  color: const Color(0xFFFEE2E2),
                  borderRadius: BorderRadius.circular(8)),
              child: const Icon(Icons.logout_rounded,
                  size: 17, color: Color(0xFFEF4444)),
            ),
            const SizedBox(width: 12),
            const Text('Sair da conta',
                style: TextStyle(
                    color: Color(0xFFEF4444),
                    fontSize: 14,
                    fontWeight: FontWeight.w600)),
          ]),
        ),
      ],
      onSelected: (v) {
        switch (v) {
          case 'conta':
            Navigator.push(context,
                MaterialPageRoute(builder: (_) => const ContaScreen()));
          case 'pedidos':
            Navigator.push(context,
                MaterialPageRoute(builder: (_) => const PedidosScreen()));
          case 'favoritos':
            Navigator.push(context,
                MaterialPageRoute(builder: (_) => const FavoritosScreen()));
          case 'alertas':
            Navigator.push(context,
                MaterialPageRoute(builder: (_) => const AlertasScreen()));
          case 'config':
            Navigator.push(context,
                MaterialPageRoute(builder: (_) => const ConfigScreen()));
          case 'logout':
            context.read<AuthProvider>().logout();
            context.read<CartProvider>().clear();
            Navigator.pushAndRemoveUntil(
                context,
                MaterialPageRoute(builder: (_) => const LoginScreen()),
                (_) => false);
        }
      },
    );
  }

  PopupMenuItem<String> _menuItem(
      IconData icon, String label, String value) {
    return PopupMenuItem<String>(
      value: value,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: Row(children: [
        Container(
          width: 32,
          height: 32,
          decoration: BoxDecoration(
              color: const Color(0xFFF3F4F6),
              borderRadius: BorderRadius.circular(8)),
          child: Icon(icon, size: 17, color: _kText),
        ),
        const SizedBox(width: 12),
        Text(label,
            style: const TextStyle(
                fontSize: 14, color: _kText, fontWeight: FontWeight.w500)),
        const Spacer(),
        const Icon(Icons.chevron_right_rounded,
            size: 16, color: Color(0xFFD1D5DB)),
      ]),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// NAV BAR
// ─────────────────────────────────────────────────────────────────────────────

class _NavBar extends StatelessWidget {
  final ProductsProvider prods;
  const _NavBar({required this.prods});

  @override
  Widget build(BuildContext context) {
    return Container(
      color: _kNavy,
      height: 44,
      child: ListView.separated(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        scrollDirection: Axis.horizontal,
        itemCount: prods.categories.length,
        separatorBuilder: (_, _) => const SizedBox(width: 4),
        itemBuilder: (_, i) {
          final cat = prods.categories[i];
          final sel = cat == prods.selectedCategory;
          return GestureDetector(
            onTap: () => prods.setCategory(cat),
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 180),
              padding:
                  const EdgeInsets.symmetric(horizontal: 14, vertical: 4),
              decoration: BoxDecoration(
                color: sel ? _kPurple : Colors.transparent,
                borderRadius: BorderRadius.circular(20),
                border: sel
                    ? null
                    : Border.all(
                        color: Colors.white.withValues(alpha: 0.15)),
              ),
              child: Text(cat,
                  style: TextStyle(
                      color: sel ? Colors.white : Colors.white70,
                      fontSize: 12.5,
                      fontWeight:
                          sel ? FontWeight.w700 : FontWeight.w400)),
            ),
          );
        },
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// BANNER CAROUSEL
// ─────────────────────────────────────────────────────────────────────────────

class _Banner extends StatefulWidget {
  final PageController ctrl;
  final int page;
  final ValueChanged<int> onChanged;
  const _Banner(
      {required this.ctrl, required this.page, required this.onChanged});

  @override
  State<_Banner> createState() => _BannerState();
}

class _BannerState extends State<_Banner> {
  void _scroll(bool left) {
    if (!widget.ctrl.hasClients) return;
    final next = left
        ? (widget.page - 1).clamp(0, _promos.length - 1)
        : (widget.page + 1).clamp(0, _promos.length - 1);
    widget.ctrl.animateToPage(next,
        duration: const Duration(milliseconds: 420), curve: Curves.easeInOut);
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      color: _kNavy,
      child: Column(
        children: [
          SizedBox(
            height: 252,
            child: PageView.builder(
              controller: widget.ctrl,
              onPageChanged: widget.onChanged,
              itemCount: _promos.length,
              itemBuilder: (_, i) => _PromoCard(promo: _promos[i], active: i == widget.page),
            ),
          ),
          // Dots + arrows row
          Container(
            color: const Color(0xFF12103A),
            padding: const EdgeInsets.symmetric(vertical: 9),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                _NavChip(isLeft: true, onTap: () => _scroll(true)),
                const SizedBox(width: 10),
                ...List.generate(_promos.length, (i) {
                  final active = i == widget.page;
                  return AnimatedContainer(
                    duration: const Duration(milliseconds: 250),
                    margin: const EdgeInsets.symmetric(horizontal: 3),
                    width: active ? 22 : 7,
                    height: 7,
                    decoration: BoxDecoration(
                      color: active
                          ? _promos[widget.page].accent
                          : Colors.white.withValues(alpha: 0.25),
                      borderRadius: BorderRadius.circular(4),
                    ),
                  );
                }),
                const SizedBox(width: 10),
                _NavChip(isLeft: false, onTap: () => _scroll(false)),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _PromoCard extends StatefulWidget {
  final _Promo promo;
  final bool active;
  const _PromoCard({required this.promo, required this.active});

  @override
  State<_PromoCard> createState() => _PromoCardState();
}

class _PromoCardState extends State<_PromoCard>
    with SingleTickerProviderStateMixin {
  late AnimationController _ac;
  late Animation<double> _scale;

  @override
  void initState() {
    super.initState();
    _ac = AnimationController(
        vsync: this, duration: const Duration(milliseconds: 350));
    _scale = Tween<double>(begin: 0.94, end: 1.0)
        .animate(CurvedAnimation(parent: _ac, curve: Curves.easeOut));
    if (widget.active) _ac.forward();
  }

  @override
  void didUpdateWidget(_PromoCard old) {
    super.didUpdateWidget(old);
    if (widget.active && !old.active) _ac.forward();
    if (!widget.active && old.active) _ac.reverse();
  }

  @override
  void dispose() {
    _ac.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final p = widget.promo;
    return Padding(
      padding: const EdgeInsets.fromLTRB(6, 12, 6, 4),
      child: ScaleTransition(
        scale: _scale,
        child: GestureDetector(
          onTap: () => context.read<ProductsProvider>().setCategory(p.cat),
          child: ClipRRect(
          borderRadius: BorderRadius.circular(14),
          child: Stack(fit: StackFit.expand, children: [
            // Background gradient
            Container(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [p.bg1, p.bg2],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
              ),
            ),
            // Product image (right side, faded)
            Positioned(
              right: -20,
              top: 0,
              bottom: 0,
              width: 220,
              child: ShaderMask(
                shaderCallback: (bounds) => LinearGradient(
                  begin: Alignment.centerLeft,
                  end: Alignment.centerRight,
                  colors: [Colors.transparent, Colors.white.withValues(alpha: 0.55)],
                ).createShader(bounds),
                blendMode: BlendMode.dstIn,
                child: Image.network(p.img,
                    fit: BoxFit.cover,
                    errorBuilder: (_, _, _) => const SizedBox()),
              ),
            ),
            // Lime green glow blob (decorative)
            Positioned(
              right: 40,
              top: -30,
              child: Container(
                width: 180,
                height: 180,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: p.accent.withValues(alpha: 0.15),
                ),
              ),
            ),
            // Content
            Padding(
              padding: const EdgeInsets.fromLTRB(22, 18, 140, 18),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  // Tag badge
                  Container(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 10, vertical: 4),
                    decoration: BoxDecoration(
                      color: p.accent.withValues(alpha: 0.22),
                      borderRadius: BorderRadius.circular(6),
                      border: Border.all(
                          color: p.accent.withValues(alpha: 0.55)),
                    ),
                    child: Text(p.tag,
                        style: TextStyle(
                            color: p.accent,
                            fontSize: 10,
                            fontWeight: FontWeight.w800,
                            letterSpacing: 0.8)),
                  ),
                  const SizedBox(height: 10),
                  // Title
                  Text(p.title,
                      style: const TextStyle(
                          color: Colors.white,
                          fontSize: 26,
                          fontWeight: FontWeight.w900,
                          height: 1.12,
                          letterSpacing: -0.5)),
                  const SizedBox(height: 8),
                  // Sub
                  Text(p.sub,
                      style: TextStyle(
                          color: Colors.white.withValues(alpha: 0.72),
                          fontSize: 12,
                          height: 1.5)),
                  const SizedBox(height: 14),
                  // CTA button
                  Container(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 18, vertical: 9),
                    decoration: BoxDecoration(
                      color: p.accent,
                      borderRadius: BorderRadius.circular(24),
                    ),
                    child: Text(p.btn,
                        style: const TextStyle(
                            color: Colors.black87,
                            fontSize: 13,
                            fontWeight: FontWeight.w800)),
                  ),
                ],
              ),
            ),
          ]),
        ),
        ),
      ),
    );
  }
}

class _NavChip extends StatelessWidget {
  final bool isLeft;
  final VoidCallback onTap;
  const _NavChip({required this.isLeft, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(20),
      child: Container(
        width: 28,
        height: 28,
        decoration: BoxDecoration(
          color: Colors.white.withValues(alpha: 0.12),
          shape: BoxShape.circle,
          border: Border.all(color: Colors.white.withValues(alpha: 0.20)),
        ),
        child: Icon(
          isLeft ? Icons.chevron_left_rounded : Icons.chevron_right_rounded,
          size: 18,
          color: Colors.white70,
        ),
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// KABUM-STYLE IT SECTION
// ─────────────────────────────────────────────────────────────────────────────

class _KabumSection extends StatelessWidget {
  const _KabumSection();

  static const _cats = [
    (icon: Icons.memory_rounded,              label: 'Processadores', color: Color(0xFFFF6500), cat: 'Processadores'),
    (icon: Icons.videogame_asset_rounded,     label: 'GPUs & VGAs',   color: Color(0xFF8B5CF6), cat: 'Placas de vídeo'),
    (icon: Icons.laptop_rounded,              label: 'Notebooks',     color: Color(0xFF0EA5E9), cat: 'Notebooks'),
    (icon: Icons.mouse_rounded,               label: 'Periféricos',   color: Color(0xFF10B981), cat: 'Periféricos'),
    (icon: Icons.storage_rounded,             label: 'SSDs & HDDs',   color: Color(0xFFF59E0B), cat: 'SSDs & HDDs'),
    (icon: Icons.headset_rounded,             label: 'Headsets',      color: Color(0xFFEC4899), cat: 'Headsets'),
    (icon: Icons.monitor_rounded,             label: 'Monitores',     color: Color(0xFF14B8A6), cat: 'Monitores'),
    (icon: Icons.keyboard_rounded,            label: 'Teclados',      color: Color(0xFF6366F1), cat: 'Teclados'),
    (icon: Icons.chair_rounded,               label: 'Cadeiras',      color: Color(0xFFEF4444), cat: 'Cadeiras'),
    (icon: Icons.router_rounded,              label: 'Redes & Wi-Fi', color: Color(0xFF84CC16), cat: 'Redes & Wi-Fi'),
    (icon: Icons.videocam_rounded,            label: 'Webcams',       color: Color(0xFFF97316), cat: 'Webcams'),
    (icon: Icons.power_settings_new_rounded,  label: 'Fontes',        color: Color(0xFFFFD700), cat: 'Fontes'),
  ];

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(top: 10),
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          colors: [Color(0xFF0C0C1A), Color(0xFF12103A)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
      ),
      padding: const EdgeInsets.fromLTRB(20, 20, 20, 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(children: [
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
              decoration: BoxDecoration(
                color: _kPurple,
                borderRadius: BorderRadius.circular(6),
              ),
              child: const Text('OlysTech',
                  style: TextStyle(
                      color: Colors.white,
                      fontSize: 11,
                      fontWeight: FontWeight.w900,
                      letterSpacing: 0.5)),
            ),
            const SizedBox(width: 12),
            const Text('Destaques em TI & Gaming',
                style: TextStyle(
                    color: Colors.white,
                    fontSize: 16,
                    fontWeight: FontWeight.w800)),
            const Spacer(),
            GestureDetector(
              onTap: () => context.read<ProductsProvider>().setCategory('Todos'),
              child: Text('Ver tudo ›',
                  style: TextStyle(
                      color: Colors.white.withValues(alpha: 0.50),
                      fontSize: 13)),
            ),
          ]),
          const SizedBox(height: 16),
          SizedBox(
            height: 108,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              padding: EdgeInsets.zero,
              itemCount: _cats.length,
              separatorBuilder: (_, _) => const SizedBox(width: 10),
              itemBuilder: (ctx, i) => _KabumCat(
                cat: _cats[i],
                onTap: () => ctx.read<ProductsProvider>().setCategory(_cats[i].cat),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _KabumCat extends StatefulWidget {
  final ({IconData icon, String label, Color color, String cat}) cat;
  final VoidCallback onTap;
  const _KabumCat({required this.cat, required this.onTap});

  @override
  State<_KabumCat> createState() => _KabumCatState();
}

class _KabumCatState extends State<_KabumCat> {
  bool _hov = false;

  @override
  Widget build(BuildContext context) {
    final c = widget.cat;
    return GestureDetector(
      onTap: widget.onTap,
      child: MouseRegion(
        onEnter: (_) => setState(() => _hov = true),
        onExit: (_) => setState(() => _hov = false),
        cursor: SystemMouseCursors.click,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 150),
          width: 108,
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
          decoration: BoxDecoration(
            color: _hov
                ? c.color.withValues(alpha: 0.18)
                : const Color(0xFF1A1A30),
            borderRadius: BorderRadius.circular(10),
            border: Border.all(
              color: _hov
                  ? c.color.withValues(alpha: 0.70)
                  : Colors.white.withValues(alpha: 0.08),
            ),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 36,
                height: 36,
                decoration: BoxDecoration(
                  color: c.color.withValues(alpha: 0.15),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Icon(c.icon, color: c.color, size: 20),
              ),
              const SizedBox(height: 8),
              Text(c.label,
                  maxLines: 2,
                  style: TextStyle(
                      color: _hov ? Colors.white : Colors.white70,
                      fontSize: 11,
                      fontWeight: FontWeight.w600,
                      height: 1.3)),
            ],
          ),
        ),
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// STORE ROW
// ─────────────────────────────────────────────────────────────────────────────

class _StoreRow extends StatelessWidget {
  const _StoreRow();

  static const _stores = [
    _StoreData('MAGALU',  Color(0xFF2563EB), Colors.white,  'Magazine Luiza', '1%'),
    _StoreData('CB',      Color(0xFF1D4ED8), Colors.white,  'Casas Bahia',    '0.5%'),
    _StoreData('amazon',  Color(0xFF111827), Color(0xFFFF9900), 'Amazon',     'Até 60%OFF!'),
    _StoreData('FAST',    Color(0xFF1C1C1C), Colors.white,  'Fast Shop',      'Até 6%'),
    _StoreData('ā',       Color(0xFFDC2626), Colors.white,  'Americanas',     '0.5%'),
    _StoreData('⏵',       Color(0xFF111827), Color(0xFFFF6B00), 'Ponto',      '0.5%'),
    _StoreData('KaBuM!',  Color(0xFFEA580C), Colors.white,  'KaBuM!',         '0.5%'),
    _StoreData('extra',   Color(0xFFDC2626), Colors.white,  'Extra',          '0.5%'),
    _StoreData('B=',      Color(0xFF1E3A5F), Colors.white,  'Brastemp',       '0.5%'),
    _StoreData('W',       Color(0xFF1E3A8A), Colors.white,  'Webcontinental', '0.5%'),
    _StoreData('LG',      Color(0xFFDC2626), Colors.white,  'Loja Online LG', '0.5%'),
    _StoreData('Consul',  Color(0xFF16A34A), Colors.white,  'Consul',         '0.5%'),
  ];

  @override
  Widget build(BuildContext context) {
    return Container(
      color: _kCard,
      padding: const EdgeInsets.fromLTRB(20, 22, 20, 22),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'Comparação de preços e cashback é na OlysTech!',
                style: TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w800,
                    color: _kText),
              ),
              GestureDetector(
                onTap: () => ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text('Mais lojas parceiras em breve!'),
                    duration: Duration(seconds: 2),
                  ),
                ),
                child: const Row(children: [
                  Text('Ver mais',
                      style: TextStyle(
                          fontSize: 13,
                          color: _kSub,
                          fontWeight: FontWeight.w500)),
                  SizedBox(width: 3),
                  Icon(Icons.chevron_right_rounded,
                      size: 18, color: _kSub),
                ]),
              ),
            ],
          ),
          const SizedBox(height: 20),
          SizedBox(
            height: 112,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              padding: EdgeInsets.zero,
              itemCount: _stores.length,
              separatorBuilder: (_, _) => const SizedBox(width: 20),
              itemBuilder: (_, i) => _StoreCircle(data: _stores[i]),
            ),
          ),
        ],
      ),
    );
  }
}

class _StoreData {
  final String logo;
  final Color bg, fg;
  final String name, discount;
  const _StoreData(this.logo, this.bg, this.fg, this.name, this.discount);
}

class _StoreCircle extends StatelessWidget {
  final _StoreData data;
  const _StoreCircle({required this.data});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 76,
      child: Column(children: [
        Container(
          width: 70,
          height: 70,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: data.bg,
            boxShadow: [
              BoxShadow(
                  color: data.bg.withValues(alpha: 0.30),
                  blurRadius: 8,
                  offset: const Offset(0, 3)),
            ],
          ),
          child: Center(
            child: FittedBox(
              fit: BoxFit.scaleDown,
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 6),
                child: Text(data.logo,
                    textAlign: TextAlign.center,
                    style: TextStyle(
                        color: data.fg,
                        fontSize: data.logo.length > 4 ? 11 : 18,
                        fontWeight: FontWeight.w900,
                        letterSpacing: data.logo.length > 4 ? 0 : 0.5,
                        height: 1)),
              ),
            ),
          ),
        ),
        const SizedBox(height: 8),
        Text(data.name,
            textAlign: TextAlign.center,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
                fontSize: 11, color: _kSub, fontWeight: FontWeight.w400)),
        const SizedBox(height: 2),
        Text(data.discount,
            textAlign: TextAlign.center,
            style: const TextStyle(
                fontSize: 11,
                color: _kText,
                fontWeight: FontWeight.w700)),
      ]),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// SHARED ARROW BUTTON
// ─────────────────────────────────────────────────────────────────────────────

class _ArrowBtn extends StatefulWidget {
  final bool isLeft;
  final VoidCallback onTap;
  const _ArrowBtn({required this.isLeft, required this.onTap});

  @override
  State<_ArrowBtn> createState() => _ArrowBtnState();
}

class _ArrowBtnState extends State<_ArrowBtn> {
  bool _hov = false;

  @override
  Widget build(BuildContext context) {
    return MouseRegion(
      onEnter: (_) => setState(() => _hov = true),
      onExit: (_) => setState(() => _hov = false),
      cursor: SystemMouseCursors.click,
      child: GestureDetector(
        onTap: widget.onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 120),
          width: 30,
          height: 30,
          decoration: BoxDecoration(
            color: _hov ? const Color(0xFFF3F4F6) : Colors.white,
            border: Border.all(
                color: _hov
                    ? const Color(0xFF9CA3AF)
                    : const Color(0xFFD1D5DB)),
            borderRadius: BorderRadius.circular(4),
          ),
          child: Icon(
            widget.isLeft
                ? Icons.chevron_left_rounded
                : Icons.chevron_right_rounded,
            size: 20,
            color: _kText,
          ),
        ),
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// HORIZONTAL PRODUCT SECTION
// ─────────────────────────────────────────────────────────────────────────────

class _HSection extends StatefulWidget {
  final String title;
  final List<Product> items;
  const _HSection({required this.title, required this.items});

  @override
  State<_HSection> createState() => _HSectionState();
}

class _HSectionState extends State<_HSection> {
  final _scroll = ScrollController();
  static const _step = 636.0; // ≈ 3 × (204 + 8)

  void _go(bool left) {
    if (!_scroll.hasClients) return;
    final target = (left ? _scroll.offset - _step : _scroll.offset + _step)
        .clamp(0.0, _scroll.position.maxScrollExtent);
    _scroll.animateTo(target,
        duration: const Duration(milliseconds: 380), curve: Curves.easeInOut);
  }

  @override
  void dispose() {
    _scroll.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      color: _kCard,
      margin: const EdgeInsets.only(top: 10),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 18, 14, 12),
            child: Row(children: [
              Expanded(
                child: Text(widget.title,
                    style: const TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w800,
                        color: _kText)),
              ),
              _ArrowBtn(isLeft: true, onTap: () => _go(true)),
              const SizedBox(width: 4),
              _ArrowBtn(isLeft: false, onTap: () => _go(false)),
            ]),
          ),
          SizedBox(
            height: 358,
            child: ListView.separated(
              controller: _scroll,
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 14),
              scrollDirection: Axis.horizontal,
              itemCount: widget.items.length,
              separatorBuilder: (_, _) => const SizedBox(width: 8),
              itemBuilder: (_, i) => _ZoomCard(product: widget.items[i]),
            ),
          ),
        ],
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// ZOOM-STYLE PRODUCT CARD
// ─────────────────────────────────────────────────────────────────────────────

class _ZoomCard extends StatefulWidget {
  final Product product;
  const _ZoomCard({required this.product});

  @override
  State<_ZoomCard> createState() => _ZoomCardState();
}

class _ZoomCardState extends State<_ZoomCard> {
  bool _fav = false;
  bool _hov = false;

  double get _rating {
    const r = [4.7, 4.8, 4.3, 4.5, 4.6, 4.9, 4.4, 4.2, 4.1, 4.7];
    final id = int.tryParse(widget.product.id) ?? 1;
    return r[id % r.length];
  }

  int get _reviews {
    const c = [25, 916, 354, 180, 67, 233, 12, 445, 89, 42];
    final id = int.tryParse(widget.product.id) ?? 1;
    return c[id % c.length];
  }

  String get _installments {
    final m = widget.product.price / 10;
    return '10x de ${_fmtPrice(m)}';
  }

  String get _cashback {
    const map = {
      'Amazon': '1%',
      'KaBuM!': '0.5%',
      'Pichau': '0.5%',
      'Terabyte': '0.5%',
    };
    return '${map[widget.product.store] ?? '0.5%'} de volta na loja toda';
  }

  Future<void> _launch() async {
    final uri = Uri.parse(widget.product.url);
    if (await canLaunchUrl(uri)) {
      launchUrl(uri, mode: LaunchMode.externalApplication);
    }
  }

  @override
  Widget build(BuildContext context) {
    final p = widget.product;
    return MouseRegion(
      onEnter: (_) => setState(() => _hov = true),
      onExit: (_) => setState(() => _hov = false),
      cursor: SystemMouseCursors.click,
      child: GestureDetector(
        onTap: _launch,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 150),
          width: 204,
          decoration: BoxDecoration(
            color: _kCard,
            borderRadius: BorderRadius.circular(8),
            border: Border.all(
              color: _hov
                  ? _kPurple.withValues(alpha: 0.45)
                  : const Color(0xFFE5E7EB),
            ),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: _hov ? 0.10 : 0.04),
                blurRadius: _hov ? 18 : 6,
                offset: Offset(0, _hov ? 5 : 2),
              ),
            ],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // ── Image + heart ────────────────────────────────────────────
              Stack(children: [
                ClipRRect(
                  borderRadius:
                      const BorderRadius.vertical(top: Radius.circular(8)),
                  child: Container(
                    height: 160,
                    color: const Color(0xFFF9F9F9),
                    child: Image.network(
                      p.imageUrl,
                      height: 160,
                      width: double.infinity,
                      fit: BoxFit.contain,
                      errorBuilder: (_, _, _) => const Center(
                        child: Icon(Icons.image_not_supported_outlined,
                            color: Color(0xFFD1D5DB), size: 36),
                      ),
                    ),
                  ),
                ),
                Positioned(
                  top: 8,
                  right: 8,
                  child: GestureDetector(
                    behavior: HitTestBehavior.opaque,
                    onTap: () {
                      setState(() => _fav = !_fav);
                    },
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 200),
                      width: 30,
                      height: 30,
                      decoration: BoxDecoration(
                        color: Colors.white,
                        shape: BoxShape.circle,
                        boxShadow: [
                          BoxShadow(
                              color: Colors.black.withValues(alpha: 0.12),
                              blurRadius: 5),
                        ],
                      ),
                      child: Icon(
                        _fav
                            ? Icons.favorite_rounded
                            : Icons.favorite_border_rounded,
                        size: 16,
                        color: _fav
                            ? const Color(0xFFEF4444)
                            : const Color(0xFFAAAAAA),
                      ),
                    ),
                  ),
                ),
              ]),
              // ── Content ──────────────────────────────────────────────────
              Padding(
                padding: const EdgeInsets.fromLTRB(10, 8, 10, 12),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    if (p.isBestSeller) ...[
                      Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 8, vertical: 3),
                        decoration: BoxDecoration(
                          color: _kPurple,
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: const Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(Icons.local_offer_rounded,
                                size: 9, color: Colors.white),
                            SizedBox(width: 4),
                            Text('Oferta do dia',
                                style: TextStyle(
                                    color: Colors.white,
                                    fontSize: 10,
                                    fontWeight: FontWeight.w700)),
                          ],
                        ),
                      ),
                      const SizedBox(height: 6),
                    ],
                    Text(p.name,
                        maxLines: 3,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w500,
                            color: _kText,
                            height: 1.35)),
                    const SizedBox(height: 6),
                    Row(children: [
                      const Icon(Icons.star_border_rounded,
                          size: 14, color: Color(0xFF9CA3AF)),
                      const SizedBox(width: 2),
                      Text('$_rating',
                          style:
                              const TextStyle(fontSize: 12, color: _kSub)),
                      const SizedBox(width: 2),
                      Text('($_reviews)',
                          style: const TextStyle(
                              fontSize: 12, color: Color(0xFFAAAAAA))),
                    ]),
                    const SizedBox(height: 10),
                    Text(_fmtPrice(p.price),
                        style: const TextStyle(
                            fontSize: 17,
                            fontWeight: FontWeight.w900,
                            color: _kText)),
                    const SizedBox(height: 2),
                    Text(_installments,
                        style:
                            const TextStyle(fontSize: 11, color: _kSub)),
                    const SizedBox(height: 4),
                    Text(_cashback,
                        style: const TextStyle(
                            fontSize: 11, color: Color(0xFF059669))),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// BLOG ROW — articles (left) + app download (right)
// ─────────────────────────────────────────────────────────────────────────────

class _BlogRow extends StatelessWidget {
  const _BlogRow();

  @override
  Widget build(BuildContext context) {
    return Container(
      color: _kCard,
      margin: const EdgeInsets.only(top: 10),
      padding: const EdgeInsets.fromLTRB(20, 28, 20, 28),
      child: _BlogContent(),
    );
  }
}

class _BlogContent extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Container(
              width: 4, height: 22,
              decoration: BoxDecoration(
                color: _kPurple,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
            const SizedBox(width: 10),
            const Text(
              'Dicas & Reviews',
              style: TextStyle(
                  fontSize: 17, fontWeight: FontWeight.w800, color: _kText),
            ),
            const Spacer(),
            GestureDetector(
              onTap: () => ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text('Blog em breve!'),
                  duration: Duration(seconds: 2),
                ),
              ),
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
                decoration: BoxDecoration(
                  color: Color(0x1A7C3AED),
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: Color(0x4D7C3AED)),
                ),
                child: const Row(mainAxisSize: MainAxisSize.min, children: [
                  Icon(Icons.article_outlined, size: 14, color: _kPurple),
                  SizedBox(width: 6),
                  Text('Ver todos',
                      style: TextStyle(
                          fontSize: 13,
                          color: _kPurple,
                          fontWeight: FontWeight.w600)),
                ]),
              ),
            ),
          ],
        ),
        const SizedBox(height: 20),
        LayoutBuilder(builder: (_, c) {
          if (c.maxWidth > 600) {
            return Row(
              children: [
                for (int i = 0; i < _blogArts.length; i++) ...[
                  if (i > 0) const SizedBox(width: 14),
                  Expanded(child: _BlogCard(art: _blogArts[i])),
                ],
              ],
            );
          }
          return Column(children: [
            Row(children: [
              Expanded(child: _BlogCard(art: _blogArts[0])),
              const SizedBox(width: 12),
              Expanded(child: _BlogCard(art: _blogArts[1])),
            ]),
            const SizedBox(height: 12),
            Row(children: [
              Expanded(child: _BlogCard(art: _blogArts[2])),
              const SizedBox(width: 12),
              Expanded(child: _BlogCard(art: _blogArts[3])),
            ]),
          ]);
        }),
      ],
    );
  }
}

class _BlogCard extends StatefulWidget {
  final _Art art;
  const _BlogCard({required this.art});

  @override
  State<_BlogCard> createState() => _BlogCardState();
}

class _BlogCardState extends State<_BlogCard> {
  bool _hov = false;

  @override
  Widget build(BuildContext context) {
    return MouseRegion(
      onEnter: (_) => setState(() => _hov = true),
      onExit: (_) => setState(() => _hov = false),
      cursor: SystemMouseCursors.click,
      child: GestureDetector(
        onTap: () => ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(widget.art.title),
            duration: const Duration(seconds: 2),
          ),
        ),
        child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        decoration: BoxDecoration(
          color: _hov ? const Color(0xFFF5F3FF) : const Color(0xFFF9FAFB),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: _hov
                ? const Color(0x4D7C3AED)
                : const Color(0xFFE5E7EB),
          ),
          boxShadow: _hov
              ? [BoxShadow(color: const Color(0x157C3AED), blurRadius: 12, offset: const Offset(0, 4))]
              : [],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            ClipRRect(
              borderRadius: const BorderRadius.vertical(top: Radius.circular(12)),
              child: Image.network(
                widget.art.img,
                height: 120,
                width: double.infinity,
                fit: BoxFit.cover,
                errorBuilder: (_, e, s) => Container(
                  height: 120,
                  color: const Color(0xFFE5E7EB),
                  child: const Icon(Icons.image_outlined,
                      color: Color(0xFF9CA3AF), size: 32),
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    widget.art.title,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                      color: _hov ? _kPurple : _kText,
                      height: 1.4,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Row(children: [
                    const Icon(Icons.calendar_today_outlined,
                        size: 11, color: _kSub),
                    const SizedBox(width: 4),
                    Text(widget.art.date,
                        style: const TextStyle(fontSize: 11, color: _kSub)),
                  ]),
                ],
              ),
            ),
          ],
        ),
        ),
      ),
    );
  }
}


// ─────────────────────────────────────────────────────────────────────────────
// TIPS / "OlysTech indica" SECTION
// ─────────────────────────────────────────────────────────────────────────────

class _TipsSection extends StatefulWidget {
  const _TipsSection();

  @override
  State<_TipsSection> createState() => _TipsSectionState();
}

class _TipsSectionState extends State<_TipsSection> {
  final _scroll = ScrollController();
  static const _step = 792.0; // ≈ 3 × (256 + 8)

  void _go(bool left) {
    if (!_scroll.hasClients) return;
    final target = (left ? _scroll.offset - _step : _scroll.offset + _step)
        .clamp(0.0, _scroll.position.maxScrollExtent);
    _scroll.animateTo(target,
        duration: const Duration(milliseconds: 380), curve: Curves.easeInOut);
  }

  @override
  void dispose() {
    _scroll.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      color: _kCard,
      margin: const EdgeInsets.only(top: 10),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 18, 14, 12),
            child: Row(children: [
              const Expanded(
                child: Text(
                    'OlysTech indica: como fazer a compra certa sem estresse!',
                    style: TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w800,
                        color: _kText)),
              ),
              _ArrowBtn(isLeft: true, onTap: () => _go(true)),
              const SizedBox(width: 4),
              _ArrowBtn(isLeft: false, onTap: () => _go(false)),
            ]),
          ),
          SizedBox(
            height: 348,
            child: ListView.separated(
              controller: _scroll,
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
              scrollDirection: Axis.horizontal,
              itemCount: _tipArts.length,
              separatorBuilder: (_, _) => const SizedBox(width: 12),
              itemBuilder: (_, i) => _TipCard(tip: _tipArts[i]),
            ),
          ),
        ],
      ),
    );
  }
}

class _TipCard extends StatefulWidget {
  final _Tip tip;
  const _TipCard({required this.tip});

  @override
  State<_TipCard> createState() => _TipCardState();
}

class _TipCardState extends State<_TipCard> {
  bool _hov = false;

  Color _avatarColor(String name) {
    const colors = [
      Color(0xFF7C3AED), Color(0xFF0369A1), Color(0xFF059669),
      Color(0xFFDC2626), Color(0xFF2563EB),
    ];
    return colors[name.hashCode.abs() % colors.length];
  }

  String _initials(String name) {
    final parts = name.trim().split(' ');
    return parts.take(2).map((w) => w.isEmpty ? '' : w[0].toUpperCase()).join();
  }

  @override
  Widget build(BuildContext context) {
    final t = widget.tip;
    return MouseRegion(
      onEnter: (_) => setState(() => _hov = true),
      onExit: (_) => setState(() => _hov = false),
      cursor: SystemMouseCursors.click,
      child: GestureDetector(
        onTap: () => ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(widget.tip.title),
            duration: const Duration(seconds: 2),
          ),
        ),
        child: AnimatedContainer(
        duration: const Duration(milliseconds: 150),
        width: 256,
        decoration: BoxDecoration(
          color: _kCard,
          borderRadius: BorderRadius.circular(8),
          border: Border.all(
            color: _hov
                ? _kPurple.withValues(alpha: 0.35)
                : const Color(0xFFE5E7EB),
          ),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: _hov ? 0.09 : 0.04),
              blurRadius: _hov ? 14 : 6,
              offset: Offset(0, _hov ? 4 : 2),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            ClipRRect(
              borderRadius:
                  const BorderRadius.vertical(top: Radius.circular(8)),
              child: Image.network(t.img,
                  height: 152,
                  width: double.infinity,
                  fit: BoxFit.cover,
                  errorBuilder: (_, _, _) => Container(
                        height: 152,
                        color: const Color(0xFFE5E7EB),
                      )),
            ),
            Expanded(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(12, 10, 12, 12),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 8, vertical: 2),
                      decoration: BoxDecoration(
                        border:
                            Border.all(color: const Color(0xFFD1D5DB)),
                        borderRadius: BorderRadius.circular(4),
                      ),
                      child: Text(t.cat,
                          style: const TextStyle(
                              fontSize: 11, color: _kSub)),
                    ),
                    const SizedBox(height: 8),
                    Text(t.title,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w700,
                            color: _hov ? _kPurple : _kText,
                            height: 1.35,
                            decoration: _hov
                                ? TextDecoration.underline
                                : TextDecoration.none,
                            decorationColor: _kPurple)),
                    const SizedBox(height: 5),
                    Text(t.excerpt,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                            fontSize: 12, color: _kSub, height: 1.4)),
                    const Spacer(),
                    const Divider(height: 16, thickness: 0.5),
                    Row(children: [
                      Container(
                        width: 26,
                        height: 26,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: _avatarColor(t.author),
                        ),
                        child: Center(
                          child: Text(_initials(t.author),
                              style: const TextStyle(
                                  color: Colors.white,
                                  fontSize: 9,
                                  fontWeight: FontWeight.w700)),
                        ),
                      ),
                      const SizedBox(width: 7),
                      Expanded(
                        child: Text(t.author,
                            style: const TextStyle(
                                fontSize: 11,
                                color: _kText,
                                fontWeight: FontWeight.w500)),
                      ),
                      Text(t.date,
                          style: const TextStyle(
                              fontSize: 11, color: _kSub)),
                    ]),
                  ],
                ),
              ),
            ),
          ],
        ),
        ),
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// SORT / FILTER BAR
// ─────────────────────────────────────────────────────────────────────────────

class _SortFilterBar extends StatelessWidget {
  final ProductsProvider prods;
  const _SortFilterBar({required this.prods});

  @override
  Widget build(BuildContext context) {
    return Container(
      color: Colors.white,
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Row(children: [
          Text(
            '${prods.products.length} produto${prods.products.length != 1 ? 's' : ''} encontrado${prods.products.length != 1 ? 's' : ''}',
            style: const TextStyle(fontSize: 13, color: _kSub),
          ),
          const Spacer(),
          const Text('Ordenar: ',
              style: TextStyle(fontSize: 12, color: _kSub)),
          _SortDropdown(prods: prods),
        ]),
        const SizedBox(height: 10),
        _BrandChips(prods: prods),
      ]),
    );
  }
}

class _SortDropdown extends StatelessWidget {
  final ProductsProvider prods;
  const _SortDropdown({required this.prods});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 2),
      decoration: BoxDecoration(
        border: Border.all(color: const Color(0xFFE5E7EB)),
        borderRadius: BorderRadius.circular(8),
      ),
      child: DropdownButtonHideUnderline(
        child: DropdownButton<SortMode>(
          value: prods.sortMode,
          isDense: true,
          iconSize: 18,
          style: const TextStyle(
              fontSize: 12, color: _kText, fontWeight: FontWeight.w600),
          items: const [
            DropdownMenuItem(
                value: SortMode.relevance, child: Text('Mais relevantes')),
            DropdownMenuItem(
                value: SortMode.brandAZ, child: Text('Marca A–Z')),
            DropdownMenuItem(
                value: SortMode.priceAsc, child: Text('Menor preço')),
            DropdownMenuItem(
                value: SortMode.priceDesc, child: Text('Maior preço')),
          ],
          onChanged: (v) {
            if (v != null) context.read<ProductsProvider>().setSortMode(v);
          },
        ),
      ),
    );
  }
}

class _BrandChips extends StatelessWidget {
  final ProductsProvider prods;
  const _BrandChips({required this.prods});

  @override
  Widget build(BuildContext context) {
    final brands = prods.brands;
    final all = <Widget>[
      _BrandChip(
        label: 'Todas',
        selected: prods.selectedBrand.isEmpty,
        onTap: () => context.read<ProductsProvider>().setBrand(''),
      ),
      ...brands.map((b) => _BrandChip(
            label: b,
            selected: prods.selectedBrand == b,
            onTap: () => context
                .read<ProductsProvider>()
                .setBrand(prods.selectedBrand == b ? '' : b),
          )),
    ];
    return SizedBox(
      height: 32,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        itemCount: all.length,
        separatorBuilder: (_, _) => const SizedBox(width: 8),
        itemBuilder: (_, i) => all[i],
      ),
    );
  }
}

class _BrandChip extends StatelessWidget {
  final String label;
  final bool selected;
  final VoidCallback onTap;
  const _BrandChip(
      {required this.label, required this.selected, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 150),
        padding:
            const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
        decoration: BoxDecoration(
          color: selected ? _kPurple : Colors.white,
          border: Border.all(
              color:
                  selected ? _kPurple : const Color(0xFFE5E7EB)),
          borderRadius: BorderRadius.circular(20),
        ),
        child: Text(label,
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w600,
              color: selected ? Colors.white : _kSub,
            )),
      ),
    );
  }
}

class _BrandHeader extends StatelessWidget {
  final String brand;
  final int count;
  const _BrandHeader({required this.brand, required this.count});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 20, 16, 10),
      child: Row(children: [
        Container(
          width: 4,
          height: 22,
          decoration: BoxDecoration(
              color: _kPurple, borderRadius: BorderRadius.circular(2)),
        ),
        const SizedBox(width: 10),
        Text(brand,
            style: const TextStyle(
                fontSize: 15,
                fontWeight: FontWeight.w800,
                color: _kText)),
        const SizedBox(width: 8),
        Container(
          padding:
              const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
          decoration: BoxDecoration(
            color: _kPurple.withValues(alpha: 0.10),
            borderRadius: BorderRadius.circular(12),
          ),
          child: Text('$count produto${count != 1 ? 's' : ''}',
              style: const TextStyle(
                  fontSize: 11,
                  color: _kPurple,
                  fontWeight: FontWeight.w700)),
        ),
        const Spacer(),
        GestureDetector(
          onTap: () => context.read<ProductsProvider>().setBrand(brand),
          child: Text('Ver todos ›',
              style: const TextStyle(fontSize: 12, color: _kSub)),
        ),
      ]),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// GRID SECTION TITLE
// ─────────────────────────────────────────────────────────────────────────────

class _GridTitle extends StatelessWidget {
  final String label;
  final int count;
  const _GridTitle({required this.label, required this.count});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 20, 16, 12),
      child: Row(children: [
        Container(
          width: 4,
          height: 20,
          decoration: BoxDecoration(
              color: _kPurple, borderRadius: BorderRadius.circular(2)),
        ),
        const SizedBox(width: 10),
        Text(label,
            style: const TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w800,
                color: _kText)),
        const SizedBox(width: 8),
        Container(
          padding:
              const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
          decoration: BoxDecoration(
            color: _kPurple.withValues(alpha: 0.10),
            borderRadius: BorderRadius.circular(12),
          ),
          child: Text('$count',
              style: const TextStyle(
                  fontSize: 12,
                  color: _kPurple,
                  fontWeight: FontWeight.w700)),
        ),
      ]),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// EMPTY STATE
// ─────────────────────────────────────────────────────────────────────────────

class _EmptyState extends StatelessWidget {
  final VoidCallback onClear;
  const _EmptyState({required this.onClear});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 80,
            height: 80,
            decoration: BoxDecoration(
              color: _kPurple.withValues(alpha: 0.08),
              shape: BoxShape.circle,
            ),
            child: const Icon(Icons.search_off_rounded,
                size: 40, color: _kPurple),
          ),
          const SizedBox(height: 16),
          const Text('Nenhum produto encontrado',
              style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w700,
                  color: _kText)),
          const SizedBox(height: 6),
          const Text('Tente outro termo ou categoria',
              style: TextStyle(fontSize: 13, color: _kSub)),
          const SizedBox(height: 20),
          TextButton.icon(
            onPressed: onClear,
            icon: const Icon(Icons.refresh_rounded, size: 16),
            label: const Text('Limpar filtros'),
            style: TextButton.styleFrom(
              foregroundColor: _kPurple,
              backgroundColor: _kPurple.withValues(alpha: 0.08),
              padding: const EdgeInsets.symmetric(
                  horizontal: 20, vertical: 10),
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10)),
            ),
          ),
        ],
      ),
    );
  }
}
