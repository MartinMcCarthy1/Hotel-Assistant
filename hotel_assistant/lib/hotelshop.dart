
import 'package:material_ui/material_ui.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class ShopPage extends StatefulWidget {
  const ShopPage({super.key});

  @override
  State<ShopPage> createState() => _ShopPageState();
}

class _ShopPageState extends State<ShopPage> {
  static const Color darkBlue = Color(0xFF263B53);
  static const Color lightCream = Color(0xFFFFF4EE);
  static const Color cardBlue = Color(0xFFD7DCE8);
  static const Color white = Color(0xFFFFFFFF);
  static const Color bodyText = Color(0xFF465568);
  static const Color mutedText = Color(0xFF536174);

  final List<ShopProduct> _products = [
    ShopProduct(
      name: 'Bath Salts',
      description: 'Relaxing bath salts for a peaceful soak.',
      price: 12.00,
    ),
    ShopProduct(
      name: 'Handmade Soap',
      description: 'A gentle soap for everyday use.',
      price: 8.00,
    ),
    ShopProduct(
      name: 'Body Lotion',
      description: 'Soft and moisturising body lotion.',
      price: 14.00,
    ),
    ShopProduct(
      name: 'Hotel Slippers',
      description: 'Comfortable slippers to take home.',
      price: 10.00,
    ),
    ShopProduct(
      name: 'Scented Candle',
      description: 'A calming scent for your home.',
      price: 16.00,
    ),
  ];

  final Map<String, int> _basket = {};

  bool _showCart = false;
  bool _isCheckingOut = false;

