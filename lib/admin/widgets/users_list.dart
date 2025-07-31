import 'package:flutter/material.dart';
import 'package:student_prtec/core/colors.dart';
import 'package:student_prtec/core/font_helper.dart';
import 'package:student_prtec/models/specialization.dart';
import 'package:student_prtec/models/student_model.dart';
import 'package:student_prtec/admin/services/admin_service.dart';
import 'package:student_prtec/admin/widgets/student_details_page.dart';

class UsersListPage extends StatefulWidget {
  const UsersListPage({super.key});

  @override
  State<UsersListPage> createState() => _UsersListPageState();
}

class _UsersListPageState extends State<UsersListPage> {
  final AdminService _adminService = AdminService();
  final TextEditingController _searchController = TextEditingController();

  List<StudentProgress> _students = [];
  List<StudentProgress> _filteredStudents = [];
  List<dynamic> _instructors = [];
  List<dynamic> _filteredInstructors = [];
  List<TrackModel> _tracks = [];
  TrackModel? _selectedTrack;
  bool _isLoading = true;
  bool _showStudents = true; // true for students, false for instructors

  // Selection mode variables
  bool _isSelectionMode = false;
  Set<String> _selectedStudentIds = {};
  Set<String> _selectedInstructorIds = {};

  @override
  void initState() {
    super.initState();
    _loadInitialData();
  }

  Future<void> _loadInitialData() async {
    try {
      setState(() => _isLoading = true);

      // Load tracks
      final tracks = await fetchSpecializations();
      print('تم تحميل ${tracks.length} تخصص');

      // Load students and instructors
      final students = await _adminService.getAllStudents();
      print('تم تحميل ${students.length} طالب');

      final instructors = await _adminService.getAllInstructors();
      print('تم تحميل ${instructors.length} معلم');

      setState(() {
        _tracks = tracks;
        _students = students;
        _filteredStudents = students;
        _instructors = instructors;
        _filteredInstructors = instructors;
        _isLoading = false;
      });
    } catch (e) {
      print('خطأ في تحميل البيانات: $e');
      setState(() => _isLoading = false);
      _showError('فشل في تحميل البيانات: ${e.toString()}');
    }
  }

  Future<void> _filterByTrack(TrackModel? track) async {
    try {
      setState(() {
        _isLoading = true;
        _selectedTrack = track;
      });

      List<StudentProgress> filteredStudents;
      List<dynamic> filteredInstructors;

      if (track == null) {
        // Show all
        filteredStudents = await _adminService.getAllStudents();
        filteredInstructors = await _adminService.getAllInstructors();
      } else {
        // Filter by track
        filteredStudents = await _adminService.getStudentsByTrack(track.id);
        filteredInstructors = await _adminService.getInstructorsByTrack(
          track.id,
        );
      }

      setState(() {
        _students = filteredStudents;
        _filteredStudents = filteredStudents;
        _instructors = filteredInstructors;
        _filteredInstructors = filteredInstructors;
        _isLoading = false;
      });

      // إعادة تطبيق البحث إذا كان هناك نص بحث
      if (_searchController.text.isNotEmpty) {
        _performSearch(_searchController.text);
      }
    } catch (e) {
      setState(() => _isLoading = false);
      _showError('فشل في تطبيق الفلتر: ${e.toString()}');
    }
  }

  void _performSearch(String query) {
    setState(() {
      if (query.isEmpty) {
        _filteredStudents = _students;
        _filteredInstructors = _instructors;
      } else {
        _filteredStudents = _students.where((student) {
          return student.name.toLowerCase().contains(query.toLowerCase()) ||
              student.email.toLowerCase().contains(query.toLowerCase()) ||
              student.track.toLowerCase().contains(query.toLowerCase());
        }).toList();

        _filteredInstructors = _instructors.where((instructor) {
          final name = instructor['name']?.toString().toLowerCase() ?? '';
          final username =
              instructor['username']?.toString().toLowerCase() ?? '';
          final track =
              instructor['track_name']?.toString().toLowerCase() ?? '';

          return name.contains(query.toLowerCase()) ||
              username.contains(query.toLowerCase()) ||
              track.contains(query.toLowerCase());
        }).toList();
      }
    });
  }

