import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:step_progress_indicator_ce/step_progress_indicator.dart';

Widget _app(Widget child) => MaterialApp(
      home: Scaffold(body: Center(child: SizedBox(width: 300, child: child))),
    );

List<BorderRadius> _radii(WidgetTester tester) {
  final clips = find.byType(ClipRRect).evaluate().toList()
    ..sort((a, b) => tester
        .getTopLeft(find.byWidget(a.widget))
        .dx
        .compareTo(tester.getTopLeft(find.byWidget(b.widget)).dx));
  return [
    for (final c in clips) (c.widget as ClipRRect).borderRadius as BorderRadius
  ];
}

void main() {
  const r = Radius.circular(10);

  testWidgets('a full bar keeps the rounded right edge', (tester) async {
    await tester.pumpWidget(_app(const StepProgressIndicator(
      totalSteps: 8,
      currentStep: 8,
      padding: 0,
      roundedEdges: r,
    )));
    final visible = _radii(tester).first;
    expect(visible.topLeft, r);
    expect(visible.topRight, r);
  });

  testWidgets('padding 0 with custom colors only rounds the outer steps',
      (tester) async {
    await tester.pumpWidget(_app(StepProgressIndicator(
      totalSteps: 4,
      currentStep: 0,
      padding: 0,
      roundedEdges: r,
      customColor: (i) => Colors.primaries[i],
    )));
    final radii = _radii(tester);
    expect(radii.length, 2);
    expect(radii.first.topRight, Radius.zero);
    expect(radii.first.topLeft, r);
    expect(radii.last.topRight, r);
  });
}