  void _addToBasket(ShopProduct product) {
    setState(() {
      _basket[product.name] = (_basket[product.name] ?? 0) + 1;
    });

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('${product.name} added to your basket'),
        duration: const Duration(seconds: 1),
      ),
    );
  }

  double _getTotal() {
    double total = 0;

    for (final product in _products) {
      final quantity = _basket[product.name] ?? 0;
      total += product.price * quantity;
    }

    return total;
  }

  int _getItemCount() {
    int count = 0;

    for (final quantity in _basket.values) {
      count += quantity;
    }

    return count;
  }

  Future<void> _checkout() async {
    if (_basket.isEmpty || _isCheckingOut) return;

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) {
        return AlertDialog(
          backgroundColor: white,
          title: const Text(
            'Confirm your order',
            style: TextStyle(color: darkBlue),
          ),
          content: Text(
            'Your total is €${_getTotal().toStringAsFixed(2)}.\n\n'
            'This is a mock checkout. No payment will be taken.',
            style: const TextStyle(
              color: bodyText,
              height: 1.5,
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context, false),
              child: const Text(
                'Cancel',
                style: TextStyle(color: bodyText),
              ),
            ),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: darkBlue,
                foregroundColor: white,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(5),
                ),
              ),
              onPressed: () => Navigator.pop(context, true),
              child: const Text('Place order'),
            ),
          ],
        );
      },
    );

    if (confirmed != true || !mounted) return;

    setState(() {
      _isCheckingOut = true;
    });

    try {
      final orderItems = _basket.entries.map((entry) {
        final product = _products.firstWhere(
          (item) => item.name == entry.key,
        );

        return {
          'productName': product.name,
          'description': product.description,
          'unitPrice': product.price,
          'quantity': entry.value,
          'subtotal': product.price * entry.value,
        };
      }).toList();

      await FirebaseFirestore.instance.collection('orders').add({
        'items': orderItems,
        'total': _getTotal(),
        'currency': 'EUR',
        'itemCount': _getItemCount(),
        'status': 'Pending',
        'createdAt': FieldValue.serverTimestamp(),
      });

      if (!mounted) return;

      setState(() {
        _basket.clear();
        _showCart = false;
        _isCheckingOut = false;
      });

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Your order has been saved successfully!'),
          duration: Duration(seconds: 3),
        ),
      );
    } catch (error) {
      if (!mounted) return;

      setState(() {
        _isCheckingOut = false;
      });

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Could not save your order: $error'),
          duration: const Duration(seconds: 5),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      color: lightCream,
      child: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: _showCart ? _buildCart() : _buildShop(),
        ),
      ),
    );
  }

  Widget _buildShop() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Hotel Shop',
          style: TextStyle(
            fontSize: 24,
            fontWeight: FontWeight.bold,
            color: darkBlue,
          ),
        ),
        const SizedBox(height: 4),
        const Text(
          'A few little things to make your stay special.',
          style: TextStyle(
            color: bodyText,
            fontSize: 14,
          ),
        ),
        const SizedBox(height: 16),
        Expanded(
          child: ListView.separated(
            itemCount: _products.length,
            separatorBuilder: (context, index) =>
                const SizedBox(height: 8),
            itemBuilder: (context, index) {
              final product = _products[index];

              return Card(
                color: white,
                elevation: 0,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(5),
                  side: const BorderSide(color: cardBlue),
                ),
                child: Padding(
                  padding: const EdgeInsets.all(14),
                  child: Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              product.name,
                              style: const TextStyle(
                                color: darkBlue,
                                fontSize: 16,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              product.description,
                              style: const TextStyle(
                                color: bodyText,
                                fontSize: 12,
                              ),
                            ),
                            const SizedBox(height: 8),
                            Text(
                              '€${product.price.toStringAsFixed(2)}',
                              style: const TextStyle(
                                color: darkBlue,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 8),
                      ElevatedButton(
                        onPressed: () => _addToBasket(product),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: darkBlue,
                          foregroundColor: white,
                          padding: const EdgeInsets.symmetric(
                            horizontal: 16,
                          ),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(5),
                          ),
                        ),
                        child: const Text('Add'),
                      ),
                    ],
                  ),
                ),
              );
            },
          ),
        ),
        const SizedBox(height: 12),
        SizedBox(
          width: double.infinity,
          child: ElevatedButton.icon(
            onPressed: () {
              setState(() {
                _showCart = true;
              });
            },
            icon: const Icon(Icons.shopping_basket_outlined),
            label: Text('VIEW CART (${_getItemCount()})'),
            style: ElevatedButton.styleFrom(
              backgroundColor: darkBlue,
              foregroundColor: white,
              padding: const EdgeInsets.symmetric(vertical: 15),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(5),
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildCart() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            IconButton(
              onPressed: () {
                setState(() {
                  _showCart = false;
                });
              },
              icon: const Icon(Icons.arrow_back),
              color: darkBlue,
            ),
            const Text(
              'Your Basket',
              style: TextStyle(
                color: darkBlue,
                fontSize: 24,
                fontWeight: FontWeight.bold,
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        Expanded(
          child: _basket.isEmpty
              ? const Center(
                  child: Text(
                    'Your basket is empty.',
                    style: TextStyle(
                      color: bodyText,
                      fontSize: 15,
                    ),
                  ),
                )
              : ListView(
                  children: [
                    ..._basket.entries.map((entry) {
                      final product = _products.firstWhere(
                        (item) => item.name == entry.key,
                      );

                      return Card(
                        color: white,
                        elevation: 0,
                        margin: const EdgeInsets.only(bottom: 10),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(5),
                          side: const BorderSide(color: cardBlue),
                        ),
                        child: Padding(
                          padding: const EdgeInsets.all(14),
                          child: Row(
                            children: [
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      product.name,
                                      style: const TextStyle(
                                        color: darkBlue,
                                        fontSize: 14,
                                        fontWeight: FontWeight.w600,
                                      ),
                                    ),
                                    const SizedBox(height: 5),
                                    Text(
                                      '${entry.value} x €${product.price.toStringAsFixed(2)}',
                                      style: const TextStyle(
                                        color: bodyText,
                                        fontSize: 13,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              Text(
                                '€${(product.price * entry.value).toStringAsFixed(2)}',
                                style: const TextStyle(
                                  color: darkBlue,
                                  fontWeight: FontWeight.bold,
                                  fontSize: 15,
                                ),
                              ),
                            ],
                          ),
                        ),
                      );
                    }),
                  ],
                ),
        ),
        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: cardBlue,
            borderRadius: BorderRadius.circular(5),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'Total (${_getItemCount()} items)',
                    style: const TextStyle(
                      color: darkBlue,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  Text(
                    '€${_getTotal().toStringAsFixed(2)}',
                    style: const TextStyle(
                      color: darkBlue,
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 14),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: _basket.isEmpty || _isCheckingOut
                      ? null
                      : _checkout,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: darkBlue,
                    foregroundColor: white,
                    disabledBackgroundColor: mutedText,
                    disabledForegroundColor: white,
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(5),
                    ),
                  ),
                  child: _isCheckingOut
                      ? const SizedBox(
                          height: 20,
                          width: 20,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            color: white,
                          ),
                        )
                      : const Text(
                          'CHECKOUT',
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                            letterSpacing: 1,
                          ),
                        ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class ShopProduct {
  final String name;
  final String description;
  final double price;

  const ShopProduct({
    required this.name,
    required this.description,
    required this.price,
  });
}