  void _showError(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message), backgroundColor: Colors.red),
    );
  }

  void _toggleSelectionMode() {
    setState(() {
      _isSelectionMode = !_isSelectionMode;
      if (!_isSelectionMode) {
        _selectedStudentIds.clear();
        _selectedInstructorIds.clear();
      }
    });
  }

  void _toggleStudentSelection(String studentId) {
    setState(() {
      if (_selectedStudentIds.contains(studentId)) {
        _selectedStudentIds.remove(studentId);
      } else {
        _selectedStudentIds.add(studentId);
      }
    });
  }

  void _toggleInstructorSelection(String instructorId) {
    setState(() {
      if (_selectedInstructorIds.contains(instructorId)) {
        _selectedInstructorIds.remove(instructorId);
      } else {
        _selectedInstructorIds.add(instructorId);
      }
    });
  }

  Future<void> _deleteSelectedUsers() async {
    if (_showStudents && _selectedStudentIds.isEmpty) return;
    if (!_showStudents && _selectedInstructorIds.isEmpty) return;

    final count = _showStudents
        ? _selectedStudentIds.length
        : _selectedInstructorIds.length;

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: const Color(0xFF1E293B),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        contentPadding: const EdgeInsets.all(16),
        content: SizedBox(
          width: 200,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                '$count محدد',
                style: FontHelper.safeCairo(fontSize: 16, color: Colors.white),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 16),
              Row(
                children: [
                  Expanded(
                    child: TextButton(
                      onPressed: () => Navigator.of(context).pop(false),
                      child: Text(
                        'إلغاء',
                        style: FontHelper.safeCairo(
                          color: const Color(0xFF9CA3AF),
                          fontSize: 14,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: ElevatedButton(
                      onPressed: () => Navigator.of(context).pop(true),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.red,
                        padding: const EdgeInsets.symmetric(vertical: 8),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(8),
                        ),
                      ),
                      child: Text(
                        'حذف',
                        style: FontHelper.safeCairo(
                          color: Colors.white,
                          fontSize: 14,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );

    if (confirmed == true) {
      await _performDeletion();
    }
  }

  Future<void> _performDeletion() async {
    try {
      setState(() => _isLoading = true);

      if (_showStudents) {
        // Delete selected students
        for (String studentId in _selectedStudentIds) {
          await _adminService.deleteStudent(studentId);
        }
        _selectedStudentIds.clear();
      } else {
        // Delete selected instructors
        for (String instructorId in _selectedInstructorIds) {
          await _adminService.deleteInstructor(instructorId);
        }
        _selectedInstructorIds.clear();
      }

      // Reload data
      await _loadInitialData();
      _toggleSelectionMode(); // Exit selection mode

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('تم الحذف بنجاح'),
            backgroundColor: Colors.green,
          ),
        );
      }
    } catch (e) {
      setState(() => _isLoading = false);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('خطأ في الحذف: ${e.toString()}'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  Color _getProgressColor(double progress) {
    if (progress >= 80) return Colors.green;
    if (progress >= 60) return Colors.blue;
    if (progress >= 40) return Colors.orange;
    return Colors.red;
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(color: AppColors.background),
      child: Column(
        children: [
          // Selection Mode Header
          if (_isSelectionMode) ...[
            Container(
              margin: const EdgeInsets.all(16),
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [AppColors.primary, AppColors.accent],
                ),
                borderRadius: BorderRadius.circular(20),
                boxShadow: [
                  BoxShadow(
                    color: AppColors.primary.withOpacity(0.3),
                    blurRadius: 20,
                    offset: const Offset(0, 8),
                  ),
                ],
              ),
              child: Row(
                children: [
                  Text(
                    _showStudents
                        ? '${_selectedStudentIds.length} طالب'
                        : '${_selectedInstructorIds.length} معلم',
                    style: FontHelper.safeCairo(
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                      fontSize: 16,
                    ),
                  ),
                  const Spacer(),
                  Container(
                    decoration: BoxDecoration(
                      color: Colors.white.withOpacity(0.2),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: TextButton(
                      onPressed: _toggleSelectionMode,
                      child: Text(
                        'إلغاء',
                        style: FontHelper.safeCairo(
                          color: Colors.white,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Container(
                    decoration: BoxDecoration(
                      gradient: const LinearGradient(
                        colors: [Color(0xFFEF4444), Color(0xFFF87171)],
                      ),
                      borderRadius: BorderRadius.circular(14),
                      boxShadow: [
                        BoxShadow(
                          color: const Color(0xFFEF4444).withOpacity(0.4),
                          blurRadius: 12,
                          offset: const Offset(0, 4),
                        ),
                      ],
                    ),
                    child: ElevatedButton.icon(
                      onPressed:
                          (_showStudents && _selectedStudentIds.isNotEmpty) ||
                              (!_showStudents &&
                                  _selectedInstructorIds.isNotEmpty)
                          ? _deleteSelectedUsers
                          : null,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.transparent,
                        foregroundColor: Colors.white,
                        elevation: 0,
                        padding: const EdgeInsets.symmetric(
                          horizontal: 20,
                          vertical: 12,
                        ),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(14),
                        ),
                      ),
                      icon: const Icon(Icons.delete_sweep, size: 20),
                      label: Text(
                        'حذف المحدد',
                        style: FontHelper.safeCairo(
                          color: Colors.white,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],

          // Compact Filter Bar
          Container(
            margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            decoration: BoxDecoration(
              color: AppColors.primary.withOpacity(0.1),
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: AppColors.primary.withOpacity(0.2)),
            ),
            child: Row(
              children: [
                // Filters Dropdown
                Expanded(
                  flex: 2,
                  child: PopupMenuButton<String>(
                    offset: const Offset(0, 50),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                    color: AppColors.primary,
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 8,
                      ),
                      decoration: BoxDecoration(
                        color: AppColors.primary.withOpacity(0.2),
                        borderRadius: BorderRadius.circular(10),
                        border: Border.all(
                          color: AppColors.primary.withOpacity(0.3),
                        ),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(Icons.tune, color: AppColors.primary, size: 18),
                          const SizedBox(width: 6),
                          Text(
                            'فلاتر',
                            style: FontHelper.safeCairo(
                              color: AppColors.primary,
                              fontWeight: FontWeight.bold,
                              fontSize: 14,
                            ),
                          ),
                          const SizedBox(width: 4),
                          Icon(
                            Icons.arrow_drop_down,
                            color: AppColors.primary,
                            size: 18,
                          ),
                        ],
                      ),
                    ),
                    itemBuilder: (context) => [
                      // Track Filter
                      PopupMenuItem<String>(
                        enabled: false,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'التخصص:',
                              style: FontHelper.safeCairo(
                                color: Colors.white,
                                fontWeight: FontWeight.bold,
                                fontSize: 14,
                              ),
                            ),
                            const SizedBox(height: 8),
                            DropdownButtonHideUnderline(
                              child: DropdownButton<TrackModel?>(
                                isExpanded: true,
                                hint: Text(
                                  'اختر التخصص',
                                  style: FontHelper.safeCairo(
                                    color: Colors.white70,
                                    fontSize: 13,
                                  ),
                                ),
                                value: _selectedTrack,
                                icon: const Icon(
                                  Icons.expand_more,
                                  color: Colors.white,
                                  size: 20,
                                ),
                                dropdownColor: AppColors.accent,
                                items: [
                                  DropdownMenuItem<TrackModel?>(
                                    value: null,
                                    child: Text(
                                      'جميع التخصصات',
                                      style: FontHelper.safeCairo(
                                        color: Colors.white,
                                        fontSize: 13,
                                      ),
                                    ),
                                  ),
                                  ..._tracks.map((track) {
                                    return DropdownMenuItem<TrackModel?>(
                                      value: track,
                                      child: Text(
                                        track.name,
                                        style: FontHelper.safeCairo(
                                          color: Colors.white,
                                          fontSize: 13,
                                        ),
                                      ),
                                    );
                                  }).toList(),
                                ],
                                onChanged: (value) {
                                  Navigator.pop(context);
                                  _filterByTrack(value);
                                },
                              ),
                            ),
                          ],
                        ),
                      ),
                      const PopupMenuDivider(),
                      // Selection Mode
                      if (!_isSelectionMode)
                        PopupMenuItem<String>(
                          value: 'selection',
                          child: Row(
                            children: [
                              Icon(
                                Icons.checklist,
                                color: Colors.white,
                                size: 16,
                              ),
                              const SizedBox(width: 8),
                              Text(
                                'تحديد متعدد للحذف',
                                style: FontHelper.safeCairo(
                                  color: Colors.white,
                                  fontSize: 13,
                                ),
                              ),
                            ],
                          ),
                        ),
                    ],
                    onSelected: (value) {
                      if (value == 'selection') {
                        _toggleSelectionMode();
                      }
                    },
                  ),
                ),

                const SizedBox(width: 12),

                // Search Field
                Expanded(
                  flex: 3,
                  child: Container(
                    height: 40,
                    decoration: BoxDecoration(
                      color: Colors.white.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(
                        color: AppColors.primary.withOpacity(0.3),
                      ),
                    ),
                    child: TextField(
                      controller: _searchController,
                      onChanged: _performSearch,
                      style: FontHelper.safeCairo(
                        color: Colors.white,
                        fontSize: 14,
                      ),
                      decoration: InputDecoration(
                        hintText: _showStudents
                            ? 'بحث في الطلاب...'
                            : 'بحث في المعلمين...',
                        hintStyle: FontHelper.safeCairo(
                          color: Colors.white54,
                          fontSize: 14,
                        ),
                        prefixIcon: Icon(
                          Icons.search,
                          color: AppColors.primary,
                          size: 18,
                        ),
                        suffixIcon: _searchController.text.isNotEmpty
                            ? IconButton(
                                icon: Icon(
                                  Icons.clear,
                                  color: Colors.white54,
                                  size: 16,
                                ),
                                onPressed: () {
                                  _searchController.clear();
                                  _performSearch('');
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
                ),
              ],
            ),
          ),

          // Students/Instructors Toggle (Centered)
          Container(
            margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                // Students Tab
                GestureDetector(
                  onTap: () {
                    setState(() {
                      _showStudents = true;
                      if (_isSelectionMode) {
                        _selectedStudentIds.clear();
                        _selectedInstructorIds.clear();
                      }
                    });
                  },
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 20,
                      vertical: 12,
                    ),
                    decoration: BoxDecoration(
                      gradient: _showStudents
                          ? LinearGradient(
                              colors: [AppColors.primary, AppColors.accent],
                            )
                          : null,
                      color: _showStudents ? null : Colors.transparent,
                      borderRadius: const BorderRadius.only(
                        topLeft: Radius.circular(12),
                        bottomLeft: Radius.circular(12),
                      ),
                      border: Border.all(
                        color: _showStudents
                            ? AppColors.primary
                            : AppColors.primary.withOpacity(0.3),
                      ),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          Icons.school,
                          color: _showStudents
                              ? Colors.white
                              : AppColors.primary,
                          size: 18,
                        ),
                        const SizedBox(width: 8),
                        Text(
                          'الطلاب (${_filteredStudents.length})',
                          style: FontHelper.safeCairo(
                            color: _showStudents
                                ? Colors.white
                                : AppColors.primary,
                            fontWeight: FontWeight.bold,
                            fontSize: 14,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),

                // Instructors Tab
                GestureDetector(
                  onTap: () {
                    setState(() {
                      _showStudents = false;
                      if (_isSelectionMode) {
                        _selectedStudentIds.clear();
                        _selectedInstructorIds.clear();
                      }
                    });
                  },
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 20,
                      vertical: 12,
                    ),
                    decoration: BoxDecoration(
                      gradient: !_showStudents
                          ? LinearGradient(
                              colors: [AppColors.accent, AppColors.primary],
                            )
                          : null,
                      color: !_showStudents ? null : Colors.transparent,
                      borderRadius: const BorderRadius.only(
                        topRight: Radius.circular(12),
                        bottomRight: Radius.circular(12),
                      ),
                      border: Border.all(
                        color: !_showStudents
                            ? AppColors.accent
                            : AppColors.primary.withOpacity(0.3),
                      ),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          Icons.person,
                          color: !_showStudents
                              ? Colors.white
                              : AppColors.primary,
                          size: 18,
                        ),
                        const SizedBox(width: 8),
                        Text(
                          'المعلمين (${_filteredInstructors.length})',
                          style: FontHelper.safeCairo(
                            color: !_showStudents
                                ? Colors.white
                                : AppColors.primary,
                            fontWeight: FontWeight.bold,
                            fontSize: 14,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(height: 16),

          // Users List
          Expanded(
            child: _isLoading
                ? Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Container(
                          padding: const EdgeInsets.all(24),
                          decoration: BoxDecoration(
                            color: AppColors.primary.withOpacity(0.1),
                            borderRadius: BorderRadius.circular(20),
                            border: Border.all(
                              color: AppColors.primary.withOpacity(0.2),
                            ),
                          ),
                          child: Column(
                            children: [
                              CircularProgressIndicator(
                                valueColor: AlwaysStoppedAnimation<Color>(
                                  AppColors.primary,
                                ),
                                strokeWidth: 3,
                              ),
                              const SizedBox(height: 16),
                              Text(
                                'جاري تحميل البيانات...',
                                style: FontHelper.safeCairo(
                                  color: Colors.white,
                                  fontSize: 16,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  )
                : _showStudents
                ? _buildStudentsList()
                : _buildInstructorsList(),
          ),
        ],
      ),
    );
  }

  Widget _buildStudentsList() {
    if (_filteredStudents.isEmpty) {
      return Center(
        child: SingleChildScrollView(
          child: Container(
            margin: const EdgeInsets.all(16),
            padding: const EdgeInsets.all(32),
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [Color(0xFF1E293B), Color(0xFF334155)],
              ),
              borderRadius: BorderRadius.circular(24),
              border: Border.all(
                color: const Color(0xFF475569).withOpacity(0.3),
              ),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.2),
                  blurRadius: 30,
                  offset: const Offset(0, 10),
                ),
              ],
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      colors: [AppColors.primary, AppColors.accent],
                    ),
                    borderRadius: BorderRadius.circular(20),
                    boxShadow: [
                      BoxShadow(
                        color: AppColors.primary.withOpacity(0.3),
                        blurRadius: 20,
                        offset: const Offset(0, 8),
                      ),
                    ],
                  ),
                  child: const Icon(
                    Icons.school_outlined,
                    size: 56,
                    color: Colors.white,
                  ),
                ),
                const SizedBox(height: 24),
                Text(
                  _searchController.text.isNotEmpty
                      ? 'لا توجد نتائج بحث'
                      : 'لا يوجد طلاب',
                  style: FontHelper.safeCairo(
                    fontSize: 22,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                ),
                const SizedBox(height: 12),
                Text(
                  _searchController.text.isNotEmpty
                      ? 'جرب البحث بكلمات مختلفة أو قم بتغيير الفلتر'
                      : 'لا يوجد طلاب مسجلين حالياً في النظام',
                  style: FontHelper.safeCairo(
                    fontSize: 16,
                    color: const Color(0xFF9CA3AF),
                  ),
                  textAlign: TextAlign.center,
                ),
                if (_searchController.text.isEmpty) ...[
                  const SizedBox(height: 20),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 8,
                    ),
                    decoration: BoxDecoration(
                      gradient: const LinearGradient(
                        colors: [Color(0xFF10B981), Color(0xFF34D399)],
                      ),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Text(
                      'ابدأ بإضافة طلاب جدد',
                      style: FontHelper.safeCairo(
                        color: Colors.white,
                        fontSize: 14,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ],
              ],
            ),
          ),
        ),
      );
    }

    return ListView.builder(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      itemCount: _filteredStudents.length,
      itemBuilder: (context, index) {
        final student = _filteredStudents[index];
        final isSelected = _selectedStudentIds.contains(student.id);

        return Container(
          margin: const EdgeInsets.only(bottom: 12),
          decoration: BoxDecoration(
            color: const Color(0xFF1E293B),
            borderRadius: BorderRadius.circular(16),
            border: Border.all(
              color: isSelected
                  ? const Color(0xFF3B82F6).withOpacity(0.5)
                  : const Color(0xFF475569).withOpacity(0.2),
              width: isSelected ? 1.5 : 1,
            ),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.1),
                blurRadius: 8,
                offset: const Offset(0, 2),
              ),
            ],
          ),
          child: Material(
            color: Colors.transparent,
            child: InkWell(
              borderRadius: BorderRadius.circular(24),
              splashColor: const Color(0xFF3B82F6).withOpacity(0.1),
              highlightColor: const Color(0xFF3B82F6).withOpacity(0.05),
              onTap: () {
                if (_isSelectionMode) {
                  _toggleStudentSelection(student.id);
                } else {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) =>
                          StudentDetailsPage(student: student),
                    ),
                  );
                }
              },
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Row(
                  children: [
                    // Modern Leading (Avatar or Checkbox)
                    _isSelectionMode
                        ? Container(
                            width: 48,
                            height: 48,
                            decoration: BoxDecoration(
                              gradient: isSelected
                                  ? const LinearGradient(
                                      colors: [
                                        Color(0xFF3B82F6),
                                        Color(0xFF8B5CF6),
                                      ],
                                    )
                                  : const LinearGradient(
                                      colors: [
                                        Color(0xFF6B7280),
                                        Color(0xFF9CA3AF),
                                      ],
                                    ),
                              borderRadius: BorderRadius.circular(16),
                              boxShadow: [
                                if (isSelected)
                                  BoxShadow(
                                    color: const Color(
                                      0xFF3B82F6,
                                    ).withOpacity(0.3),
                                    blurRadius: 12,
                                    offset: const Offset(0, 4),
                                  ),
                              ],
                            ),
                            child: Checkbox(
                              value: isSelected,
                              onChanged: (_) =>
                                  _toggleStudentSelection(student.id),
                              activeColor: Colors.transparent,
                              checkColor: Colors.white,
                              side: BorderSide.none,
                            ),
                          )
                        : Container(
                            width: 48,
                            height: 48,
                            decoration: BoxDecoration(
                              gradient: LinearGradient(
                                colors: [AppColors.primary, AppColors.accent],
                                begin: Alignment.topLeft,
                                end: Alignment.bottomRight,
                              ),
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: Center(
                              child: Text(
                                student.name.isNotEmpty
                                    ? student.name[0].toUpperCase()
                                    : 'S',
                                style: FontHelper.safeCairo(
                                  color: Colors.white,
                                  fontWeight: FontWeight.bold,
                                  fontSize: 20,
                                ),
                              ),
                            ),
                          ),

                    const SizedBox(width: 12),

                    // Modern Content
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            student.name,
                            style: FontHelper.safeCairo(
                              fontWeight: FontWeight.bold,
                              fontSize: 16,
                              color: Colors.white,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                          const SizedBox(height: 4),
                          Text(
                            student.email,
                            style: FontHelper.safeCairo(
                              color: const Color(0xFF9CA3AF),
                              fontSize: 13,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                          const SizedBox(height: 8),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 10,
                              vertical: 4,
                            ),
                            decoration: BoxDecoration(
                              color: const Color(0xFF374151),
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: Text(
                              student.track,
                              style: FontHelper.safeCairo(
                                color: Colors.white,
                                fontSize: 12,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),

                    // Modern Trailing (Progress only)
                    if (!_isSelectionMode) ...[
                      const SizedBox(width: 12),
                      Container(
                        width: 48,
                        height: 48,
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            colors: [
                              _getProgressColor(student.progress),
                              _getProgressColor(
                                student.progress,
                              ).withOpacity(0.7),
                            ],
                          ),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Text(
                              '${student.progress.toStringAsFixed(0)}%',
                              style: FontHelper.safeCairo(
                                fontWeight: FontWeight.bold,
                                color: Colors.white,
                                fontSize: 14,
                              ),
                            ),
                            Text(
                              '${student.completedTasks}/${student.totalTasks}',
                              style: FontHelper.safeCairo(
                                fontSize: 9,
                                color: Colors.white.withOpacity(0.8),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _buildInstructorsList() {
    if (_filteredInstructors.isEmpty) {
      return Center(
        child: SingleChildScrollView(
          child: Container(
            margin: const EdgeInsets.all(16),
            padding: const EdgeInsets.all(32),
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [Color(0xFF1E293B), Color(0xFF334155)],
              ),
              borderRadius: BorderRadius.circular(24),
              border: Border.all(
                color: const Color(0xFF475569).withOpacity(0.3),
              ),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.2),
                  blurRadius: 30,
                  offset: const Offset(0, 10),
                ),
              ],
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(
                      colors: [Color(0xFF10B981), Color(0xFF34D399)],
                    ),
                    borderRadius: BorderRadius.circular(20),
                    boxShadow: [
                      BoxShadow(
                        color: const Color(0xFF10B981).withOpacity(0.3),
                        blurRadius: 20,
                        offset: const Offset(0, 8),
                      ),
                    ],
                  ),
                  child: const Icon(
                    Icons.person_outlined,
                    size: 56,
                    color: Colors.white,
                  ),
                ),
                const SizedBox(height: 24),
                Text(
                  _searchController.text.isNotEmpty
                      ? 'لا توجد نتائج بحث'
                      : 'لا يوجد معلمين',
                  style: FontHelper.safeCairo(
                    fontSize: 22,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                ),
                const SizedBox(height: 12),
                Text(
                  _searchController.text.isNotEmpty
                      ? 'جرب البحث بكلمات مختلفة أو قم بتغيير الفلتر'
                      : 'لا يوجد معلمين مسجلين حالياً في النظام',
                  style: FontHelper.safeCairo(
                    fontSize: 16,
                    color: const Color(0xFF9CA3AF),
                  ),
                  textAlign: TextAlign.center,
                ),
                if (_searchController.text.isEmpty) ...[
                  const SizedBox(height: 20),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 8,
                    ),
                    decoration: BoxDecoration(
                      gradient: const LinearGradient(
                        colors: [Color(0xFF3B82F6), Color(0xFF8B5CF6)],
                      ),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Text(
                      'ابدأ بإضافة معلمين جدد',
                      style: FontHelper.safeCairo(
                        color: Colors.white,
                        fontSize: 14,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ],
              ],
            ),
          ),
        ),
      );
    }

    return ListView.builder(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      itemCount: _filteredInstructors.length,
      itemBuilder: (context, index) {
        final instructor = _filteredInstructors[index];
        final instructorId = instructor['id']?.toString() ?? '';
        final isSelected = _selectedInstructorIds.contains(instructorId);

        return Container(
          margin: const EdgeInsets.only(bottom: 12),
          decoration: BoxDecoration(
            color: const Color(0xFF1E293B),
            borderRadius: BorderRadius.circular(16),
            border: Border.all(
              color: isSelected
                  ? const Color(0xFF10B981).withOpacity(0.5)
                  : const Color(0xFF475569).withOpacity(0.2),
              width: isSelected ? 1.5 : 1,
            ),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.1),
                blurRadius: 8,
                offset: const Offset(0, 2),
              ),
            ],
          ),
          child: Material(
            color: Colors.transparent,
            child: InkWell(
              borderRadius: BorderRadius.circular(24),
              splashColor: const Color(0xFF10B981).withOpacity(0.1),
              highlightColor: const Color(0xFF10B981).withOpacity(0.05),
              onTap: _isSelectionMode && instructorId.isNotEmpty
                  ? () => _toggleInstructorSelection(instructorId)
                  : null,
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Row(
                  children: [
                    // Modern Leading (Avatar or Checkbox)
                    _isSelectionMode
                        ? Container(
                            width: 48,
                            height: 48,
                            decoration: BoxDecoration(
                              gradient: isSelected
                                  ? const LinearGradient(
                                      colors: [
                                        Color(0xFF10B981),
                                        Color(0xFF34D399),
                                      ],
                                    )
                                  : const LinearGradient(
                                      colors: [
                                        Color(0xFF6B7280),
                                        Color(0xFF9CA3AF),
                                      ],
                                    ),
                              borderRadius: BorderRadius.circular(16),
                              boxShadow: [
                                if (isSelected)
                                  BoxShadow(
                                    color: const Color(
                                      0xFF10B981,
                                    ).withOpacity(0.3),
                                    blurRadius: 12,
                                    offset: const Offset(0, 4),
                                  ),
                              ],
                            ),
                            child: Checkbox(
                              value: isSelected,
                              onChanged: instructorId.isNotEmpty
                                  ? (_) =>
                                        _toggleInstructorSelection(instructorId)
                                  : null,
                              activeColor: Colors.transparent,
                              checkColor: Colors.white,
                              side: BorderSide.none,
                            ),
                          )
                        : Container(
                            width: 48,
                            height: 48,
                            decoration: BoxDecoration(
                              gradient: const LinearGradient(
                                colors: [Color(0xFF10B981), Color(0xFF34D399)],
                                begin: Alignment.topLeft,
                                end: Alignment.bottomRight,
                              ),
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: Center(
                              child: Text(
                                instructor['name']?.isNotEmpty == true
                                    ? instructor['name'][0].toUpperCase()
                                    : 'I',
                                style: FontHelper.safeCairo(
                                  color: Colors.white,
                                  fontWeight: FontWeight.bold,
                                  fontSize: 20,
                                ),
                              ),
                            ),
                          ),

                    const SizedBox(width: 12),

                    // Modern Content
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            instructor['name'] ?? 'غير محدد',
                            style: FontHelper.safeCairo(
                              fontWeight: FontWeight.bold,
                              fontSize: 16,
                              color: Colors.white,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                          const SizedBox(height: 4),
                          Text(
                            '@${instructor['username'] ?? 'غير محدد'}',
                            style: FontHelper.safeCairo(
                              color: const Color(0xFF9CA3AF),
                              fontSize: 13,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                          const SizedBox(height: 8),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 10,
                              vertical: 4,
                            ),
                            decoration: BoxDecoration(
                              color: const Color(0xFF374151),
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: Text(
                              instructor['track_name'] ?? 'غير محدد',
                              style: FontHelper.safeCairo(
                                color: Colors.white,
                                fontSize: 12,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),

                    // Modern Trailing (Status Icon)
                    if (!_isSelectionMode) ...[
                      const SizedBox(width: 12),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 6,
                        ),
                        decoration: BoxDecoration(
                          color: const Color(0xFF10B981).withOpacity(0.2),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Text(
                          'نشط',
                          style: FontHelper.safeCairo(
                            color: const Color(0xFF10B981),
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}
