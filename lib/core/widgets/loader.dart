import 'dart:async';
import 'dart:math' as math;
import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';

enum LoaderVariant {
  spinner,
  dots,
  bars,
  dotMatrix,
  dither,
  ascii,
  asciiLine,
  asciiBraille,
  asciiBlocks,
  asciiBounce,
  morph,
  comet,
  scramble,
  metaballs,
  newton,
  helix,
  percent
}

const Map<LoaderVariant, List<String>> asciiSets = {
  LoaderVariant.ascii: ['⠋', '⠙', '⠹', '⠸', '⠼', '⠴', '⠦', '⠧', '⠇', '⠏'],
  LoaderVariant.asciiLine: ['|', '/', '-', '\\'],
  LoaderVariant.asciiBraille: ['⣾', '⣽', '⣻', '⢿', '⡿', '⣟', '⣯', '⣷'],
  LoaderVariant.asciiBlocks: [
    '▁',
    '▂',
    '▃',
    '▄',
    '▅',
    '▆',
    '▇',
    '█',
    '▇',
    '▆',
    '▅',
    '▄',
    '▃',
    '▂'
  ],
  LoaderVariant.asciiBounce: ['⠁', '⠂', '⠄', '⡀', '⢀', '⠠', '⠐', '⠈'],
};

class Loader extends StatelessWidget {
  final LoaderVariant variant;
  final double size;
  final double speed;
  final String label;

  const Loader({
    super.key,
    this.variant = LoaderVariant.spinner,
    this.size = 32.0,
    this.speed = 1.0,
    this.label = "Loading",
  });

  @override
  Widget build(BuildContext context) {
    final bool reduce = MediaQuery.of(context).disableAnimations;
    final color = Theme.of(context).colorScheme.onSurface;

    Widget child;
    switch (variant) {
      case LoaderVariant.ascii:
      case LoaderVariant.asciiLine:
      case LoaderVariant.asciiBraille:
      case LoaderVariant.asciiBlocks:
      case LoaderVariant.asciiBounce:
        child = AsciiLoader(
            frames: asciiSets[variant]!,
            size: size,
            speed: speed,
            reduce: reduce,
            color: color);
        break;
      case LoaderVariant.scramble:
        child = ScrambleLoader(
            size: size, speed: speed, reduce: reduce, color: color);
        break;
      case LoaderVariant.percent:
        child = PercentLoader(
            size: size, speed: speed, reduce: reduce, color: color);
        break;
      case LoaderVariant.spinner:
        child = SpinnerLoader(
            size: size, speed: speed, reduce: reduce, color: color);
        break;
      case LoaderVariant.dots:
        child =
            DotsLoader(size: size, speed: speed, reduce: reduce, color: color);
        break;
      case LoaderVariant.bars:
        child =
            BarsLoader(size: size, speed: speed, reduce: reduce, color: color);
        break;
      case LoaderVariant.dotMatrix:
        child = DotMatrixLoader(
            size: size, speed: speed, reduce: reduce, color: color);
        break;
      case LoaderVariant.dither:
        child = DitherLoader(
            size: size, speed: speed, reduce: reduce, color: color);
        break;
      case LoaderVariant.comet:
        child =
            CometLoader(size: size, speed: speed, reduce: reduce, color: color);
        break;
      case LoaderVariant.newton:
        child = NewtonLoader(
            size: size, speed: speed, reduce: reduce, color: color);
        break;
      case LoaderVariant.helix:
        child =
            HelixLoader(size: size, speed: speed, reduce: reduce, color: color);
        break;
      case LoaderVariant.metaballs:
        child = MetaballsLoader(
            size: size, speed: speed, reduce: reduce, color: color);
        break;
      case LoaderVariant.morph:
        child =
            MorphLoader(size: size, speed: speed, reduce: reduce, color: color);
        break;
    }

    return Semantics(
      label: label,
      child: child,
    );
  }
}

class AsciiLoader extends StatefulWidget {
  final List<String> frames;
  final double size, speed;
  final bool reduce;
  final Color color;
  const AsciiLoader(
      {super.key,
      required this.frames,
      required this.size,
      required this.speed,
      required this.reduce,
      required this.color});

  @override
  State<AsciiLoader> createState() => _AsciiLoaderState();
}

class _AsciiLoaderState extends State<AsciiLoader> {
  late Timer _timer;
  int _frame = 0;

