import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../bloc/quote/quote_cubit.dart';

class QuoteCard extends StatelessWidget {
  const QuoteCard({super.key});

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return BlocBuilder<QuoteCubit, QuoteState>(
      builder: (context, state) {
        final quote = state.quote;
        return Card(
          color: scheme.primaryContainer,
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Icon(Icons.format_quote, color: scheme.onPrimaryContainer),
                    const SizedBox(width: 8),
                    Text('Цитата дня',
                        style: Theme.of(context).textTheme.titleSmall
                            ?.copyWith(color: scheme.onPrimaryContainer)),
                    const Spacer(),
                    IconButton(
                      tooltip: 'Другая цитата',
                      icon: const Icon(Icons.refresh),
                      color: scheme.onPrimaryContainer,
                      onPressed: state.isLoading
                          ? null
                          : () => context.read<QuoteCubit>().load(force: true),
                    ),
                  ],
                ),
                if (state.isLoading && quote == null)
                  const LinearProgressIndicator()
                else if (quote != null) ...[
                  Text(
                    '«${quote.text}»',
                    style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                          fontStyle: FontStyle.italic,
                          color: scheme.onPrimaryContainer,
                        ),
                  ),
                  const SizedBox(height: 8),
                  Align(
                    alignment: Alignment.centerRight,
                    child: Text('— ${quote.author}',
                        style: TextStyle(color: scheme.onPrimaryContainer)),
                  ),
                ],
              ],
            ),
          ),
        );
      },
    );
  }
}

