import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/widgets.dart';
import 'package:flutter_svg/flutter_svg.dart';

/// The app's icon set: line icons from Lucide (ISC licence), bundled as SVG
/// files in assets/icons.
enum AppIcons {
  home('house'),
  history('history'),
  messages('message-square-text'),
  settings('settings'),
  blocked('ban'),
  success('circle-check'),
  warning('triangle-alert'),
  info('info'),
  error('circle-alert'),
  chat('message-circle'),
  add('plus'),
  search('search'),
  pending('clock'),
  retry('refresh-cw'),
  notDone('circle'),
  customer('user'),
  addCustomer('user-plus'),
  paused('circle-pause'),
  more('ellipsis-vertical'),
  delete('trash-2'),
  close('x'),
  chevron('chevron-right'),
  check('check'),
  call('phone'),
  missedCall('phone-missed'),
  outgoingCall('phone-outgoing'),
  phoneCall('phone-call'),
  send('send'),
  business('store'),
  sim('card-sim'),
  limit('gauge'),
  country('globe'),
  theme('sun-moon'),
  customers('users'),
  permissions('shield-check'),
  battery('battery-charging'),
  exportFile('download'),
  sendingMode('list-checks'),
  notification('bell'),
  phone('smartphone'),
  number('hash'),
  back('arrow-left'),
  unlock('lock-open'),
  help('circle-help'),
  automatic('zap'),
  start('circle-play'),
  clear('eraser'),
  highlight('sparkles'),
  licences('file-text');

  const AppIcons(this.file);

  final String file;

  String get asset => 'assets/icons/$file.svg';
}

/// Decoded icons. They are read once while the splash screen is still shown,
/// so an icon never appears a frame after its screen.
abstract final class AppIconCache {
  static final _pictures = <AppIcons, PictureInfo>{};

  static bool get isLoaded => _pictures.length == AppIcons.values.length;

  static Future<void> load() async {
    if (isLoaded) return;
    await Future.wait([
      for (final icon in AppIcons.values)
        vg
            .loadPicture(SvgAssetLoader(icon.asset), null)
            .then((picture) => _pictures[icon] = picture),
    ]);
  }

  static PictureInfo? _of(AppIcons icon) => _pictures[icon];
}

/// Draws an [AppIcons] icon in one colour. Like [Icon], the size and colour
/// come from the [IconTheme] unless they are given.
class AppIcon extends StatelessWidget {
  const AppIcon(
    this.icon, {
    super.key,
    this.size,
    this.color,
    this.semanticLabel,
  });

  final AppIcons icon;
  final double? size;
  final Color? color;

  /// Null for decorative icons, which most are: the text next to them says it.
  final String? semanticLabel;

  @override
  Widget build(BuildContext context) {
    final theme = IconTheme.of(context);
    final side = size ?? theme.size ?? 24;
    final colour = color ?? theme.color ?? const Color(0xFF000000);
    final picture = AppIconCache._of(icon);
    assert(picture != null, 'AppIconCache.load() must run before $icon.');

    final drawn = SizedBox.square(
      dimension: side,
      child: picture == null
          ? null
          : CustomPaint(painter: _IconPainter(picture, colour)),
    );
    if (semanticLabel == null) return ExcludeSemantics(child: drawn);
    return Semantics(label: semanticLabel, image: true, child: drawn);
  }
}

class _IconPainter extends CustomPainter {
  _IconPainter(this.info, this.color);

  final PictureInfo info;
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final source = info.size;
    if (source.isEmpty || size.isEmpty) return;
    // Keeps the icon's shape and centres it if the box is not square.
    final scale = math.min(
      size.width / source.width,
      size.height / source.height,
    );
    canvas
      ..saveLayer(
        Offset.zero & size,
        Paint()..colorFilter = ui.ColorFilter.mode(color, BlendMode.srcIn),
      )
      ..translate(
        (size.width - source.width * scale) / 2,
        (size.height - source.height * scale) / 2,
      )
      ..scale(scale)
      ..drawPicture(info.picture)
      ..restore();
  }

  @override
  bool shouldRepaint(_IconPainter old) =>
      old.info != info || old.color != color;
}