  @override
  void initState() {
    super.initState();
    final ms = ((widget.reduce ? widget.speed * 2.5 : widget.speed) /
            widget.frames.length *
            1000)
        .toInt();
    _timer = Timer.periodic(Duration(milliseconds: ms), (_) {
      if (mounted) setState(() => _frame = (_frame + 1) % widget.frames.length);
    });
  }

  @override
  void dispose() {
    _timer.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Text(
      widget.frames[_frame],
      style: TextStyle(
          fontFamily: 'monospace',
          fontSize: widget.size,
          height: 1,
          color: widget.color),
    );
  }
}

class ScrambleLoader extends StatefulWidget {
  final double size, speed;
  final bool reduce;
  final Color color;
  const ScrambleLoader(
      {super.key,
      required this.size,
      required this.speed,
      required this.reduce,
      required this.color});

  @override
  State<ScrambleLoader> createState() => _ScrambleLoaderState();
}

class _ScrambleLoaderState extends State<ScrambleLoader> {
  static const target = "LOADING";
  static const glyphs = "ABCDEFGHIJKLMNOPQRSTUVWXYZ0123456789<>/*#@";
  late Timer _timer;
  String _text = "LOADING";
  int _tick = 0;
  final _rnd = math.Random();

  @override
  void initState() {
    super.initState();
    if (widget.reduce) return;

    final ms = (widget.speed / target.length * 1000 * 0.55).toInt();
    _timer = Timer.periodic(Duration(milliseconds: ms), (_) {
      if (!mounted) return;
      final reveal = _tick % (target.length + 4);
      String s = "";
      for (int i = 0; i < target.length; i++) {
        s += i < reveal ? target[i] : glyphs[_rnd.nextInt(glyphs.length)];
      }
      setState(() {
        _text = s;
        _tick++;
      });
    });
  }

  @override
  void dispose() {
    if (!widget.reduce) _timer.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Text(
      _text,
      style: TextStyle(
          fontFamily: 'monospace',
          fontWeight: FontWeight.w500,
          letterSpacing: 3,
          fontSize: widget.size * 0.42,
          color: widget.color),
    );
  }
}

class PercentLoader extends StatefulWidget {
  final double size, speed;
  final bool reduce;
  final Color color;
  const PercentLoader(
      {super.key,
      required this.size,
      required this.speed,
      required this.reduce,
      required this.color});

  @override
  State<PercentLoader> createState() => _PercentLoaderState();
}

class _PercentLoaderState extends State<PercentLoader> {
  late Timer _timer;
  int _p = 0;
  int _t = 0;

  @override
  void initState() {
    super.initState();
    final dur = (widget.reduce ? widget.speed * 2 : widget.speed) * 1000;
    const tickMs = 40;
    _timer = Timer.periodic(const Duration(milliseconds: tickMs), (_) {
      if (!mounted) return;
      _t += tickMs;
      int next = math.min(100, (_t / dur * 100).round());
      setState(() {
        _p = next;
        if (next >= 100) _t = 0;
      });
    });
  }

  @override
  void dispose() {
    _timer.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: widget.size * 1.4,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text('$_p%',
              style: TextStyle(
                  fontFamily: 'monospace',
                  fontWeight: FontWeight.w500,
                  fontSize: widget.size * 0.42,
                  color: widget.color)),
          SizedBox(height: widget.size * 0.14),
          Container(
            height: math.max(3, widget.size * 0.1),
            width: double.infinity,
            decoration: BoxDecoration(
                color: widget.color.withOpacity(0.15),
                borderRadius: BorderRadius.circular(99)),
            alignment: Alignment.centerLeft,
            child: FractionallySizedBox(
              widthFactor: _p / 100,
              child: Container(
                  decoration: BoxDecoration(
                      color: widget.color,
                      borderRadius: BorderRadius.circular(99))),
            ),
          )
        ],
      ),
    );
  }
}

class SpinnerLoader extends StatelessWidget {
  final double size, speed;
  final bool reduce;
  final Color color;
  const SpinnerLoader(
      {super.key,
      required this.size,
      required this.speed,
      required this.reduce,
      required this.color});

