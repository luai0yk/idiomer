import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:idiomer/app/l10n/app_localizations.dart';
import 'package:idiomer/app/routes/app_routes.dart';
import 'package:idiomer/core/constants/app_icons.dart';
import 'package:idiomer/core/utils/extensions/context_extension.dart';
import 'package:idiomer/core/utils/extensions/responsive_size.dart';
import 'package:idiomer/core/utils/extensions/responsive_values.dart';
import 'package:idiomer/features/idioms/domain/entities/category_entity.dart';
import 'package:idiomer/features/idioms/domain/entities/idiom_region.dart';
import 'package:idiomer/features/idioms/domain/entities/idiom_sort_option.dart';
import 'package:idiomer/features/idioms/domain/entities/idiom_type.dart';
import 'package:idiomer/features/idioms/presentation/bloc/idioms_bloc.dart';
import 'package:idiomer/features/idioms/presentation/bloc/idioms_event.dart';
import 'package:idiomer/features/idioms/presentation/bloc/idioms_state.dart';
import 'package:idiomer/features/idioms/presentation/utils/idiom_tap_helper.dart';
import 'package:idiomer/features/idioms/presentation/widgets/explore_header.dart';
import 'package:idiomer/features/idioms/presentation/widgets/idiom_card.dart';
import 'package:idiomer/features/idioms/presentation/widgets/idiom_filter_bar.dart';
import 'package:idiomer/features/idioms/presentation/widgets/idiom_filter_sheet.dart';
import 'package:idiomer/shared/widgets/appbars/my_gradient_header.dart';
import 'package:idiomer/shared/widgets/buttons/my_icon_button.dart';
import 'package:idiomer/shared/widgets/misc/my_empty_state.dart';
import 'package:idiomer/shared/widgets/misc/my_loading_state.dart';
import 'package:idiomer/shared/widgets/misc/my_progress_indicator.dart';

class IdiomsPage extends StatefulWidget {
  final int? initialCategoryId;
  final IdiomType? initialType;
  final IdiomRegion? initialRegion;
  final Object? filterTrigger;

  const IdiomsPage({
    super.key,
    this.initialCategoryId,
    this.initialType,
    this.initialRegion,
    this.filterTrigger,
  });

  @override
  State<IdiomsPage> createState() => _IdiomsPageState();
}

class _IdiomsPageState extends State<IdiomsPage> {
  final TextEditingController _searchController = TextEditingController();
  final ScrollController _scrollController = ScrollController();

  @override
  void initState() {
    super.initState();
    _scrollController.addListener(_onScroll);
  }

