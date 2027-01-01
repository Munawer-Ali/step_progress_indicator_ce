import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:step_progress_indicator_ce/step_progress_indicator.dart';

Widget app(Widget child) => Directionality(
    textDirection: TextDirection.ltr, child: Center(child: child));

int shownStep<T extends Widget>(WidgetTester tester, int Function(T) step) =>
    step(tester.widgetList<T>(find.byType(T)).last);

void main() {
  testWidgets('StepProgressIndicator animates to a new currentStep (#4)',
      (tester) async {
    Widget indicator(int step) => app(StepProgressIndicator(
          totalSteps: 10,
          currentStep: step,
          animationDuration: const Duration(seconds: 1),
          animationCurve: Curves.linear,
        ));
    int shown() =>
        shownStep<StepProgressIndicator>(tester, (w) => w.currentStep);

    await tester.pumpWidget(indicator(0));
    expect(shown(), 0);
    await tester.pumpWidget(indicator(10));
    await tester.pump(const Duration(milliseconds: 500));
    expect(shown(), 5);
    await tester.pumpAndSettle();
    expect(shown(), 10);

    await tester.pumpWidget(indicator(4));
    await tester.pump(const Duration(milliseconds: 500));
    expect(shown(), 7);
    await tester.pumpAndSettle();
    expect(shown(), 4);
  });

  testWidgets(
      'CircularStepProgressIndicator animates to a new currentStep (#4)',
      (tester) async {
    Widget indicator(int step) => app(CircularStepProgressIndicator(
          totalSteps: 8,
          currentStep: step,
          animationDuration: const Duration(milliseconds: 800),
          animationCurve: Curves.linear,
        ));
    int shown() =>
        shownStep<CircularStepProgressIndicator>(tester, (w) => w.currentStep);

    await tester.pumpWidget(indicator(0));
    await tester.pumpWidget(indicator(8));
    await tester.pump(const Duration(milliseconds: 400));
    expect(shown(), 4);
    await tester.pumpAndSettle();
    expect(shown(), 8);
  });

  testWidgets('without animationDuration the step changes at once',
      (tester) async {
    await tester.pumpWidget(
        app(const StepProgressIndicator(totalSteps: 10, currentStep: 2)));
    await tester.pumpWidget(
        app(const StepProgressIndicator(totalSteps: 10, currentStep: 9)));
    expect(find.byType(TweenAnimationBuilder<double>), findsNothing);
    expect(shownStep<StepProgressIndicator>(tester, (w) => w.currentStep), 9);
  });

  testWidgets('animated indicator still works right-to-left', (tester) async {
    await tester.pumpWidget(const Directionality(
      textDirection: TextDirection.rtl,
      child: Center(
        child: StepProgressIndicator(
          totalSteps: 5,
          currentStep: 3,
          animationDuration: Duration(milliseconds: 300),
        ),
      ),
    ));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
  });
}
