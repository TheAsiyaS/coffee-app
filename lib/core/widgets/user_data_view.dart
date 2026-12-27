import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../bloc/data_state.dart';
import '../bloc/user_data_bloc.dart';
import 'data_view.dart';

/// Shows the loading, error, empty or loaded view of a [UserDataBloc].
class UserDataView<B extends UserDataBloc<T>, T> extends StatelessWidget {
  const UserDataView({
    required this.isEmpty,
    required this.emptyIcon,
    required this.emptyMessage,
    required this.builder,
    super.key,
  });

  final bool Function(T data) isEmpty;
  final IconData emptyIcon;
  final String emptyMessage;
  final Widget Function(BuildContext context, T data) builder;

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<B, UserDataState<T>>(
      builder: (context, state) => switch (state.status) {
        LoadStatus.initial ||
        LoadStatus.loading => const Center(child: CircularProgressIndicator()),
        LoadStatus.failure => MessageView(
          icon: Icons.error_outline,
          message: state.errorMessage ?? '',
          onRetry: () => context.read<B>().add(const ReloadRequested()),
        ),
        LoadStatus.success =>
          isEmpty(state.data)
              ? MessageView(icon: emptyIcon, message: emptyMessage)
              : builder(context, state.data),
      },
    );
  }
}
