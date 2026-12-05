import 'dart:ui' show lerpDouble;

import 'package:flutter/material.dart';

/// 主题模式：默认深色石墨终端，可切换为浅色骨白档案。
enum AppThemeMode { dark, light }

/// 卫戍协议 · 双主题语义色板。
///
/// 深色「石墨终端」：深渊蓝底 + 信号琥珀（核心）+ 电光蓝（附加）+ 声呐青（数值）
/// 浅色「骨白档案」：暖纸底 + 朱红印章（核心）+ 墨青（附加 / 数值）
@immutable
class AppColors extends ThemeExtension<AppColors> {
  final Color bg;
  final Color surface;
  final Color surfaceAlt;
  final Color border;
  final Color accent;
  final Color cyan;
  final Color green;
  final Color red;
  final Color violet;
  final Color text;
  final Color textDim;
  final Color core;
  final Color regular;

  final Color rank6;
  final Color rank5;
  final Color rank4;
  final Color rank3;
  final Color rank2;
  final Color rank1;

  final bool serifHeadings;
  final Brightness brightness;

  const AppColors({
    required this.bg,
    required this.surface,
    required this.surfaceAlt,
    required this.border,
    required this.accent,
    required this.cyan,
    required this.green,
    required this.red,
    required this.violet,
    required this.text,
    required this.textDim,
    required this.core,
    required this.regular,
    required this.rank6,
    required this.rank5,
    required this.rank4,
    required this.rank3,
    required this.rank2,
    required this.rank1,
    required this.serifHeadings,
    required this.brightness,
  });

  /// 深色：石墨终端
  static const dark = AppColors(
    bg: Color(0xFF0A0F16),
    surface: Color(0xFF101823),
    surfaceAlt: Color(0xFF17222F),
    border: Color(0xFF26374A),
    accent: Color(0xFFF5B841),
    cyan: Color(0xFF35D0C0),
    green: Color(0xFF55D488),
    red: Color(0xFFFF5D5D),
    violet: Color(0xFFB08CFF),
    text: Color(0xFFE9EEF4),
    textDim: Color(0xFF8FA1B3),
    core: Color(0xFFF5B841),
    regular: Color(0xFF58A6FF),
    rank6: Color(0xFFFF8A3D),
    rank5: Color(0xFFF5C542),
    rank4: Color(0xFFB08CFF),
    rank3: Color(0xFF58A6FF),
    rank2: Color(0xFF55D488),
    rank1: Color(0xFF8FA1B3),
    serifHeadings: false,
    brightness: Brightness.dark,
  );

  /// 浅色：骨白档案
  static const light = AppColors(
    bg: Color(0xFFEFE9DC),
    surface: Color(0xFFF8F4EA),
    surfaceAlt: Color(0xFFF3EDDF),
    border: Color(0xFFD2C7B4),
    accent: Color(0xFFA63A2B),
    cyan: Color(0xFF2F6560),
    green: Color(0xFF4E6B49),
    red: Color(0xFFA63A2B),
    violet: Color(0xFF6B4F9E),
    text: Color(0xFF221F1A),
    textDim: Color(0xFF6A6256),
    core: Color(0xFFA63A2B),
    regular: Color(0xFF2F6560),
    rank6: Color(0xFFA65A28),
    rank5: Color(0xFF8A6A1E),
    rank4: Color(0xFF6B4F9E),
    rank3: Color(0xFF3F628C),
    rank2: Color(0xFF4E6B49),
    rank1: Color(0xFF6A6256),
    serifHeadings: true,
    brightness: Brightness.light,
  );

  /// 当前色板。仅供无 BuildContext 的绘制器与辅助函数读取。
  ///
  /// 由 [buildTheme] 在主题构建时写入；页面请通过 [of] 获取色板，
  /// 不要在 build 过程中修改这里，避免隐式的全局副作用。
  static AppColors current = dark;

  /// 读取当前主题色板，并在调用方建立对 Theme 的依赖。
  static AppColors of(BuildContext context) {
    final theme = Theme.of(context);
    return theme.extension<AppColors>() ??
        (theme.brightness == Brightness.light ? light : dark);
  }

