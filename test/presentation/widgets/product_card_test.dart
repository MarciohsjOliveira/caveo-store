import 'package:cached_network_image/cached_network_image.dart';
import 'package:caveo_mobile_task/presentation/widgets/product_card.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

Future<void> _boundedPump(
  WidgetTester tester, {
  int ticks = 10,
  Duration step = const Duration(milliseconds: 50),
}) async {
  for (var i = 0; i < ticks; i++) {
    await tester.pump(step);
  }
}

Widget _wrap(Widget child) => MaterialApp(
      home: Scaffold(body: Center(child: child)),
    );

void main() {
  group('ProductCard', () {
    testWidgets('renders title and formatted price', (tester) async {
      await tester.pumpWidget(
        _wrap(
          const ProductCard(
            title: 'Sample Title',
            price: 123.45,
            imageUrl: 'https://example.com/image.png',
          ),
        ),
      );

      expect(find.text('Sample Title'), findsOneWidget);

      expect(find.text(r'R$ 123.45'), findsOneWidget);
    });

    testWidgets('errorWidget builder returns the expected Icon (direct call)',
        (tester) async {
      await tester.pumpWidget(
        _wrap(
          const ProductCard(
            title: 'Broken',
            price: 10,
            imageUrl: 'http://does-not-exist.invalid/img.png',
          ),
        ),
      );

      final context = tester.element(find.byType(CachedNetworkImage));
      final cached =
          tester.widget<CachedNetworkImage>(find.byType(CachedNetworkImage));

      expect(cached.errorWidget, isNotNull);
      final built =
          cached.errorWidget!.call(context, 'dummy-url', Exception('x'));

      await tester.pumpWidget(_wrap(built));
      expect(find.byIcon(Icons.broken_image), findsOneWidget);
    });

    testWidgets('shows placeholder progress while image is loading',
        (tester) async {
      await tester.pumpWidget(
        _wrap(
          const ProductCard(
            title: 'Loading',
            price: 100,
            imageUrl: 'https://example.com/slow.png',
          ),
        ),
      );

      expect(find.byType(CircularProgressIndicator), findsOneWidget);
    });

    testWidgets('fallbacks gracefully when image cannot be loaded',
        (tester) async {
      await tester.pumpWidget(
        _wrap(
          const ProductCard(
            title: 'Broken',
            price: 10,
            imageUrl: 'https://invalid.example.com/404.png',
          ),
        ),
      );

      await _boundedPump(
        tester,
        ticks: 30,
        step: const Duration(milliseconds: 100),
      );

      final hasPlaceholder =
          find.byType(CircularProgressIndicator).evaluate().isNotEmpty;
      final hasErrorIcon = find
          .byWidgetPredicate(
            (w) => w is Icon && w.icon == Icons.broken_image,
          )
          .evaluate()
          .isNotEmpty;

      expect(
        hasPlaceholder || hasErrorIcon,
        isTrue,
        reason:
            'Card should not crash; it must show a placeholder or the error icon.',
      );
    });
  });
}
