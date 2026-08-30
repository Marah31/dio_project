import 'dart:developer' as developer;
import 'package:dio/dio.dart';
import 'package:dio_project/l10n/app_localizations.dart';
import 'package:dio_project/state/app_settings_notifier.dart';
import 'package:dio_project/state/auth_notifier.dart';
import 'package:dio_project/state/auth_provider.dart';
import 'package:dio_project/state/page_state.dart';
import 'package:dio_project/state/product_provider.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'dart:async';

class ProductUI extends ConsumerStatefulWidget {
  const ProductUI({super.key});
  @override
  ConsumerState<ProductUI> createState() => _ProductUIState();
}

class _ProductUIState extends ConsumerState<ProductUI> {
  final ScrollController _scrollController = ScrollController();
  Timer? _debounce;
  CancelToken? cancelToken;

  @override
  void initState() {
    super.initState();
    _scrollController.addListener(_onScroll);
  }

  void _onScroll() {
    if (!_scrollController.hasClients) return;
    final hasMore = ref.read(pageProvider.select((s) => s.hasMore));
    if (!hasMore) return;

    if (_scrollController.position.pixels >=
        _scrollController.position.maxScrollExtent - 200) {
      ref.read(pageProvider.notifier).fetchNextPage(cancelToken);
    }
  }

  void _onSearchChanged(String query) {
    if (_debounce?.isActive ?? false) _debounce!.cancel();

    _debounce = Timer(const Duration(milliseconds: 400), () {
      ref.read(pageProvider.notifier).searchProducts(query, cancelToken);
    });
  }

