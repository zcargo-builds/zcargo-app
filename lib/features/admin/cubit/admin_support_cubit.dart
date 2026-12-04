import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/api/api_exception.dart';
import '../data/admin_repository.dart';
import '../model/support_ticket.dart';

class AdminSupportState extends Equatable {
  const AdminSupportState({
    this.loading = false,
    this.tickets = const <AdminTicket>[],
    this.filter = 'all',
    this.error,
  });

  final bool loading;
  final List<AdminTicket> tickets;

  /// 'all' أو حالة معيّنة: open / answered / closed.
  final String filter;
  final ApiException? error;

  List<AdminTicket> get visible {
    if (filter == 'all') return tickets;
    return tickets.where((t) => t.status == filter).toList(growable: false);
  }

  int get openCount => tickets.where((t) => t.isOpen).length;

  AdminSupportState copyWith({
    bool? loading,
    List<AdminTicket>? tickets,
    String? filter,
    ApiException? error,
  }) =>
      AdminSupportState(
        loading: loading ?? this.loading,
        tickets: tickets ?? this.tickets,
        filter: filter ?? this.filter,
        error: error,
      );

  @override
  List<Object?> get props => <Object?>[loading, tickets, filter, error];
}

/// صندوق الدعم: تذاكر العملاء ومشاكل السواقين في قائمة واحدة، وقرار المشغّل.
class AdminSupportCubit extends Cubit<AdminSupportState> {
  AdminSupportCubit(this._repository) : super(const AdminSupportState());

  final AdminRepository _repository;

  Future<void> load() async {
    emit(state.copyWith(loading: true));
    final result = await _repository.supportTickets();
    if (isClosed) return;
    emit(AdminSupportState(
      tickets: result.valueOrNull ?? const <AdminTicket>[],
      filter: state.filter,
      error: result.errorOrNull,
    ));
  }

  void setFilter(String filter) => emit(state.copyWith(filter: filter));

  /// يحرّك التذكرة ويحدّث الصف في القائمة من رد الخادم نفسه.
  Future<ApiException?> setStatus(AdminTicket ticket, String status) async {
    final result = await _repository.setTicketStatus(ticket.id, status);
    final updated = result.valueOrNull;
    if (updated != null) {
      emit(state.copyWith(
        tickets: [for (final t in state.tickets) if (t.id == updated.id) updated else t],
      ));
    }
    return result.errorOrNull;
  }
}
