import 'package:flutter/material.dart';

import 'theme.dart';

/// 解析游戏内富文本标记：<@ba.vup>高亮</>、<@autochess.gray>灰</> 等
List<InlineSpan> parseRichText(String text, TextStyle base) {
  final spans = <InlineSpan>[];
  final stack = <TextStyle>[base];
  final re = RegExp(r'<@[\w.\-]+>|</>');
  var last = 0;
  for (final m in re.allMatches(text)) {
    if (m.start > last) {
      spans.add(TextSpan(text: text.substring(last, m.start), style: stack.last));
    }
    final tag = m.group(0)!;
    if (tag == '</>') {
      if (stack.length > 1) stack.removeLast();
    } else {
      stack.add(_styleFor(tag, stack.last));
    }
    last = m.end;
  }
  if (last < text.length) {
    spans.add(TextSpan(text: text.substring(last), style: stack.last));
  }
  return spans;
}

TextStyle _styleFor(String tag, TextStyle parent) {
  final t = tag.toLowerCase();
  if (t.contains('vup') || t.contains('kw')) {
    return parent.copyWith(color: AppColors.current.cyan, fontWeight: FontWeight.w600);
  }
  if (t.contains('vdown')) {
    return parent.copyWith(color: AppColors.current.red);
  }
  if (t.contains('dgreen')) {
    return parent.copyWith(color: AppColors.current.green);
  }
  if (t.contains('gray') || t.contains('grey')) {
    return parent.copyWith(color: AppColors.current.textDim);
  }
  return parent;
}

/// 富文本描述
class RichDesc extends StatelessWidget {
  final String text;
  final TextStyle? style;
  final int? maxLines;

  const RichDesc(this.text, {super.key, this.style, this.maxLines});

  @override
  Widget build(BuildContext context) {
    AppColors.of(context);
    final base = style ??
        TextStyle(
            fontSize: 13.5, height: 1.55, color: AppColors.current.text);
    return Text.rich(
      TextSpan(children: parseRichText(text, base)),
      maxLines: maxLines,
      overflow: maxLines == null ? null : TextOverflow.ellipsis,
    );
  }
}

/// 英文微标签：终端编号感
class MicroLabel extends StatelessWidget {
  final String text;
  final Color? color;
  final double size;

  const MicroLabel(this.text,
      {super.key, this.color, this.size = 9.5});

  @override
  Widget build(BuildContext context) {
    AppColors.of(context);
    return Text(
      text.toUpperCase(),
      style: mono(
          size: size,
          color: color ?? AppColors.current.textDim,
          spacing: 1.6,
          weight: FontWeight.w700),
      maxLines: 1,
      overflow: TextOverflow.ellipsis,
    );
  }
}

/// 等阶徽章：双切角 + 等宽罗马数字
class RankBadge extends StatelessWidget {
  final int rank;
  final double size;

  const RankBadge(this.rank, {super.key, this.size = 26});

  @override
  Widget build(BuildContext context) {
    AppColors.of(context);
    final c = rankColor(rank);
    return Container(
      width: size,
      height: size,
      alignment: Alignment.center,
      decoration: chamferBox(
        cut: size * 0.26,
        cutBottomLeft: true,
        color: c.withValues(alpha: 0.14),
        side: BorderSide(color: c.withValues(alpha: 0.7)),
      ),
      child: Text(
        rankRoman(rank),
        style: mono(
          size: size * 0.5,
          color: c,
          weight: FontWeight.w700,
          spacing: 0,
          height: 1,
        ),
      ),
    );
  }
}

/// 盟约小标签：切角铭牌
class BondTag extends StatelessWidget {
  final String name;
  final bool isCore;
  final VoidCallback? onTap;

  const BondTag(this.name,
      {super.key, this.isCore = false, this.onTap});

  @override
  Widget build(BuildContext context) {
    AppColors.of(context);
    final c = isCore ? AppColors.current.core : AppColors.current.regular;
    final child = Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: chamferBox(
        cut: 5,
        color: c.withValues(alpha: 0.12),
        side: BorderSide(color: c.withValues(alpha: 0.45)),
      ),
      child: Text(name,
          style: TextStyle(fontSize: 11.5, color: c, height: 1.2)),
    );
    if (onTap == null) return child;
    return InkWell(
      onTap: onTap,
      customBorder: const ChamferShape(cut: 5),
      child: child,
    );
  }
}

