import 'package:auto_route/auto_route.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';

import '../../../generated/locale_keys.g.dart';
import '../../../core/constants/app_styles.dart';

/// Official Nutri-Score colors (EU standard)
const _nutriscoreColors = {
  'a': Color(0xFF038141),
  'b': Color(0xFF85BB2F),
  'c': Color(0xFFFECB02),
  'd': Color(0xFFEE8100),
  'e': Color(0xFFE63E11),
};

List<_GradeData> _nutriscoreDataTranslated() => [
  _GradeData('A', LocaleKeys.barcode_bestChoice.tr(), LocaleKeys.barcode_bestChoiceDesc.tr(), LocaleKeys.barcode_bestChoiceRec.tr()),
  _GradeData('B', LocaleKeys.barcode_good.tr(), LocaleKeys.barcode_goodDesc.tr(), LocaleKeys.barcode_goodRec.tr()),
  _GradeData('C', LocaleKeys.barcode_moderate.tr(), LocaleKeys.barcode_moderateDesc.tr(), LocaleKeys.barcode_moderateRec.tr()),
  _GradeData('D', LocaleKeys.barcode_poor.tr(), LocaleKeys.barcode_poorDesc.tr(), LocaleKeys.barcode_poorRec.tr()),
  _GradeData('E', LocaleKeys.barcode_avoid.tr(), LocaleKeys.barcode_avoidDesc.tr(), LocaleKeys.barcode_avoidRec.tr()),
];

class _GradeData {
  const _GradeData(this.grade, this.label, this.explanation, this.recommendation);
  final String grade;
  final String label;
  final String explanation;
  final String recommendation;
}

@RoutePage()
class NutriScoreInfoScreen extends StatelessWidget {
  const NutriScoreInfoScreen({super.key, this.productGrade});

  /// Optional grade to highlight (e.g. from scanned product)
  final String? productGrade;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new_rounded),
          onPressed: () => context.router.maybePop(),
        ),
        title: Text(LocaleKeys.barcode_nutriscore.tr()),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              LocaleKeys.barcode_understandingTheScale.tr(),
              style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
            ),
            const SizedBox(height: 8),
            Text(
              LocaleKeys.barcode_nutriscoreDescription.tr(),
              style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                    color: Theme.of(context).colorScheme.onSurfaceVariant,
                    height: 1.5,
                  ),
            ),
            const SizedBox(height: 32),
            _ScaleBar(productGrade: productGrade),
            const SizedBox(height: 40),
            Text(
              LocaleKeys.barcode_whatEachGradeMeans.tr(),
              style: Theme.of(context).textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
            ),
            const SizedBox(height: 16),
            ..._nutriscoreDataTranslated().map((data) => _GradeCard(
                  grade: data.grade,
                  label: data.label,
                  explanation: data.explanation,
                  recommendation: data.recommendation,
                  isHighlighted: productGrade?.toLowerCase() == data.grade.toLowerCase(),
                )),
            const SizedBox(height: 32),
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Theme.of(context).colorScheme.surfaceContainerHighest,
                borderRadius: AppStyles.cardBorderRadius,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Icon(
                        Icons.science_outlined,
                        size: 20,
                        color: Theme.of(context).colorScheme.primary,
                      ),
                      const SizedBox(width: 8),
                      Text(
                        LocaleKeys.barcode_howItsCalculated.tr(),
                        style: Theme.of(context).textTheme.titleMedium?.copyWith(
                              fontWeight: FontWeight.w600,
                            ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Text(
                    LocaleKeys.barcode_nutriscoreCalculation.tr(),
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                          color: Theme.of(context).colorScheme.onSurfaceVariant,
                          height: 1.5,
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

class _ScaleBar extends StatelessWidget {
  const _ScaleBar({this.productGrade});

  final String? productGrade;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 56,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.08),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(12),
        child: Row(
          children: ['a', 'b', 'c', 'd', 'e'].asMap().entries.map((entry) {
            final i = entry.key;
            final g = entry.value;
            final color = _nutriscoreColors[g]!;
            final isHighlighted = productGrade?.toLowerCase() == g;
            final isFirst = i == 0;
            final isLast = i == 4;
            return Expanded(
              child: ClipRRect(
                clipBehavior: Clip.antiAlias,
                borderRadius: BorderRadius.only(
                  topLeft: isFirst ? const Radius.circular(12) : Radius.zero,
                  bottomLeft: isFirst ? const Radius.circular(12) : Radius.zero,
                  topRight: isLast ? const Radius.circular(12) : Radius.zero,
                  bottomRight: isLast ? const Radius.circular(12) : Radius.zero,
                ),
                child: Container(
                  decoration: BoxDecoration(
                    color: color,
                    borderRadius: BorderRadius.only(
                      topLeft: isFirst ? const Radius.circular(12) : Radius.zero,
                      bottomLeft: isFirst ? const Radius.circular(12) : Radius.zero,
                      topRight: isLast ? const Radius.circular(12) : Radius.zero,
                      bottomRight: isLast ? const Radius.circular(12) : Radius.zero,
                    ),
                    border: isHighlighted
                        ? Border.all(color: Colors.white, width: 3)
                        : null,
                    boxShadow: isHighlighted
                        ? [
                            BoxShadow(
                              color: color.withValues(alpha: 0.6),
                              blurRadius: 12,
                              spreadRadius: 1,
                            ),
                          ]
                        : null,
                  ),
                child: Center(
                  child: Text(
                    g.toUpperCase(),
                    style: TextStyle(
                      color: _textColorForBackground(color),
                      fontWeight: FontWeight.w800,
                      fontSize: 18,
                      letterSpacing: 0.5,
                    ),
                  ),
                  ),
                ),
              ),
            );
          }).toList(),
        ),
      ),
    );
  }

  Color _textColorForBackground(Color bg) {
    final luminance = bg.computeLuminance();
    return luminance > 0.4 ? Colors.black87 : Colors.white;
  }
}

