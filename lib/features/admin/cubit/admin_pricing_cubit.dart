import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/api/api_exception.dart';
import '../data/admin_repository.dart';
import '../model/company_pricing.dart';

class AdminPricingState extends Equatable {
  const AdminPricingState({
    this.loading = false,
    this.saving = false,
    this.companies = const <PricingCompany>[],
    this.companyId,
    this.rules = CompanyPricing.defaults,
    this.error,
    this.savedAt,
  });

  final bool loading;
  final bool saving;
  final List<PricingCompany> companies;
  final String? companyId;
  final CompanyPricing rules;
  final ApiException? error;

  /// آخر حفظ ناجح — الشاشة بتعرض منه تأكيد بدل ما تفترض إن الحفظ تم.
  final DateTime? savedAt;

  PricingCompany? get company {
    for (final c in companies) {
      if (c.id == companyId) return c;
    }
    return null;
  }

  AdminPricingState copyWith({
    bool? loading,
    bool? saving,
    List<PricingCompany>? companies,
    String? companyId,
    CompanyPricing? rules,
    ApiException? error,
    DateTime? savedAt,
    bool clearError = false,
  }) =>
      AdminPricingState(
        loading: loading ?? this.loading,
        saving: saving ?? this.saving,
        companies: companies ?? this.companies,
        companyId: companyId ?? this.companyId,
        rules: rules ?? this.rules,
        error: clearError ? null : (error ?? this.error),
        savedAt: savedAt ?? this.savedAt,
      );

  @override
  List<Object?> get props => <Object?>[loading, saving, companies, companyId, rules, error, savedAt];
}

/// أسعار الشركات: الأدمن العام يختار الشركة، يشوف قيمها الحالية (أو قيم المنصة)، ويحفظ.
class AdminPricingCubit extends Cubit<AdminPricingState> {
  AdminPricingCubit(this._repository) : super(const AdminPricingState());

  final AdminRepository _repository;

  Future<void> load() async {
    emit(state.copyWith(loading: true, clearError: true));
    final companies = await _repository.pricingCompanies();
    if (isClosed) return;
    final list = companies.valueOrNull ?? const <PricingCompany>[];
    final first = state.companyId ?? (list.isEmpty ? null : list.first.id);
    emit(state.copyWith(
      loading: false,
      companies: list,
      companyId: first,
      error: companies.errorOrNull,
    ));
    if (first != null) await loadRules(first);
  }

  Future<void> select(String companyId) async {
    emit(state.copyWith(companyId: companyId, clearError: true));
    await loadRules(companyId);
  }

  Future<void> loadRules(String companyId) async {
    emit(state.copyWith(loading: true, clearError: true));
    final result = await _repository.pricingRules(companyId);
    if (isClosed) return;
    emit(state.copyWith(
      loading: false,
      rules: result.valueOrNull ?? CompanyPricing.defaults,
      error: result.errorOrNull,
    ));
  }

  void edit(CompanyPricing rules) => emit(state.copyWith(rules: rules, clearError: true));

  Future<bool> save() async {
    final companyId = state.companyId;
    if (companyId == null) return false;
    emit(state.copyWith(saving: true, clearError: true));
    final result = await _repository.savePricingRules(companyId, state.rules);
    if (isClosed) return false;
    final saved = result.valueOrNull;
    emit(state.copyWith(
      saving: false,
      rules: saved ?? state.rules,
      error: result.errorOrNull,
      savedAt: saved == null ? null : DateTime.now(),
    ));
    return saved != null;
  }
}
