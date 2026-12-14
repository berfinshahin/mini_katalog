import 'dart:convert';

import 'package:flutter/material.dart';

void main() => runApp(const MyApp());

// ---------- MODEL ----------
class Product {
  final int id;
  final String title;
  final String subtitle;
  final String description;
  final double price;
  final String image;

  Product({
    required this.id,
    required this.title,
    required this.subtitle,
    required this.description,
    required this.price,
    required this.image,
  });

  factory Product.fromJson(Map<String, dynamic> json) => Product(
    id: json['id'],
    title: json['title'],
    subtitle: json['subtitle'],
    description: json['description'],
    price: (json['price'] as num).toDouble(),
    image: json['image'],
  );

  Map<String, dynamic> toJson() => {
    'id': id,
    'title': title,
    'subtitle': subtitle,
    'description': description,
    'price': price,
    'image': image,
  };
}

// ---------- JSON SİMÜLASYONU ----------
const String productsJson = '''
[
  {"id":1,"title":"AirPods Pro","subtitle":"Adaptive audio","description":"Active noise cancellation and adaptive audio in a compact case.","price":249,"image":"https://picsum.photos/seed/airpods/400/400"},
  {"id":2,"title":"AirPods Max","subtitle":"Sound focused","description":"High-fidelity over-ear headphones with spatial audio.","price":549,"image":"https://picsum.photos/seed/airmax/400/400"},
  {"id":3,"title":"HomePod","subtitle":"Profound sound","description":"A powerful speaker with room-sensing technology.","price":299,"image":"https://picsum.photos/seed/homepod/400/400"},
  {"id":4,"title":"HomePod Mini","subtitle":"Color pop","description":"Jam-packed with innovation, delivering big sound from a small speaker.","price":99,"image":"https://picsum.photos/seed/homemini/400/400"},
  {"id":5,"title":"iPad Air","subtitle":"Light. Bright. Full of might.","description":"A thin and light tablet with a powerful chip.","price":599,"image":"https://picsum.photos/seed/ipadair/400/400"},
  {"id":6,"title":"MacBook Pro 14","subtitle":"Pro in the max","description":"A professional laptop with a brilliant display.","price":1599,"image":"https://picsum.photos/seed/macbook/400/400"}
]
''';

// ---------- SEPET (basit state) ----------
final List<Product> cart = [];

// ---------- UYGULAMA ----------
class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Mini Katalog',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.black),
        useMaterial3: true,
      ),
      initialRoute: '/',
      routes: {
        '/': (context) => const HomePage(),
        '/detail': (context) => const DetailPage(),
        '/cart': (context) => const CartPage(),
      },
    );
  }
}

Widget productImage(String url, {double? height}) {
  return Image.network(
    url,
    height: height,
    width: double.infinity,
    fit: BoxFit.cover,
    errorBuilder: (context, error, stack) => Container(
      height: height,
      color: Colors.grey.shade200,
      child: const Center(child: Icon(Icons.image_not_supported)),
    ),
  );
}

