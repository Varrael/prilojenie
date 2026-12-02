import 'package:material_ui/material_ui.dart';

import '../../models/friend_post.dart';
import '../../utils/date_utils.dart';
import '../../utils/moods.dart';

class PostCard extends StatelessWidget {
  const PostCard({super.key, required this.post, required this.onLike});

  final FriendPost post;
  final VoidCallback onLike;

  Color _avatarColor() {
    const colors = [Colors.teal, Colors.orange, Colors.indigo, Colors.pink, Colors.green];
    return colors[post.author.hashCode.abs() % colors.length];
  }

  @override
  Widget build(BuildContext context) {
    return Card(
      clipBehavior: Clip.antiAlias,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          ListTile(
            leading: CircleAvatar(
              backgroundColor: _avatarColor(),
              foregroundColor: Colors.white,
              child: Text(post.author.characters.first),
            ),
            title: Text(post.author),
            subtitle: Text(formatDate(post.date)),
            trailing: Text(moodEmoji(post.mood), style: const TextStyle(fontSize: 28)),
          ),
          if (post.imageUrl != null)
            Image.network(
              post.imageUrl!,
              height: 200,
              width: double.infinity,
              fit: BoxFit.cover,
              loadingBuilder: (context, child, progress) => progress == null
                  ? child
                  : const SizedBox(height: 200, child: Center(child: CircularProgressIndicator())),
              errorBuilder: (_, __, ___) => Container(
                height: 200,
                color: Theme.of(context).colorScheme.surfaceContainerHighest,
                child: const Center(child: Icon(Icons.image_not_supported_outlined, size: 40)),
              ),
            ),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 4),
            child: Text(post.text),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12),
            child: Wrap(
              spacing: 6,
              children: [
                for (final h in post.habits)
                  Chip(label: Text(h), visualDensity: VisualDensity.compact),
              ],
            ),
          ),
          Row(
            children: [
              IconButton(
                onPressed: onLike,
                icon: Icon(
                  post.likedByMe ? Icons.favorite : Icons.favorite_border,
                  color: post.likedByMe ? Colors.redAccent : null,
                ),
              ),
              Text('${post.likes}'),
            ],
          ),
        ],
      ),
    );
  }
}

