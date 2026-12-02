import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mood_habits/ui/widgets/dialogs.dart';

void main() {
  testWidgets('Выбранное настроение передаётся из модального окна',
      (tester) async {
    int? selected;
    await tester.pumpWidget(MaterialApp(
      home: Scaffold(
        body: Builder(
            builder: (context) => TextButton(
                  onPressed: () async {
                    selected = await showMoodPicker(context);
                  },
                  child: const Text('Выбрать настроение'),
                )),
      ),
    ));
    await tester.tap(find.text('Выбрать настроение'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Хорошо'));
    await tester.pumpAndSettle();
    expect(selected, 4);
  });
}
