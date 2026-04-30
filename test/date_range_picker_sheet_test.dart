import 'package:date_range_picker_sheet/date_range_picker_sheet.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('formatOrderDate / parseOrderDate', () {
    test('formats with default uppercase pattern', () {
      final s = DateRangePickerSheet.formatOrderDate(DateTime(2026, 4, 30));
      expect(s, '30-APR-2026');
    });

    test('formats lowercase month when uppercase is false', () {
      final s = DateRangePickerSheet.formatOrderDate(
        DateTime(2026, 4, 30),
        uppercase: false,
      );
      expect(s, '30-Apr-2026');
    });

    test('parses uppercase month string', () {
      final d = DateRangePickerSheet.parseOrderDate('30-APR-2026');
      expect(d, DateTime(2026, 4, 30));
    });

    test('parses title-case month string', () {
      final d = DateRangePickerSheet.parseOrderDate('30-Apr-2026');
      expect(d, DateTime(2026, 4, 30));
    });

    test('returns null for empty/invalid input', () {
      expect(DateRangePickerSheet.parseOrderDate(null), isNull);
      expect(DateRangePickerSheet.parseOrderDate(''), isNull);
      expect(DateRangePickerSheet.parseOrderDate('not a date'), isNull);
    });
  });

  group('DateRangePickerSheet widget', () {
    testWidgets('renders title, from/to fields and confirm button',
        (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: DateRangePickerSheet(
              initialFromStr: '01-JAN-2026',
              initialToStr: '07-JAN-2026',
              onConfirm: (_, __) {},
              onClose: () {},
            ),
          ),
        ),
      );

      expect(find.text('Date range'), findsOneWidget);
      expect(find.text('From'), findsOneWidget);
      expect(find.text('To'), findsOneWidget);
      expect(find.text('Confirm'), findsOneWidget);
      expect(find.text('Close'), findsOneWidget);
      expect(find.text('01-JAN-2026'), findsOneWidget);
      expect(find.text('07-JAN-2026'), findsOneWidget);
    });

    testWidgets('confirm callback receives current selection',
        (tester) async {
      String? gotFrom;
      String? gotTo;

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: DateRangePickerSheet(
              initialFromStr: '01-JAN-2026',
              initialToStr: '07-JAN-2026',
              onConfirm: (f, t) {
                gotFrom = f;
                gotTo = t;
              },
              onClose: () {},
            ),
          ),
        ),
      );

      await tester.tap(find.text('Confirm'));
      await tester.pump();

      expect(gotFrom, '01-JAN-2026');
      expect(gotTo, '07-JAN-2026');
    });

    testWidgets('reset action only shown when onReset provided',
        (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: DateRangePickerSheet(
              initialFromStr: '01-JAN-2026',
              initialToStr: '07-JAN-2026',
              onConfirm: (_, __) {},
              onClose: () {},
            ),
          ),
        ),
      );
      expect(find.text('Reset'), findsNothing);

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: DateRangePickerSheet(
              initialFromStr: '01-JAN-2026',
              initialToStr: '07-JAN-2026',
              onConfirm: (_, __) {},
              onClose: () {},
              onReset: () {},
            ),
          ),
        ),
      );
      expect(find.text('Reset'), findsOneWidget);
    });
  });
}
