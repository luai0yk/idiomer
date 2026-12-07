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
    final l10n = context.l10n;
    final primary = colorScheme.primary;
    final tertiary = colorScheme.tertiary;
    final surface = colorScheme.surface;

    return Scaffold(
      backgroundColor: surface,
      body: Stack(
        children: [
          Positioned(
            top: 0,
            left: 0,
            right: 0,
            height: context.screenHeight * 0.42,
            child: IgnorePointer(
              child: DecoratedBox(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    stops: const [0.0, 0.55, 1.0],
                    colors: [
                      Color.alphaBlend(
                        primary.withValues(alpha: 0.16),
                        surface,
                      ),
                      Color.alphaBlend(
                        tertiary.withValues(alpha: 0.06),
                        surface,
                      ),
                      surface,
                    ],
                  ),
                ),
              ),
            ),
          ),
          SafeArea(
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
                    final verticalPadding = context.insetsAllL.vertical;
                    return SingleChildScrollView(
                      padding: context.insetsAllL,
                      child: ConstrainedBox(
                        constraints: BoxConstraints(
                          minHeight: (constraints.maxHeight - verticalPadding)
                              .clamp(0.0, double.infinity),
                        ),
                        child: Center(
                          child: ConstrainedBox(
                            constraints: BoxConstraints(
                              maxWidth: context.setSize(460),
                            ),
                            child: Column(
                              mainAxisSize: MainAxisSize.min,
                              crossAxisAlignment: CrossAxisAlignment.stretch,
                              children: [
                                const DbSetupHeroCard(),
                                context.verticalSpace(24),
                                ConstrainedBox(
                                  constraints: BoxConstraints(
                                    minHeight: context.setSize(240),
                                  ),
                                  child: Align(
                                    alignment: Alignment.topCenter,
                                    child: MyAnimatedFadeSwitcher(
                                      duration: AppDurations.fast,
                                      child: state.stage == DbSetupStage.error
                                          ? _buildErrorState(
                                              context,
                                              state,
                                              l10n,
                                            )
                                          : DbSetupProgressSection(
                                              key: const ValueKey('progress'),
                                              state: state,
                                            ),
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
        ],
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
      DbSetupErrorType.noInternet => l10n.noInternetTitle,
      DbSetupErrorType.networkError => l10n.dbDownloadFailedTitle,
      DbSetupErrorType.extractionFailed => l10n.dbExtractionFailedTitle,
      DbSetupErrorType.verificationFailed => l10n.dbVerificationFailedTitle,
      DbSetupErrorType.unknown || null => l10n.dbSetupFailedTitle,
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
