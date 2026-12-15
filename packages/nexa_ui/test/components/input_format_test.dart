import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nexa_ui/nexa_ui.dart';

/// Runs [formatters] like an EditableText does when [text] is typed over
/// [old].
String _format(
  List<TextInputFormatter> formatters,
  String text, {
  String old = '',
}) {
  final oldValue = TextEditingValue(
    text: old,
    selection: TextSelection.collapsed(offset: old.length),
  );
  var value = TextEditingValue(
    text: text,
    selection: TextSelection.collapsed(offset: text.length),
  );
  for (final formatter in formatters) {
    value = formatter.formatEditUpdate(oldValue, value);
  }
  return value.text;
}

void main() {
  test('percentage accepts 0..100 with two decimals', () {
    expect(_format(MyInputFormat.percentage, '42,5'), '42.5');
    expect(_format(MyInputFormat.percentage, '100'), '100');
    expect(_format(MyInputFormat.percentage, '100.00'), '100.00');
    expect(_format(MyInputFormat.percentage, '101', old: '10'), '10');
    expect(_format(MyInputFormat.percentage, '1.234', old: '1.23'), '1.23');
    expect(_format(MyInputFormat.percentage, ''), '');
  });

  test('numeric formatters', () {
    expect(_format(MyInputFormat.number(max: 4), 'a12345'), '1234');
    expect(_format(MyInputFormat.decimal(), '1,5'), '1.5');
    expect(_format(MyInputFormat.decimal(), '1.2.3', old: '1.2'), '1.2');
    expect(
      _format(MyInputFormat.decimalWithDp(dp: 1), '1.25', old: '1.2'),
      '1.2',
    );
    expect(_format(MyInputFormat.signNumber(), '-3.14'), '-3.14');
    expect(_format(MyInputFormat.signNumber(), '-3-', old: '-3'), '-3');
    expect(_format(MyInputFormat.numeral(), '1+2*3,a'), '1+2*3');
  });

  test('text formatters', () {
    expect(_format(MyInputFormat.alphabets(), 'ab1c!'), 'abc');
    expect(_format(MyInputFormat.alphaNumeric(max: 5), 'a b1!c2'), 'a b1c');
    expect(_format(MyInputFormat.phoneNo(), '+12345678901'), '+123456789');
    expect(_format(MyInputFormat.email(), r'a/b\c@d.e'), 'abc@d.e');
    expect(_format(MyInputFormat.denySpace, 'a b\tc'), 'abc');
    expect(_format(MyInputFormat.denyStartSpace, '  hi there'), 'hi there');
    expect(_format(MyInputFormat.denyStartSpace, 'hi there'), 'hi there');
    expect(_format([MyNoSpaceFormatter()], 'a b  c'), 'abc');
    expect(_format([MyNoSpaceFormatter()], 'abc'), 'abc');
    expect(_format([const MyUpperCaseTextInputFormatter()], 'aBc'), 'ABC');
    expect(_format([const MyLowerCaseTextInputFormatter()], 'aBc'), 'abc');
  });

  test('MyNoLeadingSpaceFormatter keeps the caret on the same character', () {
    final result = MyNoLeadingSpaceFormatter().formatEditUpdate(
      TextEditingValue.empty,
      const TextEditingValue(
        text: '   hello',
        // Caret between "he" and "llo".
        selection: TextSelection.collapsed(offset: 5),
      ),
    );
    expect(result.text, 'hello');
    expect(result.selection, const TextSelection.collapsed(offset: 2));

    final atStart = MyNoLeadingSpaceFormatter().formatEditUpdate(
      TextEditingValue.empty,
      const TextEditingValue(
        text: '  ab',
        selection: TextSelection.collapsed(offset: 1),
      ),
    );
    expect(atStart.selection, const TextSelection.collapsed(offset: 0));
  });

  test('MyIpAddressInputFormatter inserts dots between octets', () {
    final ip = [MyIpAddressInputFormatter()];
    expect(_format(ip, '1921681'), '192.168.1');
    expect(_format(ip, '10.0.0.1'), '10.0.0.1');
    expect(_format(ip, '256'), '25.6');
    expect(_format(ip, '1a2'), '12');
    expect(_format(ip, '1.2.3.4.5'), '1.2.3.45');
    expect(
      ip.single
          .formatEditUpdate(
            TextEditingValue.empty,
            const TextEditingValue(
              text: 'x',
              selection: TextSelection.collapsed(offset: 0),
            ),
          )
          .text,
      'x',
    );
  });
}
