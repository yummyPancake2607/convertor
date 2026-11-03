import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../core/constants/format_catalog.dart';
import '../../../core/extensions/context_extensions.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../models/file_format.dart';
import '../../../models/media_type.dart';
import '../../../providers/conversion_flow_provider.dart';

/// Home dashboard and first step of the conversion flow.
class CategoryStep extends StatelessWidget {
  const CategoryStep({super.key, this.onCategoryPicked});

  final VoidCallback? onCategoryPicked;

  static const List<MediaType> categories = <MediaType>[
    MediaType.video,
    MediaType.audio,
    MediaType.image,
    MediaType.document,
  ];

  @override
  Widget build(BuildContext context) {
    final ConversionFlowProvider flow = context.watch<ConversionFlowProvider>();
    final bool canStartPick = flow.stage == FlowStage.chooseCategory;
    final palette = context.palette;
    void choose(MediaType category) {
      onCategoryPicked?.call();
      flow.chooseCategory(category);
    }

    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: AppSizes.maxContentWidth),
        child: ListView(
          padding: const EdgeInsets.fromLTRB(
            AppSpacing.lg,
            AppSpacing.sm,
            AppSpacing.lg,
            AppSpacing.xxl,
          ),
          children: <Widget>[
            Container(
              padding: const EdgeInsets.all(AppSpacing.md),
              decoration: BoxDecoration(
                color: palette.surfaceSunken,
                borderRadius: BorderRadius.circular(AppRadius.md),
              ),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Container(
                    width: 30,
                    height: 30,
                    decoration: BoxDecoration(
                      color: palette.accentSubtle,
                      borderRadius: BorderRadius.circular(AppRadius.xs),
                    ),
                    child: Icon(
                      Icons.verified_user_outlined,
                      size: 18,
                      color: palette.accent,
                    ),
                  ),
                  const SizedBox(width: AppSpacing.sm),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        Row(
                          children: <Widget>[
                            Text(
                              '100% Offline & Private',
                              style: context.text.titleSmall,
                            ),
                            const SizedBox(width: AppSpacing.xs),
                            Icon(
                              Icons.circle,
                              size: 6,
                              color: palette.accent,
                            ),
                          ],
                        ),
                        const SizedBox(height: AppSpacing.xs),
                        Text(
                          'Files never leave your device. Conversion runs locally on your device.',
                          style: context.text.bodySmall?.copyWith(height: 1.5),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: AppSpacing.md),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.fromLTRB(
                AppSpacing.lg,
                AppSpacing.xl,
                AppSpacing.lg,
                AppSpacing.lg,
              ),
              decoration: BoxDecoration(
                color: palette.surface,
                borderRadius: BorderRadius.circular(AppRadius.lg),
                border: Border.all(color: palette.border),
              ),
              child: Column(
                children: <Widget>[
                  Container(
                    width: 56,
                    height: 56,
                    decoration: BoxDecoration(
                      color: palette.surfaceSunken,
                      borderRadius: BorderRadius.circular(AppRadius.md),
                    ),
                    child: Icon(
                      Icons.attach_file_rounded,
                      size: 28,
                      color: palette.accent,
                    ),
                  ),
                  const SizedBox(height: AppSpacing.md),
                  Text(
                    'What would you like to convert?',
                    textAlign: TextAlign.center,
                    style: context.text.headlineSmall?.copyWith(
                      fontFamily: 'serif',
                      fontWeight: FontWeight.w400,
                    ),
                  ),
                  const SizedBox(height: AppSpacing.xs),
                  Text(
                    'Choose a file type to browse files on your device.',
                    textAlign: TextAlign.center,
                    style: context.text.bodySmall,
                  ),
                  const SizedBox(height: AppSpacing.md),
                  Wrap(
                    alignment: WrapAlignment.center,
                    spacing: AppSpacing.xs,
                    runSpacing: AppSpacing.xs,
                    children: categories
                        .map(
                          (MediaType category) => _QuickCategory(
                            category: category,
                            onTap: flow.isPicking || !canStartPick
                                ? null
                                : () => choose(category),
                          ),
                        )
                        .toList(),
                  ),
                ],
              ),
            ),
            const SizedBox(height: AppSpacing.xl),
            Row(
              children: <Widget>[
                Expanded(
                  child: Text(
                    'Recent Activity',
                    style: context.text.titleMedium?.copyWith(
                      fontFamily: 'serif',
                      fontSize: 19,
                      fontWeight: FontWeight.w400,
                    ),
                  ),
                ),
                Text(
                  '${flow.jobs.length} this session',
                  style: context.text.labelSmall?.copyWith(
                    color: palette.accent,
                    fontFamily: 'monospace',
                    fontWeight: FontWeight.w400,
                  ),
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.sm),
            if (flow.jobs.isEmpty)
              Container(
                padding: const EdgeInsets.all(AppSpacing.md),
                decoration: BoxDecoration(
                  color: palette.surface,
                  border: Border.all(color: palette.border),
                  borderRadius: BorderRadius.circular(AppRadius.sm),
                ),
                child: Row(
                  children: <Widget>[
                    Icon(Icons.history, size: 19, color: palette.textTertiary),
                    const SizedBox(width: AppSpacing.sm),
                    Text(
                      'Your recent conversions will appear here.',
                      style: context.text.bodySmall,
                    ),
                  ],
                ),
              )
            else
              for (final job in flow.jobs.reversed.take(3))
                Container(
                  margin: const EdgeInsets.only(bottom: AppSpacing.xs),
                  padding: const EdgeInsets.all(AppSpacing.md),
                  decoration: BoxDecoration(
                    color: palette.surface,
                    border: Border.all(color: palette.border),
                    borderRadius: BorderRadius.circular(AppRadius.sm),
                  ),
                  child: Row(
                    children: <Widget>[
                      Icon(
                        Icons.description_outlined,
                        size: 18,
                        color: palette.accent,
                      ),
                      const SizedBox(width: AppSpacing.sm),
                      Expanded(
                        child: Text(
                          job.fileName,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: context.text.labelLarge,
                        ),
                      ),
                      Icon(
                        Icons.arrow_forward,
                        size: 14,
                        color: palette.textTertiary,
                      ),
                      const SizedBox(width: AppSpacing.xs),
                      Text(
                        job.outputFormat.badge,
                        style: context.text.labelSmall?.copyWith(
                          fontFamily: 'monospace',
                          color: palette.accent,
                        ),
                      ),
                    ],
                  ),
                ),
          ],
        ),
      ),
    );
  }
}

