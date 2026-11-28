import 'package:material_ui/material_ui.dart';

class NexusDrawerItem {
  final String title;
  final IconData icon;
  final String route;

  const NexusDrawerItem({
    required this.title,
    required this.icon,
    required this.route,
  });
}

class NexusDrawer extends StatelessWidget {
  final List<NexusDrawerItem> items;
  final int selectedIndex;
  final void Function(int, NexusDrawerItem) onItemSelected;

  const NexusDrawer({
    super.key,
    required this.items,
    required this.selectedIndex,
    required this.onItemSelected,
  });

  static const Color background = Color(0xFF090A09);
  static const Color selectedBackground = Color(0xFF20231F);
  static const Color foreground = Color(0xFFFFFFFF);
  static const Color logoBackground = Color(0xFF1A1E1A);

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final double drawerWidth = constraints.maxWidth < 900 ? 194 : 226;

        return Container(
          width: drawerWidth,
          height: double.infinity,
          color: background,
          child: SafeArea(
            child: Column(
              children: [
                const SizedBox(height: 28),
                _buildLogo(),
                const SizedBox(height: 38),
                Expanded(
                  child: ListView.builder(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 13,
                      vertical: 4,
                    ),
                    itemCount: items.length,
                    itemBuilder: (context, index) {
                      final item = items[index];

                      return Padding(
                        padding: const EdgeInsets.only(bottom: 7),
                        child: _DrawerTile(
                          item: item,
                          selected: selectedIndex == index,
                          onTap: () => onItemSelected(index, item),
                        ),
                      );
                    },
                  ),
                ),
                const SizedBox(height: 16),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildLogo() {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 112,
          height: 112,
          decoration: BoxDecoration(
            color: logoBackground,
            borderRadius: BorderRadius.circular(32),
          ),
          alignment: Alignment.center,
          child: const Icon(Icons.blur_on_rounded, size: 88, color: foreground),
        ),
        const SizedBox(height: 17),
        const Text(
          'NEXUS OS',
          textAlign: TextAlign.center,
          style: TextStyle(
            color: foreground,
            fontSize: 20,
            fontWeight: FontWeight.w800,
            letterSpacing: 2.4,
          ),
        ),
      ],
    );
  }
}

class _DrawerTile extends StatefulWidget {
  final NexusDrawerItem item;
  final bool selected;
  final VoidCallback onTap;

  const _DrawerTile({
    required this.item,
    required this.selected,
    required this.onTap,
  });

  @override
  State<_DrawerTile> createState() => _DrawerTileState();
}

class _DrawerTileState extends State<_DrawerTile> {
  bool hovered = false;

  @override
  Widget build(BuildContext context) {
    final Color tileColor = widget.selected
        ? NexusDrawer.selectedBackground
        : hovered
        ? const Color(0xFF171A17)
        : Colors.transparent;

    return MouseRegion(
      onEnter: (_) => setState(() => hovered = true),
      onExit: (_) => setState(() => hovered = false),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: widget.onTap,
          borderRadius: BorderRadius.circular(13),
          splashColor: Colors.white.withValues(alpha: 0.045),
          highlightColor: Colors.white.withValues(alpha: 0.025),
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 100),
            curve: Curves.easeOut,
            height: 49,
            padding: const EdgeInsets.symmetric(horizontal: 13),
            decoration: BoxDecoration(
              color: tileColor,
              borderRadius: BorderRadius.circular(13),
            ),
            child: Row(
              children: [
                Icon(widget.item.icon, size: 21, color: Colors.white),
                const SizedBox(width: 13),
                Expanded(
                  child: Text(
                    widget.item.title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 13.5,
                      fontWeight: FontWeight.w600,
                      letterSpacing: 0.1,
                    ),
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
