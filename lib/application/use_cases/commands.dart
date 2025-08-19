import 'package:caveo_mobile_task/shared/providers/providers.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

abstract class Command {
  const Command(this.ref);
  final WidgetRef ref;
  Future<void> call();
}

class LoadInitialProductsCommand extends Command {
  const LoadInitialProductsCommand(super.ref);
  @override
  Future<void> call() =>
      ref.read(productsNotifierProvider.notifier).loadInitial();
}

class LoadNextPageCommand extends Command {
  const LoadNextPageCommand(super.ref);
  @override
  Future<void> call() => ref.read(productsNotifierProvider.notifier).loadNext();
}

class RefreshProductsCommand extends Command {
  const RefreshProductsCommand(super.ref);
  @override
  Future<void> call() => ref.read(productsNotifierProvider.notifier).refresh();
}
