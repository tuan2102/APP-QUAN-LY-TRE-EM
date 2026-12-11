import 'dart:math' as math;

import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/router/app_routes.dart';

/// Nhắc 20-20-20 (Bước 11): mỗi 20 phút nhìn xa 6 mét trong 20 giây.
/// Có đếm ngược và hình minh họa động (vẽ bằng Flutter, không cần file Lottie).
class EyeRestScreen extends StatefulWidget {
  const EyeRestScreen({super.key, this.seconds = 20});

  final int seconds;

  @override
  State<EyeRestScreen> createState() => _EyeRestScreenState();
}

class _EyeRestScreenState extends State<EyeRestScreen> with TickerProviderStateMixin {
  late final AnimationController _countdown = AnimationController(
    vsync: this,
    duration: Duration(seconds: widget.seconds),
  );

  // Chuyển động nhẹ của mây/chim cho trẻ có cái để nhìn theo
  late final AnimationController _scene = AnimationController(vsync: this, duration: const Duration(seconds: 6))
    ..repeat();

  bool _started = false;

  @override
  void initState() {
    super.initState();
    _countdown.addStatusListener((status) {
      if (status == AnimationStatus.completed) setState(() {});
    });
  }

  @override
  void dispose() {
    _countdown.dispose();
    _scene.dispose();
    super.dispose();
  }

  void _start() {
    setState(() => _started = true);
    _countdown.forward(from: 0);
  }

  void _close() {
    if (context.canPop()) {
      context.pop();
    } else {
      context.go(AppRoutes.childHome);
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final done = _countdown.isCompleted;

    return Scaffold(
      appBar: AppBar(title: const Text('Nghỉ mắt 20-20-20')),
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 480),
            child: ListView(
              padding: const EdgeInsets.all(24),
              children: [
                AspectRatio(
                  aspectRatio: 1.3,
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(28),
                    child: AnimatedBuilder(
                      animation: Listenable.merge([_scene, _countdown]),
                      builder: (context, _) => CustomPaint(
                        painter: _FarAwayScenePainter(
                          phase: _scene.value,
                          progress: _countdown.value,
                          sky: scheme.primaryContainer,
                          ground: scheme.tertiaryContainer,
                          accent: scheme.primary,
                        ),
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 24),
                Semantics(
                  liveRegion: true,
                  child: AnimatedBuilder(
                    animation: _countdown,
                    builder: (context, _) {
                      final left = (widget.seconds * (1 - _countdown.value)).ceil();
                      return Text(
                        done ? 'Giỏi lắm! 🎉' : (_started ? '$left giây' : '20 giây'),
                        textAlign: TextAlign.center,
                        style: theme.textTheme.displayMedium?.copyWith(
                          fontWeight: FontWeight.w800,
                          color: scheme.primary,
                          fontFeatures: const [FontFeature.tabularFigures()],
                        ),
                      );
                    },
                  ),
                ),
                const SizedBox(height: 12),
                Text(
                  done
                      ? 'Mắt con đã được nghỉ ngơi. Nhớ chớp mắt thường xuyên và ngồi cách màn hình một sải tay nhé!'
                      : 'Con nhìn ra cửa sổ hoặc một vật ở xa khoảng 6 mét (dài bằng 3 chiếc giường) '
                            'trong 20 giây. Chớp mắt nhẹ nhàng nhé!',
                  textAlign: TextAlign.center,
                  style: theme.textTheme.titleMedium,
                ),
                const SizedBox(height: 28),
                if (done)
                  FilledButton.icon(
                    onPressed: _close,
                    icon: const Icon(Icons.check_rounded),
                    label: const Text('Xong'),
                  )
                else if (!_started)
                  FilledButton.icon(
                    onPressed: _start,
                    icon: const Icon(Icons.visibility_rounded),
                    label: const Text('Bắt đầu đếm ngược'),
                  )
                else
                  OutlinedButton(onPressed: _close, child: const Text('Để lúc khác')),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Cảnh đồi xa, mặt trời, mây, chim bay + vòng đếm ngược.
class _FarAwayScenePainter extends CustomPainter {
  _FarAwayScenePainter({
    required this.phase,
    required this.progress,
    required this.sky,
    required this.ground,
    required this.accent,
  });

  final double phase;
  final double progress;
  final Color sky;
  final Color ground;
  final Color accent;

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    canvas.drawRect(Offset.zero & size, Paint()..color = sky);

    // Mặt trời
    canvas.drawCircle(Offset(w * 0.78, h * 0.24), h * 0.11, Paint()..color = const Color(0xFFFFC94D));

    // Mây trôi
    final cloud = Paint()..color = Colors.white.withValues(alpha: 0.9);
    for (var i = 0; i < 2; i++) {
      final x = ((phase + i * 0.5) % 1.0) * (w + 160) - 80;
      final y = h * (0.18 + i * 0.12);
      canvas.drawOval(Rect.fromCenter(center: Offset(x, y), width: 80, height: 28), cloud);
      canvas.drawOval(Rect.fromCenter(center: Offset(x + 22, y - 10), width: 50, height: 26), cloud);
    }

    // Chim bay xa
    final bird = Paint()
      ..color = accent
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2
      ..strokeCap = StrokeCap.round;
    final bx = w * (0.15 + 0.5 * phase);
    final by = h * 0.36 + math.sin(phase * math.pi * 4) * 6;
    final wing = 6 + math.sin(phase * math.pi * 12) * 3;
    canvas.drawPath(
      Path()
        ..moveTo(bx - 10, by - wing)
        ..quadraticBezierTo(bx - 5, by, bx, by)
        ..quadraticBezierTo(bx + 5, by, bx + 10, by - wing),
      bird,
    );

    // Đồi xa và gần
    final far = Paint()..color = Color.lerp(ground, sky, 0.45)!;
    canvas.drawPath(
      Path()
        ..moveTo(0, h * 0.7)
        ..quadraticBezierTo(w * 0.3, h * 0.5, w * 0.6, h * 0.68)
        ..quadraticBezierTo(w * 0.85, h * 0.56, w, h * 0.66)
        ..lineTo(w, h)
        ..lineTo(0, h)
        ..close(),
      far,
    );
    canvas.drawPath(
      Path()
        ..moveTo(0, h * 0.86)
        ..quadraticBezierTo(w * 0.5, h * 0.72, w, h * 0.88)
        ..lineTo(w, h)
        ..lineTo(0, h)
        ..close(),
      Paint()..color = ground,
    );

    // Cây nhỏ ở xa (vật để trẻ nhìn)
    final treeX = w * 0.32;
    final treeBase = h * 0.6;
    canvas.drawRect(Rect.fromLTWH(treeX - 2, treeBase - 14, 4, 14), Paint()..color = const Color(0xFF8D6E63));
    canvas.drawCircle(Offset(treeX, treeBase - 20), 10, Paint()..color = const Color(0xFF43A047));

    // Vòng đếm ngược
    if (progress > 0) {
      final center = Offset(w * 0.5, h * 0.42);
      final radius = h * 0.3;
      canvas.drawCircle(
        center,
        radius,
        Paint()
          ..color = Colors.white.withValues(alpha: 0.35)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 8,
      );
      canvas.drawArc(
        Rect.fromCircle(center: center, radius: radius),
        -math.pi / 2,
        math.pi * 2 * progress,
        false,
        Paint()
          ..color = accent
          ..style = PaintingStyle.stroke
          ..strokeWidth = 8
          ..strokeCap = StrokeCap.round,
      );
    }
  }

  @override
  bool shouldRepaint(_FarAwayScenePainter old) => old.phase != phase || old.progress != progress;
}
