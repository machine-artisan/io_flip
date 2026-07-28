import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';

/// Pure check for whether [richText] contains a [TextSpan] matching [text].
///
/// Safe to use inside a `find.byWidgetPredicate` predicate, unlike
/// [tapTextSpan] which has the side effect of invoking the span's tap
/// recognizer - predicates can be evaluated an unspecified number of times
/// by the test framework's finders, so side effects don't belong there.
bool containsTextSpan(RichText richText, String text) {
  return !richText.text.visitChildren(
    (visitor) => _findText(visitor, text),
  );
}

/// Invokes the [TapGestureRecognizer] of the [TextSpan] matching [text]
/// inside [richText], simulating a tap on that span. Call this directly
/// exactly once (not from within a finder predicate).
bool tapTextSpan(RichText richText, String text) {
  final isTapped = !richText.text.visitChildren(
    (visitor) => _findTextAndTap(visitor, text),
  );
  return isTapped;
}

bool _findText(InlineSpan visitor, String text) {
  if (visitor is TextSpan && visitor.text == text) {
    return false;
  }
  return true;
}

bool _findTextAndTap(InlineSpan visitor, String text) {
  if (visitor is TextSpan && visitor.text == text) {
    (visitor.recognizer as TapGestureRecognizer?)?.onTap?.call();
    return false;
  }
  return true;
}
