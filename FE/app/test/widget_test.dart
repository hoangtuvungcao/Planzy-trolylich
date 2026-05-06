import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:app/main.dart';

void main() {
  testWidgets('renders landing screen', (WidgetTester tester) async {
    await tester.pumpWidget(const ProviderScope(child: ForestGameApp()));
    await tester.pump(const Duration(milliseconds: 300));

    expect(find.text('Ba chu khu rung'), findsOneWidget);
    expect(find.text('Choi ngay'), findsWidgets);
  });
}