  @override
  Widget build(BuildContext context) {
    final stroke = math.max(2.0, size * 0.09);
    final dur = Duration(milliseconds: (speed * 1000).toInt());

    Widget spinner = SizedBox(
      width: size,
      height: size,
      child: CircularProgressIndicator(
        color: color,
        strokeWidth: stroke,
        strokeCap: StrokeCap.round,
        backgroundColor: color.withOpacity(0.2),
      ),
    );

    if (reduce) {
      return spinner
          .animate(onPlay: (c) => c.repeat())
          .fade(begin: 1, end: 0.4, duration: const Duration(milliseconds: 700))
          .then()
          .fade(
              begin: 0.4, end: 1, duration: const Duration(milliseconds: 700));
    }
    // Flutter's CircularProgressIndicator already spins natively. But to match the exact Framer feel:
    return spinner
        .animate(onPlay: (c) => c.repeat())
        .rotate(duration: dur, curve: Curves.linear);
  }
}

class DotsLoader extends StatelessWidget {
  final double size, speed;
  final bool reduce;
  final Color color;
  const DotsLoader(
      {super.key,
      required this.size,
      required this.speed,
      required this.reduce,
      required this.color});

  @override
  Widget build(BuildContext context) {
    final dot = size * 0.24;
    final ms = (speed * 1000).toInt();

    return Row(
      mainAxisSize: MainAxisSize.min,
      children: List.generate(3, (i) {
        Widget child = Container(
          width: dot,
          height: dot,
          margin: EdgeInsets.only(right: i < 2 ? size * 0.14 : 0),
          decoration: BoxDecoration(color: color, shape: BoxShape.circle),
        );

        final delay = Duration(milliseconds: (i * ms * 0.16).toInt());

        if (reduce) {
          return child
              .animate(onPlay: (c) => c.repeat(), delay: delay)
              .fade(
                  begin: 0.4,
                  end: 1.0,
                  duration: Duration(milliseconds: ms ~/ 2))
              .then()
              .fade(
                  begin: 1.0,
                  end: 0.4,
                  duration: Duration(milliseconds: ms ~/ 2));
        }

        return child
            .animate(onPlay: (c) => c.repeat(), delay: delay)
            .fade(
                begin: 0.5, end: 1.0, duration: Duration(milliseconds: ms ~/ 2))
            .moveY(
                begin: 0,
                end: -size * 0.3,
                duration: Duration(milliseconds: ms ~/ 2),
                curve: Curves.easeInOut)
            .then()
            .fade(
                begin: 1.0, end: 0.5, duration: Duration(milliseconds: ms ~/ 2))
            .moveY(
                begin: -size * 0.3,
                end: 0,
                duration: Duration(milliseconds: ms ~/ 2),
                curve: Curves.easeInOut);
      }),
    );
  }
}

class BarsLoader extends StatelessWidget {
  final double size, speed;
  final bool reduce;
  final Color color;
  const BarsLoader(
      {super.key,
      required this.size,
      required this.speed,
      required this.reduce,
      required this.color});

  @override
  Widget build(BuildContext context) {
    final bar = size * 0.16;
    final ms = (speed * 1000).toInt();

    return Row(
      mainAxisSize: MainAxisSize.min,
      children: List.generate(4, (i) {
        Widget child = Container(
          width: bar,
          height: size,
          margin: EdgeInsets.only(right: i < 3 ? size * 0.1 : 0),
          decoration: BoxDecoration(
              color: color, borderRadius: BorderRadius.circular(99)),
        );

        final delay = Duration(milliseconds: (i * ms * 0.12).toInt());

        if (reduce) {
          return child
              .animate(onPlay: (c) => c.repeat(), delay: delay)
              .fade(
                  begin: 0.4,
                  end: 1.0,
                  duration: Duration(milliseconds: ms ~/ 2))
              .then()
              .fade(
                  begin: 1.0,
                  end: 0.4,
                  duration: Duration(milliseconds: ms ~/ 2));
        }

        return child
            .animate(onPlay: (c) => c.repeat(), delay: delay)
            .scaleY(
                begin: 0.3,
                end: 1.0,
                alignment: Alignment.bottomCenter,
                duration: Duration(milliseconds: ms ~/ 2),
                curve: Curves.easeInOut)
            .then()
            .scaleY(
                begin: 1.0,
                end: 0.3,
                alignment: Alignment.bottomCenter,
                duration: Duration(milliseconds: ms ~/ 2),
                curve: Curves.easeInOut);
      }),
    );
  }
}

