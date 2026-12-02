import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'bloc/auth/auth_bloc.dart';
import 'bloc/diary/diary_bloc.dart';
import 'bloc/feed/feed_cubit.dart';
import 'bloc/habits/habits_bloc.dart';
import 'bloc/profile/profile_cubit.dart';
import 'bloc/quote/quote_cubit.dart';
import 'data/api/quote_api.dart';
import 'data/local/local_storage.dart';
import 'data/repositories/auth_repository.dart';
import 'data/repositories/diary_repository.dart';
import 'data/repositories/fake_friends_repository.dart';
import 'data/repositories/habits_repository.dart';
import 'data/repositories/profile_repository.dart';
import 'data/repositories/quote_repository.dart';
import 'data/services/photo_service.dart';
import 'ui/screens/home_shell.dart';
import 'ui/screens/login_screen.dart';

class MoodHabitsApp extends StatelessWidget {
  const MoodHabitsApp({super.key, required this.storage});

  final LocalStorage storage;

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) =>
          AuthBloc(AuthRepository())..add(const AuthSubscriptionRequested()),
      child: BlocBuilder<AuthBloc, AuthState>(
        buildWhen: (previous, next) =>
            previous.status != next.status ||
            previous.user?.uid != next.user?.uid,
        builder: (context, state) {
          if (state.status == AuthStatus.unknown) {
            return const _AppFrame(
                home:
                    Scaffold(body: Center(child: CircularProgressIndicator())));
          }
          final user = state.user;
          if (user == null) return const _AppFrame(home: LoginScreen());

          // Навигатор, репозитории и состояния принадлежат одной сессии.
          return MultiRepositoryProvider(
            key: ValueKey(user.uid),
            providers: [
              RepositoryProvider(create: (_) => PhotoService()),
              RepositoryProvider(
                  create: (_) => HabitsRepository(storage, user.uid)),
              RepositoryProvider(
                  create: (_) => DiaryRepository(storage, user.uid)),
            ],
            child: MultiBlocProvider(
              providers: [
                BlocProvider(
                    create: (ctx) => HabitsBloc(ctx.read<HabitsRepository>())
                      ..add(const HabitsStarted())),
                BlocProvider(
                    create: (ctx) => DiaryBloc(ctx.read<DiaryRepository>())
                      ..add(const DiaryStarted())),
                BlocProvider(
                    create: (_) => ProfileCubit(ProfileRepository(storage))
                      ..load(user.uid, user.email ?? '')),
                BlocProvider(
                    create: (_) => FeedCubit(FakeFriendsRepository())..load()),
                BlocProvider(
                    create: (_) =>
                        QuoteCubit(QuoteRepository(QuoteApi(), storage))
                          ..load()),
              ],
              child: const _AppFrame(home: HomeShell()),
            ),
          );
        },
      ),
    );
  }
}

class _AppFrame extends StatelessWidget {
  const _AppFrame({required this.home});

  final Widget home;

  @override
  Widget build(BuildContext context) => MaterialApp(
        title: 'Mood & Habits',
        debugShowCheckedModeBanner: false,
        theme: ThemeData(
            useMaterial3: true, colorSchemeSeed: const Color(0xFF6C63FF)),
        darkTheme: ThemeData(
            useMaterial3: true,
            colorSchemeSeed: const Color(0xFF6C63FF),
            brightness: Brightness.dark),
        home: home,
      );
}
