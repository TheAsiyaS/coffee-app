import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../core/bloc/user_data_bloc.dart';
import '../core/connectivity/connectivity_bloc.dart';
import '../core/connectivity/offline_banner.dart';
import '../core/theme/app_theme.dart';
import '../features/auth/presentation/auth_bloc.dart';
import '../features/auth/presentation/auth_page.dart';
import '../features/cart/domain/cart.dart';
import '../features/cart/presentation/cart_bloc.dart';
import '../features/diary/domain/diary.dart';
import '../features/diary/presentation/diary_bloc.dart';
import '../features/favourites/presentation/favourites_bloc.dart';
import '../features/menu/presentation/menu_bloc.dart';
import '../features/ratings/presentation/ratings_bloc.dart';
import '../features/shell/presentation/main_shell.dart';
import 'app_dependencies.dart';

/// Provides the repositories and the blocs that every screen shares.
class CoffeeApp extends StatelessWidget {
  const CoffeeApp({required this.dependencies, super.key});

  final AppDependencies dependencies;

  @override
  Widget build(BuildContext context) {
    return MultiRepositoryProvider(
      providers: [
        RepositoryProvider.value(value: dependencies.menu),
        RepositoryProvider.value(value: dependencies.products),
        RepositoryProvider.value(value: dependencies.matcher),
      ],
      child: MultiBlocProvider(
        providers: [
          BlocProvider(
            create: (_) =>
                AuthBloc(dependencies.auth)..add(const AuthStarted()),
          ),
          BlocProvider(
            create: (_) =>
                ConnectivityBloc(dependencies.connection)
                  ..add(const ConnectivityStarted()),
          ),
          BlocProvider(create: (_) => MenuBloc(dependencies.menu)),
          BlocProvider(create: (_) => FavouritesBloc(dependencies.favourites)),
          BlocProvider(create: (_) => RatingsBloc(dependencies.ratings)),
          BlocProvider(create: (_) => CartBloc(dependencies.cart)),
          BlocProvider(create: (_) => DiaryBloc(dependencies.diary)),
        ],
        child: const _AppView(),
      ),
    );
  }
}

class _AppView extends StatefulWidget {
  const _AppView();

  @override
  State<_AppView> createState() => _AppViewState();
}

class _AppViewState extends State<_AppView> {
  final _messengerKey = GlobalKey<ScaffoldMessengerState>();
  final _navigatorKey = GlobalKey<NavigatorState>();

  void _showMessage(String? message) {
    if (message == null) return;
    _messengerKey.currentState
      ?..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));
  }

  void _onUserChanged(BuildContext context, AuthState state) {
    final event = UserChanged(state.username);
    context.read<FavouritesBloc>().add(event);
    context.read<RatingsBloc>().add(event);
    context.read<CartBloc>().add(event);
    context.read<DiaryBloc>().add(event);
    context.read<MenuBloc>().add(const MenuSearched(''));
    if (state.status == AuthStatus.signedOut) {
      // Close pages that belong to the user who just signed out.
      _navigatorKey.currentState?.popUntil((route) => route.isFirst);
    }
  }

  BlocListener<B, UserDataState<T>>
  _errorListener<B extends UserDataBloc<T>, T>() => BlocListener(
    listenWhen: (previous, state) =>
        state.actionErrorCount > previous.actionErrorCount,
    listener: (_, state) => _showMessage(state.actionError),
  );

  @override
  Widget build(BuildContext context) {
    return MultiBlocListener(
      listeners: [
        BlocListener<AuthBloc, AuthState>(
          listenWhen: (previous, state) => previous.username != state.username,
          listener: _onUserChanged,
        ),
        BlocListener<AuthBloc, AuthState>(
          listenWhen: (previous, state) =>
              previous.errorMessage != state.errorMessage,
          listener: (_, state) => _showMessage(state.errorMessage),
        ),
        _errorListener<FavouritesBloc, Set<String>>(),
        _errorListener<RatingsBloc, Map<String, int>>(),
        _errorListener<CartBloc, CartData>(),
        _errorListener<DiaryBloc, Diary>(),
      ],
      child: MaterialApp(
        title: 'Coffee House',
        debugShowCheckedModeBanner: false,
        scaffoldMessengerKey: _messengerKey,
        navigatorKey: _navigatorKey,
        theme: AppTheme.dark,
        builder: (_, child) => OfflineBanner(child: child!),
        home: BlocSelector<AuthBloc, AuthState, AuthStatus>(
          selector: (state) => state.status,
          builder: (_, status) => switch (status) {
            AuthStatus.unknown => const Scaffold(
              body: Center(child: CircularProgressIndicator()),
            ),
            AuthStatus.signedOut => const AuthPage(),
            AuthStatus.signedIn => const MainShell(),
          },
        ),
      ),
    );
  }
}
