import 'package:flutter_bloc/flutter_bloc.dart';
import '../../domain/entities/salary.dart';
import '../../domain/entities/transaction.dart';
import '../../domain/repositories/finance_repository.dart';

// ─── Events ───────────────────────────────────────────────────────────────────
abstract class FinanceEvent {}

class FinanceFetchRequested extends FinanceEvent {
  final int? month;
  final int? year;
  FinanceFetchRequested({this.month, this.year});
}

class AllSalariesFetchRequested extends FinanceEvent {
  final int? month;
  final int? year;
  AllSalariesFetchRequested({this.month, this.year});
}

class SalaryCalculateRequested extends FinanceEvent {
  final int month;
  final int year;
  SalaryCalculateRequested({required this.month, required this.year});
}

class AdvanceRequested extends FinanceEvent {
  final double amount;
  final String reason;
  AdvanceRequested({required this.amount, required this.reason});
}

// ─── State ────────────────────────────────────────────────────────────────────
const _finAbsent = Object();

class FinanceState {
  final List<Salary> history;
  final Salary? latestSalary;
  final Map<String, dynamic>? yearlySummary;
  final List<FinanceTransaction> transactions;
  final Salary? currentSalary;
  final List<Salary> allSalaries;
  final bool isLoading;
  final String? errorMessage;
  final bool? advanceRequestSuccess;

  const FinanceState({
    this.history = const [],
    this.latestSalary,
    this.yearlySummary,
    this.transactions = const [],
    this.currentSalary,
    this.allSalaries = const [],
    this.isLoading = false,
    this.errorMessage,
    this.advanceRequestSuccess,
  });

  FinanceState copyWith({
    List<Salary>? history,
    Object? latestSalary = _finAbsent,
    Object? yearlySummary = _finAbsent,
    List<FinanceTransaction>? transactions,
    Object? currentSalary = _finAbsent,
    List<Salary>? allSalaries,
    bool? isLoading,
    Object? errorMessage = _finAbsent,
    Object? advanceRequestSuccess = _finAbsent,
  }) {
    return FinanceState(
      history: history ?? this.history,
      latestSalary: latestSalary == _finAbsent
          ? this.latestSalary
          : latestSalary as Salary?,
      yearlySummary: yearlySummary == _finAbsent
          ? this.yearlySummary
          : yearlySummary as Map<String, dynamic>?,
      transactions: transactions ?? this.transactions,
      currentSalary: currentSalary == _finAbsent
          ? this.currentSalary
          : currentSalary as Salary?,
      allSalaries: allSalaries ?? this.allSalaries,
      isLoading: isLoading ?? this.isLoading,
      errorMessage: errorMessage == _finAbsent
          ? this.errorMessage
          : errorMessage as String?,
      advanceRequestSuccess: advanceRequestSuccess == _finAbsent
          ? this.advanceRequestSuccess
          : advanceRequestSuccess as bool?,
    );
  }
}

// ─── BLoC ─────────────────────────────────────────────────────────────────────
class FinanceBloc extends Bloc<FinanceEvent, FinanceState> {
  final FinanceRepository repository;

  FinanceBloc({required this.repository}) : super(const FinanceState()) {
    on<FinanceFetchRequested>(_onFetchRequested);
    on<AllSalariesFetchRequested>(_onAllSalariesFetchRequested);
    on<SalaryCalculateRequested>(_onSalaryCalculateRequested);
    on<AdvanceRequested>(_onAdvanceRequested);
  }

  Future<void> _onFetchRequested(
      FinanceFetchRequested event, Emitter<FinanceState> emit) async {
    emit(state.copyWith(isLoading: true, errorMessage: null));

    final now = DateTime.now();
    final targetMonth = event.month ?? now.month;
    final targetYear = event.year ?? now.year;

    try {
      final currentSalary = await repository.getMySalary(targetMonth, targetYear);
      final transactions = await repository.getMyTransactions();
      final latestSalary = await repository.getMyLatestSalary();
      final history = await repository.getMySalaryHistory();
      final yearlySummary = await repository.getMyYearlySummary(targetYear);

      emit(state.copyWith(
        currentSalary: currentSalary,
        transactions: transactions,
        latestSalary: latestSalary,
        history: history,
        yearlySummary: yearlySummary,
        isLoading: false,
      ));
    } catch (e) {
      emit(state.copyWith(
        isLoading: false,
        errorMessage: e.toString().replaceAll('Exception: ', ''),
      ));
    }
  }

  Future<void> _onAllSalariesFetchRequested(
      AllSalariesFetchRequested event, Emitter<FinanceState> emit) async {
    emit(state.copyWith(isLoading: true, errorMessage: null));

    final now = DateTime.now();
    final targetMonth = event.month ?? now.month;
    final targetYear = event.year ?? now.year;

    try {
      final allSalaries =
          await repository.getAllSalaries(targetMonth, targetYear);
      emit(state.copyWith(allSalaries: allSalaries, isLoading: false));
    } catch (e) {
      emit(state.copyWith(
        isLoading: false,
        errorMessage: e.toString().replaceAll('Exception: ', ''),
      ));
    }
  }

  Future<void> _onSalaryCalculateRequested(
      SalaryCalculateRequested event, Emitter<FinanceState> emit) async {
    emit(state.copyWith(isLoading: true));

    try {
      final salary =
          await repository.calculateMySalary(event.month, event.year);
      emit(state.copyWith(currentSalary: salary, isLoading: false));
    } catch (e) {
      emit(state.copyWith(
        isLoading: false,
        errorMessage: e.toString().replaceAll('Exception: ', ''),
      ));
    }
  }

  Future<void> _onAdvanceRequested(
      AdvanceRequested event, Emitter<FinanceState> emit) async {
    emit(state.copyWith(
      isLoading: true,
      advanceRequestSuccess: null,
      errorMessage: null,
    ));

    try {
      await repository.createTransaction(
        userId: state.currentSalary?.userId ?? 0,
        type: 'advance',
        amount: event.amount,
        reason: event.reason,
      );

      final now = DateTime.now();
      final currentSalary = await repository.getMySalary(now.month, now.year);
      final transactions = await repository.getMyTransactions();
      final latestSalary = await repository.getMyLatestSalary();
      final history = await repository.getMySalaryHistory();
      final yearlySummary = await repository.getMyYearlySummary(now.year);

      emit(state.copyWith(
        currentSalary: currentSalary,
        transactions: transactions,
        latestSalary: latestSalary,
        history: history,
        yearlySummary: yearlySummary,
        isLoading: false,
        advanceRequestSuccess: true,
      ));
    } catch (e) {
      emit(state.copyWith(
        isLoading: false,
        errorMessage: e.toString().replaceAll('Exception: ', ''),
        advanceRequestSuccess: false,
      ));
    }
  }
}