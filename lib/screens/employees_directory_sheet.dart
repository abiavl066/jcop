import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../l10n/app_language.dart';
import '../models/auth_models.dart';
import '../services/app_update_bus.dart';
import '../services/auth_service.dart';
import '../theme/empora_theme.dart';
import 'add_employee_screen.dart';

/// Interactive Employees Directory Modal & Full Sheet
class EmployeesDirectorySheet extends StatefulWidget {
  final AuthService authService;
  final String accessToken;
  final EmployeesListResponse? initialData;

  const EmployeesDirectorySheet({
    super.key,
    required this.authService,
    required this.accessToken,
    this.initialData,
  });

  static Future<void> show(
    BuildContext context, {
    required AuthService authService,
    required String accessToken,
    EmployeesListResponse? initialData,
  }) {
    return showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) => Directionality(
        textDirection: appLanguageController.textDirection,
        child: Theme(
          data: EmporaTheme.themeFor(
            isArabic: appLanguageController.value == AppLanguage.ar,
          ),
          child: EmployeesDirectorySheet(
            authService: authService,
            accessToken: accessToken,
            initialData: initialData,
          ),
        ),
      ),
    );
  }

  @override
  State<EmployeesDirectorySheet> createState() =>
      _EmployeesDirectorySheetState();
}

class _EmployeesDirectorySheetState extends State<EmployeesDirectorySheet> {
  final TextEditingController _searchController = TextEditingController();
  EmployeesListResponse? _response;
  bool _isLoading = false;
  String _activeFilter = 'all'; // 'all', 'active', 'inactive'
  int _currentPage = 1;
  static const int _pageSize = 20;

  @override
  void initState() {
    super.initState();
    AppUpdateBus.updates.addListener(_onExternalAppUpdate);
    _response = widget.initialData;
    if (_response == null || _response!.employees.isEmpty) {
      _loadEmployees();
    }
  }

  @override
  void dispose() {
    AppUpdateBus.updates.removeListener(_onExternalAppUpdate);
    _searchController.dispose();
    super.dispose();
  }

  void _onExternalAppUpdate() {
    if (!mounted) return;
    final type = AppUpdateBus.lastType.value;
    if (type == HrUpdateType.employees || type == HrUpdateType.all) {
      _loadEmployees();
    }
  }

  Future<void> _loadEmployees() async {
    setState(() => _isLoading = true);
    final res = await widget.authService.fetchEmployeesList(
      accessToken: widget.accessToken,
    );
    if (!mounted) return;
    setState(() {
      _response = res;
      _isLoading = false;
      _currentPage = 1;
    });
  }

  List<EmployeeDetails> _getFilteredEmployees() {
    final list = _response?.employees ?? const [];
    final query = _searchController.text.trim().toLowerCase();

    return list.where((emp) {
      // 1. Status Filter
      if (_activeFilter == 'active') {
        if (!emp.isActive) return false;
      } else if (_activeFilter == 'inactive') {
        if (emp.isActive) return false;
      }

      // 2. Search Query Filter
      if (query.isEmpty) return true;

      final nameEn = emp.fullNameEnglish.toLowerCase();
      final nameAr = emp.fullNameArabic.toLowerCase();
      final first = emp.firstName.toLowerCase();
      final last = emp.lastName.toLowerCase();
      final numCode = emp.employeeNumber.toLowerCase();
      final empCode = emp.employeeCode.toLowerCase();
      final dept = emp.department.toLowerCase();
      final job = emp.jobTitle.toLowerCase();
      final pos = emp.position.toLowerCase();
      final email = emp.email.toLowerCase();

      return nameEn.contains(query) ||
          nameAr.contains(query) ||
          first.contains(query) ||
          last.contains(query) ||
          numCode.contains(query) ||
          empCode.contains(query) ||
          dept.contains(query) ||
          job.contains(query) ||
          pos.contains(query) ||
          email.contains(query);
    }).toList();
  }

  void _openAddEmployee() {
    AddEmployeeScreen.show(
      context,
      authService: widget.authService,
      accessToken: widget.accessToken,
      companyId: '6accf276c8c53f184c04879f',
      defaultBranchId: '6acde2f232dd0223de4114a8',
      defaultDepartmentId: '6acde93629a2ab518ea3cc75',
      onEmployeeAdded: (newEmp) {
        setState(() {
          if (_response != null) {
            _response = EmployeesListResponse(
              success: true,
              message: 'Employee added successfully',
              counts: EmployeeCounts(
                total: _response!.counts.total + 1,
                active: _response!.counts.active + 1,
                inactive: _response!.counts.inactive,
              ),
              employees: [newEmp, ..._response!.employees],
            );
          }
          _currentPage = 1;
        });
        _loadEmployees();
      },
    );
  }

  void _showEmployeeProfileModal(EmployeeDetails employee) {
    EmployeeProfileSheet.show(context, employee);
  }

