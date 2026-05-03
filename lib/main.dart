import 'package:flutter/material.dart';

void main() {
  runApp(const ShaastraQuickCommApp());
}

// --- DATA MODELS ---
class Product {
  final String id;
  final String name;
  final double price;
  final String description;
  final String icon; 
  Product(this.id, this.name, this.price, this.description, this.icon);
}

class CartItem {
  final Product product;
  int quantity;
  CartItem(this.product, this.quantity);
}

// --- MAIN APP (State Holder) ---
class ShaastraQuickCommApp extends StatefulWidget {
  const ShaastraQuickCommApp({super.key});

  @override
  State<ShaastraQuickCommApp> createState() => _ShaastraQuickCommAppState();
}

class _ShaastraQuickCommAppState extends State<ShaastraQuickCommApp> {
  // Zepto-style catalog with Tech/IITM themed items
  final List<Product> catalog = [
    Product('1', 'Arduino Uno R3', 850.0, 'Microcontroller board for quick prototyping.', '🔌'),
    Product('2', 'Soldering Kit', 450.0, 'Includes iron, wire, and flux.', '🔥'),
    Product('3', 'ESP32 WiFi Module', 350.0, 'Dual-core IoT dev board.', '📡'),
    Product('4', 'Jumper Wires (M/M)', 120.0, 'Bundle of 40 breadboard cables.', '🪢'),
    Product('5', 'Raspberry Pi 5', 8500.0, '8GB RAM microcomputer for heavy loads.', '🍓'),
    Product('6', 'Energy Drink (Red Bull)', 125.0, 'Fuel for late night CS2810 labs.', '⚡'),
    Product('7', 'Breadboard', 90.0, 'Solderless prototyping base.', '🥖'),
    Product('8', 'Shaastra Merch Tee', 499.0, 'Official 2026 cotton t-shirt.', '👕'),
  ];

  List<CartItem> cart = [];
  String searchQuery = '';

  void updateCart(Product product, int delta) {
    setState(() {
      final existingIndex = cart.indexWhere((item) => item.product.id == product.id);
      if (existingIndex >= 0) {
        cart[existingIndex].quantity += delta;
        if (cart[existingIndex].quantity <= 0) {
          cart.removeAt(existingIndex);
        }
      } else if (delta > 0) {
        cart.add(CartItem(product, delta));
      }
    });
  }

  int getQuantity(Product product) {
    final existingIndex = cart.indexWhere((item) => item.product.id == product.id);
    return existingIndex >= 0 ? cart[existingIndex].quantity : 0;
  }

  void clearCart() {
    setState(() {
      cart.clear();
    });
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        brightness: Brightness.dark,
        scaffoldBackgroundColor: Colors.black, // True black background
        primaryColor: const Color(0xFF4A148C), // Zepto/Tech Purple
        colorScheme: const ColorScheme.dark(
          primary: Color(0xFFB388FF), 
          secondary: Colors.cyanAccent, // Tech cyan accent
        ),
        fontFamily: 'sans-serif',
      ),
      home: QuickStoreScreen(
        catalog: catalog,
        cart: cart,
        onUpdateCart: updateCart,
        getQuantity: getQuantity,
        onClearCart: clearCart,
      ),
    );
  }
}

// --- MAIN SCREEN (Zepto-Style Interface) ---
class QuickStoreScreen extends StatefulWidget {
  final List<Product> catalog;
  final List<CartItem> cart;
  final Function(Product, int) onUpdateCart;
  final int Function(Product) getQuantity;
  final VoidCallback onClearCart;

  const QuickStoreScreen({
    super.key, required this.catalog, required this.cart,
    required this.onUpdateCart, required this.getQuantity, required this.onClearCart,
  });

  @override
  State<QuickStoreScreen> createState() => _QuickStoreScreenState();
}

class _QuickStoreScreenState extends State<QuickStoreScreen> {
  String searchQuery = '';

