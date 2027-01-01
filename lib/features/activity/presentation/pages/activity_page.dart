import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../blocs/activity_detail/activity_detail_bloc.dart';
import '../../../../blocs/activity_detail/activity_detail_event.dart';
import '../../../../blocs/activity_detail/activity_detail_state.dart';
import '../../../../core/consts/google_maps_consts.dart';
import '../../../../core/consts/layout_consts.dart';
import '../../../../core/utils/activity/pace_calculator.dart';
import '../../../../core/widgets/route_map.dart';
import '../../../../core/widgets/run_stats_row.dart';
import '../../../../core/widgets/surface_card.dart';
import '../../../../core/widgets/user_tile.dart';
import '../../../../data/helper_models/activity_link.dart';
import '../../../../data/models/activity.dart';
import '../../../../l10n/app_localizations.dart';
import '../widgets/activity_details_card.dart';
import '../widgets/activity_header.dart';
import '../widgets/activity_splits_card.dart';

/// Zeigt einen einzelnen Lauf mit seiner Strecke und allen Werten.
class ActivityPage extends StatefulWidget {
  final ActivityLink link;

  const ActivityPage({super.key, required this.link});

  @override
  State<ActivityPage> createState() => _ActivityPageState();
}

class _ActivityPageState extends State<ActivityPage> {
  @override
  void initState() {
    super.initState();
    _loadActivity();
  }

  void _loadActivity() {
    context.read<ActivityDetailBloc>().add(
      LoadActivityDetail(link: widget.link),
    );
  }

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);

    return Scaffold(
      appBar: AppBar(title: Text(t.translate('activity_title'))),
      body: BlocBuilder<ActivityDetailBloc, ActivityDetailState>(
        builder: (context, state) => switch (state) {
          ActivityDetailLoaded(:final activity) => _buildActivity(
            context,
            activity,
          ),
          ActivityDetailFailure() => _buildError(t),
          _ => const Center(child: CircularProgressIndicator()),
        },
      ),
    );
  }

  /// Die Karte steht fest über den Werten, damit sie sich bewegen lässt, ohne
  /// dass dabei die Seite scrollt.
  Widget _buildActivity(BuildContext context, Activity activity) {
    return Column(
      children: [
        if (isGoogleMapsConfigured)
          Expanded(
            flex: 2,
            child: RouteMap(route: activity.route, isFinished: true),
          ),
        Expanded(
          flex: 3,
          child: ListView(
            padding: EdgeInsets.fromLTRB(
              cardMargin,
              20.0,
              cardMargin,
              24.0 + MediaQuery.paddingOf(context).bottom,
            ),
            children: [
              Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: contentPadding - cardMargin,
                ),
                child: Column(
                  children: [
                    ActivityHeader(startedAt: activity.startedAt),
                    const SizedBox(height: 8.0),
                    UserTile(user: activity.user),
                  ],
                ),
              ),
              const SizedBox(height: 12.0),
              SurfaceCard(
                child: RunStatsRow(
                  distanceInMeters: activity.distanceInMeters,
                  duration: activity.duration,
                  pace: calculatePace(
                    activity.duration,
                    activity.distanceInMeters,
                  ),
                  valueFontSize: 20.0,
                ),
              ),
              const SizedBox(height: cardSpacing),
              ActivityDetailsCard(activity: activity),
              const SizedBox(height: cardSpacing),
              ActivitySplitsCard(activity: activity),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildError(AppLocalizations t) {
    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              t.translate('activity_load_error'),
              textAlign: TextAlign.center,
              style: const TextStyle(fontSize: 16.0, height: 1.5),
            ),
            const SizedBox(height: 24.0),
            FilledButton(
              onPressed: _loadActivity,
              child: Text(t.translate('activity_retry')),
            ),
          ],
        ),
      ),
    );
  }
}
