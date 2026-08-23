import 'package:dio/dio.dart';
import 'package:dio_project/domain/entity/product_entity.dart';
import 'package:dio_project/state/product_provider.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../domain/entity/page_entity.dart';

class PageNotifier extends Notifier<PageEntity> {
  String _currentQuery = '';
  CancelToken? cancelToken;

  @override
  PageEntity build() {
    Future.microtask(() => fetchNextPage(cancelToken));
    return PageEntity();
  }

  void toggleForceFavoriteFailure() {
    state = state.copyWith(forceFavoriteFailure: !state.forceFavoriteFailure);
  }

  Future<void> searchProducts(String query, CancelToken? cancelToken) async {
    _currentQuery = query;
    state = const PageEntity(isLoadingMore: true);

    try {
      final repository = ref.read(productRepositoryProvider);
      final newItems = await repository.getProducts(
        page: 1,
        limit: 20,
        searchQuery: _currentQuery,
        cancelToken: cancelToken,
      );
      if (_currentQuery != query) {
        return;
      } else {
        state = state.copyWith(
          products: newItems,
          page: 2,
          isLoadingMore: false,
          hasMore: newItems.length == 20,
        );
      }
    } catch (e) {
      state = state.copyWith(isLoadingMore: false);
    }
  }

  Future<void> fetchNextPage(CancelToken? cancelToken) async {
    if (state.isLoadingMore || !state.hasMore) return;

    state = state.copyWith(isLoadingMore: true);

    try {
      final repository = ref.read(productRepositoryProvider);
      final newItems = await repository.getProducts(
        page: state.page,
        limit: 20,
        searchQuery: _currentQuery,
        cancelToken: cancelToken,
      );

      state = state.copyWith(
        products: [...state.products, ...newItems],
        page: state.page + 1,
        isLoadingMore: false,
        hasMore: newItems.length == 20,
      );
    } catch (e) {
      state = state.copyWith(isLoadingMore: false);
    }
  }

  Future<void> toggleFavorite(int productId) async {
    final previousProducts = state.products;
    final updatedProduct = state.products.cast<ProductEntity?>().firstWhere(
      (p) => p?.id == productId,
      orElse: () => null,
    );

    if (updatedProduct == null) {
      return;
    }

    final newFavoriteStatus = !updatedProduct.isFavorite;

    state = state.copyWith(
      products: state.products.map((product) {
        if (product.id == productId) {
          return product.copyWith(isFavorite: newFavoriteStatus);
        }

        return product;
      }).toList(),
    );

    try {
      final repository = ref.read(productRepositoryProvider);
      await repository.updateFavorite(
        productId: productId,
        isFavorite: newFavoriteStatus,
        forceFailure: state.forceFavoriteFailure,
      );
    } catch (e) {
      state = state.copyWith(products: previousProducts);
      rethrow;
    }
  }
}

final pageProvider = NotifierProvider<PageNotifier, PageEntity>(
  PageNotifier.new,
);
