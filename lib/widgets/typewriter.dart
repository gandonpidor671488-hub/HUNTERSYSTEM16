import 'dart:async';

import 'package:flutter/material.dart';

/// Текст, который печатается по буквам.
class Typewriter extends StatefulWidget {
  final String text;
  final TextStyle style;
  final int msPerChar;
  final VoidCallback? onDone;
  final TextAlign align;

  const Typewriter({
    super.key,
    required this.text,
    required this.style,
    this.msPerChar = 28,
    this.onDone,
    this.align = TextAlign.left,
  });

  @override
  State<Typewriter> createState() => _TypewriterState();
}

class _TypewriterState extends State<Typewriter> {
  Timer? _timer;
  int _n = 0;

  @override
  void initState() {
    super.initState();
    if (widget.text.isEmpty) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) widget.onDone?.call();
      });
      return;
    }
    _timer = Timer.periodic(Duration(milliseconds: widget.msPerChar), (t) {
      if (!mounted) {
        t.cancel();
        return;
      }
      setState(() => _n++);
      if (_n >= widget.text.length) {
        t.cancel();
        widget.onDone?.call();
      }
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final n = _n > widget.text.length ? widget.text.length : _n;
    final visible = widget.text.substring(0, n);
    final rest = widget.text.substring(n);
    return Text.rich(
      TextSpan(
        children: [
          TextSpan(text: visible),
          TextSpan(
            text: rest,
            style: const TextStyle(color: Colors.transparent, shadows: <Shadow>[]),
          ),
        ],
      ),
      style: widget.style,
      textAlign: widget.align,
    );
  }
}