class DotMatrixLoader extends StatelessWidget {
  final double size, speed;
  final bool reduce;
  final Color color;
  const DotMatrixLoader(
      {super.key,
      required this.size,
      required this.speed,
      required this.reduce,
      required this.color});

  @override
  Widget build(BuildContext context) {
    const n = 3;
    final gap = size * 0.14;
    final dot = (size - gap * (n - 1)) / n;
    final ms = (speed * 1000).toInt();

    return SizedBox(
      width: size,
      height: size,
      child: Wrap(
        spacing: gap,
        runSpacing: gap,
        children: List.generate(n * n, (idx) {
          final x = idx % n;
          final y = idx ~/ n;
          final delay =
              Duration(milliseconds: (((x + y) / (2 * (n - 1))) * ms).toInt());

          Widget child = Container(
            width: dot,
            height: dot,
            decoration: BoxDecoration(color: color, shape: BoxShape.circle),
          );

          if (reduce) {
            return child
                .animate(onPlay: (c) => c.repeat(), delay: delay)
                .fade(
                    begin: 0.3,
                    end: 1.0,
                    duration: Duration(milliseconds: ms ~/ 2))
                .then()
                .fade(
                    begin: 1.0,
                    end: 0.3,
                    duration: Duration(milliseconds: ms ~/ 2));
          }

          return child
              .animate(onPlay: (c) => c.repeat(), delay: delay)
              .fade(
                  begin: 0.2,
                  end: 1.0,
                  duration: Duration(milliseconds: ms ~/ 2))
              .scale(
                  begin: const Offset(0.7, 0.7),
                  end: const Offset(1, 1),
                  duration: Duration(milliseconds: ms ~/ 2),
                  curve: Curves.easeInOut)
              .then()
              .fade(
                  begin: 1.0,
                  end: 0.2,
                  duration: Duration(milliseconds: ms ~/ 2))
              .scale(
                  begin: const Offset(1, 1),
                  end: const Offset(0.7, 0.7),
                  duration: Duration(milliseconds: ms ~/ 2),
                  curve: Curves.easeInOut);
        }),
      ),
    );
  }
}

class DitherLoader extends StatelessWidget {
  final double size, speed;
  final bool reduce;
  final Color color;
  const DitherLoader(
      {super.key,
      required this.size,
      required this.speed,
      required this.reduce,
      required this.color});

  static const bayer4 = [0, 8, 2, 10, 12, 4, 14, 6, 3, 11, 1, 9, 15, 7, 13, 5];

  @override
  Widget build(BuildContext context) {
    const n = 4;
    final gap = math.max(1.0, size * 0.05);
    final cell = (size - gap * (n - 1)) / n;
    final ms = (speed * 1000).toInt();

    return SizedBox(
      width: size,
      height: size,
      child: Wrap(
        spacing: gap,
        runSpacing: gap,
        children: List.generate(bayer4.length, (idx) {
          final order = bayer4[idx];
          final delay =
              Duration(milliseconds: ((order / bayer4.length) * ms).toInt());

          Widget child = Container(width: cell, height: cell, color: color);

          return child
              .animate(onPlay: (c) => c.repeat(), delay: delay)
              .fade(
                  begin: reduce ? 0.3 : 0.1,
                  end: 1.0,
                  duration: Duration(milliseconds: ms ~/ 2),
                  curve: Curves.easeInOut)
              .then()
              .fade(
                  begin: 1.0,
                  end: reduce ? 0.3 : 0.1,
                  duration: Duration(milliseconds: ms ~/ 2),
                  curve: Curves.easeInOut);
        }),
      ),
    );
  }
}

class CometLoader extends StatelessWidget {
  final double size, speed;
  final bool reduce;
  final Color color;
  const CometLoader(
      {super.key,
      required this.size,
      required this.speed,
      required this.reduce,
      required this.color});