// ---------- ANA SAYFA ----------
class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  final List<Product> products = (jsonDecode(productsJson) as List)
      .map((e) => Product.fromJson(e as Map<String, dynamic>))
      .toList();
  String query = '';

  @override
  Widget build(BuildContext context) {
    final filtered = products
        .where((p) => p.title.toLowerCase().contains(query.toLowerCase()))
        .toList();

    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Discover',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        actions: [
          IconButton(
            onPressed: () => Navigator.pushNamed(
              context,
              '/cart',
            ).then((_) => setState(() {})),
            icon: Badge(
              isLabelVisible: cart.isNotEmpty,
              label: Text('${cart.length}'),
              child: const Icon(Icons.shopping_bag_outlined),
            ),
          ),
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16),
        child: Column(
          children: [
            TextField(
              onChanged: (v) => setState(() => query = v),
              decoration: InputDecoration(
                hintText: 'Search products',
                prefixIcon: const Icon(Icons.search),
                filled: true,
                fillColor: Colors.grey.shade100,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: BorderSide.none,
                ),
              ),
            ),
            const SizedBox(height: 12),
            Container(
              height: 80,
              width: double.infinity,
              decoration: BoxDecoration(
                color: Colors.amber.shade100,
                borderRadius: BorderRadius.circular(12),
              ),
              child: const Center(
                child: Text(
                  'GIFT STORE',
                  style: TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.bold,
                    color: Colors.indigo,
                  ),
                ),
              ),
            ),
            const SizedBox(height: 12),
            Expanded(
              child: GridView.builder(
                itemCount: filtered.length,
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 2,
                  crossAxisSpacing: 12,
                  mainAxisSpacing: 12,
                  childAspectRatio: 0.72,
                ),
                itemBuilder: (context, i) {
                  final p = filtered[i];
                  return GestureDetector(
                    onTap: () => Navigator.pushNamed(
                      context,
                      '/detail',
                      arguments: p,
                    ).then((_) => setState(() {})),
                    child: Card(
                      clipBehavior: Clip.antiAlias,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Expanded(child: productImage(p.image)),
                          Padding(
                            padding: const EdgeInsets.all(8),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  p.title,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: const TextStyle(
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                                Text(
                                  p.subtitle,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: const TextStyle(
                                    fontSize: 12,
                                    color: Colors.grey,
                                  ),
                                ),
                                Text(
                                  '\$${p.price.toStringAsFixed(0)}',
                                  style: const TextStyle(
                                    color: Colors.blue,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ---------- DETAY SAYFASI (Route Arguments) ----------
class DetailPage extends StatelessWidget {
  const DetailPage({super.key});

  @override
  Widget build(BuildContext context) {
    final p = ModalRoute.of(context)!.settings.arguments as Product;

    return Scaffold(
      appBar: AppBar(title: const Text('Back')),
      body: ListView(
        children: [
          productImage(p.image, height: 280),
          Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  p.title,
                  style: const TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                Text(p.subtitle, style: const TextStyle(color: Colors.grey)),
                const SizedBox(height: 8),
                Text(
                  '\$${p.price.toStringAsFixed(0)}',
                  style: const TextStyle(
                    fontSize: 20,
                    color: Colors.blue,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 16),
                const Text(
                  'Description',
                  style: TextStyle(fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 4),
                Text(p.description),
                const SizedBox(height: 24),
                SizedBox(
                  width: double.infinity,
                  child: FilledButton(
                    onPressed: () {
                      cart.add(p);
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(content: Text('${p.title} sepete eklendi')),
                      );
                    },
                    child: const Text('Add to cart'),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

// ---------- SEPET SAYFASI ----------
class CartPage extends StatefulWidget {
  const CartPage({super.key});

  @override
  State<CartPage> createState() => _CartPageState();
}

class _CartPageState extends State<CartPage> {
  @override
  Widget build(BuildContext context) {
    final total = cart.fold<double>(0, (sum, p) => sum + p.price);

    return Scaffold(
      appBar: AppBar(title: const Text('Cart')),
      body: cart.isEmpty
          ? const Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    Icons.shopping_cart_outlined,
                    size: 64,
                    color: Colors.grey,
                  ),
                  SizedBox(height: 8),
                  Text('Your cart is empty'),
                ],
              ),
            )
          : ListView.builder(
              itemCount: cart.length,
              itemBuilder: (context, i) {
                final p = cart[i];
                return ListTile(
                  leading: SizedBox(
                    width: 56,
                    height: 56,
                    child: productImage(p.image),
                  ),
                  title: Text(p.title),
                  subtitle: Text('\$${p.price.toStringAsFixed(0)}'),
                  trailing: IconButton(
                    icon: const Icon(Icons.remove_circle_outline),
                    onPressed: () => setState(() => cart.removeAt(i)),
                  ),
                );
              },
            ),
      bottomNavigationBar: Padding(
        padding: const EdgeInsets.all(16),
        child: FilledButton(
          onPressed: () {},
          child: Text('Checkout  (\$${total.toStringAsFixed(0)})'),
        ),
      ),
    );
  }
}
