// ignore_for_file: deprecated_member_use

import 'package:flutter/material.dart';
import '../model/memorable_days_model.dart';
import 'memorable_days_common.dart';
import 'package:nazar_e_alam/view/base/modern/modern_components.dart';

class MemorableMonthList extends StatelessWidget {
  final List<MemorableMonth> months;
  final bool modern;
  final void Function(MemorableMonth) onOpen;
  const MemorableMonthList({
    super.key,
    required this.months,
    required this.modern,
    required this.onOpen,
  });

  @override
  Widget build(BuildContext context) {
    return ListView.builder(
      padding: ModernStyle.page(context),
      itemCount: months.length,
      itemBuilder: (context, index) {
        final month = months[index];
        return Reveal(
          index: index,
          child: ModernListItem(
            index: month.month,
            title: localizedValue(month.name, memorableLanguage()),
            margin: const EdgeInsets.only(bottom: 12),
            onTap: () => onOpen(month),
          ),
        );
      },
    );
  }
}

class MemorableDayContent extends StatelessWidget {
  final MemorableMonth month;
  final bool modern;
  const MemorableDayContent({
    super.key,
    required this.month,
    required this.modern,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final language = memorableLanguage();
    return ListView(
      padding: const EdgeInsets.all(14),
      children: [
        if (localizedValue(month.heading, language).isNotEmpty)
          Padding(
            padding: const EdgeInsets.fromLTRB(8, 6, 8, 18),
            child: Text(
              localizedValue(month.heading, language),
              textAlign: TextAlign.center,
              style: theme.textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
        if (month.days.isEmpty) Center(child: Text(memorableLabel('empty'))),
        for (final day in month.days)
          Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: ModernCard(
 framed: true,
              margin: EdgeInsets.zero,
              child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        if (day.day != null) ...[
                          ModernIconBadge(label: '${day.day}', size: 36),
                          const SizedBox(width: 10),
                        ],
                        Expanded(
                          child: Text(
                            dayTitle(day.day),
                            style: theme.textTheme.titleMedium?.copyWith(
                              color: scheme.primary,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 10),
                    for (var i = 0; i < day.events.length; i++) ...[
                      if (i > 0) const SizedBox(height: 14),
                      Text(
                        localizedValue(day.events[i].description, language),
                        textDirection: language == 'ar' || language == 'ur'
                            ? TextDirection.rtl
                            : TextDirection.ltr,
                        style: theme.textTheme.bodyLarge?.copyWith(height: 1.6),
                      ),
                    ],
                  ],
                ),
            ),
          ),
      ],
    );
  }
}
