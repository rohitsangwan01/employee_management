import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../core/network/dio_client.dart';
import '../models/employee.dart';

enum EmployeeFilter { all, active, highlighted, inactive }

abstract class EmployeeRepository {
  Future<EmployeePageResult> fetchEmployees({
    String search = '',
    EmployeeFilter filter = EmployeeFilter.all,
  });

  Future<Employee> createEmployee(EmployeePayload payload);

  Future<Employee> updateEmployee(int id, Map<String, dynamic> data);

  Future<void> deleteEmployee(int id);
}

class DioEmployeeRepository implements EmployeeRepository {
  DioEmployeeRepository(this._dio);

  final Dio _dio;

  @override
  Future<EmployeePageResult> fetchEmployees({
    String search = '',
    EmployeeFilter filter = EmployeeFilter.all,
  }) async {
    final queryParams = <String, dynamic>{};
    if (search.trim().isNotEmpty) {
      queryParams['search'] = search.trim();
    }
    if (filter != EmployeeFilter.all) {
      queryParams['status'] = filter.name;
    }

    final response = await _dio.get<Map<String, dynamic>>(
      '/employees',
      queryParameters: queryParams,
    );

    final body = response.data ?? const <String, dynamic>{};
    final rawList = (body['data'] as List<dynamic>? ?? const []);
    final employees = rawList
        .map((item) => Employee.fromJson(item as Map<String, dynamic>))
        .toList();

    final meta = body['meta'] as Map<String, dynamic>?;
    final summary = meta != null
        ? EmployeeSummary.fromJson(meta)
        : EmployeeSummary(
            total: employees.length,
            active: employees.where((e) => e.isActive).length,
            highlighted: employees.where((e) => e.isHighlighted).length,
          );

    return EmployeePageResult(employees: employees, summary: summary);
  }

  @override
  Future<Employee> createEmployee(EmployeePayload payload) async {
    final response = await _dio.post<Map<String, dynamic>>(
      '/employees',
      data: payload.toJson(),
    );
    final data = response.data?['data'] as Map<String, dynamic>;
    return Employee.fromJson(data);
  }

  @override
  Future<Employee> updateEmployee(int id, Map<String, dynamic> data) async {
    final response = await _dio.patch<Map<String, dynamic>>(
      '/employees/$id',
      data: data,
    );
    final responseData = response.data?['data'] as Map<String, dynamic>;
    return Employee.fromJson(responseData);
  }

  @override
  Future<void> deleteEmployee(int id) async {
    await _dio.delete<void>('/employees/$id');
  }
}

final employeeRepositoryProvider = Provider<EmployeeRepository>((ref) {
  return DioEmployeeRepository(ref.watch(dioProvider));
});
