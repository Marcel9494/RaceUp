import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../../blocs/activity_route/activity_route_bloc.dart';
import '../../../../../blocs/activity_route/activity_route_event.dart';
import '../../../../../blocs/activity_route/activity_route_state.dart';
import '../../../../../core/styles/app_colors.dart';
import '../../../../../core/widgets/route_map.dart';

/// Kleine Karte mit der Strecke eines Laufs für die Liste der Läufe.
///
/// Lädt die Strecke, sobald sie in der Liste erscheint.
class RunMapPreview extends StatefulWidget {
  final String activityId;

  const RunMapPreview({super.key, required this.activityId});

  @override
  State<RunMapPreview> createState() => _RunMapPreviewState();
}

class _RunMapPreviewState extends State<RunMapPreview> {
  static const double _height = 160.0;

  @override
  void initState() {
    super.initState();
    context.read<ActivityRouteBloc>().add(
      LoadActivityRoute(activityId: widget.activityId),
    );
  }

  @override
  Widget build(BuildContext context) {
    final id = widget.activityId;

    return ClipRRect(
      borderRadius: BorderRadius.circular(12.0),
      child: Container(
        height: _height,
        color: AppColors.background,
        child: BlocBuilder<ActivityRouteBloc, ActivityRouteState>(
          buildWhen: (previous, current) =>
              previous.routes[id] != current.routes[id] ||
              previous.failedIds.contains(id) != current.failedIds.contains(id),
          builder: (context, state) => switch (state.routes[id]) {
            final route? => RouteMap.preview(route: route),
            null when state.failedIds.contains(id) => const Icon(
              Icons.map_outlined,
              size: 32.0,
              color: AppColors.mutedText,
            ),
            null => const Center(child: CircularProgressIndicator()),
          },
        ),
      ),
    );
  }
}