  @override
  Widget build(BuildContext context) {
    final head = size * 0.2;
    final r = size / 2 - head / 2;
    final trail = [0, 1, 2, 3, 4, 5];
    final dur = Duration(milliseconds: (speed * 1000).toInt());

    Widget comet = SizedBox(
      width: size,
      height: size,
      child: Stack(
        alignment: Alignment.center,
        children: trail.map((i) {
          final scale = 1.0 - (i * 0.13);
          final sz = head * scale;
          return Transform.translate(
            offset: Offset(0, -r),
            child: Transform.rotate(
              angle: (-i * 15) * math.pi / 180,
              origin: Offset(0, r),
              child: Container(
                width: sz,
                height: sz,
                decoration: BoxDecoration(
                    color: color.withOpacity(1.0 - (i * 0.16)),
                    shape: BoxShape.circle),
              ),
            ),
          );
        }).toList(),
      ),
    );

    if (reduce) {
      return comet
          .animate(onPlay: (c) => c.repeat())
          .fade(begin: 1, end: 0.4, duration: const Duration(milliseconds: 700))
          .then()
          .fade(
              begin: 0.4, end: 1, duration: const Duration(milliseconds: 700));
    }
    return comet
        .animate(onPlay: (c) => c.repeat())
        .rotate(duration: dur, curve: Curves.linear);
  }
}

class NewtonLoader extends StatelessWidget {
  final double size, speed;
  final bool reduce;
  final Color color;
  const NewtonLoader(
      {super.key,
      required this.size,
      required this.speed,
      required this.reduce,
      required this.color});

  @override
  Widget build(BuildContext context) {
    final d = size * 0.2;
    final out = d * 1.1;
    final ms = (speed * 1.5 * 1000).toInt();

    return Row(
      mainAxisSize: MainAxisSize.min,
      children: List.generate(5, (i) {
        Widget child = Container(
            width: d,
            height: d,
            decoration: BoxDecoration(color: color, shape: BoxShape.circle));

        if (reduce || (i != 0 && i != 4)) return child;

        if (i == 0) {
          return child
              .animate(onPlay: (c) => c.repeat())
              .moveX(
                  begin: 0,
                  end: -out,
                  duration: Duration(milliseconds: (ms * 0.28).toInt()),
                  curve: Curves.easeOut)
              .then()
              .moveX(
                  begin: -out,
                  end: 0,
                  duration: Duration(milliseconds: (ms * 0.22).toInt()),
                  curve: Curves.easeIn)
              .then()
              .moveX(
                  begin: 0,
                  end: 0,
                  duration: Duration(milliseconds: (ms * 0.5).toInt()));
        } else {
          return child
              .animate(onPlay: (c) => c.repeat())
              .moveX(
                  begin: 0,
                  end: 0,
                  duration: Duration(milliseconds: (ms * 0.5).toInt()))
              .then()
              .moveX(
                  begin: 0,
                  end: out,
                  duration: Duration(milliseconds: (ms * 0.28).toInt()),
                  curve: Curves.easeOut)
              .then()
              .moveX(
                  begin: out,
                  end: 0,
                  duration: Duration(milliseconds: (ms * 0.22).toInt()),
                  curve: Curves.easeIn);
        }
      }),
    );
  }
}

class HelixLoader extends StatelessWidget {
  final double size, speed;
  final bool reduce;
  final Color color;
  const HelixLoader(
      {super.key,
      required this.size,
      required this.speed,
      required this.reduce,
      required this.color});