/// 分区标题 → 终端代号
const Map<String, String> _sectionCodes = {
  '盟约效果': 'BOND EFFECT',
  '相关词条': 'GLOSSARY',
  '叠层教程': 'STACK GUIDE',
  '搭配推荐': 'SYNERGY',
  '所属干员': 'OPERATORS',
  '相关策略': 'S.W.E.E.P.',
  '干员特质': 'TRAIT',
  '所属盟约': 'BONDS',
  '赛季资料': 'SEASONS',
  '基础规则': 'RULES',
  '模拟模式': 'MODES',
  '数据来源与说明': 'SOURCES',
};

/// 带标题的分区卡片：切角面板 + 代号微标签 + 渐变分隔线
class SectionCard extends StatelessWidget {
  final String title;
  final IconData? icon;
  final Widget? trailing;
  final Widget child;
  final EdgeInsetsGeometry padding;

  /// 右侧英文代号；不传时按标题从内置映射推导。
  final String? code;

  const SectionCard({
    super.key,
    required this.title,
    this.icon,
    this.trailing,
    required this.child,
    this.padding = const EdgeInsets.fromLTRB(16, 14, 16, 16),
    this.code,
  });

  @override
  Widget build(BuildContext context) {
    AppColors.of(context);
    final codeText = code ??
        _sectionCodes[title] ??
        (title.contains('调整') ? 'PATCH NOTES' : 'DATA');
    return Container(
      padding: padding,
      decoration: chamferBox(
        cut: 12,
        color: AppColors.current.surface,
        side: BorderSide(color: AppColors.current.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          LayoutBuilder(builder: (context, c) {
            // 窄屏下代号让位给标题，避免「12月02日 平…」这类截断
            final showCode = c.maxWidth >= 430;
            return Row(
              children: [
                if (icon != null) ...[
                  Container(
                    width: 26,
                    height: 26,
                    alignment: Alignment.center,
                    decoration: chamferBox(
                      cut: 6,
                      color: AppColors.current.accent.withValues(alpha: 0.10),
                      side: BorderSide(
                          color: AppColors.current.accent.withValues(alpha: 0.35)),
                    ),
                    child: Icon(icon, size: 15, color: AppColors.current.accent),
                  ),
                  const SizedBox(width: 9),
                ],
                Expanded(
                  child: Row(
                    children: [
                      Flexible(
                        child: Text(title,
                            style: headingStyle(
                                size: 15,
                                spacing: 0.4,
                                color: AppColors.current.text),
                            overflow: TextOverflow.ellipsis),
                      ),
                      if (showCode) ...[
                        const SizedBox(width: 8),
                        MicroLabel(codeText,
                            color: AppColors.current.textDim.withValues(alpha: 0.75)),
                      ],
                    ],
                  ),
                ),
                if (trailing != null) ...[
                  const SizedBox(width: 8),
                  ?trailing,
                ],
              ],
            );
          }),
          const SizedBox(height: 10),
          Container(
            height: 1,
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [
                  AppColors.current.accent.withValues(alpha: 0.45),
                  AppColors.current.border.withValues(alpha: 0.6),
                  AppColors.current.border.withValues(alpha: 0.15),
                ],
                stops: const [0, 0.35, 1],
              ),
            ),
          ),
          const SizedBox(height: 12),
          child,
        ],
      ),
    );
  }
}

/// 列表分组标题：斜切色标 + 代号
class GroupHeader extends StatelessWidget {
  final String title;
  final String sub;
  final Color color;
  final String code;

  const GroupHeader({
    super.key,
    required this.title,
    required this.sub,
    required this.color,
    required this.code,
  });

  @override
  Widget build(BuildContext context) {
    AppColors.of(context);
    return Padding(
      padding: const EdgeInsets.only(bottom: 10, top: 4),
      child: Row(
        children: [
          Transform(
            transform: Matrix4.skewX(-0.35),
            child: Container(width: 5, height: 18, color: color),
          ),
          const SizedBox(width: 10),
          Text(title,
              style: headingStyle(
                  size: 16,
                  spacing: 0.5,
                  color: AppColors.current.text)),
          const SizedBox(width: 8),
          MicroLabel(code, color: color.withValues(alpha: 0.85)),
          const SizedBox(width: 10),
          Expanded(
            child: Text(sub,
                style:
                    TextStyle(fontSize: 12, color: AppColors.current.textDim),
                overflow: TextOverflow.ellipsis),
          ),
        ],
      ),
    );
  }
}

