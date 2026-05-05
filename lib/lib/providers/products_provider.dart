import 'package:flutter/foundation.dart';
import '../models/product.dart';

enum SortMode { relevance, brandAZ, priceAsc, priceDesc }

class ProductsProvider extends ChangeNotifier {
  final List<Product> _allProducts = const [
    // ── Placas de Vídeo ───────────────────────────────────────────────────────
    Product(
      id: '1',
      name: 'GeForce RTX 4090 24GB GDDR6X',
      description: 'A GPU mais poderosa do mercado para 4K, ray tracing e criação de conteúdo.',
      price: 12999,
      imageUrl: 'https://images.unsplash.com/photo-1587202372775-e229f172b9d7?w=600&q=80',
      category: 'Placas de vídeo',
      brand: 'NVIDIA',
      store: 'KaBuM!',
      url: 'https://www.kabum.com.br/busca/rtx-4090',
      isBestSeller: false,
    ),
    Product(
      id: '2',
      name: 'GeForce RTX 4080 Super 16GB',
      description: 'Desempenho absurdo para 4K gaming e renderização profissional.',
      price: 7999,
      imageUrl: 'https://images.unsplash.com/photo-1591488320449-011701bb6704?w=600&q=80',
      category: 'Placas de vídeo',
      brand: 'NVIDIA',
      store: 'Pichau',
      url: 'https://www.pichau.com.br/busca?q=rtx+4080+super',
      isBestSeller: false,
    ),
    Product(
      id: '3',
      name: 'GeForce RTX 4070 Ti Super 16GB',
      description: 'Excelente para 1440p e 4K com DLSS 3 e Frame Generation.',
      price: 5299,
      imageUrl: 'https://images.unsplash.com/photo-1587202372775-e229f172b9d7?w=600&q=80',
      category: 'Placas de vídeo',
      brand: 'NVIDIA',
      store: 'KaBuM!',
      url: 'https://www.kabum.com.br/busca/rtx-4070-ti-super',
      isBestSeller: true,
    ),
    Product(
      id: '4',
      name: 'GeForce RTX 4070 Super 12GB',
      description: 'Melhor custo-benefício para 1440p com ray tracing e DLSS 3.',
      price: 3799,
      imageUrl: 'https://images.unsplash.com/photo-1591488320449-011701bb6704?w=600&q=80',
      category: 'Placas de vídeo',
      brand: 'NVIDIA',
      store: 'Amazon',
      url: 'https://www.amazon.com.br/s?k=rtx+4070+super',
      isBestSeller: true,
    ),
    Product(
      id: '5',
      name: 'Radeon RX 7900 XTX 24GB',
      description: 'Topo de linha AMD com 24GB GDDR6 para 4K e ray tracing nativo.',
      price: 7499,
      imageUrl: 'https://images.unsplash.com/photo-1517336714731-489689fd1ca8?w=600&q=80',
      category: 'Placas de vídeo',
      brand: 'AMD',
      store: 'Pichau',
      url: 'https://www.pichau.com.br/busca?q=rx+7900+xtx',
      isBestSeller: false,
    ),
    Product(
      id: '6',
      name: 'Radeon RX 7800 XT 16GB',
      description: 'Ótima opção para 1440p com 16GB VRAM e boa relação custo-benefício.',
      price: 2999,
      imageUrl: 'https://images.unsplash.com/photo-1517336714731-489689fd1ca8?w=600&q=80',
      category: 'Placas de vídeo',
      brand: 'AMD',
      store: 'Terabyte',
      url: 'https://www.terabyteshop.com.br/busca?str=rx+7800+xt',
      isBestSeller: true,
    ),
    // ── Processadores ─────────────────────────────────────────────────────────
    Product(
      id: '7',
      name: 'Intel Core i9-14900K 24-Core',
      description: 'Processador desktop topo de linha com 24 núcleos e boost de até 6 GHz.',
      price: 2899,
      imageUrl: 'https://images.unsplash.com/photo-1591799264318-7e6ef8ddb7ea?w=600&q=80',
      category: 'Processadores',
      brand: 'Intel',
      store: 'KaBuM!',
      url: 'https://www.kabum.com.br/busca/core-i9-14900k',
      isBestSeller: false,
    ),
    Product(
      id: '8',
      name: 'Intel Core i7-14700K 20-Core',
      description: '20 núcleos para gaming e criação de conteúdo com excelente desempenho.',
      price: 1999,
      imageUrl: 'https://images.unsplash.com/photo-1555617981-dac3880eac6e?w=600&q=80',
      category: 'Processadores',
      brand: 'Intel',
      store: 'Amazon',
      url: 'https://www.amazon.com.br/s?k=core+i7-14700k',
      isBestSeller: true,
    ),
    Product(
      id: '9',
      name: 'Intel Core i5-14600K 14-Core',
      description: 'Melhor custo-benefício Intel para gamers, 14 núcleos e boost de 5.3 GHz.',
      price: 1299,
      imageUrl: 'https://images.unsplash.com/photo-1591799264318-7e6ef8ddb7ea?w=600&q=80',
      category: 'Processadores',
      brand: 'Intel',
      store: 'Pichau',
      url: 'https://www.pichau.com.br/busca?q=core+i5-14600k',
      isBestSeller: true,
    ),
    Product(
      id: '10',
      name: 'AMD Ryzen 9 7950X 16-Core',
      description: '16 núcleos para workstations, streaming e criação 3D de alto nível.',
      price: 3199,
      imageUrl: 'https://images.unsplash.com/photo-1555617981-dac3880eac6e?w=600&q=80',
      category: 'Processadores',
      brand: 'AMD',
      store: 'KaBuM!',
      url: 'https://www.kabum.com.br/busca/ryzen-9-7950x',
      isBestSeller: false,
    ),
    Product(
      id: '11',
      name: 'AMD Ryzen 7 7800X3D 8-Core',
      description: 'O melhor processador para gaming com tecnologia 3D V-Cache da AMD.',
      price: 2099,
      imageUrl: 'https://images.unsplash.com/photo-1591799264318-7e6ef8ddb7ea?w=600&q=80',
      category: 'Processadores',
      brand: 'AMD',
      store: 'Terabyte',
      url: 'https://www.terabyteshop.com.br/busca?str=ryzen+7+7800x3d',
      isBestSeller: true,
    ),
    Product(
      id: '12',
      name: 'AMD Ryzen 5 7600X 6-Core',
      description: 'Excelente entrada no ecossistema AM5 com desempenho ágil para jogos.',
      price: 999,
      imageUrl: 'https://images.unsplash.com/photo-1555617981-dac3880eac6e?w=600&q=80',
      category: 'Processadores',
      brand: 'AMD',
      store: 'Amazon',
      url: 'https://www.amazon.com.br/s?k=ryzen+5+7600x',
      isBestSeller: true,
    ),
    // ── Notebooks ─────────────────────────────────────────────────────────────
    Product(
      id: '13',
      name: 'Dell XPS 15 9530 OLED 3.5K',
      description: 'Notebook premium com tela OLED 3.5K, Core i9-13900H e RTX 4060.',
      price: 9799,
      imageUrl: 'https://images.unsplash.com/photo-1496181133206-80ce9b88a853?w=600&q=80',
      category: 'Notebooks',
      brand: 'Dell',
      store: 'Amazon',
      url: 'https://www.amazon.com.br/s?k=dell+xps+15+9530',
      isBestSeller: false,
    ),
    Product(
      id: '14',
      name: 'Lenovo Legion 5 Pro QHD 165Hz',
      description: 'Notebook gamer com tela QHD 165Hz, Ryzen 7 7745HX e RTX 4070.',
      price: 7299,
      imageUrl: 'https://images.unsplash.com/photo-1593642632559-0c6d3fc62b89?w=600&q=80',
      category: 'Notebooks',
      brand: 'Lenovo',
      store: 'KaBuM!',
      url: 'https://www.kabum.com.br/busca/lenovo-legion-5-pro',
      isBestSeller: true,
    ),
    Product(
      id: '15',
      name: 'Asus ROG Strix G16 FHD 165Hz',
      description: 'Design agressivo com Core i9-13980HX, RTX 4070 e RGB avançado.',
      price: 6899,
      imageUrl: 'https://images.unsplash.com/photo-1588872657578-7efd1f1555ed?w=600&q=80',
      category: 'Notebooks',
      brand: 'Asus',
      store: 'Pichau',
      url: 'https://www.pichau.com.br/busca?q=asus+rog+strix+g16',
      isBestSeller: false,
    ),
    Product(
      id: '16',
      name: 'Acer Nitro 5 FHD 144Hz RTX 4060',
      description: 'Notebook gamer com ótimo custo-benefício, i5-13500H e RTX 4060.',
      price: 3499,
      imageUrl: 'https://images.unsplash.com/photo-1519389950473-47ba0277781c?w=600&q=80',
      category: 'Notebooks',
      brand: 'Acer',
      store: 'Amazon',
      url: 'https://www.amazon.com.br/s?k=acer+nitro+5+rtx+4060',
      isBestSeller: true,
    ),
    Product(
      id: '17',
      name: 'Lenovo ThinkPad X1 Carbon Gen 11',
      description: 'Ultra-leve, resistente e seguro para profissionais exigentes.',
      price: 8499,
      imageUrl: 'https://images.unsplash.com/photo-1496181133206-80ce9b88a853?w=600&q=80',
      category: 'Notebooks',
      brand: 'Lenovo',
      store: 'Terabyte',
      url: 'https://www.terabyteshop.com.br/busca?str=thinkpad+x1+carbon',
      isBestSeller: false,
    ),
    // ── Monitores ─────────────────────────────────────────────────────────────
    Product(
      id: '18',
      name: 'Asus ROG Swift PG27AQN 360Hz',
      description: 'Monitor IPS 1440p 360Hz com G-Sync Ultimate para e-sports de elite.',
      price: 5999,
      imageUrl: 'https://images.unsplash.com/photo-1527814050087-3793815479db?w=600&q=80',
      category: 'Monitores',
      brand: 'Asus',
      store: 'KaBuM!',
      url: 'https://www.kabum.com.br/busca/asus-rog-swift-pg27aqn',
      isBestSeller: false,
    ),
    Product(
      id: '19',
      name: 'LG UltraGear 27GP950 4K 160Hz',
      description: 'Monitor Nano IPS 4K com 160Hz, HDR600 e HDMI 2.1 para consoles.',
      price: 3299,
      imageUrl: 'https://images.unsplash.com/photo-1547394765-185e1e68f34e?w=600&q=80',
      category: 'Monitores',
      brand: 'LG',
      store: 'Amazon',
      url: 'https://www.amazon.com.br/s?k=lg+ultragear+27gp950',
      isBestSeller: true,
    ),
    Product(
      id: '20',
      name: 'Samsung Odyssey G7 32" QHD 240Hz',
      description: 'Monitor VA curvo 1000R com QHD 240Hz e DisplayHDR 600.',
      price: 2799,
      imageUrl: 'https://images.unsplash.com/photo-1527814050087-3793815479db?w=600&q=80',
      category: 'Monitores',
      brand: 'Samsung',
      store: 'Terabyte',
      url: 'https://www.terabyteshop.com.br/busca?str=samsung+odyssey+g7',
      isBestSeller: true,
    ),
    Product(
      id: '21',
      name: 'AOC AGON AG275QXN 27" 165Hz',
      description: 'Monitor IPS QHD 165Hz com AMD FreeSync Premium para gaming fluido.',
      price: 1299,
      imageUrl: 'https://images.unsplash.com/photo-1547394765-185e1e68f34e?w=600&q=80',
      category: 'Monitores',
      brand: 'AOC',
      store: 'Pichau',
      url: 'https://www.pichau.com.br/busca?q=aoc+agon+27+165hz',
      isBestSeller: true,
    ),
    // ── Placas-mãe ────────────────────────────────────────────────────────────
    Product(
      id: '22',
      name: 'ASUS ROG Maximus Z790 Apex',
      description: 'Placa-mãe flagship para i9-14900K com OC extremo e Wi-Fi 6E.',
      price: 4999,
      imageUrl: 'https://images.unsplash.com/photo-1562976540-1502c2145186?w=600&q=80',
      category: 'Placas-mãe',
      brand: 'Asus',
      store: 'KaBuM!',
      url: 'https://www.kabum.com.br/busca/asus-rog-maximus-z790',
      isBestSeller: false,
    ),
    Product(
      id: '23',
      name: 'ASUS ROG Strix B650E-F Gaming',
      description: 'Placa-mãe AMD AM5 com Wi-Fi 6E, PCIe 5.0 e suporte a DDR5.',
      price: 1899,
      imageUrl: 'https://images.unsplash.com/photo-1562976540-1502c2145186?w=600&q=80',
      category: 'Placas-mãe',
      brand: 'Asus',
      store: 'Amazon',
      url: 'https://www.amazon.com.br/s?k=asus+rog+strix+b650e',
      isBestSeller: true,
    ),
    Product(
      id: '24',
      name: 'MSI MAG B760M Mortar WiFi',
      description: 'Excelente placa-mãe micro-ATX para Intel 12ª/13ª/14ª gen com Wi-Fi.',
      price: 899,
      imageUrl: 'https://images.unsplash.com/photo-1562976540-1502c2145186?w=600&q=80',
      category: 'Placas-mãe',
      brand: 'MSI',
      store: 'Pichau',
      url: 'https://www.pichau.com.br/busca?q=msi+mag+b760m+mortar',
      isBestSeller: true,
    ),
    Product(
      id: '25',
      name: 'Gigabyte B650 AORUS Elite AX',
      description: 'Placa-mãe ATX para Ryzen 7000 com Wi-Fi 6E e PCIe 5.0.',
      price: 1499,
      imageUrl: 'https://images.unsplash.com/photo-1562976540-1502c2145186?w=600&q=80',
      category: 'Placas-mãe',
      brand: 'Gigabyte',
      store: 'Terabyte',
      url: 'https://www.terabyteshop.com.br/busca?str=gigabyte+b650+aorus+elite',
      isBestSeller: false,
    ),
    // ── Celular ───────────────────────────────────────────────────────────────
    Product(
      id: '26',
      name: 'Apple iPhone 15 Pro Max 256GB Titânio',
      description: 'Chip A17 Pro, câmera 48MP com zoom óptico 5x e tela Super Retina XDR 6.7".',
      price: 9299,
      imageUrl: 'https://images.unsplash.com/photo-1592750475338-74b7b21085ab?w=600&q=80',
      category: 'Celular',
      brand: 'Apple',
      store: 'Amazon',
      url: 'https://www.amazon.com.br/s?k=iphone+15+pro+max',
      isBestSeller: false,
    ),
    Product(
      id: '27',
      name: 'Apple iPhone 15 128GB',
      description: 'Chip A16 Bionic, Dynamic Island, câmera 48MP e USB-C.',
      price: 5499,
      imageUrl: 'https://images.unsplash.com/photo-1556656793-08538906a9f8?w=600&q=80',
      category: 'Celular',
      brand: 'Apple',
      store: 'KaBuM!',
      url: 'https://www.kabum.com.br/busca/iphone-15',
      isBestSeller: true,
    ),
    Product(
      id: '28',
      name: 'Samsung Galaxy S24 Ultra 256GB',
      description: 'Snapdragon 8 Gen 3, câmera 200MP, S Pen integrada e tela 6.8" QHD+.',
      price: 8499,
      imageUrl: 'https://images.unsplash.com/photo-1610945415295-d9bbf067e59c?w=600&q=80',
      category: 'Celular',
      brand: 'Samsung',
      store: 'Amazon',
      url: 'https://www.amazon.com.br/s?k=samsung+galaxy+s24+ultra',
      isBestSeller: true,
    ),
    Product(
      id: '29',
      name: 'Samsung Galaxy S24 128GB',
      description: 'Snapdragon 8 Gen 3, tela AMOLED 6.2" 120Hz e bateria de longa duração.',
      price: 4799,
      imageUrl: 'https://images.unsplash.com/photo-1610945415295-d9bbf067e59c?w=600&q=80',
      category: 'Celular',
      brand: 'Samsung',
      store: 'Pichau',
      url: 'https://www.pichau.com.br/busca?q=samsung+galaxy+s24',
      isBestSeller: true,
    ),
    Product(
      id: '30',
      name: 'Samsung Galaxy A55 5G 256GB',
      description: 'Tela Super AMOLED 6.6" 120Hz, câmera 50MP e design premium com 5G.',
      price: 2299,
      imageUrl: 'https://images.unsplash.com/photo-1511707171634-5f897ff02aa9?w=600&q=80',
      category: 'Celular',
      brand: 'Samsung',
      store: 'KaBuM!',
      url: 'https://www.kabum.com.br/busca/samsung-galaxy-a55',
      isBestSeller: true,
    ),
    Product(
      id: '31',
      name: 'Samsung Galaxy A35 5G 128GB',
      description: 'AMOLED 6.6" 120Hz, câmera tripla 50MP e bateria 5000mAh com 5G.',
      price: 1799,
      imageUrl: 'https://images.unsplash.com/photo-1511707171634-5f897ff02aa9?w=600&q=80',
      category: 'Celular',
      brand: 'Samsung',
      store: 'Amazon',
      url: 'https://www.amazon.com.br/s?k=samsung+galaxy+a35+5g',
      isBestSeller: true,
    ),
    Product(
      id: '32',
      name: 'Motorola Edge 50 Pro 256GB',
      description: 'Snapdragon 7s Gen 2, tela pOLED 6.7" 144Hz e carregamento 125W.',
      price: 2999,
      imageUrl: 'https://images.unsplash.com/photo-1580910051074-3eb694886505?w=600&q=80',
      category: 'Celular',
      brand: 'Motorola',
      store: 'Terabyte',
      url: 'https://www.terabyteshop.com.br/busca?str=motorola+edge+50+pro',
      isBestSeller: false,
    ),
    Product(
      id: '33',
      name: 'Motorola Moto G84 256GB',
      description: 'Tela pOLED 6.5" 120Hz, câmera 50MP OIS e bateria 5000mAh.',
      price: 1299,
      imageUrl: 'https://images.unsplash.com/photo-1580910051074-3eb694886505?w=600&q=80',
      category: 'Celular',
      brand: 'Motorola',
      store: 'Amazon',
      url: 'https://www.amazon.com.br/s?k=moto+g84',
      isBestSeller: true,
    ),
    Product(
      id: '34',
      name: 'Xiaomi 14 256GB',
      description: 'Snapdragon 8 Gen 3, câmera Leica tripla 50MP e tela AMOLED 6.36" 120Hz.',
      price: 4999,
      imageUrl: 'https://images.unsplash.com/photo-1592750475338-74b7b21085ab?w=600&q=80',
      category: 'Celular',
      brand: 'Xiaomi',
      store: 'Pichau',
      url: 'https://www.pichau.com.br/busca?q=xiaomi+14',
      isBestSeller: false,
    ),
    Product(
      id: '35',
      name: 'Xiaomi POCO X6 Pro 256GB',
      description: 'Dimensity 8300-Ultra, tela AMOLED 6.67" 144Hz e câmera 64MP.',
      price: 2199,
      imageUrl: 'https://images.unsplash.com/photo-1556656793-08538906a9f8?w=600&q=80',
      category: 'Celular',
      brand: 'Xiaomi',
      store: 'KaBuM!',
      url: 'https://www.kabum.com.br/busca/poco-x6-pro',
      isBestSeller: true,
    ),
  ];

