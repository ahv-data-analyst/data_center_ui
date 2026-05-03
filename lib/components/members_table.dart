import 'package:ahv_data_center_ui/models/member.dart';
import 'package:ahv_data_center_ui/services/remote_services,.dart';
import 'package:flutter/material.dart';

class MembersTable extends StatefulWidget {
  final List<Member> initialData;
  final int totalRecords;

  const MembersTable({
    super.key,
    required this.initialData,
    required this.totalRecords,
  });

  @override
  State<MembersTable> createState() => _MembersTableState();
}

class _MembersTableState extends State<MembersTable> {
  late MemberDataSource _source;

  @override
  void initState() {
    super.initState();
    _source = MemberDataSource(
      context,
      widget.totalRecords,
      widget.initialData,
    );
  }

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header Section
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [Colors.greenAccent.shade700, Colors.green.shade700],
              ),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: Colors.white.withOpacity(0.2),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: const Icon(
                    Icons.people,
                    color: Colors.white,
                    size: 28,
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        "Member Records",
                        style: TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                          color: Colors.white,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        "Total Members: ${widget.totalRecords}",
                        style: TextStyle(
                          fontSize: 12,
                          color: Colors.white.withOpacity(0.8),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),

          // Table Section
          Container(
            decoration: BoxDecoration(
              border: Border.all(color: Colors.grey.shade200),
              borderRadius: BorderRadius.circular(12),
              boxShadow: [
                BoxShadow(
                  color: Colors.grey.withOpacity(0.1),
                  blurRadius: 8,
                  offset: const Offset(0, 2),
                ),
              ],
            ),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(12),
              child: PaginatedDataTable(
                header: null,
                rowsPerPage: 25,
                availableRowsPerPage: const [10, 25, 50, 100],
                columnSpacing: 18,
                horizontalMargin: 16,
                showFirstLastButtons: true,
                headingRowColor: MaterialStateProperty.all(
                  Colors.greenAccent.shade700.withOpacity(0.1),
                ),
                headingRowHeight: 56,
                dataRowHeight: 56,
                columns: _buildColumns(),
                source: _source,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

List<DataColumn> _buildColumns() {
  const labels = [
    "Name",
    "Surname",
    "Membership №",
    "Serving Group",
    "Cell Number",
    "Date Of Birth",
    "ID",
    "Province",
    "Country",
    "Branch",
    "Year of Arrival",
    "Gender",
  ];

  return labels
      .map(
        (label) => DataColumn(
          label: Text(
            label,
            style: const TextStyle(
              fontWeight: FontWeight.w600,
              fontSize: 13,
              color: Color(0xFF2E7D32),
            ),
          ),
        ),
      )
      .toList();
}

class MemberDataSource extends DataTableSource {
  final List<Member?> _data = [];
  int _totalCount = 0;
  bool _isLoading = false;
  final BuildContext context;

  MemberDataSource(this.context, int totalCount, List<Member> initialData) {
    _totalCount = totalCount;
    _data.addAll(List.generate(_totalCount, (index) => null));

    for (int i = 0; i < initialData.length; i++) {
      _data[i] = initialData[i];
    }
  }

  @override
  DataRow? getRow(int index) {
    if (index >= _data.length) return null;

    final member = _data[index];

    if (member == null) {
      _fetchPage(index);
      return DataRow.byIndex(
        index: index,
        color: MaterialStateProperty.all(Colors.grey.shade50),
        cells: List.generate(
          12,
          (i) => DataCell(
            Center(
              child: SizedBox(
                width: 24,
                height: 24,
                child: CircularProgressIndicator(
                  strokeWidth: 2,
                  valueColor: AlwaysStoppedAnimation<Color>(
                    Colors.green.shade300,
                  ),
                ),
              ),
            ),
          ),
        ),
      );
    }

    return DataRow.byIndex(
      index: index,
      color: MaterialStateProperty.all(
        index.isEven ? Colors.white : Colors.grey.shade50,
      ),
      cells: [
        _buildDataCell(member.name),
        _buildDataCell(member.surname),
        _buildDataCell(member.trshMembershipNumber),
        _buildDataCell(member.servingGroup),
        _buildDataCell(member.assessmentCode),
        _buildDataCell(member.birthOfDate),
        _buildDataCell(member.id.toString(), isNumeric: true),
        _buildDataCell(member.province),
        _buildDataCell(member.countryOfAttendance),
        _buildDataCell(member.branch),
        _buildDataCell(member.yearOfArrival),
        _buildGenderCell(member.gender),
      ],
    );
  }

  DataCell _buildDataCell(String text, {bool isNumeric = false}) {
    return DataCell(
      Text(
        text,
        style: TextStyle(
          fontSize: 12,
          color: Colors.grey.shade800,
          fontWeight: isNumeric ? FontWeight.w600 : FontWeight.w400,
        ),
        overflow: TextOverflow.ellipsis,
      ),
    );
  }

  DataCell _buildGenderCell(String gender) {
    final isMale = gender.toUpperCase().startsWith('M');
    return DataCell(
      Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
        decoration: BoxDecoration(
          color: isMale ? Colors.blue.shade100 : Colors.pink.shade100,
          borderRadius: BorderRadius.circular(6),
        ),
        child: Text(
          gender,
          style: TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.w600,
            color: isMale ? Colors.blue.shade700 : Colors.pink.shade700,
          ),
        ),
      ),
    );
  }

  Future<void> _fetchPage(int index) async {
    if (_isLoading) return;
    _isLoading = true;

    int page = (index ~/ 50) + 1;

    try {
      final response = await RemoteServices().getMembers(page: page);

      if (response != null) {
        List<dynamic> dataList = response['data'];
        List<Member> newItems = dataList
            .map((json) => Member.fromJson(json))
            .toList();
        int start = (page - 1) * 50;

        for (int i = 0; i < newItems.length; i++) {
          if (start + i < _data.length) {
            _data[start + i] = newItems[i];
          }
        }
        notifyListeners();
      }
    } catch (e) {
      print('Error fetching page: $e');
    } finally {
      _isLoading = false;
    }
  }

  @override
  bool get isRowCountApproximate => false;

  @override
  int get rowCount => _data.length;

  @override
  int get selectedRowCount => 0;
}
