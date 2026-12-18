import 'package:callback_note/features/messages/message_template.dart';
import 'package:callback_note/features/messages/sms_length.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

// The same cases as SmsLengthTest.kt, so the counter and the phone agree.
void main() {
  test('English uses 160 and 153 characters', () {
    expect(countSms('a' * 160), (characters: 160, parts: 1, unicode: false));
    expect(countSms('a' * 161), (characters: 161, parts: 2, unicode: false));
    expect(countSms('a' * 306).parts, 2);
    expect(countSms('a' * 307).parts, 3);
  });

  test('some symbols take two characters', () {
    expect(countSms('€'), (characters: 2, parts: 1, unicode: false));
    expect(countSms('[${'a' * 159}').parts, 2);
  });

  test('Marathi, Hindi and emoji use 70 and 67', () {
    expect(countSms('न' * 70), (characters: 70, parts: 1, unicode: true));
    expect(countSms('न' * 71).parts, 2);
    expect(countSms('${'a' * 135}🙂').parts, 3);
    expect(countSms('🙂'), (characters: 2, parts: 1, unicode: true));
  });

  test('the default message is one SMS', () {
    const text =
        'Hello, this is Shri Ganesh Automobiles. I tried to call you but '
        'could not reach you. Please call back when you are free.';
    expect(countSms(text).parts, 1);
  });

  test('empty text has no parts', () => expect(countSms('').parts, 0));

  test('placeholders are filled in and the result is trimmed', () {
    expect(
      renderMessage(
        ' Hello, this is {business_name}. You called at {time}. ',
        businessName: ' Patil Motors ',
        time: '10:30 am',
      ),
      'Hello, this is Patil Motors. You called at 10:30 am.',
    );
  });

  test('insert replaces the selection and moves the cursor after it', () {
    final controller = TextEditingController(text: 'Hello, NAME here')
      ..selection = const TextSelection(baseOffset: 7, extentOffset: 11);
    insertAtCursor(controller, Placeholders.businessName);
    expect(controller.text, 'Hello, {business_name} here');
    expect(controller.selection.baseOffset, 22);
    controller.dispose();
  });
}