  @override
  Widget build(BuildContext context) {
    const rows = 7;
    final dot = size * 0.14;
    final amp = size * 0.32;
    final ms = (speed * 1000).toInt();

    return SizedBox(
      width: size,
      height: size,
      child: Stack(
        children: List.generate(rows, (r) {
          final top = (r / (rows - 1)) * (size - dot);
          final delay = Duration(milliseconds: ((r / rows) * ms).toInt());

          Widget buildDot(bool reversed) {
            Widget child = Positioned(
              left: size / 2 - dot / 2,
              top: top,
              child: Container(
                  width: dot,
                  height: dot,
                  decoration:
                      BoxDecoration(color: color, shape: BoxShape.circle)),
            );

            if (reduce) {
              return child
                  .animate(onPlay: (c) => c.repeat(), delay: delay)
                  .fade(
                      begin: 0.4,
                      end: 1.0,
                      duration: Duration(milliseconds: ms ~/ 2))
                  .then()
                  .fade(
                      begin: 1.0,
                      end: 0.4,
                      duration: Duration(milliseconds: ms ~/ 2));
            }

            return child
                .animate(onPlay: (c) => c.repeat(), delay: delay)
                .moveX(
                    begin: reversed ? -amp : amp,
                    end: reversed ? amp : -amp,
                    duration: Duration(milliseconds: ms ~/ 2),
                    curve: Curves.easeInOut)
                .scale(
                    begin: Offset(reversed ? 0.5 : 1, reversed ? 0.5 : 1),
                    end: Offset(reversed ? 1 : 0.5, reversed ? 1 : 0.5),
                    duration: Duration(milliseconds: ms ~/ 2),
                    curve: Curves.easeInOut)
                .fade(
                    begin: reversed ? 0.45 : 1,
                    end: reversed ? 1 : 0.45,
                    duration: Duration(milliseconds: ms ~/ 2))
                .then()
                .moveX(
                    begin: reversed ? amp : -amp,
                    end: reversed ? -amp : amp,
                    duration: Duration(milliseconds: ms ~/ 2),
                    curve: Curves.easeInOut)
                .scale(
                    begin: Offset(reversed ? 1 : 0.5, reversed ? 1 : 0.5),
                    end: Offset(reversed ? 0.5 : 1, reversed ? 0.5 : 1),
                    duration: Duration(milliseconds: ms ~/ 2),
                    curve: Curves.easeInOut)
                .fade(
                    begin: reversed ? 1 : 0.45,
                    end: reversed ? 0.45 : 1,
                    duration: Duration(milliseconds: ms ~/ 2));
          }

          return Stack(children: [buildDot(false), buildDot(true)]);
        }),
      ),
    );
  }
}

class MetaballsLoader extends StatelessWidget {
  final double size, speed;
  final bool reduce;
  final Color color;
  const MetaballsLoader(
      {super.key,
      required this.size,
      required this.speed,
      required this.reduce,
      required this.color});

  @override
  Widget build(BuildContext context) {
    final ms = (speed * 1.6 * 1000).toInt();

    // The SVG feColorMatrix equivalent in Flutter to threshold the blurred circles
    const colorMatrix = ColorFilter.matrix([
      1,
      0,
      0,
      0,
      0,
      0,
      1,
      0,
      0,
      0,
      0,
      0,
      1,
      0,
      0,
      0,
      0,
      0,
      20,
      -2000,
    ]);

    Widget buildCircle(bool right) {
      Widget child = Positioned(
        left: reduce ? (right ? size * 0.6 : size * 0.4) - 15 : null,
        top: size * 0.5 - 15,
        child: Container(
            width: 30,
            height: 30,
            decoration: BoxDecoration(color: color, shape: BoxShape.circle)),
      );

      if (reduce) {
        return child
            .animate(onPlay: (c) => c.repeat())
            .fade(
                begin: 0.4, end: 1.0, duration: Duration(milliseconds: ms ~/ 2))
            .then()
            .fade(
                begin: 1.0,
                end: 0.4,
                duration: Duration(milliseconds: ms ~/ 2));
      }

      return child
          .animate(onPlay: (c) => c.repeat())
          .moveX(
              begin: right ? size * 0.7 - 15 : size * 0.3 - 15,
              end: right ? size * 0.3 - 15 : size * 0.7 - 15,
              duration: Duration(milliseconds: ms ~/ 2),
              curve: Curves.easeInOut)
          .then()
          .moveX(
              begin: right ? size * 0.3 - 15 : size * 0.7 - 15,
              end: right ? size * 0.7 - 15 : size * 0.3 - 15,
              duration: Duration(milliseconds: ms ~/ 2),
              curve: Curves.easeInOut);
    }

    return SizedBox(
      width: size,
      height: size,
      child: ImageFiltered(
        imageFilter: colorMatrix,
        child: ImageFiltered(
          imageFilter: ImageFilter.blur(sigmaX: 5, sigmaY: 5),
          child: Stack(children: [buildCircle(false), buildCircle(true)]),
        ),
      ),
    );
  }
}

// --- Morph Math and Painter ---
const int _morphPoints = 24;

double _ngonRadius(double ang, int n, [double phase = 0.0]) {
  final seg = (2 * math.pi) / n;
  final a = ang - phase;
  final local = (((a % seg) + seg) % seg) - seg / 2;
  return math.cos(math.pi / n) / math.cos(local);
}