  String _searchQuery = '';
  String _selectedCategory = 'Todos';
  SortMode _sortMode = SortMode.brandAZ;
  String _selectedBrand = '';

  String get searchQuery => _searchQuery;
  String get selectedCategory => _selectedCategory;
  SortMode get sortMode => _sortMode;
  String get selectedBrand => _selectedBrand;
  List<Product> get allProducts => List.unmodifiable(_allProducts);

  List<String> get categories {
    final cats = _allProducts.map((p) => p.category).toSet().toList()..sort();
    return ['Todos', ...cats];
  }

  List<String> get brands {
    final set = <String>{};
    for (final p in _allProducts) {
      if (_selectedCategory == 'Todos' || p.category == _selectedCategory) {
        set.add(p.brand);
      }
    }
    return set.toList()..sort();
  }

  List<Product> get products {
    var list = _allProducts.where((p) {
      final matchCat = _selectedCategory == 'Todos' || p.category == _selectedCategory;
      final matchSearch = _searchQuery.isEmpty ||
          p.name.toLowerCase().contains(_searchQuery.toLowerCase()) ||
          p.brand.toLowerCase().contains(_searchQuery.toLowerCase()) ||
          p.store.toLowerCase().contains(_searchQuery.toLowerCase());
      final matchBrand = _selectedBrand.isEmpty || p.brand == _selectedBrand;
      return matchCat && matchSearch && matchBrand;
    }).toList();

    switch (_sortMode) {
      case SortMode.relevance:
        list.sort((a, b) => (b.isBestSeller ? 1 : 0).compareTo(a.isBestSeller ? 1 : 0));
      case SortMode.brandAZ:
        list.sort((a, b) {
          final c = a.brand.compareTo(b.brand);
          return c != 0 ? c : a.price.compareTo(b.price);
        });
      case SortMode.priceAsc:
        list.sort((a, b) => a.price.compareTo(b.price));
      case SortMode.priceDesc:
        list.sort((a, b) => b.price.compareTo(a.price));
    }
    return list;
  }

  List<Product> get bestSellers =>
      _allProducts.where((p) => p.isBestSeller).toList();

  List<Product> get cheapest {
    final sorted = List<Product>.from(_allProducts)
      ..sort((a, b) => a.price.compareTo(b.price));
    return sorted.take(10).toList();
  }

  void setSearch(String query) {
    _searchQuery = query;
    notifyListeners();
  }

  void setCategory(String category) {
    _selectedCategory = category;
    _selectedBrand = '';
    notifyListeners();
  }

  void setSortMode(SortMode mode) {
    _sortMode = mode;
    notifyListeners();
  }

  void setBrand(String brand) {
    _selectedBrand = brand;
    notifyListeners();
  }

  void clearFilters() {
    _searchQuery = '';
    _selectedCategory = 'Todos';
    _selectedBrand = '';
    notifyListeners();
  }
}
