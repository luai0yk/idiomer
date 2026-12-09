import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:idiomer/app/l10n/app_localizations.dart';
import 'package:idiomer/core/constants/app_durations.dart';
import 'package:idiomer/core/constants/app_icons.dart';
import 'package:idiomer/core/utils/extensions/context_extension.dart';
import 'package:idiomer/core/utils/extensions/responsive_size.dart';
import 'package:idiomer/core/utils/extensions/responsive_values.dart';
import 'package:idiomer/core/utils/helpers/settings_helper.dart';
import 'package:idiomer/features/db_setup/domain/entities/db_setup_progress.dart';
import 'package:idiomer/features/db_setup/presentation/cubit/db_setup_cubit.dart';
import 'package:idiomer/features/db_setup/presentation/cubit/db_setup_state.dart';
import 'package:idiomer/features/db_setup/presentation/widgets/db_setup_hero_card.dart';
import 'package:idiomer/features/db_setup/presentation/widgets/db_setup_progress_section.dart';
import 'package:idiomer/shared/widgets/animations/my_animated_fade_switcher.dart';
import 'package:idiomer/shared/widgets/misc/my_empty_state.dart';

class DbSetupPage extends StatefulWidget {
  const DbSetupPage({super.key});

  @override
  State<DbSetupPage> createState() => _DbSetupPageState();
}

class _DbSetupPageState extends State<DbSetupPage> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        context.read<DbSetupCubit>().startSetup();
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = context.colorScheme;
    final textTheme = context.textTheme;
    final l10n = context.l10n;
    final surface = colorScheme.surface;
    final primary = colorScheme.primary;
    final tertiary = colorScheme.tertiary;

    return Scaffold(
      backgroundColor: surface,
      body: DecoratedBox(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            stops: const [0.0, 0.42, 1.0],
            colors: [
              Color.alphaBlend(primary.withValues(alpha: 0.11), surface),
              Color.alphaBlend(tertiary.withValues(alpha: 0.04), surface),
              surface,
            ],
          ),
        ),
        child: SafeArea(
          child: BlocConsumer<DbSetupCubit, DbSetupState>(
            listenWhen: (prev, curr) =>
                prev.stage != curr.stage && curr.stage == DbSetupStage.ready,
            listener: (context, state) {
              final defaultTab = SettingsHelper.readDefaultTab(context);
              context.go(SettingsHelper.routeForDefaultTab(defaultTab));
            },
            builder: (context, state) {
              return LayoutBuilder(
                builder: (context, constraints) {
                  final pagePadding = EdgeInsets.symmetric(
                    horizontal: context.spaceXl,
                    vertical: context.spaceL,
                  );
                  return SingleChildScrollView(
                    padding: pagePadding,
                    child: ConstrainedBox(
                      constraints: BoxConstraints(
                        minHeight:
                            (constraints.maxHeight - pagePadding.vertical)
                                .clamp(0.0, double.infinity),
                      ),
                      child: Center(
                        child: ConstrainedBox(
                          constraints: BoxConstraints(
                            maxWidth: context.setSize(420),
                          ),
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              const DbSetupHeroCard(),
                              context.verticalSpace(32),
                              ConstrainedBox(
                                constraints: BoxConstraints(
                                  minHeight: context.setSize(220),
                                ),
                                child: Align(
                                  alignment: Alignment.topCenter,
                                  child: MyAnimatedFadeSwitcher(
                                    duration: AppDurations.fast,
                                    child: state.stage == DbSetupStage.error
                                        ? _buildErrorState(context, state, l10n)
                                        : DbSetupProgressSection(
                                            key: const ValueKey('progress'),
                                            state: state,
                                          ),
                                  ),
                                ),
                              ),
                              context.verticalSpace(24),
                              AnimatedOpacity(
                                opacity: state.stage == DbSetupStage.error
                                    ? 0.0
                                    : 1.0,
                                duration: AppDurations.fast,
                                child: Text(
                                  l10n.dbSetupOneTimeNote,
                                  textAlign: TextAlign.center,
                                  style: textTheme.bodySmall?.copyWith(
                                    color: colorScheme.onSurfaceVariant
                                        .withValues(alpha: 0.78),
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  );
                },
              );
            },
          ),
        ),
      ),
    );
  }

  Widget _buildErrorState(
    BuildContext context,
    DbSetupState state,
    AppLocalizations l10n,
  ) {
    final isNoInternet = state.errorType == DbSetupErrorType.noInternet;
    return MyEmptyState(
      key: ValueKey('error_${state.errorType}'),
      size: MyEmptyStateSize.small,
      icon: isNoInternet ? AppIcons.connectionError : AppIcons.error,
      title: _errorTitle(state.errorType, l10n),
      subtitle: _errorSubtitle(state.errorType, l10n),
      actionText: l10n.tryAgain,
      onAction: context.read<DbSetupCubit>().retry,
    );
  }

  String _errorTitle(DbSetupErrorType? errorType, AppLocalizations l10n) {
    return switch (errorType) {
      DbSetupErrorType.noInternet => l10n.noInternetConnection,
      DbSetupErrorType.networkError => l10n.downloadFailed,
      DbSetupErrorType.extractionFailed => l10n.extractionFailed,
      DbSetupErrorType.verificationFailed => l10n.databaseVerificationFailed,
      DbSetupErrorType.unknown || null => l10n.setupFailed,
    };
  }

  String _errorSubtitle(DbSetupErrorType? errorType, AppLocalizations l10n) {
    return switch (errorType) {
      DbSetupErrorType.noInternet => l10n.noInternetSubtitle,
      DbSetupErrorType.networkError => l10n.dbDownloadFailedSubtitle,
      DbSetupErrorType.extractionFailed => l10n.dbExtractionFailedSubtitle,
      DbSetupErrorType.verificationFailed => l10n.dbVerificationFailedSubtitle,
      DbSetupErrorType.unknown || null => l10n.dbSetupFailedSubtitle,
    };
  }
}