class _QuickCategory extends StatelessWidget {
  const _QuickCategory({required this.category, required this.onTap});
  final MediaType category;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) => OutlinedButton.icon(
    onPressed: onTap,
    icon: Icon(category.icon, size: 16, color: context.palette.accent),
    label: Text(category == MediaType.document ? 'PDF / DOCX' : category.label),
    style: OutlinedButton.styleFrom(
      minimumSize: const Size(0, 38),
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
      textStyle: const TextStyle(fontFamily: 'monospace', fontSize: 12),
      side: BorderSide.none,
      backgroundColor: context.palette.surfaceSunken,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppRadius.xs),
      ),
    ),
  );
}

class _CategoryCard extends StatelessWidget {
  const _CategoryCard({
    required this.category,
    required this.onTap,
    required this.busy,
  });
  final MediaType category;
  final VoidCallback? onTap;
  final bool busy;

  String get _examples {
    final List<FileFormat> formats = FormatCatalog.byMediaType(category)
        .where((FileFormat format) => format.canRead)
        .take(5)
        .toList();
    return formats.map((FileFormat format) => format.badge).join(', ');
  }

  @override
  Widget build(BuildContext context) {
    final accent = context.palette.accent;
    return Material(
      color: context.palette.surface,
      borderRadius: BorderRadius.circular(AppRadius.xs),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(AppRadius.xs),
        child: Container(
          constraints: const BoxConstraints(minHeight: 64),
          padding: const EdgeInsets.all(AppSpacing.md),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(AppRadius.xs),
            border: Border.all(color: context.palette.border),
          ),
          child: Row(
            children: <Widget>[
              Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  color: context.palette.surfaceSunken,
                  borderRadius: BorderRadius.circular(AppRadius.xs),
                ),
                child: busy
                    ? Padding(
                        padding: const EdgeInsets.all(11),
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          color: accent,
                        ),
                      )
                    : Icon(category.icon, size: 22, color: accent),
              ),
              const SizedBox(width: AppSpacing.md),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: <Widget>[
                    Text(
                      category == MediaType.document
                          ? 'Documents & PDF'
                          : '${category.label} Converter',
                      style: context.text.titleSmall,
                    ),
                    const SizedBox(height: 2),
                    Text(
                      _examples,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: context.text.bodySmall?.copyWith(fontSize: 12),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: AppSpacing.sm),
              Icon(
                Icons.arrow_forward,
                size: 19,
                color: context.palette.borderStrong,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
