import 'package:equatable/equatable.dart';

enum LoadStatus { initial, loading, success, failure }

/// The state of anything that is loaded once and shown on screen.
class DataState<T> extends Equatable {
  const DataState.initial() : this._(LoadStatus.initial);
  const DataState.loading() : this._(LoadStatus.loading);
  const DataState.success(T data) : this._(LoadStatus.success, data: data);
  const DataState.failure(String message)
    : this._(LoadStatus.failure, errorMessage: message);

  const DataState._(this.status, {this.data, this.errorMessage});

  final LoadStatus status;
  final T? data;
  final String? errorMessage;

  @override
  List<Object?> get props => [status, data, errorMessage];
}
