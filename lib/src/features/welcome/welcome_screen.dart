import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../l10n/app_localizations.dart';
import '../../providers.dart';
import '../../ui/theme/theme.dart';

/// Màn chào lần mở đầu: 3 trang, bỏ qua được, không xin quyền nào (AC-34).
class WelcomeScreen extends ConsumerStatefulWidget {
  const WelcomeScreen({super.key});

  @override
  ConsumerState<WelcomeScreen> createState() => _WelcomeScreenState();
}

class _WelcomeScreenState extends ConsumerState<WelcomeScreen> {
  final _pages = PageController();
  int _page = 0;

  @override
  void dispose() {
    _pages.dispose();
    super.dispose();
  }

  void _finish() => ref.read(settingsRepositoryProvider).setOnboardingDone();

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final colors = context.orbiday;
    final pages = [
      (l.welcomeTitle1, l.welcomeBody1, _ArtPage.habits),
      (l.welcomeTitle2, l.welcomeBody2, _ArtPage.today),
      (l.welcomeTitle3, l.welcomeBody3, _ArtPage.private),
    ];
    final last = _page == pages.length - 1;
    return Scaffold(
      body: SafeArea(
        bottom: false,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Align(
              alignment: AlignmentDirectional.centerEnd,
              child: Padding(
                padding: const EdgeInsets.fromLTRB(0, 4, 8, 0),
                child: TextButton(
                  style: TextButton.styleFrom(
                    foregroundColor: colors.skipped,
                  ),
                  onPressed: _finish,
                  child: Text(l.skip),
                ),
              ),
            ),
            Expanded(
              child: PageView(
                controller: _pages,
                onPageChanged: (i) => setState(() => _page = i),
                children: [
                  for (final (title, body, art) in pages)
                    SingleChildScrollView(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 28,
                        vertical: 8,
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          SizedBox(
                            height: 270,
                            child: Center(
                              child: SizedBox(
                                width: 280,
                                height: 220,
                                child: CustomPaint(
                                  painter: _WelcomePainter(
                                    art: art,
                                    scheme: theme.colorScheme,
                                    colors: colors,
                                  ),
                                  isComplex: true,
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(height: 16),
                          Semantics(
                            header: true,
                            child: Text(title, style: theme.textTheme.displaySmall),
                          ),
                          const SizedBox(height: 12),
                          Text(
                            body,
                            style: theme.textTheme.bodyLarge?.copyWith(
                              color: theme.colorScheme.onSurfaceVariant,
                            ),
                          ),
                        ],
                      ),
                    ),
                ],
              ),
            ),
            Semantics(
              label: l.welcomePageOf(_page + 1),
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: 8),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    for (var i = 0; i < pages.length; i++)
                      AnimatedContainer(
                        duration: OrbidayMotion.tick,
                        curve: OrbidayMotion.standardCurve,
                        margin: const EdgeInsets.symmetric(horizontal: 4),
                        width: i == _page ? 24 : 8,
                        height: 8,
                        decoration: BoxDecoration(
                          color: i == _page
                              ? theme.colorScheme.primary
                              : theme.colorScheme.outlineVariant,
                          borderRadius: BorderRadius.circular(4),
                        ),
                      ),
                  ],
                ),
              ),
            ),
            SafeArea(
              top: false,
              child: Padding(
                padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
                child: FilledButton(
                  style: FilledButton.styleFrom(
                    minimumSize: const Size.fromHeight(OrbidaySize.buttonH),
                  ),
                  onPressed: last
                      ? _finish
                      : () => _pages.nextPage(
                          duration: OrbidayMotion.sink,
                          curve: OrbidayMotion.standardCurve,
                        ),
                  child: Text(last ? l.getStarted : l.next),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

enum _ArtPage { habits, today, private }

/// Minh họa ba trang chào, vẽ theo `design/hifi` (Batch 1).
class _WelcomePainter extends CustomPainter {
  const _WelcomePainter({
    required this.art,
    required this.scheme,
    required this.colors,
  });

  final _ArtPage art;
  final ColorScheme scheme;
  final OrbidayColors colors;

  @override
  void paint(Canvas canvas, Size size) {
    canvas.save();
    canvas.scale(size.width / 280, size.height / 220);
    switch (art) {
      case _ArtPage.habits:
        _habits(canvas);
      case _ArtPage.today:
        _today(canvas);
      case _ArtPage.private:
        _private(canvas);
    }
    canvas.restore();
  }

  Paint _stroke(Color color, double width) => Paint()
    ..style = PaintingStyle.stroke
    ..strokeWidth = width
    ..strokeCap = StrokeCap.round
    ..color = color;

  Paint _fill(Color color) => Paint()..color = color;

  void _dashedCircle(Canvas canvas, Offset center, double radius) {
    final paint = _stroke(scheme.outlineVariant, 2);
    final circumference = 2 * math.pi * radius;
    const dash = 2.0;
    const gap = 7.0;
    final count = (circumference / (dash + gap)).floor();
    for (var i = 0; i < count; i++) {
      final start = i * (dash + gap) / radius;
      final sweep = dash / radius;
      canvas.drawArc(
        Rect.fromCircle(center: center, radius: radius),
        start,
        sweep,
        false,
        paint,
      );
    }
  }

  void _dashedArc(
    Canvas canvas,
    Offset center,
    double radius,
    double start,
    double sweep,
  ) {
    final paint = _stroke(scheme.outlineVariant, 3);
    const dash = 2.0;
    const gap = 7.0;
    final step = (dash + gap) / radius;
    var angle = start;
    while (angle < start + sweep) {
      canvas.drawArc(
        Rect.fromCircle(center: center, radius: radius),
        angle,
        math.min(dash / radius, start + sweep - angle),
        false,
        paint,
      );
      angle += step;
    }
  }

  void _habits(Canvas canvas) {
    final center = const Offset(140, 110);
    _dashedCircle(canvas, center, 88);

    final ring = Rect.fromCircle(center: center, radius: 40);
    canvas.drawArc(ring, 0, math.pi * 2, false, _stroke(scheme.primaryContainer, 13));
    canvas.drawArc(ring, math.pi, 2.5, false, _stroke(scheme.primary, 13));
    canvas.drawCircle(const Offset(174, 87), 13, _fill(colors.sunMark));

    canvas.drawCircle(const Offset(77, 48), 22, _fill(scheme.primary));
    final check = _stroke(scheme.onPrimary, 4);
    canvas.drawPath(
      Path()
        ..moveTo(67, 48)
        ..lineTo(74, 55)
        ..lineTo(87, 41),
      check,
    );

    final smallRing = Rect.fromCircle(center: const Offset(218, 78), radius: 19);
    canvas.drawCircle(const Offset(218, 78), 19, _fill(scheme.surface));
    canvas.drawArc(smallRing, 0, math.pi * 2, false, _stroke(scheme.outlineVariant, 6));
    canvas.drawArc(
      smallRing,
      -math.pi / 2,
      74 / 19,
      false,
      _stroke(scheme.primary, 6),
    );

    final clock = Rect.fromCircle(center: const Offset(200, 175), radius: 19);
    canvas.drawCircle(const Offset(200, 175), 19, _fill(scheme.surface));
    canvas.drawArc(clock, 0, math.pi * 2, false, _stroke(scheme.outlineVariant, 6));
    canvas.drawArc(
      clock,
      -math.pi / 2,
      40 / 19,
      false,
      _stroke(colors.sunMark, 6),
    );
    final hands = _stroke(scheme.onSurfaceVariant, 3);
    canvas.drawLine(const Offset(200, 166), const Offset(200, 175), hands);
    canvas.drawLine(const Offset(200, 175), const Offset(206, 179), hands);

    final card = RRect.fromRectAndRadius(
      const Rect.fromLTWH(56, 150, 40, 40),
      const Radius.circular(12),
    );
    canvas.drawRRect(card, _fill(scheme.surface));
    canvas.drawRRect(card, _stroke(scheme.primary, 4));
    final lines = _stroke(scheme.primary, 3);
    canvas.drawLine(const Offset(65, 163), const Offset(87, 163), lines);
    canvas.drawLine(const Offset(65, 171), const Offset(87, 171), lines);
    canvas.drawLine(const Offset(65, 179), const Offset(77, 179), lines);
  }

  void _today(Canvas canvas) {
    const center = Offset(140, 92);
    _dashedArc(canvas, center, 110, math.pi, math.pi);
    canvas.drawArc(
      Rect.fromCircle(center: center, radius: 110),
      math.pi,
      1.924,
      false,
      _stroke(scheme.primary, 5),
    );
    canvas.drawCircle(const Offset(186, 16), 14, _fill(colors.sunMark));

    final pill = _fill(scheme.surfaceContainerHighest);
    final bar = _fill(scheme.onSurfaceVariant.withValues(alpha: 0.5));
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        const Rect.fromLTWH(36, 104, 208, 30),
        const Radius.circular(15),
      ),
      pill,
    );
    canvas.drawCircle(const Offset(54, 119), 9, _fill(scheme.primary));
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        const Rect.fromLTWH(72, 114, 96, 10),
        const Radius.circular(5),
      ),
      bar,
    );

    canvas.drawRRect(
      RRect.fromRectAndRadius(
        const Rect.fromLTWH(36, 142, 208, 30),
        const Radius.circular(15),
      ),
      pill,
    );
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        const Rect.fromLTWH(46, 148, 17, 17),
        const Radius.circular(5),
      ),
      _stroke(scheme.outline, 2.5),
    );
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        const Rect.fromLTWH(72, 152, 120, 10),
        const Radius.circular(5),
      ),
      bar,
    );

    canvas.drawRRect(
      RRect.fromRectAndRadius(
        const Rect.fromLTWH(36, 180, 208, 30),
        const Radius.circular(15),
      ),
      pill,
    );
    final ring = Rect.fromCircle(center: const Offset(54, 195), radius: 8.5);
    canvas.drawArc(ring, 0, math.pi * 2, false, _stroke(scheme.outlineVariant, 3.5));
    canvas.drawArc(
      ring,
      -math.pi / 2,
      30 / 8.5,
      false,
      _stroke(scheme.primary, 3.5),
    );
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        const Rect.fromLTWH(72, 190, 76, 10),
        const Radius.circular(5),
      ),
      bar,
    );
  }

  void _private(Canvas canvas) {
    canvas.drawCircle(
      const Offset(140, 110),
      96,
      _fill(scheme.primaryContainer.withValues(alpha: 0.55)),
    );

    final phone = RRect.fromRectAndRadius(
      const Rect.fromLTWH(92, 18, 96, 184),
      const Radius.circular(22),
    );
    canvas.drawRRect(phone, _fill(scheme.surface));
    canvas.drawRRect(phone, _stroke(scheme.onSurface, 4));
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        const Rect.fromLTWH(124, 28, 32, 8),
        const Radius.circular(4),
      ),
      _fill(scheme.onSurface),
    );

    final ring = Rect.fromCircle(center: const Offset(140, 104), radius: 28);
    canvas.drawArc(ring, 0, math.pi * 2, false, _stroke(scheme.primaryContainer, 8));
    canvas.drawArc(ring, math.pi, 2.484, false, _stroke(scheme.primary, 8));
    canvas.drawCircle(const Offset(164, 88), 8, _fill(colors.sunMark));

    final line = _fill(scheme.outlineVariant);
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        const Rect.fromLTWH(112, 150, 56, 8),
        const Radius.circular(4),
      ),
      line,
    );
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        const Rect.fromLTWH(120, 166, 40, 8),
        const Radius.circular(4),
      ),
      line,
    );

    canvas.save();
    canvas.translate(176, 140);
    canvas.drawCircle(Offset.zero, 26, _fill(scheme.tertiaryContainer));
    final lock = _fill(scheme.onTertiaryContainer);
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        const Rect.fromLTWH(-11, -3, 22, 17),
        const Radius.circular(4),
      ),
      lock,
    );
    canvas.drawArc(
      Rect.fromCircle(center: const Offset(0, -3), radius: 6),
      math.pi,
      math.pi,
      false,
      _stroke(scheme.onTertiaryContainer, 3.5),
    );
    canvas.restore();
  }

  @override
  bool shouldRepaint(_WelcomePainter old) =>
      old.art != art || old.scheme != scheme || old.colors != colors;
}