  @override
  Widget build(BuildContext context) {
    int totalItems = widget.cart.fold(0, (sum, item) => sum + item.quantity);
    double totalValue = widget.cart.fold(0, (sum, item) => sum + (item.product.price * item.quantity));

    // Instant Search Filtering
    final filteredCatalog = widget.catalog.where((p) => p.name.toLowerCase().contains(searchQuery.toLowerCase())).toList();

    return Scaffold(
      body: SafeArea(
        child: Stack(
          children: [
            // Subdued Tech Background Element
            Positioned(
              right: -50, top: 100,
              child: Opacity(
                opacity: 0.05,
                child: Transform.rotate(
                  angle: -0.2,
                  child: const Text('{ IITM : 2026 }', style: TextStyle(fontSize: 100, fontWeight: FontWeight.w900)),
                ),
              ),
            ),

            Column(
              children: [
                // 1. Header (Location & ETA)
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 20, 16, 10),
                  child: Row(
                    children: [
                      const Icon(Icons.location_on, color: Colors.cyanAccent, size: 28),
                      const SizedBox(width: 10),
                      const Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text('Delivery to CS Lab', style: TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold)),
                            Text('ETA: 10 Milliseconds ⚡', style: TextStyle(color: Color(0xFFB388FF), fontSize: 13, fontWeight: FontWeight.w600)),
                          ],
                        ),
                      ),
                      CircleAvatar(
                        backgroundColor: Colors.white10,
                        child: IconButton(
                          icon: const Icon(Icons.person, color: Colors.white),
                          onPressed: () {}, // Dummy profile
                        ),
                      )
                    ],
                  ),
                ),

                // 2. Search Bar
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                  child: TextField(
                    onChanged: (value) => setState(() => searchQuery = value),
                    style: const TextStyle(color: Colors.white),
                    decoration: InputDecoration(
                      hintText: 'Search for hardware, merch...',
                      hintStyle: const TextStyle(color: Colors.white38),
                      prefixIcon: const Icon(Icons.search, color: Colors.white54),
                      filled: true,
                      fillColor: const Color(0xFF1E1E1E),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(16),
                        borderSide: BorderSide.none,
                      ),
                    ),
                  ),
                ),

                // 3. Product List
                Expanded(
                  child: ListView.separated(
                    padding: const EdgeInsets.only(bottom: 100), // Space for floating cart
                    itemCount: filteredCatalog.length,
                    separatorBuilder: (context, index) => const Divider(color: Colors.white10, height: 1),
                    itemBuilder: (context, index) {
                      final product = filteredCatalog[index];
                      final qty = widget.getQuantity(product);

                      return Padding(
                        padding: const EdgeInsets.all(16),
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.center,
                          children: [
                            // Product Image/Icon Box
                            Container(
                              height: 70, width: 70,
                              decoration: BoxDecoration(
                                color: const Color(0xFF1E1E1E),
                                borderRadius: BorderRadius.circular(12),
                                border: Border.all(color: Colors.white10),
                              ),
                              child: Center(child: Text(product.icon, style: const TextStyle(fontSize: 40))),
                            ),
                            const SizedBox(width: 16),
                            // Details
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(product.name, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Colors.white)),
                                  const SizedBox(height: 4),
                                  Text(product.description, style: const TextStyle(fontSize: 12, color: Colors.white54), maxLines: 2, overflow: TextOverflow.ellipsis),
                                  const SizedBox(height: 8),
                                  Text('₹${product.price}', style: const TextStyle(fontSize: 15, fontWeight: FontWeight.bold, color: Colors.cyanAccent)),
                                ],
                              ),
                            ),
                            // Quick-Commerce Add/Remove Control
                            const SizedBox(width: 10),
                            AnimatedSwitcher(
                              duration: const Duration(milliseconds: 200),
                              child: qty == 0
                                  ? // Zepto style ADD button
                                    SizedBox(
                                      key: const ValueKey('add'),
                                      height: 36, width: 80,
                                      child: ElevatedButton(
                                        onPressed: () => widget.onUpdateCart(product, 1),
                                        style: ElevatedButton.styleFrom(
                                          backgroundColor: const Color(0xFF4A148C), // Deep Purple
                                          foregroundColor: Colors.white,
                                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                                          padding: EdgeInsets.zero,
                                        ),
                                        child: const Text('ADD', style: TextStyle(fontWeight: FontWeight.bold)),
                                      ),
                                    )
                                  : // Zepto style inline +/- controls
                                    Container(
                                      key: const ValueKey('controls'),
                                      height: 36, width: 90,
                                      decoration: BoxDecoration(
                                        color: const Color(0xFF4A148C),
                                        borderRadius: BorderRadius.circular(8),
                                      ),
                                      child: Row(
                                        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                                        children: [
                                          InkWell(
                                            onTap: () => widget.onUpdateCart(product, -1),
                                            child: const Padding(padding: EdgeInsets.all(4.0), child: Icon(Icons.remove, color: Colors.white, size: 18)),
                                          ),
                                          Text('$qty', style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 16)),
                                          InkWell(
                                            onTap: () => widget.onUpdateCart(product, 1),
                                            child: const Padding(padding: EdgeInsets.all(4.0), child: Icon(Icons.add, color: Colors.white, size: 18)),
                                          ),
                                        ],
                                      ),
                                    ),
                            ),
                          ],
                        ),
                      );
                    },
                  ),
                ),
              ],
            ),

            // 4. The Persistent Floating Cart Strip (Shows only if cart has items)
            if (totalItems > 0)
              Positioned(
                bottom: 20, left: 16, right: 16,
                child: GestureDetector(
                  onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => CheckoutScreen(
                    cart: widget.cart, onUpdateCart: widget.onUpdateCart, onClearCart: widget.onClearCart))),
                  child: Container(
                    height: 60,
                    decoration: BoxDecoration(
                      color: const Color(0xFFB388FF), // Light vibrant purple
                      borderRadius: BorderRadius.circular(16),
                      boxShadow: const [BoxShadow(color: Colors.black54, blurRadius: 10, offset: Offset(0, 5))],
                    ),
                    padding: const EdgeInsets.symmetric(horizontal: 20),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text('$totalItems ITEM${totalItems > 1 ? 'S' : ''}', style: const TextStyle(color: Colors.black54, fontSize: 11, fontWeight: FontWeight.bold)),
                            Text('₹$totalValue', style: const TextStyle(color: Colors.black, fontSize: 18, fontWeight: FontWeight.w900)),
                          ],
                        ),
                        const Row(
                          children: [
                            Text('View Cart', style: TextStyle(color: Colors.black, fontSize: 16, fontWeight: FontWeight.bold)),
                            SizedBox(width: 5),
                            Icon(Icons.arrow_forward_ios, color: Colors.black, size: 16),
                          ],
                        )
                      ],
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

