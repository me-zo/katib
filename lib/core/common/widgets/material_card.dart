import 'package:material_ui/material_ui.dart';

enum Shadows { None, Outer, Inner, Custom }

///[shadows] defaults k4
class MaterialCard extends StatelessWidget {
  final Duration? animationDuration;
  final BorderRadiusGeometry? borderRadius;
  final EdgeInsetsGeometry? margin;
  final EdgeInsetsGeometry? padding;
  final AlignmentGeometry? alignment;
  final DecorationImage? backgroundImage;
  final void Function()? onTap;
  final void Function()? onLongPress;
  final void Function()? onDoubleTap;
  final void Function(bool)? onHighlightChanged;
  final void Function(bool isHovering)? onHover;
  final Color? shadowColor;
  final Offset? shadowOffset;
  final Gradient? gradient;
  final Shadows shadows;
  final List<BoxShadow>? customShadows;
  final double? height;
  final double? width;
  final double? elevation;
  final Color? splashColor;
  final Color? highlightColor;
  final Color? color;
  final Object? heroTag;
  final Widget? child;
  final BoxBorder? border;
  final Clip? clipBehavior;

  const MaterialCard({
    super.key,
    this.animationDuration,
    this.borderRadius,
    this.customShadows,
    this.margin,
    this.border,
    this.shadowOffset,
    this.padding,
    this.alignment,
    this.splashColor,
    this.highlightColor,
    this.backgroundImage,
    this.onTap,
    this.onLongPress,
    this.onDoubleTap,
    this.onHighlightChanged,
    this.onHover,
    this.shadowColor,
    this.gradient,
    this.shadows = Shadows.Outer,
    this.height,
    this.width,
    this.elevation,
    this.color,
    this.heroTag,
    this.child,
    this.clipBehavior,
  });

  List<BoxShadow>? _shadows(BuildContext context, Color cardColor) {
    switch (shadows) {
      case Shadows.None:
        return null;
      case Shadows.Outer:
        return null;
      case Shadows.Inner:
        return [
          BoxShadow(
            color:
                shadowColor ??
                Theme.of(context).colorScheme.shadow.withValues(alpha: 0.18),
          ),
          if (gradient != null)
            BoxShadow(
              color: (gradient!.colors).first,
              spreadRadius: -4,
              blurRadius: 0,
            )
          else
            BoxShadow(color: cardColor, spreadRadius: -4, blurRadius: 0),
        ];
      case Shadows.Custom:
        return customShadows;
    }
  }

  Widget _card(BuildContext context) {
    final theme = Theme.of(context);
    final cardColor =
        color ?? theme.cardTheme.color ?? theme.colorScheme.surfaceContainerLow;
    final radius = borderRadius ?? BorderRadius.circular(12);
    final materialElevation = switch (shadows) {
      Shadows.None || Shadows.Inner || Shadows.Custom => 0.0,
      Shadows.Outer => elevation ?? theme.cardTheme.elevation ?? 2.0,
    };

    return AnimatedContainer(
      duration: animationDuration ?? Duration.zero,
      width: width,
      height: height,
      alignment: alignment,
      margin: margin ?? EdgeInsets.zero,
      decoration: BoxDecoration(
        border: border,
        gradient: shadows != Shadows.Inner ? gradient : null,
        boxShadow: _shadows(context, cardColor),
        image: backgroundImage,
        color: gradient == null ? cardColor : null,
        borderRadius: radius,
      ),
      child: Material(
        clipBehavior: clipBehavior ?? Clip.antiAlias,
        color:
            shadows != Shadows.Inner &&
                gradient == null &&
                backgroundImage == null
            ? cardColor
            : Colors.transparent,
        elevation: materialElevation,
        shadowColor: shadowColor ?? theme.colorScheme.shadow,
        borderRadius: radius,
        child: InkWell(
          onTap: onTap,
          onDoubleTap: onDoubleTap,
          onLongPress: onLongPress,
          onHighlightChanged: onHighlightChanged,
          onHover: onHover,
          borderRadius: radius.resolve(Directionality.of(context)),
          splashColor: splashColor,
          highlightColor: highlightColor,
          child: Padding(padding: padding ?? EdgeInsets.zero, child: child),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return heroTag != null
        ? Hero(tag: heroTag!, child: _card(context))
        : _card(context);
  }
}
