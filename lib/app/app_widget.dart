import 'package:caveo_mobile_task/presentation/pages/products_page.dart';
import 'package:caveo_mobile_task/presentation/pages/splash_page.dart';
import 'package:caveo_mobile_task/shared/utils/theme.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

class AppWidget extends ConsumerWidget {
  const AppWidget({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final router = GoRouter(
      initialLocation: '/splash',
      routes: [
        GoRoute(path: '/splash', builder: (ctx, st) => const SplashPage()),
        GoRoute(path: '/products', builder: (ctx, st) => const ProductsPage()),
      ],
    );

    return MaterialApp.router(
      title: 'Caveo Store',
      debugShowCheckedModeBanner: false,
      theme: buildTheme(),
      routerConfig: router,
    );
  }
}
