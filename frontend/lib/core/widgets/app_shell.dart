import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:medicare_app/core/auth/auth_provider.dart';
import 'package:medicare_app/core/router/nav_items.dart';
import 'package:provider/provider.dart';

class AppShell extends StatelessWidget {
  const AppShell({super.key, required this.location, required this.child});

  final String location;
  final Widget child;

  static const _maxBarItems = 5;

  void _showMore(BuildContext context, List<NavItem> rest) {
    showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      builder: (sheetContext) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            for (final item in rest)
              ListTile(
                leading: Icon(item.icon),
                title: Text(item.label),
                onTap: () {
                  Navigator.pop(sheetContext);
                  context.go(item.path);
                },
              ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();
    final user = auth.user;
    if (user == null) return const SizedBox.shrink();
    final items = navItemsFor(user.role);
    final selected = selectedNavIndex(items, location);
    final width = MediaQuery.sizeOf(context).width;
    final appBar = AppBar(
      title: Text(items[selected].label),
      actions: [
        if (width >= 600) Center(child: Text(user.name)),
        IconButton(
          tooltip: 'Log out',
          onPressed: auth.logout,
          icon: const Icon(Icons.logout),
        ),
        const SizedBox(width: 8),
      ],
    );

    if (width >= 900) {
      final extended = width >= 1200;
      return Scaffold(
        appBar: appBar,
        body: Row(
          children: [
            LayoutBuilder(
              builder: (context, constraints) => SingleChildScrollView(
                child: ConstrainedBox(
                  constraints: BoxConstraints(minHeight: constraints.maxHeight),
                  child: IntrinsicHeight(
                    child: NavigationRail(
                      extended: extended,
                      labelType: extended
                          ? NavigationRailLabelType.none
                          : NavigationRailLabelType.all,
                      selectedIndex: selected,
                      onDestinationSelected: (i) => context.go(items[i].path),
                      destinations: [
                        for (final item in items)
                          NavigationRailDestination(
                            icon: Icon(item.icon),
                            label: Text(item.label),
                          ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
            const VerticalDivider(width: 1),
            Expanded(child: child),
          ],
        ),
      );
    }

    final hasMore = items.length > _maxBarItems;
    final shown = hasMore ? items.sublist(0, _maxBarItems - 1) : items;
    return Scaffold(
      appBar: appBar,
      body: child,
      bottomNavigationBar: NavigationBar(
        selectedIndex: selected < shown.length ? selected : shown.length,
        onDestinationSelected: (i) => i < shown.length
            ? context.go(shown[i].path)
            : _showMore(context, items.sublist(shown.length)),
        destinations: [
          for (final item in shown)
            NavigationDestination(icon: Icon(item.icon), label: item.label),
          if (hasMore)
            const NavigationDestination(
              icon: Icon(Icons.more_horiz),
              label: 'More',
            ),
        ],
      ),
    );
  }
}
