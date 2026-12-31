import 'dart:math' as math;
import 'package:flame/game.dart';
import 'package:flutter/material.dart';

class PixelOrbitGame extends FlameGame {
  final _random = math.Random();
  final List<_Enemy> _enemies = [];
  final List<_Shot> _shots = [];
  final List<_Impact> _impacts = [];
  double _spawnTimer = 0, _fireTimer = 0, _coreHp = 100;
  double _manualCooldown = 0;
  int _credits = 0, _wave = 1, _kills = 0;

  @override
  Color backgroundColor() => const Color(0xFF080B14);

  // The player can actively defend by tapping or dragging across enemies.
  // This is separate from the automatic core turret.
  void manualStrikeAt(double x, double y) {
    if (_coreHp <= 0 || _manualCooldown > 0) return;
    _manualCooldown = .075;
    _impacts.add(_Impact(x, y));
    _Enemy? target;
    var best = 44.0 * 44.0;
    for (final enemy in _enemies) {
      final dx = enemy.x - x, dy = enemy.y - y;
      final distanceSquared = dx * dx + dy * dy;
      if (distanceSquared < best) {
        best = distanceSquared;
        target = enemy;
      }
    }
    if (target != null) {
      target.hp -= 2;
      target.flash = .12;
      if (target.hp <= 0) {
        _credits += 2;
        _kills++;
      }
    }
  }

  @override
  void render(Canvas canvas) {
    super.render(canvas);
    final c = Offset(size.x / 2, size.y / 2);
    final r = math.min(size.x, size.y) * .31;
    _drawBackdrop(canvas);
    canvas.drawCircle(c, r + 12, Paint()..color = const Color(0x102FBAE8)
      ..style = PaintingStyle.stroke..strokeWidth = 22);
    canvas.drawCircle(c, r, Paint()..color = const Color(0xFF31536B)
      ..style = PaintingStyle.stroke..strokeWidth = 2);
    canvas.drawCircle(c, r - 9, Paint()..color = const Color(0x332D789C)
      ..style = PaintingStyle.stroke..strokeWidth = 1);
    for (int i = 0; i < 48; i++) {
      final a = i * math.pi / 24;
      final inner = r - (i % 4 == 0 ? 10 : 5);
      canvas.drawLine(Offset(c.dx + math.cos(a) * inner, c.dy + math.sin(a) * inner),
        Offset(c.dx + math.cos(a) * (r + 2), c.dy + math.sin(a) * (r + 2)),
        Paint()..color = i % 4 == 0 ? const Color(0xFF4E9AB8) : const Color(0x553F718B));
    }
    canvas.drawCircle(c, 31, Paint()..color = const Color(0x3372E6FF)
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 15));
    canvas.drawCircle(c, 24, Paint()..color = const Color(0xFF142E43)
      ..style = PaintingStyle.stroke..strokeWidth = 3);
    canvas.drawCircle(c, 15, Paint()..shader = const RadialGradient(
      colors: [Color(0xFFE6FFFF), Color(0xFF5ADFFF), Color(0xFF236CBA)],
    ).createShader(Rect.fromCircle(center: c, radius: 15)));
    canvas.drawCircle(c, 5, Paint()..color = Colors.white);

