import 'package:material_ui/material_ui.dart';

import '../../../core/theme/strata_themes.dart';
import '../../../core/widgets/strata_card.dart';
import '../../../core/widgets/strata_ring_gauge.dart';
import '../../app_state/app_view_model.dart';

class _PersonPreview {
  _PersonPreview({
    required this.name,
    required this.initial,
    required this.color,
    required this.circle,
    required this.daysAgo,
    required this.warmth,
    required this.askNext,
    required this.extra,
  });

  final String name;
  final String initial;
  final Color color;
  final String circle;
  int daysAgo;
  double warmth;
  final String askNext;
  final String extra;
}

class RelationshipsScreen extends StatefulWidget {
  const RelationshipsScreen({super.key, required this.viewModel});

  final AppViewModel viewModel;

  @override
  State<RelationshipsScreen> createState() => _RelationshipsScreenState();
}

class _RelationshipsScreenState extends State<RelationshipsScreen> {
  String _circle = 'All';

  late final List<_PersonPreview> _people = [
    _PersonPreview(
      name: 'Alex',
      initial: 'A',
      color: const Color(0xFF2E5BFF),
      circle: 'Close Friends',
      daysAgo: 6,
      warmth: 0.76,
      askNext: 'Ask about his new apartment',
      extra: 'Birthday in 10d · Gift 150 RON',
    ),
    _PersonPreview(
      name: 'Mom',
      initial: 'M',
      color: const Color(0xFFE13662),
      circle: 'Family',
      daysAgo: 2,
      warmth: 0.94,
      askNext: 'Plan Sunday lunch',
      extra: 'Prefers chamomile tea',
    ),
    _PersonPreview(
      name: 'Vlad',
      initial: 'V',
      color: const Color(0xFFD9820B),
      circle: 'Close Friends',
      daysAgo: 18,
      warmth: 0.42,
      askNext: 'Check in about cycling race',
      extra: 'Owes 60 RON · Bowling',
    ),
    _PersonPreview(
      name: 'Elena',
      initial: 'E',
      color: const Color(0xFF00B36B),
      circle: 'Partner',
      daysAgo: 1,
      warmth: 0.98,
      askNext: 'Saturday hike plan',
      extra: 'Linked to Plans · Weekend Trip',
    ),
  ];

  void _logHangout(_PersonPreview person, String feel) {
    setState(() {
      person.daysAgo = 0;
      person.warmth = 1.0;
    });
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('Logged hangout with ${person.name} ($feel)')),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final palette = context.strataPalette;
    final filtered = _circle == 'All'
        ? _people
        : _people.where((p) => p.circle == _circle).toList();

    return Scaffold(
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(18, 14, 18, 34),
          children: [
            Text(
              'RELATIONSHIPS · PREVIEW (V0.6)',
              style: theme.textTheme.labelSmall?.copyWith(
                color: palette.relationships,
              ),
            ),
            const SizedBox(height: 3),
            Text('Your People', style: theme.textTheme.headlineMedium),
            const SizedBox(height: 14),
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: [
                  for (final c in const [
                    'All',
                    'Family',
                    'Close Friends',
                    'Partner',
                  ])
                    Padding(
                      padding: const EdgeInsets.only(right: 8),
                      child: ChoiceChip(
                        label: Text(c),
                        selected: _circle == c,
                        onSelected: (_) => setState(() => _circle = c),
                      ),
                    ),
                ],
              ),
            ),
            const SizedBox(height: 14),
            for (var i = 0; i < filtered.length; i++) ...[
              StrataCard(
                padding: const EdgeInsets.all(14),
                child: Column(
                  children: [
                    Row(
                      children: [
                        StrataRingGauge(
                          progress: filtered[i].warmth,
                          color: filtered[i].warmth < 0.55
                              ? palette.money
                              : palette.relationships,
                          trackColor: palette.cardAlt,
                          size: 52,
                          strokeWidth: 4,
                          center: Container(
                            width: 38,
                            height: 38,
                            decoration: BoxDecoration(
                              color: filtered[i].color,
                              shape: BoxShape.circle,
                            ),
                            alignment: Alignment.center,
                            child: Text(
                              filtered[i].initial,
                              style: const TextStyle(
                                color: Colors.white,
                                fontWeight: FontWeight.w700,
                                fontSize: 15,
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  Text(
                                    filtered[i].name,
                                    style: theme.textTheme.titleMedium,
                                  ),
                                  const Spacer(),
                                  Text(
                                    '${filtered[i].daysAgo}d ago',
                                    style: theme.textTheme.bodySmall,
                                  ),
                                ],
                              ),
                              const SizedBox(height: 2),
                              Text(
                                filtered[i].askNext,
                                style: theme.textTheme.bodySmall?.copyWith(
                                  color: palette.textPrimary,
                                ),
                              ),
                              Text(
                                filtered[i].extra,
                                style: theme.textTheme.bodySmall,
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        Expanded(
                          child: FilledButton(
                            style: FilledButton.styleFrom(
                              backgroundColor: palette.bodySoft,
                              foregroundColor: palette.body,
                              minimumSize: const Size(0, 34),
                              padding: const EdgeInsets.symmetric(horizontal: 8),
                              textStyle: const TextStyle(
                                fontSize: 11.5,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            onPressed: () => _logHangout(filtered[i], 'Energized'),
                            child: const Text('Met · Energized'),
                          ),
                        ),
                        const SizedBox(width: 8),
                        OutlinedButton(
                          style: OutlinedButton.styleFrom(
                            minimumSize: const Size(0, 34),
                            padding: const EdgeInsets.symmetric(horizontal: 12),
                            textStyle: const TextStyle(
                              fontSize: 11.5,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          onPressed: () => _logHangout(filtered[i], 'Neutral'),
                          child: const Text('Neutral'),
                        ),
                        const SizedBox(width: 8),
                        OutlinedButton(
                          style: OutlinedButton.styleFrom(
                            minimumSize: const Size(0, 34),
                            padding: const EdgeInsets.symmetric(horizontal: 12),
                            textStyle: const TextStyle(
                              fontSize: 11.5,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          onPressed: () => _logHangout(filtered[i], 'Drained'),
                          child: const Text('Drained'),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              if (i < filtered.length - 1) const SizedBox(height: 11),
            ],
          ],
        ),
      ),
    );
  }
}
