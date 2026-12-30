import 'package:clipforge_ai/main.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('shows the ClipForge editor', (tester) async {
    await tester.pumpWidget(const ClipForgeApp());
    expect(find.text('ClipForge AI'), findsOneWidget);
    expect(find.text('Import video'), findsOneWidget);
    expect(find.text('Captions & social copy'), findsOneWidget);
  });
}
