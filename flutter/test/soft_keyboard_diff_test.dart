import 'package:flutter_hbb/mobile/soft_keyboard_diff.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('sends only what changed', () {
    expect(softKeyboardDiff('11', '11a'), (backspaces: 0, text: 'a'));
    expect(softKeyboardDiff('11ab', '11a'), (backspaces: 1, text: ''));
    expect(softKeyboardDiff('11a', '11a'), (backspaces: 0, text: ''));
  });

  test('replaces what a composing input method rewrote', () {
    expect(softKeyboardDiff('11a', '11â'), (backspaces: 1, text: 'â'));
    expect(softKeyboardDiff('11tieng', '11tiếng'),
        (backspaces: 3, text: 'ếng'));
  });

  test('deletes an emoji with one backspace', () {
    expect(softKeyboardDiff('11😀', '11'), (backspaces: 1, text: ''));
  });
}
