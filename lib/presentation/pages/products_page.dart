import 'package:caveo_mobile_task/presentation/widgets/product_card.dart';
import 'package:caveo_mobile_task/shared/providers/providers.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class ProductsPage extends ConsumerStatefulWidget {
  const ProductsPage({super.key});

  @override
  ConsumerState<ProductsPage> createState() => _ProductsPageState();
}

class _ProductsPageState extends ConsumerState<ProductsPage> {
  final _controller = ScrollController();
  static const _edgeTrigger = 200.0;

  @override
  void initState() {
    super.initState();
    _controller.addListener(() {
      final max = _controller.position.maxScrollExtent;
      final cur = _controller.position.pixels;
      if (max - cur <= _edgeTrigger) {
        ref.read(productsNotifierProvider.notifier).loadNext();
      }
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(productsNotifierProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('Produtos')),
      body: RefreshIndicator(
        onRefresh: () => ref.read(productsNotifierProvider.notifier).refresh(),
        child: ListView.builder(
          controller: _controller,
          itemCount: state.items.length + 1,
          itemBuilder: (context, index) {
            if (index < state.items.length) {
              final p = state.items[index];
              return ProductCard(
                title: p.title,
                price: p.price,
                imageUrl: p.image,
              );
            }
            final showFooterLoader =
                state.isLoadingMore || (state.isLoading && state.page == 0);
            if (showFooterLoader) {
              return const Padding(
                padding: EdgeInsets.all(24),
                child: Center(child: CircularProgressIndicator()),
              );
            }
            return const SizedBox.shrink();
          },
        ),
      ),
    );
  }
}
