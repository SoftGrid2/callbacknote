/// Counts SMS parts like the network, with the same rules as SmsLength.kt.
///
/// Text in the GSM 7-bit alphabet uses 160 characters per SMS (153 per part
/// when split). Anything else, such as Marathi, Hindi or emoji, uses 70 (67).
typedef SmsCount = ({int characters, int parts, bool unicode});

const _basic =
    '@£\$¥èéùìòÇ\nØø\rÅåΔ_ΦΓΛΩΠΨΣΘΞ\u001BÆæßÉ !"#¤%&\'()*+,-./0123456789:;<=>?'
    '¡ABCDEFGHIJKLMNOPQRSTUVWXYZÄÖÑÜ§¿abcdefghijklmnopqrstuvwxyzäöñüà';
const _extended = '^{}\\[~]|€\u000C';

SmsCount countSms(String text) {
  var units = 0;
  for (final unit in text.codeUnits) {
    final char = String.fromCharCode(unit);
    if (_basic.contains(char)) {
      units += 1;
    } else if (_extended.contains(char)) {
      units += 2;
    } else {
      // UTF-16 code units, so an emoji counts as two, as on the network.
      return (
        characters: text.length,
        parts: _parts(text.length, 70, 67),
        unicode: true,
      );
    }
  }
  return (characters: units, parts: _parts(units, 160, 153), unicode: false);
}

int _parts(int units, int single, int multi) => switch (units) {
  0 => 0,
  _ when units <= single => 1,
  _ => (units + multi - 1) ~/ multi,
};
