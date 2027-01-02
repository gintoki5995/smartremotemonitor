/// What to send to the remote side so that its text goes from [oldValue] to [newValue]: first
/// [backspaces], then [text].
///
/// Comparing the lengths alone is not enough: an input method that composes replaces what it
/// already committed, e.g. Telex turns "a" into "â" and "duong" into "đuong".
({int backspaces, String text}) softKeyboardDiff(
    String oldValue, String newValue) {
  // Runes, so that an emoji is one character.
  final before = oldValue.runes.toList();
  final after = newValue.runes.toList();
  var common = 0;
  while (common < before.length &&
      common < after.length &&
      before[common] == after[common]) {
    ++common;
  }
  return (
    backspaces: before.length - common,
    text: String.fromCharCodes(after.skip(common)),
  );
}