  @override
  void didUpdateWidget(covariant IdiomsPage oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.filterTrigger != oldWidget.filterTrigger ||
        widget.initialCategoryId != oldWidget.initialCategoryId ||
        widget.initialType != oldWidget.initialType ||
        widget.initialRegion != oldWidget.initialRegion) {
      context.read<IdiomsBloc>().add(
        IdiomsFiltersApplied(
          categoryId: widget.initialCategoryId,
          type: widget.initialType,
          region: widget.initialRegion,
        ),
      );
    }
  }

  void _onScroll() {
    if (!_scrollController.hasClients) return;
    final position = _scrollController.position;
    if (position.pixels >= position.maxScrollExtent - 250) {
      context.read<IdiomsBloc>().add(const IdiomsLoadMoreRequested());
    }
  }

  @override
  void dispose() {
    _searchController.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final colorScheme = context.colorScheme;

    return Scaffold(
      backgroundColor: colorScheme.surface,
      body: ScrollUnderHeaderColumn(
        floatingBarHeight: ExploreSearchHeader.barHeight(context),
        headerBuilder: (context, showBottomBorder) => ExploreFixedHeader(
          showBottomBorder: showBottomBorder,
          trailing: MyIconButton.ghost(
            icon: AppIcons.settings,
            tooltip: l10n.settings,
            iconColor: colorScheme.primary,
            onPressed: () => context.push(AppRoutes.settings),
          ),
        ),
        body: CustomScrollView(
          controller: _scrollController,
          slivers: [
            BlocSelector<
              IdiomsBloc,
              IdiomsState,
              ({
                List<CategoryEntity> categories,
                int? selectedCategoryId,
                IdiomType? selectedType,
                IdiomRegion? selectedRegion,
                int activeFilterCount,
              })
            >(
              selector: (state) => (
                categories: state.categories,
                selectedCategoryId: state.selectedCategoryId,
                selectedType: state.selectedType,
                selectedRegion: state.selectedRegion,
                activeFilterCount: state.activeFilterCount,
              ),
              builder: (context, filterState) {
                return ExploreSearchHeader(
                  searchController: _searchController,
                  onSearchChanged: (value) {
                    context.read<IdiomsBloc>().add(IdiomsSearchChanged(value));
                  },
                  hasFilters: true,
                  activeFilterCount: filterState.activeFilterCount,
                  onOpenFilterSheet: () {
                    IdiomFilterSheet.show(
                      context,
                      categories: filterState.categories,
                      selectedCategoryId: filterState.selectedCategoryId,
                      showTypeFilter: true,
                      selectedType: filterState.selectedType,
                      showRegionFilter: true,
                      selectedRegion: filterState.selectedRegion,
                      onApply: (categoryId, type, region) {
                        context.read<IdiomsBloc>().add(
                          IdiomsFiltersApplied(
                            categoryId: categoryId,
                            type: type,
                            region: region,
                          ),
                        );
                      },
                    );
                  },
                );
              },
            ),
            BlocSelector<
              IdiomsBloc,
              IdiomsState,
              ({
                IdiomSortOption sortOption,
                IdiomType? selectedType,
                IdiomRegion? selectedRegion,
                String? selectedCategoryName,
              })
            >(
              selector: (state) {
                final isArabic =
                    Directionality.of(context) == TextDirection.rtl;
                final categoryName = state.categories
                    .where((c) => c.id == state.selectedCategoryId)
                    .firstOrNull
                    ?.localizedName(isArabic: isArabic);
                return (
                  sortOption: state.sortOption,
                  selectedType: state.selectedType,
                  selectedRegion: state.selectedRegion,
                  selectedCategoryName: categoryName,
                );
              },
              builder: (context, filterBarState) {
                return SliverToBoxAdapter(
                  child: IdiomFilterBar(
                    sortOption: filterBarState.sortOption,
                    selectedType: filterBarState.selectedType,
                    selectedRegion: filterBarState.selectedRegion,
                    selectedCategoryName: filterBarState.selectedCategoryName,
                    onSortSelected: (nextSort) {
                      context.read<IdiomsBloc>().add(
                        IdiomsSortChanged(nextSort),
                      );
                    },
                    onClearType: () {
                      context.read<IdiomsBloc>().add(
                        const IdiomsTypeSelected(null),
                      );
                    },
                    onClearRegion: () {
                      context.read<IdiomsBloc>().add(
                        const IdiomsRegionSelected(null),
                      );
                    },
                    onClearCategory: () {
                      context.read<IdiomsBloc>().add(
                        const IdiomsCategorySelected(null, toggle: false),
                      );
                    },
                  ),
                );
              },
            ),
            BlocBuilder<IdiomsBloc, IdiomsState>(
              builder: (context, state) =>
                  _buildBodySliver(context, state, l10n),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildBodySliver(
    BuildContext context,
    IdiomsState state,
    AppLocalizations l10n,
  ) {
    if (state.status == IdiomsStatus.initial ||
        state.status == IdiomsStatus.loading) {
      return SliverFillRemaining(
        hasScrollBody: false,
        child: Center(child: MyLoadingState(label: l10n.loadingContent)),
      );
    }

    if (state.status == IdiomsStatus.error) {
      return SliverFillRemaining(
        hasScrollBody: false,
        child: Center(
          child: MyEmptyState(
            icon: AppIcons.error,
            title: l10n.somethingWentWrong,
            subtitle: l10n.loadErrorSubtitle,
            actionText: l10n.retry,
            onAction: () {
              context.read<IdiomsBloc>().add(const IdiomsRetryRequested());
            },
          ),
        ),
      );
    }

    if (state.idioms.isEmpty) {
      if (state.hasActiveFilters) {
        return SliverFillRemaining(
          hasScrollBody: false,
          child: Center(
            child: MyEmptyState(
              icon: AppIcons.searchOff,
              title: l10n.noResultsFound,
              subtitle: l10n.tryAdjustingSearch,
              actionText: l10n.clear,
              onAction: () {
                _searchController.clear();
                context.read<IdiomsBloc>().add(const IdiomsFiltersCleared());
              },
            ),
          ),
        );
      }

      return SliverFillRemaining(
        hasScrollBody: false,
        child: Center(
          child: MyEmptyState(
            icon: AppIcons.idioms,
            title: l10n.noEntriesYet,
            subtitle: l10n.noEntriesSubtitle,
          ),
        ),
      );
    }

    final itemCount = state.idioms.length + (state.isLoadingMore ? 1 : 0);

    return SliverPadding(
      padding: EdgeInsets.fromLTRB(
        context.spaceM,
        context.spaceXs,
        context.spaceM,
        context.setSize(100),
      ),
      sliver: SliverList.separated(
        itemCount: itemCount,
        separatorBuilder: (_, _) => context.verticalSpace(10),
        itemBuilder: (context, index) {
          if (index >= state.idioms.length) {
            return Padding(
              padding: context.insetsVerticalM,
              child: const Center(child: MyProgressIndicator()),
            );
          }

          final idiom = state.idioms[index];
          return IdiomCard(
            idiom: idiom,
            onTap: () =>
                IdiomTapHelper.handleIdiomTap(context, idiomId: idiom.id),
          );
        },
      ),
    );
  }
}