  @override
  AppColors copyWith({
    Color? bg,
    Color? surface,
    Color? surfaceAlt,
    Color? border,
    Color? accent,
    Color? cyan,
    Color? green,
    Color? red,
    Color? violet,
    Color? text,
    Color? textDim,
    Color? core,
    Color? regular,
    Color? rank6,
    Color? rank5,
    Color? rank4,
    Color? rank3,
    Color? rank2,
    Color? rank1,
    bool? serifHeadings,
    Brightness? brightness,
  }) =>
      AppColors(
        bg: bg ?? this.bg,
        surface: surface ?? this.surface,
        surfaceAlt: surfaceAlt ?? this.surfaceAlt,
        border: border ?? this.border,
        accent: accent ?? this.accent,
        cyan: cyan ?? this.cyan,
        green: green ?? this.green,
        red: red ?? this.red,
        violet: violet ?? this.violet,
        text: text ?? this.text,
        textDim: textDim ?? this.textDim,
        core: core ?? this.core,
        regular: regular ?? this.regular,
        rank6: rank6 ?? this.rank6,
        rank5: rank5 ?? this.rank5,
        rank4: rank4 ?? this.rank4,
        rank3: rank3 ?? this.rank3,
        rank2: rank2 ?? this.rank2,
        rank1: rank1 ?? this.rank1,
        serifHeadings: serifHeadings ?? this.serifHeadings,
        brightness: brightness ?? this.brightness,
      );

  @override
  AppColors lerp(ThemeExtension<AppColors>? other, double t) {
    if (other is! AppColors) return this;
    return AppColors(
      bg: Color.lerp(bg, other.bg, t)!,
      surface: Color.lerp(surface, other.surface, t)!,
      surfaceAlt: Color.lerp(surfaceAlt, other.surfaceAlt, t)!,
      border: Color.lerp(border, other.border, t)!,
      accent: Color.lerp(accent, other.accent, t)!,
      cyan: Color.lerp(cyan, other.cyan, t)!,
      green: Color.lerp(green, other.green, t)!,
      red: Color.lerp(red, other.red, t)!,
      violet: Color.lerp(violet, other.violet, t)!,
      text: Color.lerp(text, other.text, t)!,
      textDim: Color.lerp(textDim, other.textDim, t)!,
      core: Color.lerp(core, other.core, t)!,
      regular: Color.lerp(regular, other.regular, t)!,
      rank6: Color.lerp(rank6, other.rank6, t)!,
      rank5: Color.lerp(rank5, other.rank5, t)!,
      rank4: Color.lerp(rank4, other.rank4, t)!,
      rank3: Color.lerp(rank3, other.rank3, t)!,
      rank2: Color.lerp(rank2, other.rank2, t)!,
      rank1: Color.lerp(rank1, other.rank1, t)!,
      serifHeadings: t < 0.5 ? serifHeadings : other.serifHeadings,
      brightness: t < 0.5 ? brightness : other.brightness,
    );
  }
}

/// 标题字体：浅色用宋体，深色用无衬线。
TextStyle headingStyle({
  double size = 16,
  Color? color,
  FontWeight weight = FontWeight.w800,
  double spacing = 0.4,
  double? height,
}) {
  final c = AppColors.current;
  return TextStyle(
    fontFamily: c.serifHeadings ? 'Source Han Serif SC' : null,
    fontFamilyFallback: c.serifHeadings
        ? const [
            'Noto Serif CJK SC',
            'Noto Serif SC',
            'Songti SC',
            'STSong',
            'SimSun',
            'serif',
          ]
        : null,
    fontSize: size,
    color: color ?? c.text,
    fontWeight: weight,
    letterSpacing: spacing,
    height: height,
  );
}

/// 等阶颜色（明日方舟稀有度）
Color rankColor(int rank) {
  final c = AppColors.current;
  switch (rank) {
    case 6:
      return c.rank6;
    case 5:
      return c.rank5;
    case 4:
      return c.rank4;
    case 3:
      return c.rank3;
    case 2:
      return c.rank2;
    default:
      return c.rank1;
  }
}

String rankRoman(int rank) {
  const r = ['', 'Ⅰ', 'Ⅱ', 'Ⅲ', 'Ⅳ', 'Ⅴ', 'Ⅵ'];
  return (rank >= 1 && rank <= 6) ? r[rank] : '$rank';
}

/// 等宽字体：编号 / 数值 / 英文微标签
const List<String> kMonoFallback = ['Consolas', 'monospace', 'Courier New'];

