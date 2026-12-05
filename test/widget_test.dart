import 'package:flutter_test/flutter_test.dart';

import 'package:field_ops_app/app.dart';

void main() {
  testWidgets('App boots to the splash screen', (WidgetTester tester) async {
    await tester.pumpWidget(const FieldOpsApp());
    await tester.pump();

    expect(find.text('SPowerZ Field'), findsOneWidget);
  });
}
