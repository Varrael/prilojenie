import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../data/repositories/fake_friends_repository.dart';
import '../../models/friend_post.dart';

class FeedState extends Equatable {
  const FeedState({this.isLoading = false, this.posts = const [], this.error});

  final bool isLoading;
  final List<FriendPost> posts;
  final String? error;

  @override
  List<Object?> get props => [isLoading, posts, error];
}

class FeedCubit extends Cubit<FeedState> {
  FeedCubit(this._repository) : super(const FeedState());

  final FakeFriendsRepository _repository;

  Future<void> load() async {
    emit(FeedState(isLoading: true, posts: state.posts));
    try {
      final posts = await _repository.fetchPosts();
      if (isClosed) return;
      emit(FeedState(posts: posts));
    } catch (e) {
      if (isClosed) return;
      emit(FeedState(posts: state.posts, error: 'Не удалось загрузить ленту'));
    }
  }

  void toggleLike(String postId) {
    final posts = [
      for (final p in state.posts) p.id == postId ? p.toggleLike() : p,
    ];
    emit(FeedState(posts: posts));
  }
}