  @override
  Widget build(BuildContext context) {
    final strings = AppStrings(appLanguageController.value);
    final isAr = strings.isAr;

    final counts = _response?.counts;
    final totalCount = counts?.total ?? _response?.employees.length ?? 0;
    final activeCount =
        counts?.active ??
        (_response?.employees.where((e) => e.isActive).length ?? 0);
    final inactiveCount =
        counts?.inactive ??
        (_response?.employees.where((e) => !e.isActive).length ?? 0);

    final filteredList = _getFilteredEmployees();
    final totalPages = (filteredList.length / _pageSize).ceil();
    final safePage = totalPages > 0 ? _currentPage.clamp(1, totalPages) : 1;
    final startIndex = (safePage - 1) * _pageSize;
    final endIndex = min(startIndex + _pageSize, filteredList.length);
    final pageItems = filteredList.isEmpty
        ? <EmployeeDetails>[]
        : filteredList.sublist(startIndex, endIndex);

    return DraggableScrollableSheet(
      initialChildSize: 0.90,
      minChildSize: 0.50,
      maxChildSize: 0.95,
      builder: (context, scrollController) {
        return Container(
          decoration: const BoxDecoration(
            color: Color(0xFFF8FAFC),
            borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
          ),
          child: Column(
            children: [
              // ── Drag Handle & Header
              Container(
                padding: const EdgeInsets.fromLTRB(20, 12, 20, 14),
                decoration: const BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
                  border: Border(
                    bottom: BorderSide(color: Color(0xFFE2E8F0), width: 1),
                  ),
                ),
                child: Column(
                  children: [
                    Center(
                      child: Container(
                        width: 44,
                        height: 4,
                        margin: const EdgeInsets.only(bottom: 12),
                        decoration: BoxDecoration(
                          color: const Color(0xFFCBD5E1),
                          borderRadius: BorderRadius.circular(4),
                        ),
                      ),
                    ),
                    Row(
                      children: [
                        Container(
                          width: 40,
                          height: 40,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            gradient: EmporaTheme.brandGradient,
                            boxShadow: [
                              BoxShadow(
                                color: EmporaTheme.royalBlue.withValues(
                                  alpha: 0.25,
                                ),
                                blurRadius: 10,
                                offset: const Offset(0, 3),
                              ),
                            ],
                          ),
                          child: const Icon(
                            Icons.groups_rounded,
                            color: Colors.white,
                            size: 22,
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                strings.directoryTitle,
                                style: EmporaTheme.font(
                                  isArabic: isAr,
                                  isHeading: true,
                                  fontSize: 17,
                                  fontWeight: FontWeight.w800,
                                  color: const Color(0xFF0F172A),
                                ),
                              ),
                              const SizedBox(height: 2),
                              Text(
                                isAr
                                    ? '$totalCount موظف مسجل بالمنظومة'
                                    : '$totalCount Registered Employees',
                                style: EmporaTheme.font(
                                  isArabic: isAr,
                                  fontSize: 12,
                                  color: const Color(0xFF64748B),
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ],
                          ),
                        ),
                        // Refresh button
                        IconButton(
                          onPressed: _isLoading ? null : _loadEmployees,
                          icon: _isLoading
                              ? const SizedBox(
                                  width: 18,
                                  height: 18,
                                  child: CircularProgressIndicator(
                                    strokeWidth: 2,
                                    color: EmporaTheme.royalBlue,
                                  ),
                                )
                              : const Icon(
                                  Icons.refresh_rounded,
                                  color: EmporaTheme.royalBlue,
                                ),
                          tooltip: 'Refresh',
                        ),
                        // Close button
                        IconButton(
                          onPressed: () => Navigator.of(context).pop(),
                          icon: const Icon(Icons.close_rounded),
                          color: const Color(0xFF64748B),
                        ),
                      ],
                    ),
                  ],
                ),
              ),

              // ── Search & Filter Controls
              Container(
                padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
                color: const Color.fromARGB(255, 57, 54, 66),
                child: Column(
                  children: [
                    // Search bar
                    Container(
                      height: 44,
                      decoration: BoxDecoration(
                        color: const Color.fromARGB(255, 38, 45, 77),
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(color: const Color(0xFFE2E8F0)),
                      ),
                      child: TextField(
                        controller: _searchController,
                        onChanged: (_) => setState(() => _currentPage = 1),
                        style: EmporaTheme.font(
                          isArabic: isAr,
                          fontSize: 13.5,
                          fontWeight: FontWeight.w600,
                          color: const Color(0xFF0F172A),
                        ),
                        decoration: InputDecoration(
                          hintText: strings.searchEmployees,
                          hintStyle: EmporaTheme.font(
                            isArabic: isAr,
                            fontSize: 13,
                            color: const Color(0xFF94A3B8),
                          ),
                          prefixIcon: const Icon(
                            Icons.search_rounded,
                            color: Color(0xFF64748B),
                            size: 20,
                          ),
                          suffixIcon: _searchController.text.isNotEmpty
                              ? IconButton(
                                  icon: const Icon(
                                    Icons.close_rounded,
                                    size: 18,
                                    color: Color(0xFF64748B),
                                  ),
                                  onPressed: () {
                                    _searchController.clear();
                                    setState(() => _currentPage = 1);
                                  },
                                )
                              : null,
                          border: InputBorder.none,
                          contentPadding: const EdgeInsets.symmetric(
                            vertical: 10,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 10),

                    // Filter Pills & Add Employee Action
                    SingleChildScrollView(
                      scrollDirection: Axis.horizontal,
                      child: Row(
                        children: [
                          _buildFilterPill(
                            label: '${strings.allFilter} ($totalCount)',
                            isSelected: _activeFilter == 'all',
                            color: EmporaTheme.royalBlue,
                            onTap: () => setState(() {
                              _activeFilter = 'all';
                              _currentPage = 1;
                            }),
                            isAr: isAr,
                          ),
                          const SizedBox(width: 8),
                          _buildFilterPill(
                            label: '${strings.activeFilter} ($activeCount)',
                            isSelected: _activeFilter == 'active',
                            color: const Color(0xFF10B981),
                            onTap: () => setState(() {
                              _activeFilter = 'active';
                              _currentPage = 1;
                            }),
                            isAr: isAr,
                          ),
                          const SizedBox(width: 8),
                          _buildFilterPill(
                            label: '${strings.inactiveFilter} ($inactiveCount)',
                            isSelected: _activeFilter == 'inactive',
                            color: const Color(0xFFE11D48),
                            onTap: () => setState(() {
                              _activeFilter = 'inactive';
                              _currentPage = 1;
                            }),
                            isAr: isAr,
                          ),
                          const SizedBox(width: 10),
                          GestureDetector(
                            onTap: _openAddEmployee,
                            behavior: HitTestBehavior.opaque,
                            child: Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 12,
                                vertical: 7,
                              ),
                              decoration: BoxDecoration(
                                gradient: EmporaTheme.buttonGradient,
                                borderRadius: BorderRadius.circular(16),
                                boxShadow: [
                                  BoxShadow(
                                    color: EmporaTheme.royalBlue.withValues(
                                      alpha: 0.3,
                                    ),
                                    blurRadius: 8,
                                    offset: const Offset(0, 2),
                                  ),
                                ],
                              ),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  const Icon(
                                    Icons.person_add_rounded,
                                    size: 14,
                                    color: Colors.white,
                                  ),
                                  const SizedBox(width: 5),
                                  Text(
                                    strings.navAddEmployee,
                                    style: EmporaTheme.font(
                                      isArabic: isAr,
                                      fontSize: 11.5,
                                      fontWeight: FontWeight.w800,
                                      color: Colors.white,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),

              // ── Employees List with 20 by 20 Pagination
              Expanded(
                child: _isLoading && (_response == null)
                    ? const Center(
                        child: CircularProgressIndicator(
                          color: EmporaTheme.royalBlue,
                        ),
                      )
                    : filteredList.isEmpty
                    ? Center(
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(
                              Icons.people_outline_rounded,
                              size: 48,
                              color: const Color(0xFF94A3B8),
                            ),
                            const SizedBox(height: 12),
                            Text(
                              strings.noEmployeesFound,
                              style: EmporaTheme.font(
                                isArabic: isAr,
                                fontSize: 15,
                                fontWeight: FontWeight.w700,
                                color: const Color(0xFF64748B),
                              ),
                            ),
                          ],
                        ),
                      )
                    : ListView.separated(
                        controller: scrollController,
                        padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
                        itemCount: pageItems.length + (totalPages > 1 ? 1 : 0),
                        separatorBuilder: (_, index) {
                          if (index == pageItems.length - 1) {
                            return const SizedBox(height: 14);
                          }
                          return const SizedBox(height: 10);
                        },
                        itemBuilder: (context, index) {
                          if (index == pageItems.length) {
                            return _buildSheetPaginationBar(
                              totalPages: totalPages,
                              currentPage: safePage,
                              startIndex: startIndex,
                              endIndex: endIndex,
                              totalCount: filteredList.length,
                              isArabic: isAr,
                              strings: strings,
                              scrollController: scrollController,
                            );
                          }
                          final emp = pageItems[index];
                          return _EmployeeListCard(
                            employee: emp,
                            isAr: isAr,
                            onTap: () => _showEmployeeProfileModal(emp),
                          );
                        },
                      ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildFilterPill({
    required String label,
    required bool isSelected,
    required Color color,
    required VoidCallback onTap,
    required bool isAr,
  }) {
    return GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 150),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6.5),
        decoration: BoxDecoration(
          color: isSelected ? color : Colors.white,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: isSelected ? color : const Color(0xFFCBD5E1),
            width: 1.2,
          ),
          boxShadow: [
            if (isSelected)
              BoxShadow(
                color: color.withValues(alpha: 0.28),
                blurRadius: 8,
                offset: const Offset(0, 2),
              ),
          ],
        ),
        child: Text(
          label,
          style: EmporaTheme.font(
            isArabic: isAr,
            fontSize: 12,
            fontWeight: isSelected ? FontWeight.w800 : FontWeight.w600,
            color: isSelected ? Colors.white : const Color(0xFF475569),
          ),
        ),
      ),
    );
  }

  void _changeSheetPage(int p, ScrollController? scrollController) {
    setState(() => _currentPage = p);
    if (scrollController != null && scrollController.hasClients) {
      scrollController.jumpTo(0.0);
    }
  }

  Widget _buildSheetPaginationBar({
    required int totalPages,
    required int currentPage,
    required int startIndex,
    required int endIndex,
    required int totalCount,
    required bool isArabic,
    required AppStrings strings,
    ScrollController? scrollController,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: const Color(0xFFE2E8F0)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.04),
            blurRadius: 10,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Column(
        children: [
          Text(
            strings.paginationShowing(startIndex + 1, endIndex, totalCount),
            style: EmporaTheme.font(
              isArabic: isArabic,
              fontSize: 12.5,
              fontWeight: FontWeight.w700,
              color: const Color(0xFF64748B),
            ),
          ),
          const SizedBox(height: 10),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              // Previous button
              GestureDetector(
                onTap: currentPage > 1
                    ? () => _changeSheetPage(currentPage - 1, scrollController)
                    : null,
                behavior: HitTestBehavior.opaque,
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 14,
                    vertical: 8,
                  ),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(14),
                    color: currentPage > 1
                        ? const Color(0xFFF1F5F9)
                        : const Color(0xFFF8FAFC),
                    border: Border.all(
                      color: currentPage > 1
                          ? const Color(0xFFCBD5E1)
                          : const Color(0xFFE2E8F0),
                    ),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        isArabic
                            ? Icons.chevron_right_rounded
                            : Icons.chevron_left_rounded,
                        size: 18,
                        color: currentPage > 1
                            ? EmporaTheme.royalBlue
                            : const Color(0xFF94A3B8),
                      ),
                      const SizedBox(width: 4),
                      Text(
                        strings.paginationPrevious,
                        style: EmporaTheme.font(
                          isArabic: isArabic,
                          fontSize: 12,
                          fontWeight: FontWeight.w700,
                          color: currentPage > 1
                              ? EmporaTheme.royalBlue
                              : const Color(0xFF94A3B8),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(width: 8),

              // Page Numbers
              for (int p = 1; p <= totalPages; p++) ...[
                GestureDetector(
                  onTap: () => _changeSheetPage(p, scrollController),
                  behavior: HitTestBehavior.opaque,
                  child: Container(
                    width: 36,
                    height: 36,
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(12),
                      gradient: p == currentPage
                          ? EmporaTheme.buttonGradient
                          : null,
                      color: p == currentPage ? null : Colors.white,
                      border: p == currentPage
                          ? null
                          : Border.all(color: const Color(0xFFE2E8F0)),
                      boxShadow: p == currentPage
                          ? [
                              BoxShadow(
                                color: EmporaTheme.royalBlue.withValues(
                                  alpha: 0.35,
                                ),
                                blurRadius: 10,
                                offset: const Offset(0, 3),
                              ),
                            ]
                          : null,
                    ),
                    child: Text(
                      '$p',
                      style: EmporaTheme.font(
                        isArabic: isArabic,
                        fontSize: 13,
                        fontWeight: p == currentPage
                            ? FontWeight.w900
                            : FontWeight.w700,
                        color: p == currentPage
                            ? Colors.white
                            : const Color(0xFF475569),
                      ),
                    ),
                  ),
                ),
                if (p < totalPages) const SizedBox(width: 6),
              ],

              const SizedBox(width: 8),

              // Next button
              GestureDetector(
                onTap: currentPage < totalPages
                    ? () => _changeSheetPage(currentPage + 1, scrollController)
                    : null,
                behavior: HitTestBehavior.opaque,
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 14,
                    vertical: 8,
                  ),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(14),
                    color: currentPage < totalPages
                        ? const Color(0xFFF1F5F9)
                        : const Color(0xFFF8FAFC),
                    border: Border.all(
                      color: currentPage < totalPages
                          ? const Color(0xFFCBD5E1)
                          : const Color(0xFFE2E8F0),
                    ),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        strings.paginationNext,
                        style: EmporaTheme.font(
                          isArabic: isArabic,
                          fontSize: 12,
                          fontWeight: FontWeight.w700,
                          color: currentPage < totalPages
                              ? EmporaTheme.royalBlue
                              : const Color(0xFF94A3B8),
                        ),
                      ),
                      const SizedBox(width: 4),
                      Icon(
                        isArabic
                            ? Icons.chevron_left_rounded
                            : Icons.chevron_right_rounded,
                        size: 18,
                        color: currentPage < totalPages
                            ? EmporaTheme.royalBlue
                            : const Color(0xFF94A3B8),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

/// Single Employee Card in Directory with Localized Subtitle
class _EmployeeListCard extends StatelessWidget {
  final EmployeeDetails employee;
  final bool isAr;
  final VoidCallback onTap;

  const _EmployeeListCard({
    required this.employee,
    required this.isAr,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final name = isAr
        ? (employee.fullNameArabic.isNotEmpty
              ? employee.fullNameArabic
              : employee.displayName)
        : (employee.fullNameEnglish.isNotEmpty
              ? employee.fullNameEnglish
              : employee.displayName);
    final initial = name.isNotEmpty ? name[0].toUpperCase() : 'E';
    final isActive = employee.isActive;

    final job = isAr
        ? (employee.positionInfo?.titleArabic.isNotEmpty == true
              ? employee.positionInfo!.titleArabic
              : EmployeeProfileSheet._loc(
                  employee.jobTitle.isNotEmpty
                      ? employee.jobTitle
                      : employee.position,
                  true,
                ))
        : (employee.positionInfo?.titleEnglish.isNotEmpty == true
              ? employee.positionInfo!.titleEnglish
              : EmployeeProfileSheet._loc(
                  employee.jobTitle.isNotEmpty
                      ? employee.jobTitle
                      : employee.position,
                  false,
                ));

    final dept = isAr
        ? (employee.departmentInfo?.departmentNameArabic.isNotEmpty == true
              ? employee.departmentInfo!.departmentNameArabic
              : EmployeeProfileSheet._loc(employee.department, true))
        : (employee.departmentInfo?.departmentNameEnglish.isNotEmpty == true
              ? employee.departmentInfo!.departmentNameEnglish
              : EmployeeProfileSheet._loc(employee.department, false));

    String roleSubtitle = job;
    if (dept.isNotEmpty) {
      final jNorm = job.toLowerCase().replaceAll(RegExp(r'[^a-z0-9؀-ۿ]'), '');
      final dNorm = dept.toLowerCase().replaceAll(RegExp(r'[^a-z0-9؀-ۿ]'), '');
      if (roleSubtitle.isEmpty) {
        roleSubtitle = dept;
      } else if (jNorm.isNotEmpty &&
          dNorm.isNotEmpty &&
          !jNorm.contains(dNorm) &&
          !dNorm.contains(jNorm)) {
        roleSubtitle = '$roleSubtitle • $dept';
      }
    }

    return Material(
      color: Colors.white,
      borderRadius: BorderRadius.circular(20),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(20),
        child: Container(
          padding: const EdgeInsets.all(15),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: const Color(0xFFE2E8F0), width: 1),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.03),
                blurRadius: 10,
                offset: const Offset(0, 3),
              ),
            ],
          ),
          child: Row(
            children: [
              _CleanAvatar(
                photoUrl: employee.photo,
                initial: initial,
                size: 52,
                showActiveBadge: isActive,
                isArabic: isAr,
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            name,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: EmporaTheme.font(
                              isArabic: isAr,
                              isHeading: true,
                              fontSize: 15,
                              fontWeight: FontWeight.w800,
                              color: const Color(0xFF0F172A),
                            ),
                          ),
                        ),
                        const SizedBox(width: 6),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 7,
                            vertical: 3,
                          ),
                          decoration: BoxDecoration(
                            color: employee.statusBadgeColor.withValues(
                              alpha: 0.12,
                            ),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Text(
                            employee.statusDisplayName(isAr),
                            style: EmporaTheme.font(
                              isArabic: isAr,
                              fontSize: 10,
                              fontWeight: FontWeight.w800,
                              color: employee.statusTextColor,
                            ),
                          ),
                        ),
                      ],
                    ),
                    if (roleSubtitle.isNotEmpty) ...[
                      const SizedBox(height: 4),
                      Text(
                        roleSubtitle,
                        maxLines: 3,
                        overflow: TextOverflow.visible,
                        softWrap: true,
                        style: EmporaTheme.font(
                          isArabic: isAr,
                          fontSize: 12,
                          color: const Color(0xFF64748B),
                          fontWeight: FontWeight.w600,
                          height: 1.25,
                        ),
                      ),
                    ],
                    const SizedBox(height: 6),
                    Row(
                      children: [
                        if (employee.employeeNumber.isNotEmpty) ...[
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 6,
                              vertical: 2,
                            ),
                            decoration: BoxDecoration(
                              color: const Color(0xFFF1F5F9),
                              borderRadius: BorderRadius.circular(6),
                            ),
                            child: Text(
                              employee.employeeNumber,
                              style: const TextStyle(
                                fontSize: 10.5,
                                fontWeight: FontWeight.w700,
                                color: Color(0xFF475569),
                              ),
                            ),
                          ),
                          const SizedBox(width: 6),
                        ],
                        if (employee.employeeCode.isNotEmpty) ...[
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 6,
                              vertical: 2,
                            ),
                            decoration: BoxDecoration(
                              color: const Color(0xFFF1F5F9),
                              borderRadius: BorderRadius.circular(6),
                            ),
                            child: Text(
                              employee.employeeCode,
                              style: const TextStyle(
                                fontSize: 10.5,
                                fontWeight: FontWeight.w700,
                                color: Color(0xFF64748B),
                              ),
                            ),
                          ),
                        ],
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 6),
              Icon(
                isAr ? Icons.chevron_left_rounded : Icons.chevron_right_rounded,
                color: const Color(0xFF94A3B8),
                size: 22,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Clean Avatar with Active Jewel Badge
class _CleanAvatar extends StatelessWidget {
  final String photoUrl;
  final String initial;
  final double size;
  final bool showActiveBadge;
  final bool isArabic;

  const _CleanAvatar({
    required this.photoUrl,
    required this.initial,
    this.size = 52,
    this.showActiveBadge = false,
    this.isArabic = false,
  });

  @override
  Widget build(BuildContext context) {
    final hasPhoto = photoUrl.trim().isNotEmpty && photoUrl.startsWith('http');

    return Stack(
      clipBehavior: Clip.none,
      children: [
        Container(
          width: size,
          height: size,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: const Color(0xFFF1F5F9),
            border: Border.all(color: const Color(0xFFE2E8F0), width: 1.5),
          ),
          child: ClipOval(
            child: hasPhoto
                ? Image.network(
                    photoUrl,
                    fit: BoxFit.cover,
                    errorBuilder: (_, _, _) => _fallback(),
                  )
                : _fallback(),
          ),
        ),
        if (showActiveBadge)
          Positioned(
            bottom: 0,
            right: isArabic ? null : 0,
            left: isArabic ? 0 : null,
            child: Container(
              width: 13,
              height: 13,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: const Color(0xFF10B981),
                border: Border.all(color: Colors.white, width: 2),
                boxShadow: [
                  BoxShadow(
                    color: const Color(0xFF10B981).withValues(alpha: 0.5),
                    blurRadius: 4,
                  ),
                ],
              ),
            ),
          ),
      ],
    );
  }

  Widget _fallback() {
    return Container(
      alignment: Alignment.center,
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFFE0E7FF), Color(0xFFC7D2FE)],
        ),
      ),
      child: Text(
        initial,
        style: TextStyle(
          color: const Color(0xFF3730A3),
          fontWeight: FontWeight.w800,
          fontSize: size * 0.40,
        ),
      ),
    );
  }
}

/// Full Stunning Employee Profile Modal Sheet with Liquid Luxury Glass Design
class EmployeeProfileSheet extends StatelessWidget {
  final EmployeeDetails employee;

  const EmployeeProfileSheet({super.key, required this.employee});

  static Future<void> show(BuildContext context, EmployeeDetails employee) {
    return showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      barrierColor: Colors.black.withValues(alpha: 0.55),
      isDismissible: true,
      enableDrag: true,
      builder: (ctx) => Stack(
        children: [
          // Clicking anywhere outside closes the modal properly
          Positioned.fill(
            child: GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: () => Navigator.of(ctx).pop(),
            ),
          ),
          Directionality(
            textDirection: appLanguageController.textDirection,
            child: Theme(
              data: EmporaTheme.themeFor(
                isArabic: appLanguageController.value == AppLanguage.ar,
              ),
              child: EmployeeProfileSheet(employee: employee),
            ),
          ),
        ],
      ),
    );
  }

  static String _loc(String raw, bool isAr) {
    final trimmed = raw.trim();
    if (trimmed.isEmpty) return '—';

    final coordMatch = RegExp(r'(-?\d+\.\d+)\s*[, ]\s*(-?\d+\.\d+)')
        .firstMatch(trimmed);
    if (coordMatch != null) {
      return formatLocationAddress(trimmed, isArabic: isAr);
    }

    const enToAr = {
      'active': 'نشط',
      'inactive': 'غير نشط',
      'full-time': 'دوام كامل',
      'fulltime': 'دوام كامل',
      'part-time': 'دوام جزئي',
      'permanent': 'دائم',
      'contract': 'عقد مؤقت',
      'probation': 'تحت التجربة',
      'male': 'ذكر',
      'female': 'أنثى',
      'married': 'متزوج',
      'single': 'أعزب',
      'sudan': 'السودان',
      'sudanese': 'سوداني',
      'saudi arabia': 'المملكة العربية السعودية',
      'saudi arabic': 'المملكة العربية السعودية',
      'saudi': 'سعودي',
      'egypt': 'مصر',
      'islam': 'الإسلام',
      'al qassim': 'القصيم',
      'unaizah': 'عنيزة',
      'information technology': 'تقنية المعلومات',
      'it': 'تقنية المعلومات',
      'management': 'الإدارة',
      'administration': 'الإدارة',
      'technical support': 'الدعم الفني',
      'technical support manager': 'مدير الدعم الفني',
      'technical support staff': 'فريق الدعم الفني',
      'it department manager': 'مدير قسم تقنية المعلومات',
      'software developer': 'مطور برامج',
      'programmer': 'مبرمج',
      'developer': 'مطور',
      'riad judai': 'رياض جضيع',
      'arun': 'أرون',
      'unaizah branch': 'فرع عنيزة',
      'saturday – thursday': 'السبت – الخميس',
      'saturday - thursday': 'السبت – الخميس',
      'sunday – thursday': 'الأحد – الخميس',
      'sunday - thursday': 'الأحد – الخميس',
      '9:00 am – 6:00 pm': 'من 9:00 ص إلى 6:00 م',
      '9:00 am - 6:00 pm': 'من 9:00 ص إلى 6:00 م',
      'human resources': 'الموارد البشرية',
      'finance': 'المالية',
      'marketing': 'التسويق',
      'sales': 'المبيعات',
      'operations': 'العمليات',
      'alinma bank': 'بنك الإنماء',
      'al rajhi bank': 'مصرف الراجحي',
      'tawuniya': 'شركة التعاونية للتأمين',
      'tawuniya insurance': 'شركة التعاونية للتأمين',
      'fit and healthy': 'سليم ومعافى ولله الحمد',
      'fit & healthy': 'سليم ومعافى ولله الحمد',
      'no known allergies': 'لا يوجد تحسس',
      'none': 'لا يوجد',
      'brother': 'أخ',
      'father': 'أب',
      'mother': 'أم',
      'sister': 'أخت',
      'sar': 'ر.س',
    };

    const arToEn = {
      'نشط': 'Active',
      'غير نشط': 'Inactive',
      'دوام كامل': 'Full-Time',
      'دوام جزئي': 'Part-Time',
      'دائم': 'Permanent',
      'عقد دائم': 'Permanent',
      'عقد مؤقت': 'Contract',
      'تحت التجربة': 'Probation',
      'ذكر': 'Male',
      'أنثى': 'Female',
      'متزوج': 'Married',
      'أعزب': 'Single',
      'مصر': 'Egypt',
      'سودان': 'Sudan',
      'سوداني': 'Sudanese',
      'المملكة العربية السعودية': 'Saudi Arabia',
      'السعودية': 'Saudi Arabia',
      'سعودي': 'Saudi',
      'الإسلام': 'Islam',
      'إسلام': 'Islam',
      'القصيم': 'Al Qassim',
      'عنيزة': 'Unaizah',
      'القصيم - عنيزة': 'Al Qassim - Unaizah',
      'القصيم – عنيزة': 'Al Qassim - Unaizah',
      'تقنية المعلومات': 'Information Technology',
      'الموارد البشرية': 'Human Resources',
      'المالية': 'Finance',
      'التسويق': 'Marketing',
      'المبيعات': 'Sales',
      'العمليات': 'Operations',
      'الإدارة': 'Management',
      'الادارة': 'Management',
      'ادارة': 'Management',
      'إدارة': 'Management',
      'الدعم الفني': 'Technical Support',
      'دعم فني': 'Technical Support',
      'مدير الدعم الفني': 'Technical Support Manager',
      'فريق الدعم الفني': 'Technical Support Staff',
      'مدير قسم تقنية المعلومات': 'IT Department Manager',
      'مطور برامج': 'Software Developer',
      'مطور': 'Developer',
      'مبرمج': 'Software Developer',
      'من 9 ل6': '9:00 AM – 6:00 PM',
      'من 9:00 ص إلى 6:00 م': '9:00 AM – 6:00 PM',
      'السبت للخميس': 'Saturday – Thursday',
      'السبت – الخميس': 'Saturday – Thursday',
      'السبت - الخميس': 'Saturday – Thursday',
      'الأحد – الخميس': 'Sunday – Thursday',
      'الأحد - الخميس': 'Sunday – Thursday',
      'سكن': 'Housing Allowance',
      'مواصلات': 'Transportation',
      'ترفيه': 'Entertainment & Wellness',
      'إعاشة': 'Food Allowance',
      'سليم ومعافى ولله الحمد': 'Fit & Healthy',
      'سليم معافاة ولله الحمد': 'Fit & Healthy',
      'لا يوجد تحسس': 'No known allergies',
      'لا يوجد': 'None',
      'رياض جضيع': 'Riad Judai',
      'رياض': 'Riad',
      'أرون': 'Arun',
      'فرع عنيزة': 'Unaizah Branch',
      'ر.س': 'SAR',
      'أخ': 'Brother',
      'اخي': 'Brother',
      'أخي': 'Brother',
      'أب': 'Father',
      'أم': 'Mother',
      'أخت': 'Sister',
      'بنك الإنماء': 'Alinma Bank',
      'مصرف الراجحي': 'Al Rajhi Bank',
      'شركة التعاونية للتأمين': 'Tawuniya Insurance',
      'التعاونية': 'Tawuniya Insurance',
    };

    final lower = trimmed.toLowerCase();
    if (isAr) {
      if (enToAr.containsKey(lower)) return enToAr[lower]!;
      return trimmed;
    } else {
      if (lower == 'it') return 'Information Technology';
      if (lower == 'saudi arabic') return 'Saudi Arabia';
      if (lower == 'full-time' || lower == 'fulltime') return 'Full-Time';
      if (lower == 'part-time') return 'Part-Time';
      if (arToEn.containsKey(trimmed)) return arToEn[trimmed]!;
      if (arToEn.containsKey(lower)) return arToEn[lower]!;
      final norm = trimmed
          .replaceAll('أ', 'ا')
          .replaceAll('إ', 'ا')
          .replaceAll('آ', 'ا');
      for (final entry in arToEn.entries) {
        final keyNorm = entry.key
            .replaceAll('أ', 'ا')
            .replaceAll('إ', 'ا')
            .replaceAll('آ', 'ا');
        if (keyNorm == norm) return entry.value;
      }
      return trimmed;
    }
  }

  static String formatLocationAddress(
    String raw, {
    String? city,
    String? country,
    double? lat,
    double? lng,
    required bool isArabic,
  }) {
    final trimmed = raw.trim();

    double? resolvedLat = lat;
    double? resolvedLng = lng;

    if ((resolvedLat == null || resolvedLng == null) && trimmed.isNotEmpty) {
      final match = RegExp(r'(-?\d+\.\d+)\s*[, ]\s*(-?\d+\.\d+)')
          .firstMatch(trimmed);
      if (match != null) {
        try {
          var p1 = double.parse(match.group(1)!);
          var p2 = double.parse(match.group(2)!);
          if (p1 > 34 && p2 < 34) {
            resolvedLat = p2;
            resolvedLng = p1;
          } else {
            resolvedLat = p1;
            resolvedLng = p2;
          }
        } catch (_) {}
      }
    }

    if (resolvedLat != null && resolvedLng != null) {
      if (resolvedLat > 34 && resolvedLng < 34) {
        final tmp = resolvedLat;
        resolvedLat = resolvedLng;
        resolvedLng = tmp;
      }

      // Unaizah, Al Qassim
      if (resolvedLat >= 25.95 &&
          resolvedLat <= 26.25 &&
          resolvedLng >= 43.85 &&
          resolvedLng <= 44.15) {
        return isArabic
            ? 'عنيزة، منطقة القصيم، المملكة العربية السعودية'
            : 'Unaizah, Al Qassim, Saudi Arabia';
      }

      // Buraydah, Al Qassim
      if (resolvedLat >= 26.25 &&
          resolvedLat <= 26.50 &&
          resolvedLng >= 43.80 &&
          resolvedLng <= 44.15) {
        return isArabic
            ? 'بريدة، منطقة القصيم، المملكة العربية السعودية'
            : 'Buraydah, Al Qassim, Saudi Arabia';
      }

      // Al Qassim General
      if (resolvedLat >= 25.4 &&
          resolvedLat <= 26.8 &&
          resolvedLng >= 43.2 &&
          resolvedLng <= 44.8) {
        return isArabic
            ? 'منطقة القصيم، المملكة العربية السعودية'
            : 'Al Qassim Region, Saudi Arabia';
      }

      // Riyadh
      if (resolvedLat >= 24.2 &&
          resolvedLat <= 25.4 &&
          resolvedLng >= 46.2 &&
          resolvedLng <= 47.4) {
        return isArabic
            ? 'الرياض، المملكة العربية السعودية'
            : 'Riyadh, Saudi Arabia';
      }

      // Jeddah
      if (resolvedLat >= 21.1 &&
          resolvedLat <= 22.0 &&
          resolvedLng >= 38.8 &&
          resolvedLng <= 39.8) {
        return isArabic
            ? 'جدة، منطقة مكة المكرمة، المملكة العربية السعودية'
            : 'Jeddah, Makkah Province, Saudi Arabia';
      }

      // Mecca
      if (resolvedLat >= 21.2 &&
          resolvedLat <= 21.6 &&
          resolvedLng >= 39.6 &&
          resolvedLng <= 40.1) {
        return isArabic
            ? 'مكة المكرمة، المملكة العربية السعودية'
            : 'Mecca, Saudi Arabia';
      }

      // Medina
      if (resolvedLat >= 24.2 &&
          resolvedLat <= 24.8 &&
          resolvedLng >= 39.2 &&
          resolvedLng <= 40.0) {
        return isArabic
            ? 'المدينة المنورة، المملكة العربية السعودية'
            : 'Medina, Saudi Arabia';
      }

      // Dammam / Khobar / Dhahran
      if (resolvedLat >= 26.0 &&
          resolvedLat <= 26.8 &&
          resolvedLng >= 49.8 &&
          resolvedLng <= 50.5) {
        return isArabic
            ? 'الدمام، المنطقة الشرقية، المملكة العربية السعودية'
            : 'Dammam, Eastern Province, Saudi Arabia';
      }

      // Al Ahsa
      if (resolvedLat >= 25.2 &&
          resolvedLat <= 25.6 &&
          resolvedLng >= 49.4 &&
          resolvedLng <= 49.8) {
        return isArabic
            ? 'الأحساء، المنطقة الشرقية، المملكة العربية السعودية'
            : 'Al Ahsa, Eastern Province, Saudi Arabia';
      }

      // Tabuk
      if (resolvedLat >= 28.2 &&
          resolvedLat <= 28.6 &&
          resolvedLng >= 36.4 &&
          resolvedLng <= 36.8) {
        return isArabic
            ? 'تبوك، المملكة العربية السعودية'
            : 'Tabuk, Saudi Arabia';
      }

      // Abha / Asir
      if (resolvedLat >= 18.1 &&
          resolvedLat <= 18.5 &&
          resolvedLng >= 42.4 &&
          resolvedLng <= 42.9) {
        return isArabic
            ? 'أبها، منطقة عسير، المملكة العربية السعودية'
            : 'Abha, Asir Region, Saudi Arabia';
      }

      // Taif
      if (resolvedLat >= 21.2 &&
          resolvedLat <= 21.5 &&
          resolvedLng >= 40.3 &&
          resolvedLng <= 40.6) {
        return isArabic
            ? 'الطائف، المملكة العربية السعودية'
            : 'Taif, Saudi Arabia';
      }

      // Cairo, Egypt
      if (resolvedLat >= 29.5 &&
          resolvedLat <= 31.5 &&
          resolvedLng >= 30.5 &&
          resolvedLng <= 32.5) {
        return isArabic ? 'القاهرة، جمهورية مصر العربية' : 'Cairo, Egypt';
      }

      // Alexandria, Egypt
      if (resolvedLat >= 31.0 &&
          resolvedLat <= 31.4 &&
          resolvedLng >= 29.7 &&
          resolvedLng <= 30.2) {
        return isArabic
            ? 'الإسكندرية، جمهورية مصر العربية'
            : 'Alexandria, Egypt';
      }

      // General Saudi Arabia
      if (resolvedLat >= 16.0 &&
          resolvedLat <= 32.5 &&
          resolvedLng >= 34.5 &&
          resolvedLng <= 55.8) {
        return isArabic
            ? 'المملكة العربية السعودية (${resolvedLat.toStringAsFixed(4)}, ${resolvedLng.toStringAsFixed(4)})'
            : 'Saudi Arabia (${resolvedLat.toStringAsFixed(4)}, ${resolvedLng.toStringAsFixed(4)})';
      }

      // General Egypt
      if (resolvedLat >= 22.0 &&
          resolvedLat <= 31.8 &&
          resolvedLng >= 25.0 &&
          resolvedLng <= 35.0) {
        return isArabic
            ? 'جمهورية مصر العربية (${resolvedLat.toStringAsFixed(4)}, ${resolvedLng.toStringAsFixed(4)})'
            : 'Egypt (${resolvedLat.toStringAsFixed(4)}, ${resolvedLng.toStringAsFixed(4)})';
      }

      return '${resolvedLat.toStringAsFixed(4)}, ${resolvedLng.toStringAsFixed(4)}';
    }

    final isRawCoords = RegExp(r'^-?\d+(\.\d+)?\s*[, ]\s*-?\d+(\.\d+)?$')
        .hasMatch(trimmed);
    if (!isRawCoords && trimmed.isNotEmpty && trimmed != '—') {
      return _loc(trimmed, isArabic);
    }

    final cName = (city != null && city.trim().isNotEmpty && city != '—')
        ? _loc(city.trim(), isArabic)
        : '';
    final countryName =
        (country != null && country.trim().isNotEmpty && country != '—')
        ? _loc(country.trim(), isArabic)
        : '';

    if (cName.isNotEmpty && countryName.isNotEmpty) {
      return isArabic ? '$cName، $countryName' : '$cName, $countryName';
    }
    if (cName.isNotEmpty) return cName;
    if (countryName.isNotEmpty) return countryName;

    return trimmed.isNotEmpty ? trimmed : '—';
  }

  String _formatDate(String iso) {
    if (iso.isEmpty) return '—';
    final p = DateTime.tryParse(iso);
    if (p == null) return iso;
    return '${p.year}-${p.month.toString().padLeft(2, '0')}-${p.day.toString().padLeft(2, '0')}';
  }

  @override
  Widget build(BuildContext context) {
    final strings = AppStrings(appLanguageController.value);
    final isAr = strings.isAr;
    final name = isAr
        ? (employee.fullNameArabic.isNotEmpty
              ? employee.fullNameArabic
              : employee.displayName)
        : (employee.fullNameEnglish.isNotEmpty
              ? employee.fullNameEnglish
              : employee.displayName);
    final initial = name.isNotEmpty ? name[0].toUpperCase() : 'E';

    final jobTitleRaw =
        employee.positionInfo?.titleEnglish.isNotEmpty == true && !isAr
        ? employee.positionInfo!.titleEnglish
        : (employee.positionInfo?.titleArabic.isNotEmpty == true && isAr
              ? employee.positionInfo!.titleArabic
              : (employee.jobTitle.isNotEmpty
                    ? employee.jobTitle
                    : employee.position));
    final jobTitle = _loc(jobTitleRaw, isAr);

    final deptRaw =
        employee.departmentInfo?.departmentNameEnglish.isNotEmpty == true &&
            !isAr
        ? employee.departmentInfo!.departmentNameEnglish
        : (employee.departmentInfo?.departmentNameArabic.isNotEmpty == true &&
                  isAr
              ? employee.departmentInfo!.departmentNameArabic
              : employee.department);
    final department = _loc(deptRaw, isAr);

    final isActive = employee.isActive;

    // Construct clean role label without redundant repetition
    String roleLabel = jobTitle;
    if (department.isNotEmpty) {
      final jNorm = jobTitle.toLowerCase().replaceAll(
        RegExp(r'[^a-z0-9؀-ۿ]'),
        '',
      );
      final dNorm = department.toLowerCase().replaceAll(
        RegExp(r'[^a-z0-9؀-ۿ]'),
        '',
      );
      if (roleLabel.isEmpty) {
        roleLabel = department;
      } else if (jNorm.isNotEmpty &&
          dNorm.isNotEmpty &&
          !jNorm.contains(dNorm) &&
          !dNorm.contains(jNorm)) {
        roleLabel = roleLabel.isNotEmpty
            ? '$roleLabel • $department'
            : department;
      }
    }

    return DraggableScrollableSheet(
      initialChildSize: 0.88,
      minChildSize: 0.45,
      maxChildSize: 0.96,
      builder: (ctx, scrollController) {
        return GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: () {}, // Consumes inside taps so they do not close the sheet
          child: Container(
            decoration: const BoxDecoration(
              color: Color(0xFFF8FAFC),
              borderRadius: BorderRadius.vertical(top: Radius.circular(32)),
            ),
            child: Column(
              children: [
                // ── LIQUID GLASS HERO HEADER ──
                Container(
                  decoration: BoxDecoration(
                    borderRadius: const BorderRadius.vertical(
                      top: Radius.circular(32),
                    ),
                    border: Border.all(
                      color: Colors.white.withValues(alpha: 0.38),
                      width: 1.2,
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: const Color(0xFF2563EB).withValues(alpha: 0.35),
                        blurRadius: 28,
                        offset: const Offset(0, 10),
                      ),
                    ],
                  ),
                  child: ClipRRect(
                    borderRadius: const BorderRadius.vertical(
                      top: Radius.circular(32),
                    ),
                    child: Stack(
                      children: [
                        // Liquid gradient base
                        Positioned.fill(
                          child: Container(
                            decoration: const BoxDecoration(
                              gradient: EmporaTheme.liquidHeroGradient,
                            ),
                          ),
                        ),
                        // Radial Orb 1 (Top-Right Warm Gold Accent)
                        Positioned(
                          top: -45,
                          right: isAr ? null : -45,
                          left: isAr ? -45 : null,
                          child: Container(
                            width: 170,
                            height: 170,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              gradient: RadialGradient(
                                colors: [
                                  const Color(0xFFD4AF37)
                                      .withValues(alpha: 0.16),
                                  Colors.transparent,
                                ],
                              ),
                            ),
                          ),
                        ),
                        // Radial Orb 2 (Bottom-Left Royal Navy Luster)
                        Positioned(
                          bottom: -45,
                          left: isAr ? null : -35,
                          right: isAr ? -35 : null,
                          child: Container(
                            width: 160,
                            height: 160,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              gradient: RadialGradient(
                                colors: [
                                  const Color(0xFF1E40AF)
                                      .withValues(alpha: 0.20),
                                  Colors.transparent,
                                ],
                              ),
                            ),
                          ),
                        ),
                        // Frosted glass sheen overlay
                        Positioned.fill(
                          child: Container(
                            decoration: BoxDecoration(
                              gradient: LinearGradient(
                                begin: Alignment.topLeft,
                                end: Alignment.bottomRight,
                                colors: [
                                  Colors.white.withValues(alpha: 0.16),
                                  Colors.transparent,
                                  Colors.white.withValues(alpha: 0.05),
                                ],
                              ),
                            ),
                          ),
                        ),
                        // Header Content
                        Padding(
                          padding: const EdgeInsets.fromLTRB(20, 10, 20, 18),
                          child: Column(
                            children: [
                              // 1. Top action bar with symmetric drag handle and cleanly aligned close button
                              Row(
                                children: [
                                  const SizedBox(
                                    width: 36,
                                  ), // Symmetrical balance spacer
                                  Expanded(
                                    child: Center(
                                      child: Container(
                                        width: 44,
                                        height: 4.5,
                                        decoration: BoxDecoration(
                                          color: Colors.white.withValues(
                                            alpha: 0.55,
                                          ),
                                          borderRadius: BorderRadius.circular(
                                            4,
                                          ),
                                        ),
                                      ),
                                    ),
                                  ),
                                  GestureDetector(
                                    onTap: () => Navigator.of(ctx).pop(),
                                    behavior: HitTestBehavior.opaque,
                                    child: Container(
                                      width: 36,
                                      height: 36,
                                      decoration: BoxDecoration(
                                        shape: BoxShape.circle,
                                        color: Colors.white.withValues(
                                          alpha: 0.22,
                                        ),
                                        border: Border.all(
                                          color: Colors.white.withValues(
                                            alpha: 0.40,
                                          ),
                                          width: 1.2,
                                        ),
                                      ),
                                      child: const Icon(
                                        Icons.close_rounded,
                                        color: Colors.white,
                                        size: 20,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 12),

                              // 2. Avatar & Info Row (Full width available, no crowding or truncation!)
                              Row(
                                crossAxisAlignment: CrossAxisAlignment.center,
                                children: [
                                  // Double-ringed glowing avatar with active pulse jewel
                                  Stack(
                                    clipBehavior: Clip.none,
                                    children: [
                                      Container(
                                        padding: const EdgeInsets.all(2.5),
                                        decoration: BoxDecoration(
                                          shape: BoxShape.circle,
                                          gradient: const LinearGradient(
                                            begin: Alignment.topLeft,
                                            end: Alignment.bottomRight,
                                            colors: [
                                              Colors.white,
                                              Color(0xFF67E8F9),
                                            ],
                                          ),
                                          boxShadow: [
                                            BoxShadow(
                                              color: const Color(0xFF00F5FF)
                                                  .withValues(alpha: 0.40),
                                              blurRadius: 14,
                                              offset: const Offset(0, 4),
                                            ),
                                          ],
                                        ),
                                        child: _CleanAvatar(
                                          photoUrl: employee.photo,
                                          initial: initial,
                                          size: 68,
                                        ),
                                      ),
                                      if (isActive)
                                        Positioned(
                                          bottom: 2,
                                          right: isAr ? null : 2,
                                          left: isAr ? 2 : null,
                                          child: Container(
                                            width: 14,
                                            height: 14,
                                            decoration: BoxDecoration(
                                              shape: BoxShape.circle,
                                              color: const Color(0xFF10B981),
                                              border: Border.all(
                                                color: Colors.white,
                                                width: 2.2,
                                              ),
                                              boxShadow: [
                                                BoxShadow(
                                                  color: const Color(0xFF10B981)
                                                      .withValues(alpha: 0.6),
                                                  blurRadius: 8,
                                                ),
                                              ],
                                            ),
                                          ),
                                        ),
                                    ],
                                  ),
                                  const SizedBox(width: 16),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          name,
                                          style: EmporaTheme.font(
                                            isArabic: isAr,
                                            isHeading: true,
                                            fontSize: 20,
                                            fontWeight: FontWeight.w900,
                                            color: Colors.white,
                                            letterSpacing: isAr ? 0.0 : 0.4,
                                          ),
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                        ),
                                        const SizedBox(height: 6),
                                        // Technical role pill - fully visible without truncation
                                        Container(
                                          padding: const EdgeInsets.symmetric(
                                            horizontal: 10,
                                            vertical: 5,
                                          ),
                                          decoration: BoxDecoration(
                                            color: Colors.white.withValues(
                                              alpha: 0.18,
                                            ),
                                            borderRadius: BorderRadius.circular(
                                              10,
                                            ),
                                            border: Border.all(
                                              color: Colors.white.withValues(
                                                alpha: 0.28,
                                              ),
                                              width: 0.8,
                                            ),
                                          ),
                                          child: Row(
                                            mainAxisSize: MainAxisSize.min,
                                            crossAxisAlignment:
                                                CrossAxisAlignment.start,
                                            children: [
                                              const Padding(
                                                padding: EdgeInsets.only(
                                                  top: 1.5,
                                                ),
                                                child: Icon(
                                                  Icons.verified_user_rounded,
                                                  size: 13,
                                                  color: Color(0xFF67E8F9),
                                                ),
                                              ),
                                              const SizedBox(width: 6),
                                              Flexible(
                                                child: Text(
                                                  roleLabel,
                                                  style: EmporaTheme.font(
                                                    isArabic: isAr,
                                                    fontSize: 12,
                                                    fontWeight: FontWeight.w700,
                                                    color: Colors.white,
                                                  ),
                                                  maxLines: 3,
                                                  overflow:
                                                      TextOverflow.visible,
                                                  softWrap: true,
                                                ),
                                              ),
                                            ],
                                          ),
                                        ),
                                        if (employee.email.isNotEmpty) ...[
                                          const SizedBox(height: 6),
                                          Row(
                                            children: [
                                              const Icon(
                                                Icons.mail_outline_rounded,
                                                size: 13,
                                                color: Colors.white70,
                                              ),
                                              const SizedBox(width: 5),
                                              Flexible(
                                                child: Text(
                                                  employee.email,
                                                  style: const TextStyle(
                                                    fontSize: 12,
                                                    color: Colors.white70,
                                                    fontWeight: FontWeight.w600,
                                                  ),
                                                  maxLines: 1,
                                                  overflow:
                                                      TextOverflow.ellipsis,
                                                ),
                                              ),
                                            ],
                                          ),
                                        ],
                                      ],
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 18),
                              // Liquid Stat Chips Row
                              Row(
                                children: [
                                  Expanded(
                                    child: _liquidStatChip(
                                      icon: Icons.badge_outlined,
                                      label: isAr ? 'الرقم الوظيفي' : 'EMP #',
                                      value: employee.employeeNumber.isNotEmpty
                                          ? employee.employeeNumber
                                          : '—',
                                      isAr: isAr,
                                    ),
                                  ),
                                  const SizedBox(width: 8),
                                  Expanded(
                                    child: _liquidStatChip(
                                      icon: Icons.qr_code_rounded,
                                      label: isAr ? 'الكود' : 'Code',
                                      value: employee.employeeCode.isNotEmpty
                                          ? employee.employeeCode
                                          : '—',
                                      isAr: isAr,
                                    ),
                                  ),
                                  const SizedBox(width: 8),
                                  Expanded(
                                    child: _liquidStatChip(
                                      icon: Icons.work_outline_rounded,
                                      label: isAr ? 'النوع' : 'Type',
                                      value: _loc(
                                        employee.employmentType.isNotEmpty
                                            ? employee.employmentType
                                            : 'full-time',
                                        isAr,
                                      ),
                                      isAr: isAr,
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),

                // ── BENTO CARDS BODY ──
                Expanded(
                  child: ListView(
                    controller: scrollController,
                    padding: const EdgeInsets.fromLTRB(18, 16, 18, 28),
                    children: [
                      // 1. Work Details Bento Card
                      _bentoCard(
                        title: isAr ? 'بيانات العمل والوظيفة' : 'Work Details',
                        icon: Icons.business_center_rounded,
                        accentColor: const Color(0xFF2563EB),
                        isAr: isAr,
                        rows: [
                          _bentoRow(
                            isAr ? 'القسم' : 'Department',
                            department,
                            isAr: isAr,
                          ),
                          _bentoRow(
                            isAr ? 'المسمى الوظيفي' : 'Job Title',
                            jobTitle,
                            isAr: isAr,
                          ),
                          _bentoRow(
                            isAr ? 'المنصب' : 'Position',
                            jobTitle,
                            isAr: isAr,
                          ),
                          _bentoRow(
                            isAr ? 'نوع التوظيف' : 'Employment Type',
                            _loc(employee.employmentType, isAr),
                            isAr: isAr,
                          ),
                          _bentoRow(
                            isAr ? 'الحالة' : 'Status',
                            employee.statusDisplayName(isAr),
                            isAr: isAr,
                            isBadge: true,
                            badgeColor: employee.statusBadgeColor,
                            badgeTextColor: employee.statusTextColor,
                          ),
                          _bentoRow(
                            isAr ? 'اكتمال الملف' : 'Profile Completeness',
                            '${employee.profileCompleteness ?? 100}%',
                            isAr: isAr,
                            isBadge: true,
                          ),
                          _bentoRow(
                            isAr ? 'المكتب والفرع' : 'Office',
                            formatLocationAddress(
                              employee.office,
                              city: employee.city,
                              country: employee.country,
                              isArabic: isAr,
                            ),
                            isAr: isAr,
                          ),
                          _bentoRow(
                            isAr ? 'أوقات العمل' : 'Work Timing',
                            employee.workTiming.isNotEmpty
                                ? _loc(employee.workTiming, isAr)
                                : '—',
                            isAr: isAr,
                          ),
                          _bentoRow(
                            isAr ? 'أيام العمل' : 'Work Week',
                            employee.workWeek.isNotEmpty
                                ? _loc(employee.workWeek, isAr)
                                : '—',
                            isAr: isAr,
                          ),
                          _bentoRow(
                            isAr ? 'المدير المباشر' : 'Reports To',
                            employee.reportsTo.isNotEmpty
                                ? _loc(employee.reportsTo, isAr)
                                : '—',
                            isAr: isAr,
                          ),
                          _bentoRow(
                            isAr ? 'تاريخ المباشرة' : 'Joining Date',
                            _formatDate(employee.joiningDate),
                            isAr: isAr,
                          ),
                          if (employee.probationEnd.isNotEmpty)
                            _bentoRow(
                              isAr ? 'نهاية التجربة' : 'Probation End',
                              _formatDate(employee.probationEnd),
                              isAr: isAr,
                            ),
                        ],
                      ),
                      const SizedBox(height: 14),

                      // 2. Contact & Address Bento Card
                      _bentoCard(
                        title: isAr ? 'الاتصال والعنوان' : 'Contact & Address',
                        icon: Icons.contact_phone_rounded,
                        accentColor: const Color(0xFF0284C7),
                        isAr: isAr,
                        rows: [
                          _bentoRow(
                            isAr ? 'البريد الإلكتروني' : 'Email',
                            employee.email.isNotEmpty ? employee.email : '—',
                            isAr: isAr,
                          ),
                          _bentoRow(
                            isAr ? 'رقم الجوال' : 'Mobile',
                            employee.mobile.isNotEmpty
                                ? employee.mobile
                                : (employee.phone.isNotEmpty
                                      ? employee.phone
                                      : '—'),
                            isAr: isAr,
                          ),
                          _bentoRow(
                            isAr ? 'الدولة' : 'Country',
                            employee.country.isNotEmpty
                                ? _loc(employee.country, isAr)
                                : '—',
                            isAr: isAr,
                          ),
                          _bentoRow(
                            isAr ? 'المدينة' : 'City',
                            formatLocationAddress(
                              employee.city,
                              country: employee.country,
                              isArabic: isAr,
                            ),
                            isAr: isAr,
                          ),
                          _bentoRow(
                            isAr ? 'العنوان الوطني' : 'Address',
                            formatLocationAddress(
                              employee.address,
                              city: employee.city,
                              country: employee.country,
                              isArabic: isAr,
                            ),
                            isAr: isAr,
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  static Widget _liquidStatChip({
    required IconData icon,
    required String label,
    required String value,
    required bool isAr,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.16),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: Colors.white.withValues(alpha: 0.28),
          width: 0.8,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, size: 12, color: Colors.white70),
              const SizedBox(width: 4),
              Flexible(
                child: Text(
                  label,
                  style: EmporaTheme.font(
                    isArabic: isAr,
                    fontSize: 9.5,
                    fontWeight: FontWeight.w700,
                    color: Colors.white70,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ],
          ),
          const SizedBox(height: 3),
          Text(
            value,
            style: EmporaTheme.font(
              isArabic: isAr,
              fontSize: 12,
              fontWeight: FontWeight.w900,
              color: Colors.white,
            ),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ],
      ),
    );
  }

  static Widget _bentoCard({
    required String title,
    required IconData icon,
    required Color accentColor,
    required bool isAr,
    required List<Widget> rows,
  }) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: const Color(0xFFE2E8F0), width: 1),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.03),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        children: [
          // Bento header
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            decoration: const BoxDecoration(
              border: Border(
                bottom: BorderSide(color: Color(0xFFF1F5F9), width: 1),
              ),
            ),
            child: Row(
              children: [
                Container(
                  width: 32,
                  height: 32,
                  decoration: BoxDecoration(
                    color: accentColor.withValues(alpha: 0.12),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Icon(icon, size: 17, color: accentColor),
                ),
                const SizedBox(width: 10),
                Text(
                  title,
                  style: EmporaTheme.font(
                    isArabic: isAr,
                    isHeading: true,
                    fontSize: 14.5,
                    fontWeight: FontWeight.w800,
                    color: const Color(0xFF0F172A),
                  ),
                ),
              ],
            ),
          ),
          // Bento rows
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
            child: Column(children: rows),
          ),
        ],
      ),
    );
  }

  static Widget _bentoRow(
    String label,
    String value, {
    required bool isAr,
    bool isBadge = false,
    Color? badgeColor,
    Color? badgeTextColor,
    bool canCopy = false,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 9),
      decoration: const BoxDecoration(
        border: Border(bottom: BorderSide(color: Color(0xFFF8FAFC), width: 1)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          SizedBox(
            width: 130,
            child: Text(
              label,
              style: EmporaTheme.font(
                isArabic: isAr,
                fontSize: 12.5,
                fontWeight: FontWeight.w600,
                color: const Color(0xFF64748B),
              ),
            ),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Align(
              alignment: isAr ? Alignment.centerLeft : Alignment.centerRight,
              child: isBadge
                  ? Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 9,
                        vertical: 3,
                      ),
                      decoration: BoxDecoration(
                        color: (badgeColor ?? const Color(0xFF10B981))
                            .withValues(alpha: 0.14),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Text(
                        value,
                        style: EmporaTheme.font(
                          isArabic: isAr,
                          fontSize: 11,
                          fontWeight: FontWeight.w800,
                          color: badgeTextColor ?? const Color(0xFF059669),
                        ),
                      ),
                    )
                  : Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Flexible(
                          child: Text(
                            value.isNotEmpty ? value : '—',
                            style: EmporaTheme.font(
                              isArabic: isAr,
                              fontSize: 13,
                              fontWeight: FontWeight.w800,
                              color: const Color(0xFF0F172A),
                            ),
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            textAlign: isAr ? TextAlign.left : TextAlign.right,
                          ),
                        ),
                        if (canCopy) ...[
                          const SizedBox(width: 6),
                          Builder(
                            builder: (context) => GestureDetector(
                              onTap: () {
                                Clipboard.setData(ClipboardData(text: value));
                                ScaffoldMessenger.of(context).showSnackBar(
                                  SnackBar(
                                    content: Text(
                                      isAr
                                          ? 'تم نسخ $label'
                                          : 'Copied $label to clipboard',
                                    ),
                                    duration: const Duration(seconds: 2),
                                    behavior: SnackBarBehavior.floating,
                                  ),
                                );
                              },
                              child: const Icon(
                                Icons.copy_rounded,
                                size: 15,
                                color: Color(0xFF64748B),
                              ),
                            ),
                          ),
                        ],
                      ],
                    ),
            ),
          ),
        ],
      ),
    );
  }
}
