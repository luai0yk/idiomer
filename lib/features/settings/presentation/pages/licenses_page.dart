import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:idiomer/app/l10n/app_localizations.dart';
import 'package:idiomer/core/constants/app_icons.dart';
import 'package:idiomer/core/utils/extensions/context_extension.dart';
import 'package:idiomer/core/utils/extensions/responsive_values.dart';
import 'package:idiomer/core/utils/helpers/ui/bottom_sheet_helper.dart';
import 'package:idiomer/features/settings/domain/entities/package_license_data.dart';
import 'package:idiomer/features/settings/presentation/cubit/licenses_cubit.dart';
import 'package:idiomer/features/settings/presentation/cubit/licenses_state.dart';
import 'package:idiomer/features/settings/presentation/widgets/license_details_sheet.dart';
import 'package:idiomer/shared/widgets/appbars/my_gradient_header.dart';
import 'package:idiomer/shared/widgets/cards/my_card.dart';
import 'package:idiomer/shared/widgets/input/my_text_field.dart';
import 'package:idiomer/shared/widgets/misc/icon_badge.dart';
import 'package:idiomer/shared/widgets/misc/my_empty_state.dart';
import 'package:idiomer/shared/widgets/misc/my_loading_state.dart';
import 'package:idiomer/shared/widgets/tiles/my_list_tile.dart';

class LicensesPage extends StatefulWidget {
  const LicensesPage({super.key});

  @override
  State<LicensesPage> createState() => _LicensesPageState();
}

class _LicensesPageState extends State<LicensesPage> {
  final TextEditingController _searchController = TextEditingController();

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _openLicenseDetails(PackageLicenseData package) {
    BottomSheetHelper.show<void>(child: LicenseDetailsSheet(package: package));
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final colorScheme = context.colorScheme;
    final cubit = context.read<LicensesCubit>();

    return Scaffold(
      backgroundColor: colorScheme.surface,
      body: ScrollUnderHeaderColumn(
        headerBuilder: (context, showBottomBorder) => MyGradientHeader(
          title: l10n.openSourceLicenses,
          withLeading: true,
          showBottomBorder: showBottomBorder,
        ),
        body: CustomScrollView(
          slivers: [
            SliverToBoxAdapter(
              child: Padding(
                padding: EdgeInsets.fromLTRB(
                  context.spaceM,
                  context.spaceS,
                  context.spaceM,
                  context.spaceS,
                ),
                child: MyTextField(
                  controller: _searchController,
                  isSearch: true,
                  hintText: l10n.search,
                  onChanged: cubit.onSearchChanged,
                ),
              ),
            ),
            BlocBuilder<LicensesCubit, LicensesState>(
              builder: (context, state) =>
                  _buildContentSliver(context, l10n, colorScheme, cubit, state),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildContentSliver(
    BuildContext context,
    AppLocalizations l10n,
    ColorScheme colorScheme,
    LicensesCubit cubit,
    LicensesState state,
  ) {
    if (state.status == LicensesStatus.initial ||
        state.status == LicensesStatus.loading) {
      return SliverFillRemaining(
        hasScrollBody: false,
        child: Center(child: MyLoadingState(label: l10n.loading)),
      );
    }

    if (state.status == LicensesStatus.error) {
      return SliverFillRemaining(
        hasScrollBody: false,
        child: Center(
          child: MyEmptyState(
            icon: AppIcons.error,
            title: l10n.failedToLoadLicenses,
            subtitle: state.errorMessage ?? l10n.loadErrorSubtitle,
            actionText: l10n.retry,
            onAction: cubit.retry,
          ),
        ),
      );
    }

    if (state.allPackages.isEmpty) {
      return SliverFillRemaining(
        hasScrollBody: false,
        child: Center(
          child: MyEmptyState(
            icon: AppIcons.receipt,
            title: l10n.noLicensesFound,
            subtitle: l10n.noLicensesFoundSubtitle,
          ),
        ),
      );
    }

    final filtered = state.filteredPackages;
    if (filtered.isEmpty) {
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
              cubit.clearSearch();
            },
          ),
        ),
      );
    }

    return SliverPadding(
      padding: EdgeInsets.fromLTRB(
        context.spaceM,
        context.spaceXs,
        context.spaceM,
        context.spaceXl,
      ),
      sliver: SliverList.separated(
        itemCount: filtered.length,
        separatorBuilder: (context, index) => context.verticalSpace(10),
        itemBuilder: (context, index) {
          final package = filtered[index];
          return MyCard.filled(
            key: ValueKey(package.packageName),
            borderRadius: context.brXl,
            padding: EdgeInsets.zero,
            child: MyListTile(
              leading: IconBadge(
                icon: AppIcons.receipt,
                color: colorScheme.primary,
              ),
              title: package.packageName,
              subtitle: l10n.licensesCount(package.licenses.length),
              subtitleColor: colorScheme.primary,
              trailingIcon: AppIcons.arrowForward(context),
              borderRadius: context.brXl,
              onTap: () => _openLicenseDetails(package),
            ),
          );
        },
      ),
    );
  }
}
