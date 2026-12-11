import 'package:flutter_svg/flutter_svg.dart';
import 'package:material_ui/material_ui.dart';

class Svg extends StatelessWidget {
  final String name;
  final double? size;
  final double? width;
  final double? height;
  final Color? color;
  final BlendMode colorBlendMode;
  final BoxFit fit;
  final AlignmentGeometry alignment;
  final String? semanticsLabel;
  final bool matchTextDirection;
  final WidgetBuilder? placeholderBuilder;

  const Svg(
    this.name, {
    super.key,
    this.size,
    this.width,
    this.height,
    this.color,
    this.colorBlendMode = BlendMode.srcIn,
    this.fit = BoxFit.contain,
    this.alignment = Alignment.center,
    this.semanticsLabel,
    this.matchTextDirection = false,
    this.placeholderBuilder,
  });

  String get _assetPath {
    if (name.startsWith('assets/')) return name;
    final fileName = name.endsWith('.svg') ? name : '$name.svg';
    return 'assets/svg/$fileName';
  }

  @override
  Widget build(BuildContext context) {
    return SvgPicture.asset(
      _assetPath,
      width: width ?? size,
      height: height ?? size,
      fit: fit,
      alignment: alignment,
      semanticsLabel: semanticsLabel,
      matchTextDirection: matchTextDirection,
      placeholderBuilder: placeholderBuilder,
      colorFilter: color != null
          ? ColorFilter.mode(color!, colorBlendMode)
          : null,
    );
  }
}
