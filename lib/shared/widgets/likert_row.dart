import 'package:flutter/material.dart';

class LikertRow extends StatelessWidget {
  final int? value; // 1..5
  final ValueChanged<int> onChanged;
  const LikertRow({super.key, required this.value, required this.onChanged});

  static const _labels = [
    'Strongly\nDisagree',
    'Disagree',
    'Neutral',
    'Agree',
    'Strongly\nAgree',
  ];

  IconData _iconFor(int i) {
    if (i == 1) return Icons.sentiment_very_dissatisfied;
    if (i == 2) return Icons.sentiment_dissatisfied;
    if (i == 3) return Icons.sentiment_neutral;
    if (i == 4) return Icons.sentiment_satisfied;
    if (i == 5) return Icons.sentiment_very_satisfied;
    return Icons.help;
  }

  Color _colorFor(BuildContext context, bool selected) {
    final primary = Theme.of(context).colorScheme.primary;
    final secondary = Theme.of(context).colorScheme.secondary;
    return selected ? primary : secondary.withOpacity(0.65);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return LayoutBuilder(
      builder: (context, constraints) {
        final isNarrow = constraints.maxWidth < 420;
        final iconSize = isNarrow ? 28.0 : 32.0;
        final tileHeight = isNarrow ? 56.0 : 72.0;

        return Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Row(
              children: [
                for (int i = 1; i <= 5; i++)
                  Expanded(
                    child: Padding(
                      padding: EdgeInsets.only(
                        right: i == 5 ? 0 : (isNarrow ? 6 : 8),
                      ),
                      child: Semantics(
                        button: true,
                        selected: value == i,
                        label:
                            '${_labels[i - 1]}.${value == i ? " Selected." : " Not selected."}',
                        child: InkWell(
                          borderRadius: BorderRadius.circular(12),
                          onTap: () => onChanged(i),
                          child: AnimatedContainer(
                            duration: const Duration(milliseconds: 160),
                            height: tileHeight,
                            padding: const EdgeInsets.symmetric(horizontal: 8),
                            decoration: BoxDecoration(
                              color: value == i
                                  ? theme.colorScheme.primary.withOpacity(0.12)
                                  : theme.cardColor,
                              borderRadius: BorderRadius.circular(12),
                              border: Border.all(
                                color: value == i
                                    ? theme.colorScheme.primary
                                    : theme.colorScheme.secondary.withOpacity(
                                        0.32,
                                      ),
                              ),
                            ),
                            child: Center(
                              child: Icon(
                                _iconFor(i),
                                size: iconSize,
                                color: _colorFor(context, value == i),
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
              ],
            ),
            const SizedBox(height: 8),
            // labels row (separate from tappable tiles for cleaner layout)
            Row(
              children: [
                for (int i = 0; i < _labels.length; i++)
                  Expanded(
                    child: Padding(
                      padding: EdgeInsets.only(
                        right: i == _labels.length - 1 ? 0 : (isNarrow ? 4 : 6),
                      ),
                      child: FittedBox(
                        fit: BoxFit.scaleDown,
                        child: Text(
                          _labels[i],
                          textAlign: TextAlign.center,
                          style: theme.textTheme.bodySmall?.copyWith(
                            fontWeight: FontWeight.w600,
                            color: theme.textTheme.bodySmall?.color
                                ?.withOpacity(0.8),
                            fontSize: isNarrow ? 11 : 12,
                          ),
                        ),
                      ),
                    ),
                  ),
              ],
            ),
          ],
        );
      },
    );
  }
}
