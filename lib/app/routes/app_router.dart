import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:idiomer/app/di/injection.dart';
import 'package:idiomer/core/utils/helpers/ui/app_navigator.dart';
import 'package:idiomer/features/app_shell/presentation/pages/app_shell_page.dart';
import 'package:idiomer/features/app_shell/presentation/widgets/swipeable_branch_container.dart';
import 'package:idiomer/features/content/domain/entities/content_detail_entity.dart';
import 'package:idiomer/features/content/domain/entities/content_region.dart';
import 'package:idiomer/features/content/domain/entities/content_type.dart';
import 'package:idiomer/features/content/presentation/bloc/content_bloc.dart';
import 'package:idiomer/features/content/presentation/bloc/content_event.dart';
import 'package:idiomer/features/content/presentation/bloc/content_state.dart';
import 'package:idiomer/features/content/presentation/cubit/content_detail_cubit.dart';
import 'package:idiomer/features/content/presentation/pages/content_detail_page.dart';
import 'package:idiomer/features/content/presentation/pages/explore_page.dart';
import 'package:idiomer/features/db_setup/presentation/cubit/db_setup_cubit.dart';
import 'package:idiomer/features/db_setup/presentation/pages/db_setup_page.dart';
import 'package:idiomer/features/favorites/presentation/bloc/favorites_bloc.dart';
import 'package:idiomer/features/favorites/presentation/pages/favorites_page.dart';
import 'package:idiomer/features/flashcards/domain/usecases/delete_flashcard_group_usecase.dart';
import 'package:idiomer/features/flashcards/domain/usecases/get_group_study_cards_usecase.dart';
import 'package:idiomer/features/flashcards/domain/usecases/watch_flashcard_group_usecase.dart';
import 'package:idiomer/features/flashcards/presentation/cubit/flashcards_cubit.dart';
import 'package:idiomer/features/flashcards/presentation/cubit/flashcards_state.dart';
import 'package:idiomer/features/flashcards/presentation/pages/flashcard_study_page.dart';
import 'package:idiomer/features/flashcards/presentation/pages/flashcards_page.dart';
import 'package:idiomer/features/home/presentation/cubit/home_cubit.dart';
import 'package:idiomer/features/home/presentation/cubit/home_state.dart';
import 'package:idiomer/features/home/presentation/pages/home_page.dart';
import 'package:idiomer/features/quiz/presentation/cubit/quiz_overview_cubit.dart';
import 'package:idiomer/features/quiz/presentation/cubit/quiz_review_cubit.dart';
import 'package:idiomer/features/quiz/presentation/cubit/quiz_session_cubit.dart';
import 'package:idiomer/features/quiz/presentation/pages/quiz_overview_page.dart';
import 'package:idiomer/features/quiz/presentation/pages/quiz_review_page.dart';
import 'package:idiomer/features/quiz/presentation/pages/quiz_session_page.dart';
import 'package:idiomer/features/reminders/presentation/cubit/reminder_cubit.dart';
import 'package:idiomer/features/reminders/presentation/pages/reminder_page.dart';
import 'package:idiomer/features/settings/presentation/cubit/licenses_cubit.dart';
import 'package:idiomer/features/settings/presentation/pages/about_page.dart';
import 'package:idiomer/features/settings/presentation/pages/licenses_page.dart';
import 'package:idiomer/features/settings/presentation/pages/settings_page.dart';

import 'app_routes.dart';

class AppRouter {
  AppRouter._();