class _GradeCard extends StatelessWidget {
  const _GradeCard({
    required this.grade,
    required this.label,
    required this.explanation,
    required this.recommendation,
    this.isHighlighted = false,
  });

  final String grade;
  final String label;
  final String explanation;
  final String recommendation;
  final bool isHighlighted;

  @override
  Widget build(BuildContext context) {
    final color = _nutriscoreColors[grade.toLowerCase()]!;

    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: Theme.of(context).colorScheme.surface,
          borderRadius: AppStyles.cardBorderRadius,
          border: Border.all(
            color: color,
            width: isHighlighted ? 5 : 1,
          ),
          boxShadow: isHighlighted
              ? null
              : [
                  BoxShadow(
                    color: color.withValues(alpha: 0.12),
                    blurRadius: 8,
                    offset: const Offset(0, 2),
                  ),
                ],
        ),
        clipBehavior: Clip.antiAlias,
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              width: 48,
              height: 48,
              decoration: BoxDecoration(
                color: color,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Center(
                child: Text(
                  grade,
                  style: TextStyle(
                    color: color.computeLuminance() > 0.4
                        ? Colors.black87
                        : Colors.white,
                    fontWeight: FontWeight.w800,
                    fontSize: 22,
                  ),
                ),
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    label,
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.w700,
                          color: color,
                        ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    explanation,
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                          color: Theme.of(context).colorScheme.onSurfaceVariant,
                          height: 1.5,
                        ),
                  ),
                  const SizedBox(height: 8),
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Icon(
                        Icons.lightbulb_outline,
                        size: 16,
                        color: Theme.of(context).colorScheme.primary,
                      ),
                      const SizedBox(width: 6),
                      Expanded(
                        child: Text(
                          recommendation,
                          style: Theme.of(context).textTheme.bodySmall?.copyWith(
                                color: Theme.of(context).colorScheme.primary,
                                fontWeight: FontWeight.w500,
                                fontStyle: FontStyle.italic,
                              ),
                        ),
                      ),
                    ],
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
