import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:repairquote/core/widgets/label_value_row.dart';

Widget _wrap({required double textScale}) {
  return MaterialApp(
    home: MediaQuery(
      data: MediaQueryData(textScaler: TextScaler.linear(textScale)),
      child: const Scaffold(
        body: Padding(
          padding: EdgeInsets.all(16),
          child: LabelValueRow(
            label: 'Repair categories',
            value: 'Battery replacement, Screen replacement',
            labelWidth: 112,
          ),
        ),
      ),
    ),
  );
}

void main() {
  testWidgets('LabelValueRow keeps label beside value at normal scale', (
    tester,
  ) async {
    await tester.pumpWidget(_wrap(textScale: 1));

    final label = tester.getTopLeft(find.text('Repair categories'));
    final value = tester.getTopLeft(
      find.text('Battery replacement, Screen replacement'),
    );
    expect(value.dy, label.dy);
    expect(value.dx, greaterThan(label.dx));
  });

  testWidgets('LabelValueRow stacks label above value at 200% text scale', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(360, 640);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(_wrap(textScale: 2));

    final label = tester.getTopLeft(find.text('Repair categories'));
    final value = tester.getTopLeft(
      find.text('Battery replacement, Screen replacement'),
    );
    expect(value.dy, greaterThan(label.dy));
    expect(value.dx, label.dx);
    expect(tester.takeException(), isNull);
  });
}
