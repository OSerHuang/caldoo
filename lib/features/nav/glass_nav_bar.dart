/// The floating frosted-glass bottom navigation bar.
///
/// A capsule that hovers over the branch content: `BackdropFilter` blurs
/// whatever scrolls beneath it, a translucent surface tint + hairline border
/// sell the glass, and the selected destination is highlighted by a primary
/// pill that glides from the previous destination whenever the selection
/// moves (spring overshoot as it settles). Render it as
/// `Scaffold.bottomNavigationBar` together with `extendBody: true`, so the
/// branch content actually passes under the glass.
library;

import 'dart:ui' show ImageFilter;

import 'package:flutter/material.dart';

/// One destination of [GlassNavBar].
@immutable
class GlassNavDestination {
  /// Creates a destination. [key] stays a stable widget-test hook.
  const GlassNavDestination({
    required this.key,
    required this.icon,
    required this.selectedIcon,
    required this.label,
  });

  /// Stable key for widget tests and semantics.
  final Key key;

  /// Unselected glyph.
  final IconData icon;

  /// Selected glyph.
  final IconData selectedIcon;

  /// The visible label.
  final String label;
}

/// The glass bar itself.
class GlassNavBar extends StatelessWidget {
  /// Creates the bar.
  const GlassNavBar({
    required this.destinations,
    required this.selectedIndex,
    required this.onDestinationSelected,
    super.key,
  });

  /// The three (or more) destinations, in display order.
  final List<GlassNavDestination> destinations;

  /// The active destination index.
  final int selectedIndex;

  /// Called with the tapped destination's index.
  final ValueChanged<int> onDestinationSelected;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme colors = theme.colorScheme;
    final bool isLight = theme.brightness == Brightness.light;
    // The glass tint: a translucent surface, so the blur has something to
    // reveal. Hairline border is bright on light canvas, faint on dark.
    final Color glass = colors.surface.withValues(alpha: isLight ? 0.66 : 0.58);
    final Color border = isLight
        ? Colors.white.withValues(alpha: 0.72)
        : colors.onSurface.withValues(alpha: 0.08);
    // The pill is one layer behind the destination cells, so sliding it is a
    // matter of animating an alignment across the equal-width cells.
    final int count = destinations.length;
    final Alignment pillAlignment = count < 2
        ? Alignment.center
        : Alignment(-1 + 2 * selectedIndex / (count - 1), 0);
    final Duration motion = MediaQuery.disableAnimationsOf(context)
        ? Duration.zero
        : const Duration(milliseconds: 400);

    return SafeArea(
      top: false,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 4, 16, 12),
        child: DecoratedBox(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(32),
            boxShadow: <BoxShadow>[
              BoxShadow(
                color: Colors.black.withValues(alpha: isLight ? 0.14 : 0.42),
                blurRadius: 28,
                offset: const Offset(0, 10),
              ),
            ],
          ),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(32),
            child: BackdropFilter(
              filter: ImageFilter.blur(sigmaX: 18, sigmaY: 18),
              child: Container(
                height: 62,
                decoration: BoxDecoration(
                  color: glass,
                  borderRadius: BorderRadius.circular(32),
                  border: Border.all(color: border),
                ),
                child: Stack(
                  fit: StackFit.expand,
                  children: <Widget>[
                    // The selection pill, behind every destination cell. It
                    // fills one cell's width minus its inset and glides to
                    // the tapped cell's alignment.
                    Positioned.fill(
                      child: AnimatedAlign(
                        alignment: pillAlignment,
                        duration: motion,
                        curve: Curves.easeOutBack,
                        child: FractionallySizedBox(
                          widthFactor: 1 / count,
                          child: Center(
                            child: Padding(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 10,
                              ),
                              child: DecoratedBox(
                                decoration: BoxDecoration(
                                  color: colors.primaryContainer,
                                  borderRadius: BorderRadius.circular(999),
                                ),
                                child: const SizedBox(
                                  width: double.infinity,
                                  height: 32,
                                ),
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                    Row(
                      children: <Widget>[
                        for (int i = 0; i < count; i++)
                          Expanded(
                            child: _Destination(
                              destination: destinations[i],
                              selected: i == selectedIndex,
                              onTap: () => onDestinationSelected(i),
                            ),
                          ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// One tappable destination: an inline icon + label, laid over the shared
/// selection pill owned by [GlassNavBar]. Its content cross-fades to the
/// selected styling while the pill slides beneath.
class _Destination extends StatelessWidget {
  const _Destination({
    required this.destination,
    required this.selected,
    required this.onTap,
  });

  final GlassNavDestination destination;

  /// Whether this destination is the active one.
  final bool selected;

  /// Called when the cell is tapped.
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final ColorScheme colors = Theme.of(context).colorScheme;
    final Color content = selected
        ? colors.onPrimaryContainer
        : colors.onSurfaceVariant;
    final Duration crossfade = MediaQuery.disableAnimationsOf(context)
        ? Duration.zero
        : const Duration(milliseconds: 200);

    return Tooltip(
      message: destination.label,
      child: Semantics(
        container: true,
        selected: selected,
        button: true,
        child: InkWell(
          key: destination.key,
          onTap: onTap,
          customBorder: const StadiumBorder(),
          child: Center(
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: <Widget>[
                AnimatedSwitcher(
                  duration: crossfade,
                  child: Icon(
                    selected ? destination.selectedIcon : destination.icon,
                    key: ValueKey<bool>(selected),
                    size: 22,
                    color: content,
                  ),
                ),
                const SizedBox(width: 6),
                AnimatedDefaultTextStyle(
                  duration: crossfade,
                  style: TextStyle(
                    fontSize: 12.5,
                    fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
                    color: content,
                  ),
                  child: Text(destination.label),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