  @override
  void dispose() {
    _scrollController.dispose();
    _debounce?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    final productIds = ref.watch(
      pageProvider.select((s) => s.products.map((p) => p.id).toList()),
    );
    final isLoadingMore = ref.watch(
      pageProvider.select((s) => s.isLoadingMore),
    );
    final lastSession = ref.watch(appSettingsProvider.select((s) => s.lastSession));

    return Scaffold(
      backgroundColor:theme.scaffoldBackgroundColor,
      appBar: AppBar(
        titleSpacing: 16,
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              l10n.deliveringTo,
              style: theme.textTheme.labelSmall?.copyWith(
                color: theme.brightness == Brightness.dark
                    ? Colors.grey.shade400
                    : Colors.grey.shade600,
              ),
            ),
            Row(
              children: [
                Text(
                  l10n.deliveryAddress,
                  style: theme.textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const Icon(Icons.keyboard_arrow_down, size: 20),
              ],
            ),
          ],
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.language),
            onPressed: () {
              ref.read(localeProvider.notifier).toggleLanguage();
            },
            tooltip: 'Toggle Language',
          ),
          IconButton(
            icon: Icon(
              theme.brightness == Brightness.dark
                  ? Icons.light_mode
                  : Icons.dark_mode,
            ),
            onPressed: () {
              ref.read(themeModeProvider.notifier).toggleTheme();
            },
            tooltip: 'Toggle Theme',
          ),
          IconButton(
            icon: const Icon(Icons.logout),
            onPressed: () {
              ref.read(authControllerProvider.notifier).logout();
            },
          ),
        ],
        elevation: 0,
        centerTitle: false,
      ),
      body: SafeArea(
        child: Column(
          children: [
            Text(
              lastSession != null 
                ? 'Welcome back! Last seen: ${lastSession.hour}:${lastSession.minute}'
                : 'Welcome to your first session!',
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              child: Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 4,
                ),
                decoration: BoxDecoration(
                  color: colorScheme.surface,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(
                    color: theme.brightness == Brightness.dark
                        ? Colors.grey.shade800
                        : Colors.grey.shade300,
                  ),
                ),
                child: TextField(
                  onChanged: _onSearchChanged,
                  style: TextStyle(color: colorScheme.onSurface),
                  decoration: InputDecoration(
                    hintText: l10n.searchPlaceholder,
                    hintStyle: TextStyle(
                      color: theme.brightness == Brightness.dark
                          ? Colors.grey.shade500
                          : Colors.grey.shade600,
                    ),
                    border: InputBorder.none,
                    prefixIcon: const Icon(Icons.search, color: Colors.grey),
                  ),
                ),
              ),
            ),
            const SizedBox(height: 8),
            Expanded(child: _buildBody(productIds, isLoadingMore)),
            ElevatedButton(
              onPressed: () {
                testConcurrent401s(ref);
              },
              child: const Text('Test concurrency case'),
            ),
            Consumer(
              builder: (context, ref, child) {
                final forceFailure = ref.watch(
                  pageProvider.select((s) => s.forceFavoriteFailure),
                );

                return Container(
                  margin: const EdgeInsets.symmetric(vertical: 12),
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 6,
                  ),
                  decoration: BoxDecoration(
                    color: colorScheme.surface,
                    borderRadius: BorderRadius.circular(30),
                    border: Border.all(
                      color: forceFailure
                          ? Colors.red.shade200
                          : (theme.brightness == Brightness.dark
                                ? Colors.grey.shade800
                                : Colors.grey.shade300),
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withValues(alpha: 0.04),
                        blurRadius: 8,
                        offset: const Offset(0, 2),
                      ),
                    ],
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        forceFailure
                            ? Icons.error_outline
                            : Icons.check_circle_outline,
                        size: 18,
                        color: forceFailure
                            ? Colors.red.shade400
                            : Colors.green.shade600,
                      ),
                      const SizedBox(width: 8),
                      Text(
                        forceFailure
                            ? 'Test Mode: Error Rollback'
                            : 'Test Mode: Normal',
                        style: TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w300,
                          color: forceFailure
                              ? Colors.red.shade400
                              : colorScheme.onSurface,
                        ),
                      ),
                      const SizedBox(width: 8),
                      Transform.scale(
                        scale: 0.8,
                        child: Switch.adaptive(
                          value: forceFailure,
                          activeColor: Colors.red.shade600,
                          activeTrackColor: Colors.red.shade100,
                          onChanged: (_) {
                            ref
                                .read(pageProvider.notifier)
                                .toggleForceFavoriteFailure();
                          },
                        ),
                      ),
                    ],
                  ),
                );
              },
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildBody(List<int> productIds, bool isLoadingMore) {
    if (productIds.isEmpty && isLoadingMore) {
      return const Center(child: CircularProgressIndicator(strokeWidth: 3));
    }

    if (productIds.isEmpty) {
      return const _EmptyState();
    }
    return ListView.separated(
      controller: _scrollController,
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
      itemCount: productIds.length + (isLoadingMore ? 1 : 0),
      separatorBuilder: (_, __) => const SizedBox(height: 12),
      itemBuilder: (context, index) {
        if (index == productIds.length) {
          return const Padding(
            padding: EdgeInsets.symmetric(vertical: 16.0),
            child: Center(child: CircularProgressIndicator(strokeWidth: 3)),
          );
        }

        final id = productIds[index];
        return _ProductCard(key: ValueKey(id), productId: id);
      },
    );
  }
}

class _ProductCard extends ConsumerWidget {
  final int productId;
  const _ProductCard({super.key, required this.productId});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    final product = ref.watch(
      pageProvider.select(
        (s) => s.products.firstWhere((p) => p.id == productId),
      ),
    );
    return Material(
      color: colorScheme.surface,
      borderRadius: BorderRadius.circular(16),
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: () {},
        child: Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(16),
            border: Border.all(
              color: theme.brightness == Brightness.dark
                  ? Colors.grey.shade800
                  : Colors.transparent,
            ),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.04),
                blurRadius: 10,
                offset: const Offset(0, 3),
              ),
            ],
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 64,
                height: 64,
                decoration: BoxDecoration(
                  color: theme.brightness == Brightness.dark
                      ? const Color(0xFF2A2A2A)
                      : const Color(0xFFEFEFF5),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: _buildProductImage(product.image),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      product.name,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w600,
                        color: colorScheme.onSurface,
                      ),
                    ),
                    const SizedBox(height: 6),
                    _CategoryChip(label: product.categoryName),
                    const SizedBox(height: 8),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text(
                    '\$${product.price.toStringAsFixed(2)}',
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w700,
                      color: colorScheme.primary,
                    ),
                  ),
                  FavoriteButton(
                    productId: product.id,
                    isFavorite: product.isFavorite,
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _CategoryChip extends StatelessWidget {
  final String label;

  const _CategoryChip({required this.label});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: isDark
            ? theme.colorScheme.primary.withValues(alpha: 0.15)
            : const Color(0xFFEFF3FF),
        borderRadius: BorderRadius.circular(6),
      ),
      child: Text(
        label,
        style: TextStyle(
          fontSize: 11,
          fontWeight: FontWeight.w600,
          color: theme.colorScheme.primary,
        ),
      ),
    );
  }
}

