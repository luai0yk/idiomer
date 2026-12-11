import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:idiomer/core/utils/extensions/context_extension.dart';
import 'package:idiomer/core/utils/extensions/responsive_size.dart';
import 'package:idiomer/core/utils/extensions/responsive_values.dart';
import 'package:idiomer/features/settings/domain/entities/package_license_data.dart';
import 'package:idiomer/shared/widgets/sheets/my_bottom_sheet.dart';

/// Bottom sheet displaying the full open-source license details for [package].
class LicenseDetailsSheet extends StatelessWidget {
  final PackageLicenseData package;

  const LicenseDetailsSheet({super.key, required this.package});

  @override
  Widget build(BuildContext context) {
    final textTheme = context.textTheme;
    final colorScheme = context.colorScheme;

    return MyBottomSheet(
      title: package.packageName,
      openWithMaxHeight: true,
      child: SingleChildScrollView(
        padding: EdgeInsets.symmetric(vertical: context.spaceS),
        child: SelectionArea(
          child: Directionality(
            textDirection: TextDirection.ltr,
            child: _buildLicensesContent(context, textTheme, colorScheme),
          ),
        ),
      ),
    );
  }

  Widget _buildLicensesContent(
    BuildContext context,
    TextTheme textTheme,
    ColorScheme colorScheme,
  ) {
    final licenses = package.licenses;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (int i = 0; i < licenses.length; i++) ...[
          if (licenses.length > 1) ...[
            if (i > 0)
              Divider(
                height: context.setSize(24),
                thickness: 1,
                color: colorScheme.outlineVariant.withValues(alpha: 0.3),
              ),
            Padding(
              padding: EdgeInsets.only(bottom: context.spaceS),
              child: Text(
                'License ${i + 1}',
                style: textTheme.labelMedium?.copyWith(
                  color: colorScheme.primary,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ],
          _buildLicenseEntry(context, licenses[i], textTheme, colorScheme),
        ],
      ],
    );
  }

  Widget _buildLicenseEntry(
    BuildContext context,
    LicenseEntry entry,
    TextTheme textTheme,
    ColorScheme colorScheme,
  ) {
    final paragraphs = entry.paragraphs.toList(growable: false);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (final paragraph in paragraphs)
          _buildParagraph(context, paragraph, textTheme, colorScheme),
      ],
    );
  }

  Widget _buildParagraph(
    BuildContext context,
    LicenseParagraph paragraph,
    TextTheme textTheme,
    ColorScheme colorScheme,
  ) {
    if (paragraph.indent == LicenseParagraph.centeredIndent) {
      return Padding(
        padding: EdgeInsets.symmetric(vertical: context.spaceS),
        child: Text(
          paragraph.text,
          textAlign: TextAlign.center,
          style: textTheme.bodySmall?.copyWith(
            fontWeight: FontWeight.bold,
            color: colorScheme.onSurface,
            height: 1.4,
          ),
        ),
      );
    }

    return Padding(
      padding: EdgeInsetsDirectional.only(
        start: context.setSize(paragraph.indent * 16.0),
        top: context.setSize(3),
        bottom: context.setSize(3),
      ),
      child: Text(
        paragraph.text,
        style: textTheme.bodySmall?.copyWith(
          color: colorScheme.onSurfaceVariant,
          height: 1.4,
          fontFamily: 'monospace',
        ),
      ),
    );
  }
}
