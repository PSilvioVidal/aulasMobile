import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:url_launcher/url_launcher.dart';
import '../models/product.dart';
import '../providers/cart_provider.dart';

const _kPurple = Color(0xFF7C3AED);
const _kText   = Color(0xFF1C1C1E);

const _storeColors = {
  'KaBuM!':   Color(0xFFFF6500),
  'Pichau':   Color(0xFF0066FF),
  'Amazon':   Color(0xFFFF9900),
  'Terabyte': Color(0xFF00AA55),
};

class ProductCard extends StatelessWidget {
  final Product product;

  const ProductCard({super.key, required this.product});

  Color get _storeColor => _storeColors[product.store] ?? _kPurple;

  Future<void> _openUrl() async {
    final uri = Uri.parse(product.url);
    if (await canLaunchUrl(uri)) launchUrl(uri, mode: LaunchMode.externalApplication);
  }

  @override
  Widget build(BuildContext context) {
    final cart   = context.watch<CartProvider>();
    final inCart = cart.contains(product.id);

    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0xFFE5E7EB)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.06),
            blurRadius: 12,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // ── Image ─────────────────────────────────────────────────
          Expanded(
            flex: 5,
            child: ClipRRect(
              borderRadius: const BorderRadius.vertical(top: Radius.circular(12)),
              child: Stack(
                fit: StackFit.expand,
                children: [
                  Image.network(
                    product.imageUrl,
                    fit: BoxFit.cover,
                    errorBuilder: (_, _, _) => Container(
                      color: const Color(0xFFF9FAFB),
                      child: const Icon(Icons.image_not_supported_outlined,
                          size: 40, color: Color(0xFFD1D5DB)),
                    ),
                  ),
                  // Store badge
                  Positioned(
                    top: 8,
                    left: 8,
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                      decoration: BoxDecoration(
                        color: _storeColor,
                        borderRadius: BorderRadius.circular(6),
                      ),
                      child: Text(
                        product.store,
                        style: const TextStyle(
                            color: Colors.white, fontSize: 10, fontWeight: FontWeight.w800),
                      ),
                    ),
                  ),
                  // Wishlist / cart heart
                  Positioned(
                    top: 6,
                    right: 6,
                    child: GestureDetector(
                      onTap: () {
                        if (inCart) {
                          cart.remove(product.id);
                        } else {
                          cart.add(product);
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              content: Text('${product.name} adicionado!'),
                              duration: const Duration(seconds: 1),
                              backgroundColor: _kPurple,
                              behavior: SnackBarBehavior.floating,
                              shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(10)),
                            ),
                          );
                        }
                      },
                      child: AnimatedContainer(
                        duration: const Duration(milliseconds: 200),
                        width: 32,
                        height: 32,
                        decoration: BoxDecoration(
                          color: inCart
                              ? _kPurple.withValues(alpha: 0.12)
                              : Colors.white.withValues(alpha: 0.92),
                          shape: BoxShape.circle,
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withValues(alpha: 0.10),
                              blurRadius: 6,
                            ),
                          ],
                        ),
                        child: Icon(
                          inCart ? Icons.favorite_rounded : Icons.favorite_border_rounded,
                          size: 16,
                          color: inCart ? _kPurple : const Color(0xFFD1D5DB),
                        ),
                      ),
                    ),
                  ),
                  // Best seller chip
                  if (product.isBestSeller)
                    Positioned(
                      bottom: 0,
                      left: 0,
                      right: 0,
                      child: Container(
                        padding: const EdgeInsets.symmetric(vertical: 3),
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            colors: [
                              Colors.black.withValues(alpha: 0.0),
                              Colors.black.withValues(alpha: 0.45),
                            ],
                          ),
                        ),
                        child: const Center(
                          child: Text(
                            '🔥 Mais Vendido',
                            style: TextStyle(
                                color: Colors.white, fontSize: 10, fontWeight: FontWeight.w700),
                          ),
                        ),
                      ),
                    ),
                ],
              ),
            ),
          ),
          // ── Info ──────────────────────────────────────────────────
          Expanded(
            flex: 6,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(12, 10, 12, 12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Brand
                  Text(
                    product.brand.toUpperCase(),
                    style: const TextStyle(
                      fontSize: 9.5,
                      color: _kPurple,
                      fontWeight: FontWeight.w700,
                      letterSpacing: 0.8,
                    ),
                  ),
                  const SizedBox(height: 3),
                  // Name
                  Text(
                    product.name,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontSize: 12.5,
                      fontWeight: FontWeight.w600,
                      color: _kText,
                      height: 1.3,
                    ),
                  ),
                  const Spacer(),
                  // Oferta chip (if bestseller)
                  if (product.isBestSeller) ...[
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
                      decoration: BoxDecoration(
                        color: const Color(0xFFF0FDF4),
                        borderRadius: BorderRadius.circular(5),
                        border: Border.all(color: const Color(0xFF86EFAC)),
                      ),
                      child: const Text(
                        'Oferta do dia',
                        style: TextStyle(
                            fontSize: 10, color: Color(0xFF16A34A), fontWeight: FontWeight.w700),
                      ),
                    ),
                    const SizedBox(height: 5),
                  ],
                  // Price
                  Text(
                    'R\$ ${product.price.toStringAsFixed(2).replaceAll('.', ',')}',
                    style: const TextStyle(
                      fontSize: 17,
                      fontWeight: FontWeight.w900,
                      color: _kText,
                    ),
                  ),
                  const SizedBox(height: 8),
                  // Button
                  GestureDetector(
                    onTap: _openUrl,
                    child: Container(
                      height: 36,
                      decoration: BoxDecoration(
                        color: _storeColor,
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: const Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Text('Ver Oferta',
                              style: TextStyle(
                                  color: Colors.white,
                                  fontSize: 12,
                                  fontWeight: FontWeight.w800)),
                          SizedBox(width: 4),
                          Icon(Icons.open_in_new_rounded, size: 12, color: Colors.white70),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
