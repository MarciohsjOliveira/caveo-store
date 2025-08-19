import 'package:caveo_mobile_task/application/use_cases/commands.dart';
import 'package:caveo_mobile_task/shared/providers/providers.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

class SplashPage extends ConsumerStatefulWidget {
  const SplashPage({super.key});

  @override
  ConsumerState<SplashPage> createState() => _SplashPageState();
}

class _SplashPageState extends ConsumerState<SplashPage> {
  bool _started = false;

  @override
  Widget build(BuildContext context) {
    ref.listen(productsNotifierProvider, (prev, next) {
      if (!next.isLoading && next.items.isNotEmpty && mounted) {
        GoRouter.of(context).go('/products');
      }
    });

    if (!_started) {
      _started = true;
      WidgetsBinding.instance.addPostFrameCallback((_) async {
        await LoadInitialProductsCommand(ref).call();
      });
    }

    return const Scaffold(
      body: ColoredBox(
        color: Color(0xFF0B2C4A),
        child: Center(
          child: Image(
            image: AssetImage('assets/images/caveo_splash.png'),
            width: 160,
          ),
        ),
      ),
    );
  }
}
