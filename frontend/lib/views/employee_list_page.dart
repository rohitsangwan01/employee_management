import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/network/dio_client.dart';
import '../../models/employee.dart';
import '../../repositories/employee_repository.dart';
import '../../viewmodels/employee_list_viewmodel.dart';
import 'widgets/employee_card.dart';
import 'widgets/employee_form_sheet.dart';
import 'widgets/summary_header.dart';

class EmployeeListPage extends ConsumerStatefulWidget {
  const EmployeeListPage({super.key});

  @override
  ConsumerState<EmployeeListPage> createState() => _EmployeeListPageState();
}

class _EmployeeListPageState extends ConsumerState<EmployeeListPage> {
  final TextEditingController _searchController = TextEditingController();
  Timer? _searchDebounce;

  @override
  void dispose() {
    _searchDebounce?.cancel();
    _searchController.dispose();
    super.dispose();
  }

  void _onSearchChanged(String value) {
    _searchDebounce?.cancel();
    _searchDebounce = Timer(const Duration(milliseconds: 300), () {
      ref.read(employeeListViewModelProvider.notifier).setSearchQuery(value);
    });
  }

  Future<void> _handleAddEmployee() async {
    final payload = await showEmployeeFormSheet(context);
    if (payload == null) return;
    await _runAction(
      () => ref
          .read(employeeListViewModelProvider.notifier)
          .createEmployee(payload),
      successMessage: 'Employee added.',
    );
  }

  Future<void> _handleEditEmployee(Employee employee) async {
    final payload = await showEmployeeFormSheet(context, existing: employee);
    if (payload == null) return;
    await _runAction(
      () => ref
          .read(employeeListViewModelProvider.notifier)
          .updateEmployee(employee.id, payload),
      successMessage: 'Employee updated.',
    );
  }

  Future<void> _handleDeleteEmployee(Employee employee) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete Employee'),
        content: Text('Remove ${employee.name} from the directory?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            style: FilledButton.styleFrom(
              backgroundColor: Theme.of(context).colorScheme.error,
            ),
            onPressed: () => Navigator.of(context).pop(true),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
    if (confirmed != true) return;

    await _runAction(
      () => ref
          .read(employeeListViewModelProvider.notifier)
          .deleteEmployee(employee.id),
      successMessage: '${employee.name} removed.',
    );
  }

  Future<void> _runAction(
    Future<void> Function() action, {
    required String successMessage,
  }) async {
    try {
      await action();
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(successMessage)),
      );
    } catch (error) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          backgroundColor: Theme.of(context).colorScheme.error,
          content: Text(extractDioErrorMessage(error)),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final asyncState = ref.watch(employeeListViewModelProvider);
    final viewModel = ref.read(employeeListViewModelProvider.notifier);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Employee Directory'),
        centerTitle: false,
        actions: [
          IconButton(
            tooltip: 'Refresh',
            onPressed: viewModel.refresh,
            icon: const Icon(Icons.refresh),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _handleAddEmployee,
        icon: const Icon(Icons.person_add_alt_1),
        label: const Text('Add Employee'),
      ),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 820),
          child: asyncState.when(
            loading: () => const Center(child: CircularProgressIndicator()),
            error: (error, _) => _ErrorState(
              message: extractDioErrorMessage(error),
              onRetry: viewModel.refresh,
            ),
            data: (data) => RefreshIndicator(
              onRefresh: viewModel.refresh,
              child: ListView(
                padding: const EdgeInsets.fromLTRB(16, 12, 16, 96),
                children: [
                  SummaryHeader(summary: data.summary),
                  const SizedBox(height: 14),
                  TextField(
                    controller: _searchController,
                    onChanged: _onSearchChanged,
                    decoration: InputDecoration(
                      hintText: 'Search by name, role, department, or email...',
                      prefixIcon: const Icon(Icons.search),
                      suffixIcon: _searchController.text.isNotEmpty
                          ? IconButton(
                              onPressed: () {
                                _searchController.clear();
                                viewModel.setSearchQuery('');
                              },
                              icon: const Icon(Icons.clear),
                            )
                          : null,
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(14),
                      ),
                      filled: true,
                    ),
                  ),
                  const SizedBox(height: 10),
                  SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    child: Row(
                      children: [
                        _FilterChip(
                          label: 'All',
                          selected: data.filter == EmployeeFilter.all,
                          onSelected: () =>
                              viewModel.setFilter(EmployeeFilter.all),
                        ),
                        const SizedBox(width: 8),
                        _FilterChip(
                          label: 'Active',
                          selected: data.filter == EmployeeFilter.active,
                          onSelected: () =>
                              viewModel.setFilter(EmployeeFilter.active),
                        ),
                        const SizedBox(width: 8),
                        _FilterChip(
                          label: '5+ Yrs Active',
                          selected: data.filter == EmployeeFilter.highlighted,
                          onSelected: () =>
                              viewModel.setFilter(EmployeeFilter.highlighted),
                        ),
                        const SizedBox(width: 8),
                        _FilterChip(
                          label: 'Inactive',
                          selected: data.filter == EmployeeFilter.inactive,
                          onSelected: () =>
                              viewModel.setFilter(EmployeeFilter.inactive),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 12),
                  if (data.employees.isEmpty)
                    const Padding(
                      padding: EdgeInsets.symmetric(vertical: 48),
                      child: Column(
                        children: [
                          Icon(
                            Icons.person_search_outlined,
                            size: 48,
                            color: Colors.grey,
                          ),
                          SizedBox(height: 12),
                          Text(
                            'No employees match your filter.',
                            style: TextStyle(fontSize: 16, color: Colors.grey),
                          ),
                        ],
                      ),
                    )
                  else
                    ...data.employees.map(
                      (employee) => Padding(
                        padding: const EdgeInsets.only(bottom: 10),
                        child: EmployeeCard(
                          employee: employee,
                          isBusy: data.busyEmployeeIds.contains(employee.id),
                          onToggleActive: () => _runAction(
                            () => viewModel.toggleActiveStatus(employee),
                            successMessage: employee.isActive
                                ? '${employee.name} marked inactive.'
                                : '${employee.name} marked active.',
                          ),
                          onEdit: () => _handleEditEmployee(employee),
                          onDelete: () => _handleDeleteEmployee(employee),
                        ),
                      ),
                    ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _FilterChip extends StatelessWidget {
  const _FilterChip({
    required this.label,
    required this.selected,
    required this.onSelected,
  });

  final String label;
  final bool selected;
  final VoidCallback onSelected;

  @override
  Widget build(BuildContext context) {
    return FilterChip(
      label: Text(label),
      selected: selected,
      onSelected: (_) => onSelected(),
    );
  }
}

class _ErrorState extends StatelessWidget {
  const _ErrorState({required this.message, required this.onRetry});

  final String message;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              Icons.cloud_off_outlined,
              size: 52,
              color: Theme.of(context).colorScheme.error,
            ),
            const SizedBox(height: 12),
            Text(
              'Could not load employees',
              style: Theme.of(context).textTheme.titleMedium,
            ),
            const SizedBox(height: 6),
            Text(
              message,
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                color: Theme.of(context).colorScheme.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: 16),
            FilledButton.icon(
              onPressed: onRetry,
              icon: const Icon(Icons.refresh),
              label: const Text('Retry'),
            ),
          ],
        ),
      ),
    );
  }
}