TextStyle mono({
  double size = 11,
  Color? color,
  FontWeight weight = FontWeight.w600,
  double spacing = 0.6,
  double? height,
}) =>
    TextStyle(
      fontFamily: 'Consolas',
      fontFamilyFallback: kMonoFallback,
      fontSize: size,
      color: color ?? AppColors.current.textDim,
      fontWeight: weight,
      letterSpacing: spacing,
      height: height,
    );

/// 切角造型：明日方舟式工业切角面板
/// [cut] 右上切角尺寸，[cutBottomLeft] 追加左下切角
class ChamferShape extends OutlinedBorder {
  final double cut;
  final bool cutBottomLeft;

  const ChamferShape({
    this.cut = 10,
    this.cutBottomLeft = false,
    super.side,
  });

  @override
  OutlinedBorder copyWith({BorderSide? side}) => ChamferShape(
        cut: cut,
        cutBottomLeft: cutBottomLeft,
        side: side ?? this.side,
      );

  @override
  EdgeInsetsGeometry get dimensions => EdgeInsets.all(side.width);

  Path _path(Rect r, double c) {
    final p = Path();
    p.moveTo(r.left, r.top);
    p.lineTo(r.right - c, r.top);
    p.lineTo(r.right, r.top + c);
    p.lineTo(r.right, r.bottom);
    if (cutBottomLeft) {
      p.lineTo(r.left + c, r.bottom);
      p.lineTo(r.left, r.bottom - c);
    } else {
      p.lineTo(r.left, r.bottom);
    }
    p.close();
    return p;
  }

  double _cutFor(Rect r) => cut.clamp(0.0, r.shortestSide / 2);

  @override
  Path getOuterPath(Rect rect, {TextDirection? textDirection}) =>
      _path(rect, _cutFor(rect));

  @override
  Path getInnerPath(Rect rect, {TextDirection? textDirection}) =>
      _path(rect.deflate(side.width), _cutFor(rect.deflate(side.width)));

  @override
  void paint(Canvas canvas, Rect rect, {TextDirection? textDirection}) {
    if (side.style == BorderStyle.none || side.width <= 0) return;
    canvas.drawPath(
      getOuterPath(rect.deflate(side.width / 2)),
      side.toPaint(),
    );
  }

  @override
  ShapeBorder scale(double t) => ChamferShape(
        cut: cut * t,
        cutBottomLeft: cutBottomLeft,
        side: side.scale(t),
      );

  @override
  ShapeBorder? lerpFrom(ShapeBorder? a, double t) {
    if (a is ChamferShape) {
      return ChamferShape(
        cut: lerpDouble(a.cut, cut, t)!,
        cutBottomLeft: cutBottomLeft,
        side: BorderSide.lerp(a.side, side, t),
      );
    }
    return super.lerpFrom(a, t);
  }

  @override
  ShapeBorder? lerpTo(ShapeBorder? b, double t) {
    if (b is ChamferShape) {
      return ChamferShape(
        cut: lerpDouble(cut, b.cut, t)!,
        cutBottomLeft: cutBottomLeft,
        side: BorderSide.lerp(side, b.side, t),
      );
    }
    return super.lerpTo(b, t);
  }
}

/// 切角面板装饰（填色 / 渐变 / 描边一次到位）
ShapeDecoration chamferBox({
  double cut = 10,
  bool cutBottomLeft = false,
  Color? color,
  Gradient? gradient,
  BorderSide? side,
  List<BoxShadow>? shadow,
}) =>
    ShapeDecoration(
      color: color,
      gradient: gradient,
      shadows: shadow,
      shape: ChamferShape(
        cut: cut,
        cutBottomLeft: cutBottomLeft,
        side: side ?? BorderSide(color: AppColors.current.border),
      ),
    );

/// 页面转场：淡入 + 轻微上浮，终端切换感
class _ProtocolTransitionsBuilder extends PageTransitionsBuilder {
  const _ProtocolTransitionsBuilder();

  @override
  Widget buildTransitions<T>(
    PageRoute<T> route,
    BuildContext context,
    Animation<double> animation,
    Animation<double> secondaryAnimation,
    Widget child,
  ) {
    final curved = CurvedAnimation(
      parent: animation,
      curve: Curves.easeOutCubic,
      reverseCurve: Curves.easeIn,
    );
    return FadeTransition(
      opacity: curved,
      child: SlideTransition(
        position: Tween<Offset>(
          begin: const Offset(0, 0.018),
          end: Offset.zero,
        ).animate(curved),
        child: child,
      ),
    );
  }
}