List<Offset> _morphPath(double Function(double) radiusAt) {
  List<Offset> points = [];
  for (int i = 0; i < _morphPoints; i++) {
    final ang = (i / _morphPoints) * 2 * math.pi - math.pi / 2;
    final r = math.min(1.05, radiusAt(ang));
    final x = 50 + math.cos(ang) * 46 * r;
    final y = 50 + math.sin(ang) * 46 * r;
    points.add(Offset(x, y));
  }
  return points;
}

final List<List<Offset>> _morphPaths = [
  _morphPath((_) => 1), // circle
  _morphPath((a) => _ngonRadius(a, 4, math.pi / 4)), // square
  _morphPath((a) => _ngonRadius(a, 3)), // triangle
  _morphPath((a) => _ngonRadius(a, 6)), // hexagon
  _morphPath((a) => _ngonRadius(a, 4)), // diamond
];

// Replicating MORPH_SEQ logic from React: duplicate each to HOLD
final List<List<Offset>> _morphSeq = _morphPaths.expand((p) => [p, p]).toList()
  ..add(_morphPaths[0]);
const _morphRot = [
  0.0,
  0.0,
  72.0,
  72.0,
  144.0,
  144.0,
  216.0,
  216.0,
  288.0,
  288.0,
  360.0
];
const _morphScale = [1.0, 1.0, 0.88, 0.88, 1.0, 1.0, 0.88, 0.88, 1.0, 1.0, 1.0];

class MorphLoader extends StatelessWidget {
  final double size, speed;
  final bool reduce;
  final Color color;
  const MorphLoader(
      {super.key,
      required this.size,
      required this.speed,
      required this.reduce,
      required this.color});

  @override
  Widget build(BuildContext context) {
    if (reduce) {
      return CustomPaint(
        size: Size(size, size),
        painter: _MorphPainter(progress: 0, color: color),
      )
          .animate(onPlay: (c) => c.repeat())
          .fade(
              begin: 1.0, end: 0.4, duration: const Duration(milliseconds: 700))
          .then()
          .fade(
              begin: 0.4,
              end: 1.0,
              duration: const Duration(milliseconds: 700));
    }

    // Using flutter_animate's CustomEffect to drive the path interpolation smoothly.
    return SizedBox(
      width: size,
      height: size,
      child: Container().animate(onPlay: (c) => c.repeat()).custom(
            duration: Duration(milliseconds: (speed * 5 * 1000).toInt()),
            curve: Curves.easeInOut,
            builder: (context, value, child) {
              return CustomPaint(
                size: Size(size, size),
                painter: _MorphPainter(progress: value, color: color),
              );
            },
          ),
    );
  }
}

class _MorphPainter extends CustomPainter {
  final double progress; // 0.0 to 1.0
  final Color color;

  _MorphPainter({required this.progress, required this.color});

  @override
  void paint(Canvas canvas, Size size) {
    final int segments = _morphSeq.length - 1;
    final double rawIdx = progress * segments;
    final int idx = math.min(rawIdx.floor(), segments - 1);
    final double t = rawIdx - idx; // local progress between two paths

    final startPath = _morphSeq[idx];
    final endPath = _morphSeq[idx + 1];

    // Interpolate Rotation and Scale
    final rotStart = _morphRot[idx];
    final rotEnd = _morphRot[idx + 1];
    final rot = rotStart + (rotEnd - rotStart) * t;

    final scaleStart = _morphScale[idx];
    final scaleEnd = _morphScale[idx + 1];
    final scale = scaleStart + (scaleEnd - scaleStart) * t;

    Path path = Path();
    for (int i = 0; i < _morphPoints; i++) {
      final p1 = startPath[i];
      final p2 = endPath[i];
      // Lerp points mapping them from 0-100 coordinate space to the actual Widget `size`
      final x = (p1.dx + (p2.dx - p1.dx) * t) * (size.width / 100.0);
      final y = (p1.dy + (p2.dy - p1.dy) * t) * (size.height / 100.0);

      if (i == 0)
        path.moveTo(x, y);
      else
        path.lineTo(x, y);
    }
    path.close();

    canvas.save();
    canvas.translate(size.width / 2, size.height / 2);
    canvas.rotate(rot * math.pi / 180);
    canvas.scale(scale);
    canvas.translate(-size.width / 2, -size.height / 2);

    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.fill;

    canvas.drawPath(path, paint);
    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant _MorphPainter oldDelegate) =>
      oldDelegate.progress != progress;
}
