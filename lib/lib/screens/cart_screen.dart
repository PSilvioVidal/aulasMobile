import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/cart_provider.dart';
import '../theme/app_theme.dart';

class CartScreen extends StatelessWidget {
  const CartScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final cart = context.watch<CartProvider>();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Carrinho'),
        actions: [
          if (cart.items.isNotEmpty)
            TextButton.icon(
              onPressed: () => _confirmClear(context, cart),
              icon: const Icon(Icons.delete_outline, color: AppTheme.errorColor),
              label: const Text('Limpar', style: TextStyle(color: AppTheme.errorColor)),
            ),
        ],
      ),
      body: cart.items.isEmpty
          ? const Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(Icons.shopping_cart_outlined, size: 72, color: AppTheme.greenMid),
                  SizedBox(height: 16),
                  Text('Carrinho vazio', style: TextStyle(fontSize: 18, color: AppTheme.greenMid, fontWeight: FontWeight.w700)),
                  SizedBox(height: 4),
                  Text('Adicione produtos para continuar.', style: TextStyle(color: AppTheme.greenMid)),
                ],
              ),
            )
          : Column(
              children: [
                Expanded(
                  child: ListView.builder(
                    padding: const EdgeInsets.all(16),
                    itemCount: cart.items.length,
                    itemBuilder: (_, i) {
                      final item = cart.items[i];
                      return Card(
                        margin: const EdgeInsets.only(bottom: 12),
                        child: Padding(
                          padding: const EdgeInsets.all(12),
                          child: Row(
                            children: [
                              ClipRRect(
                                borderRadius: BorderRadius.circular(10),
                                child: Image.network(
                                  item.product.imageUrl,
                                  width: 70,
                                  height: 70,
                                  fit: BoxFit.cover,
                                  errorBuilder: (_, _, _) => Container(
                                    width: 70,
                                    height: 70,
                                    color: const Color(0xFFEEF1DF),
                                    child: const Icon(Icons.image_not_supported_outlined, color: AppTheme.greenMid),
                                  ),
                                ),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(item.product.name, style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 14)),
                                    const SizedBox(height: 4),
                                    Text(
                                      'R\$ ${item.product.price.toStringAsFixed(2).replaceAll('.', ',')}',
                                      style: const TextStyle(color: AppTheme.greenDark, fontWeight: FontWeight.w700),
                                    ),
                                  ],
                                ),
                              ),
                              Row(
                                children: [
                                  IconButton(
                                    onPressed: () => cart.decreaseQuantity(item.product.id),
                                    icon: const Icon(Icons.remove_circle_outline),
                                    color: AppTheme.greenDark,
                                    iconSize: 22,
                                  ),
                                  Text('${item.quantity}', style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 16)),
                                  IconButton(
                                    onPressed: () => cart.add(item.product),
                                    icon: const Icon(Icons.add_circle_outline),
                                    color: AppTheme.greenDark,
                                    iconSize: 22,
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                      );
                    },
                  ),
                ),
                Container(
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.08), blurRadius: 12, offset: const Offset(0, -4))],
                    borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
                  ),
                  child: Column(
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text('${cart.itemCount} ${cart.itemCount == 1 ? 'item' : 'itens'}', style: const TextStyle(color: AppTheme.greenMid)),
                          Text(
                            'Total: R\$ ${cart.totalPrice.toStringAsFixed(2).replaceAll('.', ',')}',
                            style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w800, color: AppTheme.greenDark),
                          ),
                        ],
                      ),
                      const SizedBox(height: 14),
                      ElevatedButton.icon(
                        onPressed: () => _checkout(context, cart),
                        icon: const Icon(Icons.payment),
                        label: const Text('Finalizar compra'),
                      ),
                    ],
                  ),
                ),
              ],
            ),
    );
  }

  void _confirmClear(BuildContext context, CartProvider cart) {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('Limpar carrinho'),
        content: const Text('Deseja remover todos os itens do carrinho?'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancelar')),
          TextButton(
            onPressed: () {
              cart.clear();
              Navigator.pop(context);
            },
            child: const Text('Limpar', style: TextStyle(color: AppTheme.errorColor)),
          ),
        ],
      ),
    );
  }

  void _checkout(BuildContext context, CartProvider cart) {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('Pedido confirmado!'),
        content: Text('Seu pedido de R\$ ${cart.totalPrice.toStringAsFixed(2).replaceAll('.', ',')} foi realizado com sucesso.'),
        actions: [
          ElevatedButton(
            onPressed: () {
              cart.clear();
              Navigator.pop(context);
              Navigator.pop(context);
            },
            child: const Text('Voltar às compras'),
          ),
        ],
      ),
    );
  }
}