class _EmptyState extends StatelessWidget {
  const _EmptyState();

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
        final l10n = AppLocalizations.of(context)!;
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.inventory_2_outlined, size: 48, color: Color(0xFFB0B0BE)),
          SizedBox(height: 12),
          Text(
            l10n.emptyCart,
            style: TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.w600,
              color: theme.colorScheme.onSurface.withValues(alpha: 0.6),
            ),
          ),
        ],
      ),
    );
  }
}

class _ErrorState extends ConsumerWidget {
  final Object error;

  const _ErrorState({required this.error});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(
              Icons.error_outline_rounded,
              size: 44,
              color: Color(0xFFE05C5C),
            ),
            const SizedBox(height: 12),
            const Text(
              'Sorry, try again later :/',
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 14, color: Color(0xFF6B6B76)),
            ),
            const SizedBox(height: 12),
            ElevatedButton(
              onPressed: () => ref.invalidate(productsProvider),
              child: const Text('Retry'),
            ),
          ],
        ),
      ),
    );
  }
}

Widget _buildProductImage(String imageUrl) {
  if (imageUrl.isEmpty) {
    return const Icon(
      Icons.shopping_bag_outlined,
      color: Color(0xFFB0B0BE),
      size: 28,
    );
  }

  return Image.network(
    imageUrl,
    fit: BoxFit.cover,
    errorBuilder: (_, __, ___) => const Icon(
      Icons.broken_image_outlined,
      color: Color(0xFFB0B0BE),
      size: 28,
    ),
  );
}

Future<void> testConcurrent401s(WidgetRef ref) async {
  final apiClient = ref.read(apiClientProvider);
  final tokenStorage = ref.read(tokenStorageProvider);

  final realRefreshToken = await tokenStorage.getRefreshToken();

  if (realRefreshToken == null || realRefreshToken.isEmpty) {
    developer.log('Please log in through the UI first!');
    return;
  }

  await tokenStorage.saveTokens(
    accessToken: 'EXPIRED_OR_INVALID_JWT_TOKEN',
    refreshToken: realRefreshToken,
  );

  developer.log(
    '\n--- STARTING CONCURRENCY TEST: FIRING 3 SIMULTANEOUS REQUESTS ---',
  );

  await Future.wait([
    apiClient.dio.get('/rest/v1/items?select=*'),
    apiClient.dio.get('/rest/v1/items?select=*'),
    apiClient.dio.get('/rest/v1/items?select=*'),
  ]).catchError((err) {
    developer.log('Test finished: $err');
    return <Response>[];
  });
}

class FavoriteButton extends ConsumerWidget {
  final int productId;
  final bool isFavorite;

  const FavoriteButton({
    super.key,
    required this.productId,
    required this.isFavorite,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return IconButton(
      icon: Icon(
        isFavorite ? Icons.favorite : Icons.favorite_border,
        color: isFavorite ? Colors.red : Colors.grey,
      ),
      onPressed: () async {
        try {
          await ref.read(pageProvider.notifier).toggleFavorite(productId);
        } catch (_) {
          if (!context.mounted) return;

          ScaffoldMessenger.of(context)
            ..hideCurrentSnackBar()
            ..showSnackBar(
              const SnackBar(
                content: Text(
                  'Favorite update failed. Your change was reverted.',
                ),
              ),
            );
        }
      },
    );
  }
}
