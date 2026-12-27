import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/bloc/data_state.dart';
import '../../../core/config/env.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/utils/open_link.dart';
import '../../../core/widgets/busy_button.dart';
import '../../../core/widgets/content_width.dart';
import '../../../core/widgets/data_view.dart';
import '../../diary/domain/diary.dart';
import '../../diary/presentation/diary_bloc.dart';
import '../../menu/domain/coffee.dart';
import '../../menu/presentation/coffee_page.dart';
import '../domain/coffee_matcher.dart';
import 'matcher_bloc.dart';

/// The user says what they feel like, and gets three coffees from the menu.
class MatcherPage extends StatefulWidget {
  const MatcherPage({super.key});

  static Future<void> open(BuildContext context) => Navigator.of(context).push(
    MaterialPageRoute<void>(
      builder: (_) => BlocProvider(
        create: (context) => MatcherBloc(context.read<CoffeeMatcher>()),
        child: const MatcherPage(),
      ),
    ),
  );

  @override
  State<MatcherPage> createState() => _MatcherPageState();
}

class _MatcherPageState extends State<MatcherPage> {
  static const _ideas = [
    'Something sweet and cold',
    'Strong, no milk',
    'Mild, for the evening',
    'Creamy, but not sweet',
  ];

  final _wish = TextEditingController();

  @override
  void dispose() {
    _wish.dispose();
    super.dispose();
  }

  void _find() {
    final wish = _wish.text.trim();
    if (wish.isEmpty) return;
    FocusScope.of(context).unfocus();
    final now = DateTime.now();
    context.read<MatcherBloc>().add(
      MatchRequested(
        MatchRequest(
          wish: wish,
          caffeineTodayMg: context.read<DiaryBloc>().state.data.caffeineOn(now),
          hour: now.hour,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final state = context.watch<MatcherBloc>().state;
    return Scaffold(
      appBar: AppBar(title: const Text('Find my coffee')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: ContentWidth(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const Text('What do you feel like?', style: AppText.headline),
              const SizedBox(height: 16),
              TextField(
                controller: _wish,
                maxLength: MatchRequest.maxWishLength,
                textInputAction: TextInputAction.search,
                onSubmitted: (_) => _find(),
                decoration: const InputDecoration(
                  hintText: 'For example: something sweet, not too strong',
                  border: OutlineInputBorder(),
                ),
              ),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  for (final idea in _ideas)
                    ActionChip(
                      label: Text(idea),
                      onPressed: () {
                        _wish.text = idea;
                        _find();
                      },
                    ),
                ],
              ),
              const SizedBox(height: 16),
              BusyButton(
                label: 'Find my coffee',
                isBusy: state.status == LoadStatus.loading,
                onPressed: _find,
              ),
              const SizedBox(height: 24),
              if (state.status == LoadStatus.failure)
                MessageView(
                  icon: Icons.error_outline,
                  message: state.errorMessage ?? '',
                  onRetry: _find,
                ),
              if (state.data case final result?) _Result(result),
            ],
          ),
        ),
      ),
    );
  }
}

class _Result extends StatelessWidget {
  const _Result(this.result);

  final MatchResult result;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        for (final pick in result.picks) _PickCard(pick),
        const SizedBox(height: 8),
        Text(
          result.usedAi
              ? 'AI chose these from the menu. It can make mistakes.'
              : 'Matched on this device with simple rules, without AI.',
          style: AppText.muted,
        ),
        if (result.usedAi && Env.supportEmail.isNotEmpty)
          TextButton.icon(
            onPressed: () => _report(context),
            icon: const Icon(Icons.flag_outlined, size: 18),
            label: const Text('Report this answer'),
          ),
      ],
    );
  }

  void _report(BuildContext context) {
    final answer = [
      for (final pick in result.picks) '${pick.coffee.name}: ${pick.reason}',
    ].join('\n');
    openEmail(
      context,
      to: Env.supportEmail,
      subject: 'Report an AI answer in Coffee House',
      body: 'What is wrong with this answer?\n\n\n$answer',
    );
  }
}

class _PickCard extends StatelessWidget {
  const _PickCard(this.pick);

  final CoffeePick pick;

  @override
  Widget build(BuildContext context) {
    final coffee = pick.coffee;
    final today = context.select<DiaryBloc, int>(
      (bloc) => bloc.state.data.caffeineOn(DateTime.now()),
    );
    // The app does this sum itself. It does not leave it to the AI.
    final total = today + coffee.drink.caffeineMg;
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: () => CoffeePage.open(context, coffee),
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Row(
            children: [
              ClipOval(
                child: Image.asset(
                  coffee.image,
                  width: 72,
                  height: 72,
                  cacheHeight: 220,
                  fit: BoxFit.cover,
                  excludeFromSemantics: true,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(coffee.name, style: AppText.title),
                    Text(
                      '${coffee.brand.label} · ${formatPrice(coffee.price)}',
                      style: AppText.muted,
                    ),
                    const SizedBox(height: 4),
                    Text(pick.reason),
                    if (total > Diary.dailyGuidelineMg)
                      Text(
                        'This would bring you to $total mg of caffeine today, '
                        'over the ${Diary.dailyGuidelineMg} mg guideline.',
                        style: const TextStyle(color: AppColors.goldLight),
                      ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
