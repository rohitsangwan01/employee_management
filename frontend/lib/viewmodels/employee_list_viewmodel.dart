import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../models/employee.dart';
import '../repositories/employee_repository.dart';

class EmployeeListState {
  const EmployeeListState({
    required this.employees,
    required this.summary,
    this.searchQuery = '',
    this.filter = EmployeeFilter.all,
    this.busyEmployeeIds = const <int>{},
  });

  final List<Employee> employees;
  final EmployeeSummary summary;
  final String searchQuery;
  final EmployeeFilter filter;
  final Set<int> busyEmployeeIds;

  EmployeeListState copyWith({
    List<Employee>? employees,
    EmployeeSummary? summary,
    String? searchQuery,
    EmployeeFilter? filter,
    Set<int>? busyEmployeeIds,
  }) {
    return EmployeeListState(
      employees: employees ?? this.employees,
      summary: summary ?? this.summary,
      searchQuery: searchQuery ?? this.searchQuery,
      filter: filter ?? this.filter,
      busyEmployeeIds: busyEmployeeIds ?? this.busyEmployeeIds,
    );
  }
}

class EmployeeListViewModel extends AsyncNotifier<EmployeeListState> {
  String _searchQuery = '';
  EmployeeFilter _filter = EmployeeFilter.all;

  EmployeeRepository get _repository => ref.read(employeeRepositoryProvider);

  @override
  Future<EmployeeListState> build() async {
    return _load();
  }

  Future<EmployeeListState> _load() async {
    final result = await _repository.fetchEmployees(
      search: _searchQuery,
      filter: _filter,
    );
    return EmployeeListState(
      employees: result.employees,
      summary: result.summary,
      searchQuery: _searchQuery,
      filter: _filter,
    );
  }

  Future<void> refresh() async {
    state = const AsyncLoading();
    state = await AsyncValue.guard(_load);
  }

  Future<void> setSearchQuery(String query) async {
    if (_searchQuery == query) return;
    _searchQuery = query;
    state = await AsyncValue.guard(_load);
  }

  Future<void> setFilter(EmployeeFilter filter) async {
    if (_filter == filter) return;
    _filter = filter;
    state = await AsyncValue.guard(_load);
  }

  Future<void> createEmployee(EmployeePayload payload) async {
    await _repository.createEmployee(payload);
    state = await AsyncValue.guard(_load);
  }

  Future<void> updateEmployee(int id, EmployeePayload payload) async {
    _setBusy(id, true);
    try {
      await _repository.updateEmployee(id, payload.toJson());
      state = await AsyncValue.guard(_load);
    } finally {
      _setBusy(id, false);
    }
  }

  Future<void> toggleActiveStatus(Employee employee) async {
    _setBusy(employee.id, true);
    try {
      await _repository.updateEmployee(
        employee.id,
        {'is_active': !employee.isActive},
      );
      state = await AsyncValue.guard(_load);
    } finally {
      _setBusy(employee.id, false);
    }
  }

  Future<void> deleteEmployee(int id) async {
    _setBusy(id, true);
    try {
      await _repository.deleteEmployee(id);
      state = await AsyncValue.guard(_load);
    } finally {
      _setBusy(id, false);
    }
  }

  void _setBusy(int id, bool isBusy) {
    final current = state.value;
    if (current == null) return;
    final nextBusy = Set<int>.from(current.busyEmployeeIds);
    if (isBusy) {
      nextBusy.add(id);
    } else {
      nextBusy.remove(id);
    }
    state = AsyncData(current.copyWith(busyEmployeeIds: nextBusy));
  }
}

final employeeListViewModelProvider =
    AsyncNotifierProvider<EmployeeListViewModel, EmployeeListState>(
      EmployeeListViewModel.new,
    );
