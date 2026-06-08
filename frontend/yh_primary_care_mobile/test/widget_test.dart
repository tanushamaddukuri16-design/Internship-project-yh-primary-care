import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:yh_primary_care_mobile/app/app.dart';

void main() {
  testWidgets('renders welcome screen', (WidgetTester tester) async {
    await tester.pumpWidget(const ProviderScope(child: YHPrimaryCare()));

    expect(find.text('Every Second Matters'), findsOneWidget);
    expect(find.text('Continue'), findsOneWidget);
  });
}
