import 'dart:async';

import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';

import '../../models/product.dart';
import '../../providers/auth_provider.dart';
import '../../services/product_service.dart';
import 'product_detail_page.dart';
import 'cart_summary_bar.dart';

class CakeColors {
  static const background = Color(0xFFFFF9F5);
  static const primary = Color(0xFFB86F75);
  static const dark = Color(0xFF49332F);
  static const muted = Color(0xFF9B8580);
  static const pink = Color(0xFFF7E4E2);
  static const white = Colors.white;
}

class CustomerHomePage extends StatefulWidget {
  const CustomerHomePage({super.key});

  @override
  State<CustomerHomePage> createState() => _CustomerHomePageState();
}

class _CustomerHomePageState extends State<CustomerHomePage> {
  int _selectedIndex = 0;

  ProductService? _productService;
  final TextEditingController _searchController = TextEditingController();
  Timer? _searchDebounce;

  List<Product> _products = [];
  bool _isLoadingProducts = false;
  String? _productError;
  bool _productsInitialized = false;
  int _productRequestId = 0;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();

    if (!_productsInitialized) {
      _productsInitialized = true;
      _productService = context.read<ProductService>();
      _loadProducts();
    }
  }

  @override
  void dispose() {
    _searchDebounce?.cancel();
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _loadProducts({String? search}) async {
    final service = _productService;
    if (!mounted || service == null) return;

    final requestId = ++_productRequestId;

    setState(() {
      _isLoadingProducts = true;
      _productError = null;
    });

    try {
      final products = await service.getProducts(search: search);

      if (!mounted || requestId != _productRequestId) return;

      setState(() {
        _products = products;
        _isLoadingProducts = false;
      });
    } catch (error) {
      if (!mounted || requestId != _productRequestId) return;

      setState(() {
        _productError = 'Unable to load products. Please try again.';
        _isLoadingProducts = false;
      });
    }
  }

  void _onSearchChanged(String value) {
    _searchDebounce?.cancel();
    _searchDebounce = Timer(
      const Duration(milliseconds: 450),
      () => _loadProducts(search: value),
    );
  }

  Future<void> _logout(BuildContext context) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        backgroundColor: CakeColors.white,
        title: const Text('Sign Out?'),
        content: const Text('Are you sure you want to sign out?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            child: const Text('Sign Out'),
          ),
        ],
      ),
    );

    if (confirmed != true || !context.mounted) return;

    try {
      await context.read<AuthProvider>().logout();
    } catch (_) {
      if (!context.mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Unable to sign out. Please try again.')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<AuthProvider>(
      builder: (context, auth, child) {
        final user = auth.user;

        if (user == null) {
          return const Scaffold(
            backgroundColor: CakeColors.background,
            body: Center(
              child: CircularProgressIndicator(color: CakeColors.primary),
            ),
          );
        }

        return Scaffold(
          backgroundColor: CakeColors.background,
          body: SafeArea(
            bottom: false,
            child: IndexedStack(
              index: _selectedIndex,
              children: [
                _buildHome(user.name),
                _buildPlaceholder('Explore'),
                _buildPlaceholder('My Orders'),
                _buildPlaceholder('Profile'),
              ],
            ),
          ),
          bottomNavigationBar: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const CartSummaryBar(),
              _buildBottomNavigation(),
            ],
          ),
          floatingActionButton: null,
          appBar: null,
        );
      },
    );
  }

  Widget _buildHome(String name) {
    return RefreshIndicator(
      color: CakeColors.primary,
      onRefresh: () => _loadProducts(search: _searchController.text),
      child: CustomScrollView(
        physics: const AlwaysScrollableScrollPhysics(),
        slivers: [
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(22, 20, 22, 12),
            sliver: SliverToBoxAdapter(
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'GOOD DAY,',
                          style: TextStyle(
                            color: CakeColors.muted,
                            fontSize: 11,
                            letterSpacing: 2,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        const SizedBox(height: 5),
                        Text(
                          name,
                          style: const TextStyle(
                            color: CakeColors.dark,
                            fontSize: 23,
                            fontWeight: FontWeight.w800,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ],
                    ),
                  ),
                  _iconButton(Icons.notifications_none_rounded, () {}),
                  const SizedBox(width: 10),
                  _iconButton(Icons.logout_rounded, () => _logout(context)),
                ],
              ),
            ),
          ),
          SliverPadding(
            padding: const EdgeInsets.symmetric(horizontal: 22),
            sliver: SliverToBoxAdapter(child: _buildSearch()),
          ),
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(22, 24, 22, 0),
            sliver: SliverToBoxAdapter(child: _buildBanner()),
          ),
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(22, 30, 22, 15),
            sliver: SliverToBoxAdapter(
              child: _sectionTitle(
                'Available Cakes',
                '${_products.length} Products',
              ),
            ),
          ),
          _buildProductSliver(),
        ],
      ),
    );
  }

  Widget _buildSearch() {
    return Container(
      height: 54,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: CakeColors.dark.withValues(alpha: 0.04),
            blurRadius: 15,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: TextField(
        controller: _searchController,
        onChanged: _onSearchChanged,
        decoration: const InputDecoration(
          hintText: 'Search your favorite cake...',
          hintStyle: TextStyle(color: CakeColors.muted, fontSize: 13),
          prefixIcon: Icon(Icons.search_rounded, color: CakeColors.primary),
          border: InputBorder.none,
          contentPadding: EdgeInsets.symmetric(vertical: 17),
        ),
      ),
    );
  }

  Widget _buildBanner() {
    return Container(
      height: 185,
      decoration: BoxDecoration(
        color: const Color(0xFFF2DAD5),
        borderRadius: BorderRadius.circular(24),
      ),
      clipBehavior: Clip.antiAlias,
      child: Stack(
        children: [
          Positioned(
            right: -30,
            top: -30,
            child: Container(
              width: 190,
              height: 190,
              decoration: BoxDecoration(
                color: Colors.white.withValues(alpha: 0.25),
                shape: BoxShape.circle,
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(22),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Text(
                  'SPECIAL OFFER',
                  style: TextStyle(
                    color: CakeColors.primary,
                    fontWeight: FontWeight.w800,
                    letterSpacing: 2,
                    fontSize: 10,
                  ),
                ),
                const SizedBox(height: 10),
                const Text(
                  'Sweet moments,\nmade with love.',
                  style: TextStyle(
                    color: CakeColors.dark,
                    fontSize: 23,
                    fontWeight: FontWeight.w800,
                    height: 1.2,
                  ),
                ),
                const SizedBox(height: 13),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 14,
                    vertical: 8,
                  ),
                  decoration: BoxDecoration(
                    color: CakeColors.primary,
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: const Text(
                    'Explore Now',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 11,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ],
            ),
          ),
          const Positioned(
            right: 14,
            bottom: 20,
            child: Icon(
              Icons.cake_rounded,
              size: 105,
              color: Color(0xFFB86F75),
            ),
          ),
        ],
      ),
    );
  }

  Widget _sectionTitle(String title, String action) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          title,
          style: const TextStyle(
            color: CakeColors.dark,
            fontSize: 19,
            fontWeight: FontWeight.w800,
          ),
        ),
        Text(
          action,
          style: const TextStyle(
            color: CakeColors.primary,
            fontWeight: FontWeight.w700,
            fontSize: 12,
          ),
        ),
      ],
    );
  }

  Widget _buildProductSliver() {
    if (_isLoadingProducts && _products.isEmpty) {
      return const SliverFillRemaining(
        hasScrollBody: false,
        child: Center(
          child: CircularProgressIndicator(color: CakeColors.primary),
        ),
      );
    }

    if (_productError != null && _products.isEmpty) {
      return SliverFillRemaining(
        hasScrollBody: false,
        child: Center(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(
                  Icons.cloud_off_rounded,
                  size: 42,
                  color: CakeColors.muted,
                ),
                const SizedBox(height: 12),
                Text(
                  _productError!,
                  textAlign: TextAlign.center,
                  style: const TextStyle(color: CakeColors.dark),
                ),
                const SizedBox(height: 12),
                ElevatedButton(
                  onPressed: () =>
                      _loadProducts(search: _searchController.text),
                  child: const Text('Try Again'),
                ),
              ],
            ),
          ),
        ),
      );
    }

    if (_products.isEmpty) {
      return const SliverFillRemaining(
        hasScrollBody: false,
        child: Center(
          child: Text(
            'No cakes found.',
            style: TextStyle(color: CakeColors.muted),
          ),
        ),
      );
    }

    return SliverPadding(
      padding: const EdgeInsets.fromLTRB(22, 0, 22, 30),
      sliver: SliverGrid(
        delegate: SliverChildBuilderDelegate(
          (context, index) => _buildProductCard(_products[index]),
          childCount: _products.length,
        ),
        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: 2,
          crossAxisSpacing: 14,
          mainAxisSpacing: 16,
          childAspectRatio: 0.70,
        ),
      ),
    );
  }

  Widget _buildProductCard(Product product) {
    final priceFormatter = NumberFormat.currency(
      locale: 'id_ID',
      symbol: 'Rp ',
      decimalDigits: 0,
    );
    final isAvailable = product.stock > 0;
    final imageUrl = product.imageUrl;

    return InkWell(
      borderRadius: BorderRadius.circular(20),
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) => ProductDetailPage(product: product),
          ),
        );
      },
      child: Container(
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(20),
        ),
        clipBehavior: Clip.antiAlias,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: Container(
                width: double.infinity,
                color: CakeColors.pink,
                child: imageUrl != null && imageUrl.isNotEmpty
                    ? Image.network(
                        imageUrl,
                        width: double.infinity,
                        fit: BoxFit.cover,
                        errorBuilder: (context, error, stackTrace) {
                          return const Icon(
                            Icons.cake_rounded,
                            size: 65,
                            color: CakeColors.primary,
                          );
                        },
                      )
                    : const Center(
                        child: Icon(
                          Icons.cake_rounded,
                          size: 65,
                          color: CakeColors.primary,
                        ),
                      ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    product.name,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontWeight: FontWeight.w800,
                      color: CakeColors.dark,
                      fontSize: 13,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    product.description ?? 'No description available',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      color: CakeColors.muted,
                      fontSize: 10,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    priceFormatter.format(product.price),
                    style: const TextStyle(
                      color: CakeColors.primary,
                      fontWeight: FontWeight.w800,
                      fontSize: 12,
                    ),
                  ),
                  const SizedBox(height: 7),
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          isAvailable
                              ? 'Stock: ${product.stock}'
                              : 'Out of stock',
                          style: TextStyle(
                            fontSize: 10,
                            color: isAvailable ? CakeColors.muted : Colors.red,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                      Icon(
                        isAvailable
                            ? Icons.add_circle_rounded
                            : Icons.remove_circle_outline_rounded,
                        color: isAvailable
                            ? CakeColors.primary
                            : CakeColors.muted,
                        size: 23,
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildPlaceholder(String title) {
    return Center(
      child: Text(
        title,
        style: const TextStyle(
          fontSize: 24,
          fontWeight: FontWeight.bold,
          color: CakeColors.dark,
        ),
      ),
    );
  }

  Widget _iconButton(IconData icon, VoidCallback onPressed) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
      ),
      child: IconButton(
        onPressed: onPressed,
        icon: Icon(icon, color: CakeColors.dark, size: 21),
      ),
    );
  }

  Widget _buildBottomNavigation() {
    const items = [
      (Icons.home_rounded, 'Home'),
      (Icons.explore_outlined, 'Explore'),
      (Icons.receipt_long_outlined, 'Orders'),
      (Icons.person_outline_rounded, 'Profile'),
    ];

    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        boxShadow: [
          BoxShadow(
            color: CakeColors.dark.withValues(alpha: 0.06),
            blurRadius: 15,
            offset: const Offset(0, -4),
          ),
        ],
      ),
      child: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 8),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: List.generate(items.length, (index) {
              final selected = _selectedIndex == index;

              return InkWell(
                borderRadius: BorderRadius.circular(15),
                onTap: () {
                  setState(() {
                    _selectedIndex = index;
                  });
                },
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 13,
                    vertical: 7,
                  ),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        items[index].$1,
                        color: selected ? CakeColors.primary : CakeColors.muted,
                        size: 23,
                      ),
                      const SizedBox(height: 4),
                      Text(
                        items[index].$2,
                        style: TextStyle(
                          color: selected
                              ? CakeColors.primary
                              : CakeColors.muted,
                          fontSize: 10,
                          fontWeight: selected
                              ? FontWeight.bold
                              : FontWeight.normal,
                        ),
                      ),
                    ],
                  ),
                ),
              );
            }),
          ),
        ),
      ),
    );
  }
}
