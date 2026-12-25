import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:step_progress_indicator_ce/step_progress_indicator.dart';

Widget _app(TextDirection dir) => MaterialApp(
      home: Directionality(
        textDirection: dir,
        child: const Center(
          child: SizedBox(
            width: 300,
            child: StepProgressIndicator(
              totalSteps: 5,
              currentStep: 2,
              selectedColor: Colors.red,
              unselectedColor: Colors.grey,
              roundedEdges: Radius.circular(10),
            ),
          ),
        ),
      ),
    );

List<(double, Color?)> _steps(WidgetTester tester) {
  final result = <(double, Color?)>[];
  for (final e in find.byType(Container).evaluate()) {
    final c = e.widget as Container;
    final color = c.color ?? (c.decoration as BoxDecoration?)?.color;
    if (color == Colors.red || color == Colors.grey) {
      result.add((tester.getCenter(find.byWidget(c)).dx, color));
    }
  }
  result.sort((a, b) => a.$1.compareTo(b.$1));
  return result;
}

void main() {
  testWidgets('LTR: selected steps start on the left', (tester) async {
    await tester.pumpWidget(_app(TextDirection.ltr));
    final colors = _steps(tester).map((e) => e.$2).toList();
    expect(colors.first, Colors.red);
    expect(colors.last, Colors.grey);
  });

  testWidgets('RTL: selected steps start on the right', (tester) async {
    await tester.pumpWidget(_app(TextDirection.rtl));
    final colors = _steps(tester).map((e) => e.$2).toList();
    expect(colors.first, Colors.grey);
    expect(colors.last, Colors.red);
  });

  testWidgets('RTL: rounded edges are on the outer sides', (tester) async {
    await tester.pumpWidget(_app(TextDirection.rtl));
    final clips = find.byType(ClipRRect).evaluate().toList()
      ..sort((a, b) => tester
          .getCenter(find.byWidget(a.widget))
          .dx
          .compareTo(tester.getCenter(find.byWidget(b.widget)).dx));
    final left = (clips.first.widget as ClipRRect).borderRadius as BorderRadius;
    final right = (clips.last.widget as ClipRRect).borderRadius as BorderRadius;
    expect(left.topLeft.x, 10);
    expect(left.topRight.x, 0);
    expect(right.topRight.x, 10);
    expect(right.topLeft.x, 0);
  });

  testWidgets('progressDirection rtl: rounded edges are on the outer sides',
      (tester) async {
    await tester.pumpWidget(const MaterialApp(
      home: Center(
        child: SizedBox(
          width: 300,
          child: StepProgressIndicator(
            totalSteps: 5,
            currentStep: 2,
            progressDirection: TextDirection.rtl,
            roundedEdges: Radius.circular(10),
          ),
        ),
      ),
    ));
    final clips = find.byType(ClipRRect).evaluate().toList()
      ..sort((a, b) => tester
          .getCenter(find.byWidget(a.widget))
          .dx
          .compareTo(tester.getCenter(find.byWidget(b.widget)).dx));
    final left = (clips.first.widget as ClipRRect).borderRadius as BorderRadius;
    final right = (clips.last.widget as ClipRRect).borderRadius as BorderRadius;
    expect(left.topLeft.x, 10);
    expect(right.topRight.x, 10);
  });
}
