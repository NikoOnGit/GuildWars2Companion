// @dart=2.12

import 'package:material_ui/material_ui.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:guildwars2_companion/features/tabs/models/tab.dart';

class BubbleNavigationBar extends StatelessWidget {
  const BubbleNavigationBar({
    Key? key,
    required this.tabs,
    required this.currentIndex,
    required this.onTap,
    this.localizeTitle,
  }) : super(key: key);

  final List<TabEntry> tabs;
  final int currentIndex;
  final ValueChanged<int> onTap;
  final String Function(String title)? localizeTitle;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Material(
      color: theme.scaffoldBackgroundColor,
      child: SafeArea(
        top: false,
        left: false,
        right: false,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 10),
          child: SizedBox(
            height: 56,
            child: Row(
              children: [
                for (var index = 0; index < tabs.length; index++)
                  Expanded(
                    child: _BubbleNavigationItem(
                      key: ValueKey('Tab_${tabs[index].title}'),
                      tab: tabs[index],
                      title: localizeTitle?.call(tabs[index].title) ??
                          tabs[index].title,
                      selected: index == currentIndex,
                      brightness: theme.brightness,
                      selectedBackground: theme.brightness == Brightness.light
                          ? tabs[index].color
                          : theme.cardColor,
                      onTap: () => onTap(index),
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _BubbleNavigationItem extends StatelessWidget {
  const _BubbleNavigationItem({
    Key? key,
    required this.tab,
    required this.title,
    required this.selected,
    required this.brightness,
    required this.selectedBackground,
    required this.onTap,
  }) : super(key: key);

  final TabEntry tab;
  final String title;
  final bool selected;
  final Brightness brightness;
  final Color selectedBackground;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      selected: selected,
      label: title,
      child: InkWell(
        borderRadius: BorderRadius.circular(50),
        onTap: onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          height: 48,
          padding: const EdgeInsets.symmetric(horizontal: 8),
          decoration: BoxDecoration(
            color: selected ? selectedBackground : Colors.transparent,
            borderRadius: BorderRadius.circular(50),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            mainAxisSize: MainAxisSize.max,
            children: [
              if (tab.faIcon != null)
                FaIcon(
                  tab.faIcon,
                  key: Key('Icon_${tab.title}${selected ? '_Active' : ''}'),
                  color: selected
                      ? Colors.white
                      : brightness == Brightness.light
                          ? tab.color
                          : Colors.white70,
                  size: tab.iconSize,
                )
              else
                Icon(
                  tab.icon,
                  key: Key('Icon_${tab.title}${selected ? '_Active' : ''}'),
                  color: selected
                      ? Colors.white
                      : brightness == Brightness.light
                          ? tab.color
                          : Colors.white70,
                  size: tab.iconSize,
                ),
              Flexible(
                child: AnimatedCrossFade(
                  key: Key('Label_${tab.title}'),
                  duration: const Duration(milliseconds: 200),
                  firstCurve: Curves.fastOutSlowIn,
                  secondCurve: Curves.fastOutSlowIn.flipped,
                  sizeCurve: Curves.fastOutSlowIn,
                  crossFadeState: selected
                      ? CrossFadeState.showFirst
                      : CrossFadeState.showSecond,
                  firstChild: Padding(
                    padding: const EdgeInsets.only(left: 8),
                    child: Text(
                      title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 12,
                      ),
                    ),
                  ),
                  secondChild: const SizedBox.shrink(),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