    for (final s in _shots) {
      canvas.drawCircle(Offset(s.x, s.y), 3.2, Paint()..color = const Color(0xFF8BF3FF));
      canvas.drawCircle(Offset(s.x, s.y), 7, Paint()..color = const Color(0x558BF3FF)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 5));
    }
    for (final e in _enemies) {
      final p = Offset(e.x, e.y);
      canvas.drawCircle(p, e.radius + 5, Paint()..color = const Color(0x33FF637D)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 6));
      canvas.drawCircle(p, e.radius, Paint()..color = e.flash > 0
        ? const Color(0xFFFFFFFF) : const Color(0xFFFF7188));
      canvas.drawCircle(p, e.radius * .42, Paint()..color = const Color(0xFF351B35));
    }
    for (final impact in _impacts) {
      final progress = 1 - (impact.life / .22).clamp(0.0, 1.0);
      canvas.drawCircle(Offset(impact.x, impact.y), 7 + progress * 23,
        Paint()..color = Color.fromARGB((150 * (1 - progress)).round(), 114, 230, 255)
          ..style = PaintingStyle.stroke..strokeWidth = 2);
    }
    _drawHud(canvas);
  }

  void _drawBackdrop(Canvas canvas) {
    for (int i = 0; i < 95; i++) {
      final x = (i * 97.13) % size.x, y = (i * 53.71) % size.y;
      canvas.drawCircle(Offset(x, y), i % 7 == 0 ? 1.35 : .7,
        Paint()..color = const Color(0xFF344A60));
    }
  }

  void _drawHud(Canvas canvas) {
    final bar = Rect.fromLTWH(20, size.y - 35, math.max(80.0, size.x * .27), 7);
    canvas.drawRRect(RRect.fromRectAndRadius(bar, const Radius.circular(4)),
      Paint()..color = const Color(0xFF253447));
    canvas.drawRRect(RRect.fromRectAndRadius(
      Rect.fromLTWH(bar.left, bar.top, bar.width * (_coreHp / 100).clamp(0.0, 1.0), bar.height),
      const Radius.circular(4)), Paint()..color = const Color(0xFF72E6FF));
    _text(canvas, 'CORE ${_coreHp.ceil()}%', Offset(20, size.y - 53), 10, const Color(0xFF9CDDF0));
    _text(canvas, 'WAVE $_wave', Offset(size.x - 100, size.y - 53), 13, Colors.white);
    _text(canvas, '✦ $_credits   ELIMINATED $_kills',
      Offset(size.x - 190, 34), 10, const Color(0xFFFFD98A));
  }

  void _text(Canvas canvas, String value, Offset at, double fontSize, Color color) {
    final p = TextPainter(text: TextSpan(text: value, style: TextStyle(
      color: color, fontSize: fontSize, fontWeight: FontWeight.bold,
      letterSpacing: 1, fontFamily: 'monospace')), textDirection: TextDirection.ltr)
      ..layout();
    p.paint(canvas, at);
  }

  @override
  void update(double dt) {
    super.update(dt);
    _manualCooldown = math.max(0, _manualCooldown - dt);
    if (_coreHp <= 0) return;
    _spawnTimer += dt;
    _fireTimer += dt;
    final spawnEvery = math.max(.38, 1.55 - _wave * .045);
    if (_spawnTimer >= spawnEvery && _enemies.length < 45) {
      _spawnTimer = 0;
      _spawnEnemy();
    }
    if (_fireTimer >= .34 && _enemies.isNotEmpty) {
      _fireTimer = 0;
      _fireAtNearest();
    }
    final cx = size.x / 2, cy = size.y / 2;
    for (final e in _enemies) {
      e.flash = math.max(0, e.flash - dt);
      final dx = cx - e.x, dy = cy - e.y;
      final d = math.sqrt(dx * dx + dy * dy);
      if (d > 1) { e.x += dx / d * e.speed * dt; e.y += dy / d * e.speed * dt; }
      if (d < 35) _coreHp = math.max(0.0, _coreHp - 8 * dt);
    }
    for (final s in _shots) {
      s.x += s.vx * dt; s.y += s.vy * dt; s.life -= dt;
      for (final e in _enemies) {
        final dx = e.x - s.x, dy = e.y - s.y;
        if (!s.hit && dx * dx + dy * dy < (e.radius + 5) * (e.radius + 5)) {
          e.hp--; s.hit = true;
          if (e.hp <= 0) { _credits += 2; _kills++; }
          break;
        }
      }
    }
    for (final impact in _impacts) { impact.life -= dt; }
    _impacts.removeWhere((impact) => impact.life <= 0);
    _shots.removeWhere((s) => s.life <= 0 || s.hit);
    _enemies.removeWhere((e) => e.hp <= 0);
    _wave = 1 + _kills ~/ 12;
  }

  void _spawnEnemy() {
    final a = _random.nextDouble() * math.pi * 2;
    final r = math.min(size.x, size.y) * .46;
    _enemies.add(_Enemy(size.x / 2 + math.cos(a) * r,
      size.y / 2 + math.sin(a) * r, 1 + _wave ~/ 5,
      24 + _wave * 1.8, 7 + math.min(_wave * .15, 5)));
  }

  void _fireAtNearest() {
    final cx = size.x / 2, cy = size.y / 2;
    _Enemy? target;
    var best = double.infinity;
    for (final e in _enemies) {
      final dx = e.x - cx, dy = e.y - cy, d = dx * dx + dy * dy;
      if (d < best) { best = d; target = e; }
    }
    if (target == null) return;
    final dx = target.x - cx, dy = target.y - cy;
    final len = math.max(1.0, math.sqrt(dx * dx + dy * dy));
    _shots.add(_Shot(cx, cy, dx / len * 330, dy / len * 330));
  }
}

class _Enemy {
  _Enemy(this.x, this.y, this.hp, this.speed, this.radius);
  double x, y, speed, radius, flash = 0;
  int hp;
}
class _Shot {
  _Shot(this.x, this.y, this.vx, this.vy);
  double x, y, vx, vy;
  double life = 1.5;
  bool hit = false;
}
class _Impact {
  _Impact(this.x, this.y);
  double x, y;
  double life = .22;
}
