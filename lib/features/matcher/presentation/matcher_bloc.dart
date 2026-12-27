import 'package:bloc_concurrency/bloc_concurrency.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/bloc/data_state.dart';
import '../../../core/error/app_exception.dart';
import '../domain/coffee_matcher.dart';

final class MatchRequested {
  const MatchRequested(this.request);

  final MatchRequest request;
}

class MatcherBloc extends Bloc<MatchRequested, DataState<MatchResult>> {
  MatcherBloc(this._matcher) : super(const DataState.initial()) {
    on<MatchRequested>(_onRequested, transformer: droppable());
  }

  final CoffeeMatcher _matcher;

  Future<void> _onRequested(
    MatchRequested event,
    Emitter<DataState<MatchResult>> emit,
  ) async {
    emit(const DataState.loading());
    try {
      emit(DataState.success(await _matcher.match(event.request)));
    } on Object catch (error, stackTrace) {
      addError(error, stackTrace);
      emit(DataState.failure(AppException.messageFor(error)));
    }
  }
}