ThemeData buildTheme([AppThemeMode mode = AppThemeMode.dark]) {
  final c = mode == AppThemeMode.light ? AppColors.light : AppColors.dark;
  AppColors.current = c;

  final base = c.brightness == Brightness.light
      ? ThemeData.light(useMaterial3: true)
      : ThemeData.dark(useMaterial3: true);

  return base.copyWith(
    brightness: c.brightness,
    scaffoldBackgroundColor: c.bg,
    colorScheme: base.colorScheme.copyWith(
      brightness: c.brightness,
      primary: c.accent,
      secondary: c.cyan,
      surface: c.surface,
      error: c.red,
    ),
    extensions: [c],
    appBarTheme: AppBarTheme(
      backgroundColor: Colors.transparent,
      surfaceTintColor: Colors.transparent,
      elevation: 0,
      scrolledUnderElevation: 0,
      centerTitle: false,
      titleTextStyle: headingStyle(
        size: 17,
        color: c.text,
        spacing: 0.5,
      ),
      iconTheme: IconThemeData(color: c.textDim),
    ),
    floatingActionButtonTheme: FloatingActionButtonThemeData(
      backgroundColor: c.surfaceAlt,
      foregroundColor: c.text,
      shape: ChamferShape(
        cut: 8,
        side: BorderSide(color: c.border),
      ),
    ),
    cardTheme: CardThemeData(
      color: c.surface,
      elevation: 0,
      margin: EdgeInsets.zero,
      shape: ChamferShape(
        cut: 12,
        side: BorderSide(color: c.border),
      ),
    ),
    dialogTheme: DialogThemeData(
      backgroundColor: c.surface,
      shape: ChamferShape(
        cut: 14,
        side: BorderSide(color: c.border),
      ),
    ),
    popupMenuTheme: PopupMenuThemeData(
      color: c.surfaceAlt,
      shape: ChamferShape(
        cut: 10,
        side: BorderSide(color: c.border),
      ),
    ),
    dividerTheme: DividerThemeData(color: c.border, thickness: 1),
    textTheme: base.textTheme.apply(
      bodyColor: c.text,
      displayColor: c.text,
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: c.surfaceAlt,
      isDense: true,
      hintStyle: TextStyle(color: c.textDim, fontSize: 13),
      prefixIconColor: c.textDim,
      contentPadding:
          const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(3),
        borderSide: BorderSide(color: c.border),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(3),
        borderSide: BorderSide(color: c.border),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(3),
        borderSide:
            BorderSide(color: c.accent.withValues(alpha: 0.7), width: 1.2),
      ),
    ),
    chipTheme: base.chipTheme.copyWith(
      backgroundColor: c.surfaceAlt,
      selectedColor: c.accent.withValues(alpha: 0.16),
      side: BorderSide(color: c.border),
      labelStyle: TextStyle(color: c.text, fontSize: 12),
      shape: ChamferShape(cut: 6, side: BorderSide(color: c.border)),
    ),
    scrollbarTheme: ScrollbarThemeData(
      thumbColor: WidgetStateProperty.resolveWith((states) =>
          states.contains(WidgetState.hovered) ||
                  states.contains(WidgetState.dragged)
              ? c.accent.withValues(alpha: 0.55)
              : c.border),
      radius: const Radius.circular(2),
      thickness: WidgetStateProperty.all(5),
    ),
    textButtonTheme: TextButtonThemeData(
      style: TextButton.styleFrom(
        foregroundColor: c.accent,
        shape: const ChamferShape(cut: 6),
      ),
    ),
    tooltipTheme: TooltipThemeData(
      decoration: BoxDecoration(
        color: c.surfaceAlt,
        borderRadius: BorderRadius.circular(3),
        border: Border.all(color: c.border),
      ),
      textStyle: TextStyle(color: c.text, fontSize: 11),
    ),
    progressIndicatorTheme:
        ProgressIndicatorThemeData(color: c.accent),
    pageTransitionsTheme: const PageTransitionsTheme(
      builders: {
        TargetPlatform.android: _ProtocolTransitionsBuilder(),
        TargetPlatform.windows: _ProtocolTransitionsBuilder(),
        TargetPlatform.linux: _ProtocolTransitionsBuilder(),
        TargetPlatform.macOS: _ProtocolTransitionsBuilder(),
        TargetPlatform.iOS: _ProtocolTransitionsBuilder(),
      },
    ),
  );
}