/// 可点击卡片：切角面板，悬停描边点亮 + 四角取景框反馈
class HoverCard extends StatefulWidget {
  final Widget child;
  final VoidCallback? onTap;
  final EdgeInsetsGeometry padding;
  final EdgeInsetsGeometry? margin;
  final double radius;
  final Color? color;
  final Gradient? gradient;

  const HoverCard({
    super.key,
    required this.child,
    this.onTap,
    this.padding = const EdgeInsets.all(12),
    this.margin,
    this.radius = 12,
    this.color,
    this.gradient,
  });

  @override
  State<HoverCard> createState() => _HoverCardState();
}

class _HoverCardState extends State<HoverCard> {
  bool _hover = false;

  @override
  Widget build(BuildContext context) {
    AppColors.of(context);
    final active = _hover && widget.onTap != null;
    final cut = (widget.radius * 0.8).clamp(6.0, 12.0);
    final color = widget.color ?? AppColors.current.surfaceAlt;
    return MouseRegion(
      cursor: widget.onTap == null
          ? MouseCursor.defer
          : SystemMouseCursors.click,
      onEnter: (_) => setState(() => _hover = true),
      onExit: (_) => setState(() => _hover = false),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 140),
        curve: Curves.easeOut,
        margin: widget.margin,
        decoration: chamferBox(
          cut: cut,
          color: widget.gradient == null ? color : null,
          gradient: widget.gradient,
          side: BorderSide(
            color: active
                ? AppColors.current.accent.withValues(alpha: 0.65)
                : AppColors.current.border.withValues(alpha: 0.8),
          ),
          shadow: active
              ? [
                  BoxShadow(
                    color: AppColors.current.accent.withValues(alpha: 0.10),
                    blurRadius: 18,
                    spreadRadius: -2,
                  ),
                ]
              : null,
        ),
        child: Stack(
          children: [
            Material(
              color: Colors.transparent,
              child: InkWell(
                onTap: widget.onTap,
                customBorder: ChamferShape(cut: cut),
                child: Padding(padding: widget.padding, child: widget.child),
              ),
            ),
            Positioned.fill(
              child: IgnorePointer(
                child: AnimatedOpacity(
                  opacity: active ? 1 : 0,
                  duration: const Duration(milliseconds: 140),
                  child: CustomPaint(
                    painter: _CornerBrackets(
                        color: AppColors.current.accent.withValues(alpha: 0.9)),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// 四角取景框：悬停时的战术瞄准反馈
class _CornerBrackets extends CustomPainter {
  final Color color;

  _CornerBrackets({required this.color});

  @override
  void paint(Canvas canvas, Size size) {
    final p = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.5;
    const l = 9.0;
    const i = 3.0;
    final w = size.width, h = size.height;
    // 左上
    canvas.drawLine(const Offset(i, i + l), const Offset(i, i), p);
    canvas.drawLine(const Offset(i, i), const Offset(i + l, i), p);
    // 右上（切角侧缩短）
    canvas.drawLine(Offset(w - i - l, i), Offset(w - i - 4, i), p);
    canvas.drawLine(Offset(w - i, i + 4), Offset(w - i, i + l), p);
    // 左下
    canvas.drawLine(Offset(i, h - i - l), Offset(i, h - i), p);
    canvas.drawLine(Offset(i, h - i), Offset(i + l, h - i), p);
    // 右下
    canvas.drawLine(Offset(w - i - l, h - i), Offset(w - i, h - i), p);
    canvas.drawLine(Offset(w - i, h - i - l), Offset(w - i, h - i), p);
  }

  @override
  bool shouldRepaint(covariant _CornerBrackets oldDelegate) =>
      oldDelegate.color != color;
}

/// 终端背景：坐标网格 + 两翼氛围光
class GridBackdrop extends StatelessWidget {
  const GridBackdrop({super.key});

  @override
  Widget build(BuildContext context) {
    AppColors.of(context);
    return CustomPaint(
      painter: _GridPainter(AppColors.current),
      size: Size.infinite,
    );
  }
}

class _GridPainter extends CustomPainter {
  final AppColors palette;

  const _GridPainter(this.palette);

  @override
  void paint(Canvas canvas, Size size) {
    final line = Paint()
      ..color = palette.textDim.withValues(alpha: 0.045)
      ..strokeWidth = 1;
    final major = Paint()
      ..color = palette.textDim.withValues(alpha: 0.075)
      ..strokeWidth = 1;
    const step = 32.0;
    var i = 0;
    for (var x = 0.0; x <= size.width; x += step, i++) {
      canvas.drawLine(Offset(x, 0), Offset(x, size.height), i % 4 == 0 ? major : line);
    }
    i = 0;
    for (var y = 0.0; y <= size.height; y += step, i++) {
      canvas.drawLine(Offset(0, y), Offset(size.width, y), i % 4 == 0 ? major : line);
    }
    // 左上琥珀氛围光
    final glowA = Paint()
      ..shader = RadialGradient(
        colors: [
          palette.accent.withValues(alpha: 0.055),
          palette.accent.withValues(alpha: 0),
        ],
      ).createShader(Rect.fromCircle(
          center: Offset(size.width * 0.12, -40), radius: size.width * 0.55));
    canvas.drawRect(Offset.zero & size, glowA);
    // 右下电光蓝氛围光
    final glowB = Paint()
      ..shader = RadialGradient(
        colors: [
          palette.regular.withValues(alpha: 0.05),
          palette.regular.withValues(alpha: 0),
        ],
      ).createShader(Rect.fromCircle(
          center: Offset(size.width * 0.95, size.height + 60),
          radius: size.width * 0.6));
    canvas.drawRect(Offset.zero & size, glowB);
  }

  @override
  bool shouldRepaint(covariant _GridPainter oldDelegate) =>
      oldDelegate.palette != palette;
}

/// 状态指示灯：呼吸脉冲
class StatusLed extends StatefulWidget {
  final Color? color;
  final double size;

  const StatusLed({super.key, this.color, this.size = 7});

  @override
  State<StatusLed> createState() => _StatusLedState();
}

class _StatusLedState extends State<StatusLed>
    with SingleTickerProviderStateMixin {
  late final AnimationController _ctrl = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1400),
  );

  late final AppLifecycleListener _lifecycle =
      AppLifecycleListener(onStateChange: _onLifecycleChanged);

  bool _foreground = true;

  @override
  void initState() {
    super.initState();
    _lifecycle; // 注册前后台监听
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _syncAnimation();
  }

  void _onLifecycleChanged(AppLifecycleState state) {
    _foreground = state == AppLifecycleState.resumed ||
        state == AppLifecycleState.inactive;
    _syncAnimation();
  }

  /// 只在窗口可见、且系统未要求减少动画时呼吸，避免后台空耗。
  void _syncAnimation() {
    final enabled = _foreground &&
        TickerMode.valuesOf(context).enabled &&
        !MediaQuery.disableAnimationsOf(context);
    if (enabled && !_ctrl.isAnimating) {
      _ctrl.repeat(reverse: true);
    } else if (!enabled && _ctrl.isAnimating) {
      _ctrl.stop();
      if (mounted) setState(() {});
    }
  }

  @override
  void dispose() {
    _lifecycle.dispose();
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    AppColors.of(context);
    return AnimatedBuilder(
      animation: _ctrl,
      builder: (context, _) {
        final t = Curves.easeInOut.transform(_ctrl.value);
        final color = widget.color ?? AppColors.current.green;
        return Container(
          width: widget.size,
          height: widget.size,
          decoration: BoxDecoration(
            color: color.withValues(alpha: 0.45 + 0.55 * t),
            shape: BoxShape.circle,
            boxShadow: [
              BoxShadow(
                color: color.withValues(alpha: 0.25 + 0.35 * t),
                blurRadius: 6 + 4 * t,
              ),
            ],
          ),
        );
      },
    );
  }
}

/// 空状态提示
class EmptyHint extends StatelessWidget {
  final String text;

  const EmptyHint(this.text, {super.key});

  @override
  Widget build(BuildContext context) {
    AppColors.of(context);
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 28),
      child: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.radar, size: 22, color: AppColors.current.textDim.withValues(alpha: 0.6)),
            const SizedBox(height: 8),
            Text(text,
                style: TextStyle(color: AppColors.current.textDim, fontSize: 13)),
            const SizedBox(height: 4),
            MicroLabel('NO SIGNAL',
                color: AppColors.current.textDim.withValues(alpha: 0.5)),
          ],
        ),
      ),
    );
  }
}