// --- CART / CHECKOUT SCREEN ---
class CheckoutScreen extends StatefulWidget {
  final List<CartItem> cart;
  final Function(Product, int) onUpdateCart;
  final VoidCallback onClearCart;

  const CheckoutScreen({super.key, required this.cart, required this.onUpdateCart, required this.onClearCart});

  @override
  State<CheckoutScreen> createState() => _CheckoutScreenState();
}

class _CheckoutScreenState extends State<CheckoutScreen> {
  @override
  Widget build(BuildContext context) {
    double itemTotal = widget.cart.fold(0, (sum, item) => sum + (item.product.price * item.quantity));
    double deliveryFee = itemTotal > 500 ? 0 : 25; // Free delivery over 500
    double grandTotal = itemTotal + deliveryFee;

    return Scaffold(
      backgroundColor: const Color(0xFF121212), // Slightly off-black for contrast
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        title: const Text('Checkout', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
        iconTheme: const IconThemeData(color: Colors.white),
      ),
      body: widget.cart.isEmpty
          ? const Center(child: Text('Your cart is empty.', style: TextStyle(color: Colors.white54, fontSize: 18)))
          : Column(
              children: [
                Expanded(
                  child: ListView(
                    padding: const EdgeInsets.all(16),
                    children: [
                      // Items Section
                      Container(
                        decoration: BoxDecoration(color: const Color(0xFF1E1E1E), borderRadius: BorderRadius.circular(16)),
                        padding: const EdgeInsets.symmetric(vertical: 10),
                        child: ListView.separated(
                          shrinkWrap: true,
                          physics: const NeverScrollableScrollPhysics(),
                          itemCount: widget.cart.length,
                          separatorBuilder: (c, i) => const Divider(color: Colors.white10, height: 20),
                          itemBuilder: (context, index) {
                            final item = widget.cart[index];
                            return Padding(
                              padding: const EdgeInsets.symmetric(horizontal: 16),
                              child: Row(
                                children: [
                                  Text(item.product.icon, style: const TextStyle(fontSize: 24)),
                                  const SizedBox(width: 12),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      children: [
                                        Text(item.product.name, style: const TextStyle(color: Colors.white, fontSize: 14)),
                                        const SizedBox(height: 4),
                                        Text('₹${item.product.price}', style: const TextStyle(color: Colors.cyanAccent, fontSize: 13)),
                                      ],
                                    ),
                                  ),
                                  // Cart controls in checkout
                                  Container(
                                    height: 32, width: 80,
                                    decoration: BoxDecoration(color: const Color(0xFF4A148C), borderRadius: BorderRadius.circular(6)),
                                    child: Row(
                                      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                                      children: [
                                        InkWell(onTap: () { widget.onUpdateCart(item.product, -1); setState(() {}); }, child: const Icon(Icons.remove, color: Colors.white, size: 16)),
                                        Text('${item.quantity}', style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 14)),
                                        InkWell(onTap: () { widget.onUpdateCart(item.product, 1); setState(() {}); }, child: const Icon(Icons.add, color: Colors.white, size: 16)),
                                      ],
                                    ),
                                  )
                                ],
                              ),
                            );
                          },
                        ),
                      ),
                      const SizedBox(height: 20),

                      // Bill Details Section
                      const Text('Bill Details', style: TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.bold)),
                      const SizedBox(height: 10),
                      Container(
                        decoration: BoxDecoration(color: const Color(0xFF1E1E1E), borderRadius: BorderRadius.circular(16)),
                        padding: const EdgeInsets.all(16),
                        child: Column(
                          children: [
                            Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [const Text('Item Total', style: TextStyle(color: Colors.white70)), Text('₹$itemTotal', style: const TextStyle(color: Colors.white))]),
                            const SizedBox(height: 10),
                            Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [const Text('Delivery Fee', style: TextStyle(color: Colors.white70)), Text(deliveryFee == 0 ? 'FREE' : '₹$deliveryFee', style: TextStyle(color: deliveryFee == 0 ? Colors.greenAccent : Colors.white))]),
                            const Padding(padding: EdgeInsets.symmetric(vertical: 10), child: Divider(color: Colors.white10)),
                            Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [const Text('To Pay', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 16)), Text('₹$grandTotal', style: const TextStyle(color: Colors.cyanAccent, fontWeight: FontWeight.bold, fontSize: 18))]),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),

                // Pay Button Strip
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: const BoxDecoration(color: Color(0xFF1E1E1E), border: Border(top: BorderSide(color: Colors.white10))),
                  child: Row(
                    children: [
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text('PAY USING', style: TextStyle(color: Colors.white54, fontSize: 10)),
                          const SizedBox(height: 4),
                          Row(
                            children: [
                              Container(padding: const EdgeInsets.all(4), decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(4)), child: const Icon(Icons.account_balance_wallet, color: Colors.black, size: 16)),
                              const SizedBox(width: 8),
                              const Text('Shaastra Pay', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
                            ],
                          )
                        ],
                      ),
                      const Spacer(),
                      ElevatedButton(
                        onPressed: () {
                          // Standard checkout action
                          widget.onClearCart();
                          Navigator.pop(context);
                          ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Order Placed! Delivered in 10ms ⚡'), backgroundColor: Colors.green));
                        },
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFFB388FF),
                          foregroundColor: Colors.black,
                          padding: const EdgeInsets.symmetric(horizontal: 30, vertical: 15),
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                        ),
                        child: Text('Pay ₹$grandTotal', style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                      ),
                    ],
                  ),
                )
              ],
            ),
    );
  }
}