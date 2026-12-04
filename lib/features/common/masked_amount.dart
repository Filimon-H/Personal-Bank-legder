import 'package:flutter/material.dart';

/// Shows ***** until tapped, then the amount; tap again to hide. Hides
/// again whenever the app goes to the background.
class MaskedAmount extends StatefulWidget {
  const MaskedAmount(this.text, {super.key, this.style, this.label});

  final String text;
  final TextStyle? style;

  /// What the amount is, for screen readers ("Total balance").
  final String? label;

  @override
  State<MaskedAmount> createState() => _MaskedAmountState();
}

class _MaskedAmountState extends State<MaskedAmount> {
  bool _shown = false;
  late final _lifecycle = AppLifecycleListener(
    onHide: () {
      if (_shown && mounted) setState(() => _shown = false);
    },
  );

  @override
  void initState() {
    super.initState();
    _lifecycle; // start listening
  }

  @override
  void dispose() {
    _lifecycle.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      label: '${widget.label ?? 'Amount'}, ${_shown ? widget.text : 'hidden'}',
      hint: _shown ? 'Tap to hide' : 'Tap to show',
      excludeSemantics: true,
      child: InkWell(
        borderRadius: BorderRadius.circular(8),
        onTap: () => setState(() => _shown = !_shown),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Flexible(
              child: FittedBox(
                fit: BoxFit.scaleDown,
                alignment: Alignment.centerLeft,
                child: Text(
                  _shown ? widget.text : '***** ETB',
                  maxLines: 1,
                  style: widget.style,
                ),
              ),
            ),
            const SizedBox(width: 6),
            Icon(
              _shown
                  ? Icons.visibility_off_outlined
                  : Icons.visibility_outlined,
              size: (widget.style?.fontSize ?? 16) * 0.8,
              color: widget.style?.color,
            ),
          ],
        ),
      ),
    );
  }
}
