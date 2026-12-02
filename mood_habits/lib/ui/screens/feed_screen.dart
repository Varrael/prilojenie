import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../bloc/feed/feed_cubit.dart';
import '../widgets/post_card.dart';

/// Лента друзей (фейковые данные).
class FeedScreen extends StatelessWidget {
  const FeedScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Лента друзей')),
      body: BlocBuilder<FeedCubit, FeedState>(
        builder: (context, state) {
          if (state.isLoading && state.posts.isEmpty) {
            return const Center(child: CircularProgressIndicator());
          }
          if (state.error != null && state.posts.isEmpty) {
            return Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(state.error!),
                  const SizedBox(height: 8),
                  FilledButton(
                    onPressed: () => context.read<FeedCubit>().load(),
                    child: const Text('Повторить'),
                  ),
                ],
              ),
            );
          }
          return RefreshIndicator(
            onRefresh: () => context.read<FeedCubit>().load(),
            child: ListView.separated(
              padding: const EdgeInsets.all(16),
              itemCount: state.posts.length,
              separatorBuilder: (_, __) => const SizedBox(height: 12),
              itemBuilder: (context, i) {
                final post = state.posts[i];
                return PostCard(
                  post: post,
                  onLike: () => context.read<FeedCubit>().toggleLike(post.id),
                );
              },
            ),
          );
        },
      ),
    );
  }
}

