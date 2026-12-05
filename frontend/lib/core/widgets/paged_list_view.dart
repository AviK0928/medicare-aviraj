import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';
import 'package:medicare_app/core/api/api_error.dart';
import 'package:medicare_app/core/api/paged_controller.dart';
import 'package:medicare_app/core/utils/toast.dart';
import 'package:medicare_app/core/widgets/state_views.dart';

class PagedListView<T> extends StatelessWidget {
  const PagedListView({
    super.key,
    required this.controller,
    required this.itemBuilder,
    required this.emptyMessage,
    this.emptyIcon = Icons.inbox_outlined,
    this.emptyAction,
    this.header = const [],
    this.maxWidth = 900,
  });

  final PagedController<T> controller;
  final Widget Function(BuildContext context, T item) itemBuilder;
  final String emptyMessage;
  final IconData emptyIcon;
  final Widget? emptyAction;
  final List<Widget> header;
  final double maxWidth;

  Future<void> _loadMore(BuildContext context) async {
    try {
      await controller.loadMore();
    } on ApiError catch (e) {
      if (context.mounted) showToast(context, e.message, error: true);
    }
  }

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final side = math.max(16.0, (constraints.maxWidth - maxWidth) / 2);
        return ListenableBuilder(
          listenable: controller,
          builder: (context, _) => ListView(
            padding: EdgeInsets.symmetric(horizontal: side, vertical: 16),
            children: [...header, ..._body(context)],
          ),
        );
      },
    );
  }

  List<Widget> _body(BuildContext context) {
    final c = controller;
    if (c.loading) {
      return const [Padding(padding: EdgeInsets.all(48), child: LoadingView())];
    }
    if (c.error != null) {
      return [ErrorView(message: c.error!, onRetry: c.reload)];
    }
    if (c.items.isEmpty) {
      return [
        EmptyView(icon: emptyIcon, message: emptyMessage, action: emptyAction),
      ];
    }
    return [
      for (final item in c.items)
        Padding(
          padding: const EdgeInsets.only(bottom: 12),
          child: itemBuilder(context, item),
        ),
      if (c.hasMore)
        Center(
          child: c.loadingMore
              ? const CircularProgressIndicator()
              : OutlinedButton(
                  onPressed: () => _loadMore(context),
                  child: const Text('Load more'),
                ),
        ),
    ];
  }
}
