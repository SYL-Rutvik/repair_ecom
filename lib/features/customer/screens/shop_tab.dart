import 'package:flutter/material.dart';

class ShopTab extends StatelessWidget {
  const ShopTab({super.key});

  // Mock data for accessories
  final List<Map<String, dynamic>> products = const [
    {
      "name": "HP Black Ink",
      "price": "15.00",
      "image": Icons.print,
      "category": "Ink",
    },
    {
      "name": "Logitech Mouse",
      "price": "25.00",
      "image": Icons.mouse,
      "category": "Peripherals",
    },
    {
      "name": "Laptop RAM 8GB",
      "price": "45.00",
      "image": Icons.memory,
      "category": "Hardware",
    },
    {
      "name": "HDMI Cable 2m",
      "price": "10.00",
      "image": Icons.settings_input_hdmi,
      "category": "Cables",
    },
    {
      "name": "Laptop Charger",
      "price": "35.00",
      "image": Icons.power,
      "category": "Power",
    },
    {
      "name": "USB-C Hub",
      "price": "30.00",
      "image": Icons.usb,
      "category": "Cables",
    },
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey[50],
      body: CustomScrollView(
        slivers: [
          // 1. Modern Search Header
          SliverAppBar.medium(
            floating: true,
            title: const Text(
              "Accessories Shop",
              style: TextStyle(fontWeight: FontWeight.bold),
            ),
            bottom: PreferredSize(
              preferredSize: const Size.fromHeight(60),
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 8,
                ),
                child: SearchBar(
                  leading: const Icon(Icons.search),
                  hintText: "Search parts, ink, cables...",
                  elevation: WidgetStateProperty.all(0),
                  backgroundColor: WidgetStateProperty.all(Colors.grey[200]),
                ),
              ),
            ),
          ),

          // 2. Product Grid
          SliverPadding(
            padding: const EdgeInsets.all(16),
            sliver: SliverGrid(
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 2,
                mainAxisSpacing: 16,
                crossAxisSpacing: 16,
                childAspectRatio: 0.75,
              ),
              delegate: SliverChildBuilderDelegate((context, index) {
                final product = products[index];
                return _buildProductCard(context, product);
              }, childCount: products.length),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildProductCard(BuildContext context, Map<String, dynamic> product) {
    return Card(
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(20),
        side: BorderSide(color: Colors.grey.shade200),
      ),
      color: Colors.white,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Image / Icon Section
          Expanded(
            child: Container(
              width: double.infinity,
              decoration: BoxDecoration(
                color: Colors.blue.shade50,
                borderRadius: const BorderRadius.vertical(
                  top: Radius.circular(20),
                ),
              ),
              child: Icon(
                product['image'],
                size: 50,
                color: Colors.blue.shade800,
              ),
            ),
          ),

          // Details Section
          Padding(
            padding: const EdgeInsets.all(12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  product['name'],
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 14,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                Text(
                  product['category'],
                  style: TextStyle(color: Colors.grey.shade600, fontSize: 12),
                ),
                const SizedBox(height: 8),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      "\$${product['price']}",
                      style: TextStyle(
                        fontWeight: FontWeight.w900,
                        color: Colors.blue.shade900,
                        fontSize: 16,
                      ),
                    ),
                    IconButton.filledTonal(
                      onPressed: () {
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            content: Text("${product['name']} added to cart"),
                          ),
                        );
                      },
                      icon: const Icon(Icons.add_shopping_cart, size: 18),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
