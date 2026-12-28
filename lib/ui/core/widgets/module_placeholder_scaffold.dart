import 'package:material_ui/material_ui.dart';

import 'strata_card.dart';

class RoadmapItem {
  const RoadmapItem({
    required this.icon,
    required this.title,
    required this.description,
    this.tag = 'Planned',
  });

  final IconData icon;
  final String title;
  final String description;
  final String tag;
}

class ModulePlaceholderScaffold extends StatelessWidget {
  const ModulePlaceholderScaffold({
    super.key,
    required this.icon,
    required this.title,
    required this.tagline,
    required this.statusLabel,
    required this.roadmapItems,
    this.headerFooter,
  });

  final IconData icon;
  final String title;
  final String tagline;
  final String statusLabel;
  final List<RoadmapItem> roadmapItems;
  final Widget? headerFooter;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;

    return Scaffold(
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 18, 20, 32),
          children: [
            Row(
              children: [
                Container(
                  width: 44,
                  height: 44,
                  decoration: BoxDecoration(
                    color: scheme.primary.withValues(alpha: 0.14),
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: Icon(icon, color: scheme.primary, size: 22),
                ),
                const Spacer(),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                  decoration: BoxDecoration(
                    color: scheme.secondaryContainer,
                    borderRadius: BorderRadius.circular(999),
                    border: Border.all(color: scheme.outline),
                  ),
                  child: Text(
                    statusLabel,
                    style: theme.textTheme.labelSmall?.copyWith(
                      color: scheme.primary,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 18),
            Text(title, style: theme.textTheme.headlineMedium),
            const SizedBox(height: 8),
            Text(tagline, style: theme.textTheme.bodyMedium),
            if (headerFooter != null) ...[
              const SizedBox(height: 16),
              headerFooter!,
            ],
            const SizedBox(height: 26),
            Text(
              'WHAT\'S BEING BUILT HERE',
              style: theme.textTheme.labelSmall,
            ),
            const SizedBox(height: 12),
            for (var i = 0; i < roadmapItems.length; i++) ...[
              _RoadmapCard(item: roadmapItems[i]),
              if (i < roadmapItems.length - 1) const SizedBox(height: 12),
            ],
            const SizedBox(height: 22),
            StrataCard(
              backgroundColor: scheme.secondaryContainer.withValues(alpha: 0.6),
              padding: const EdgeInsets.all(16),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Icon(
                    Icons.offline_bolt_outlined,
                    size: 20,
                    color: scheme.primary,
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      'This pillar is reserved in your local-first database and can be hidden anytime in Settings → Modules.',
                      style: theme.textTheme.bodySmall,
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

class _RoadmapCard extends StatelessWidget {
  const _RoadmapCard({required this.item});

  final RoadmapItem item;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;

    return StrataCard(
      padding: const EdgeInsets.all(16),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 38,
            height: 38,
            decoration: BoxDecoration(
              color: scheme.secondaryContainer,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(item.icon, size: 19, color: scheme.primary),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(item.title, style: theme.textTheme.titleSmall),
                    ),
                    const SizedBox(width: 8),
                    Text(
                      item.tag,
                      style: theme.textTheme.labelSmall?.copyWith(fontSize: 10.5),
                    ),
                  ],
                ),
                const SizedBox(height: 5),
                Text(item.description, style: theme.textTheme.bodySmall),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