  static GoRouter createRouter({String initialLocation = AppRoutes.dbSetup}) {
    return GoRouter(
      navigatorKey: AppNavigator.key,
      initialLocation: initialLocation,
      routes: [
        GoRoute(
          path: AppRoutes.dbSetup,
          name: AppRoutes.dbSetup,
          builder: (context, state) => BlocProvider(
            create: (_) => sl<DbSetupCubit>(),
            child: const DbSetupPage(),
          ),
        ),
        StatefulShellRoute(
          navigatorContainerBuilder: (context, navigationShell, children) {
            return SwipeableBranchContainer(
              navigationShell: navigationShell,
              children: children,
            );
          },
          builder: (context, state, navigationShell) {
            return AppShellPage(navigationShell: navigationShell);
          },
          branches: [
            StatefulShellBranch(
              preload: true,
              routes: [
                GoRoute(
                  path: AppRoutes.home,
                  name: AppRoutes.home,
                  builder: (context, state) {
                    final cubit = sl<HomeCubit>();
                    if (cubit.state.status == HomeStatus.initial) {
                      cubit.watchHome();
                    }
                    return BlocProvider.value(
                      value: cubit,
                      child: const HomePage(),
                    );
                  },
                ),
              ],
            ),
            StatefulShellBranch(
              preload: true,
              routes: [
                GoRoute(
                  path: AppRoutes.explore,
                  name: AppRoutes.explore,
                  builder: (context, state) {
                    final categoryId = int.tryParse(
                      state.uri.queryParameters['categoryId'] ?? '',
                    );
                    final rawType = state.uri.queryParameters['type'];
                    final type = (rawType != null && rawType.isNotEmpty)
                        ? ContentType.fromDb(rawType)
                        : null;
                    final rawRegion = state.uri.queryParameters['region'];
                    final region = (rawRegion != null && rawRegion.isNotEmpty)
                        ? ContentRegion.fromDb(rawRegion)
                        : null;
                    final bloc = sl<ContentBloc>();
                    if (bloc.state.status == ContentStatus.initial) {
                      bloc.add(
                        ContentStarted(
                          categoryId: categoryId,
                          type: type,
                          region: region,
                        ),
                      );
                    }
                    return BlocProvider.value(
                      value: bloc,
                      child: ExplorePage(
                        initialCategoryId: categoryId,
                        initialType: type,
                        initialRegion: region,
                        filterTrigger: state.extra,
                      ),
                    );
                  },
                ),
              ],
            ),
            StatefulShellBranch(
              preload: true,
              routes: [
                GoRoute(
                  path: AppRoutes.flashcards,
                  name: AppRoutes.flashcards,
                  builder: (context, state) {
                    final cubit = sl<FlashcardsCubit>();
                    if (cubit.state.status == FlashcardsStatus.initial) {
                      cubit.watchAll();
                    }
                    return BlocProvider.value(
                      value: cubit,
                      child: const FlashcardsPage(),
                    );
                  },
                ),
              ],
            ),
            StatefulShellBranch(
              preload: true,
              routes: [
                GoRoute(
                  path: AppRoutes.favorites,
                  name: AppRoutes.favorites,
                  builder: (context, state) {
                    final bloc = sl<FavoritesBloc>();
                    if (bloc.state.status == ContentStatus.initial) {
                      bloc.add(const ContentStarted());
                    }
                    return BlocProvider.value(
                      value: bloc,
                      child: const FavoritesPage(),
                    );
                  },
                ),
              ],
            ),
          ],
        ),
        GoRoute(
          path: AppRoutes.settings,
          name: AppRoutes.settings,
          builder: (context, state) => const SettingsPage(withLeading: true),
        ),
        GoRoute(
          path: AppRoutes.about,
          name: AppRoutes.about,
          builder: (context, state) => const AboutPage(),
        ),
        GoRoute(
          path: AppRoutes.licenses,
          name: AppRoutes.licenses,
          builder: (context, state) => BlocProvider(
            create: (_) => sl<LicensesCubit>()..loadLicenses(),
            child: const LicensesPage(),
          ),
        ),
        GoRoute(
          path: AppRoutes.reminder,
          name: AppRoutes.reminder,
          builder: (context, state) => BlocProvider(
            create: (_) => sl<ReminderCubit>()..load(),
            child: const ReminderPage(),
          ),
        ),
        GoRoute(
          path: '${AppRoutes.contentDetail}/:id',
          name: AppRoutes.contentDetail,
          builder: (context, state) {
            final contentId =
                int.tryParse(state.pathParameters['id'] ?? '') ?? 0;
            final initialContent = state.extra is ContentDetailEntity
                ? state.extra as ContentDetailEntity
                : null;
            return BlocProvider(
              create: (_) {
                final cubit = sl<ContentDetailCubit>();
                if (initialContent != null) {
                  cubit.seedInitialContent(initialContent);
                }
                return cubit..watchContent(contentId);
              },
              child: ContentDetailPage(contentId: contentId),
            );
          },
        ),
        GoRoute(
          path: '${AppRoutes.flashcardStudy}/:id',
          name: AppRoutes.flashcardStudy,
          builder: (context, state) {
            final groupId = int.tryParse(state.pathParameters['id'] ?? '') ?? 0;
            return FlashcardStudyPage(
              groupId: groupId,
              getStudyCards: sl<GetGroupStudyCardsUseCase>(),
              watchGroup: sl<WatchFlashcardGroupUseCase>(),
              deleteGroup: sl<DeleteFlashcardGroupUseCase>(),
            );
          },
        ),
        GoRoute(
          path: AppRoutes.quizOverview,
          name: AppRoutes.quizOverview,
          builder: (context, state) => BlocProvider(
            create: (_) => sl<QuizOverviewCubit>()..watchStats(),
            child: const QuizOverviewPage(),
          ),
        ),
        GoRoute(
          path: AppRoutes.quizSession,
          name: AppRoutes.quizSession,
          builder: (context, state) {
            final args = state.extra is QuizSessionArgs
                ? state.extra as QuizSessionArgs
                : null;
            final groupId =
                args?.flashcardGroupId ??
                int.tryParse(state.uri.queryParameters['groupId'] ?? '');
            final categoryId =
                args?.categoryId ??
                int.tryParse(state.uri.queryParameters['categoryId'] ?? '');
            final rawType = state.uri.queryParameters['type'];
            final type =
                args?.type ??
                ((rawType != null && rawType.isNotEmpty)
                    ? ContentType.fromDb(rawType)
                    : null);
            final rawRegion = state.uri.queryParameters['region'];
            final region =
                args?.region ??
                ((rawRegion != null && rawRegion.isNotEmpty)
                    ? ContentRegion.fromDb(rawRegion)
                    : null);
            final groupName =
                args?.title ?? state.uri.queryParameters['groupName'];
            return BlocProvider(
              create: (_) => sl<QuizSessionCubit>()
                ..startQuiz(
                  flashcardGroupId: groupId,
                  categoryId: categoryId,
                  type: type,
                  region: region,
                  repeatQuestions: args?.repeatQuestions,
                  retryAttemptId: args?.retryAttemptId,
                ),
              child: QuizSessionPage(title: groupName),
            );
          },
        ),
        GoRoute(
          path: '${AppRoutes.quizReview}/:id',
          name: AppRoutes.quizReview,
          builder: (context, state) {
            final attemptId =
                int.tryParse(state.pathParameters['id'] ?? '') ?? 0;
            final title = state.uri.queryParameters['title'];
            return BlocProvider(
              create: (_) => sl<QuizReviewCubit>(),
              child: QuizReviewPage(attemptId: attemptId, title: title),
            );
          },
        ),
      ],
    );
  }
}
