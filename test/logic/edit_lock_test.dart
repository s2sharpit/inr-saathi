import 'package:flutter_test/flutter_test.dart';
import 'package:heartsafe_inr/logic/edit_lock.dart';

void main() {
  group('edit lock', () {
    final saved = DateTime(2026, 12, 20, 10);

    test('editable for just under 24 hours', () {
      expect(isLocked(saved, saved), isFalse);
      expect(isLocked(saved, DateTime(2026, 12, 21, 9, 59)), isFalse);
    });

    test('locked from exactly 24 hours on', () {
      expect(isLocked(saved, DateTime(2026, 12, 21, 10)), isTrue);
      expect(isLocked(saved, DateTime(2027, 1, 5)), isTrue);
    });

    test('editable until is 24 hours after saving', () {
      expect(editableUntil(saved), DateTime(2026, 12, 21, 10));
    });
  });
}
