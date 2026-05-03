import 'package:ahv_data_center_ui/models/assessment.dart';
import 'package:ahv_data_center_ui/services/remote_services,.dart';
import 'package:flutter/material.dart';

class KingTable extends StatefulWidget {
  final List<Assessment> initialData;
  final int totalRecords;

  const KingTable({
    super.key,
    required this.initialData,
    required this.totalRecords,
  });

  @override
  State<KingTable> createState() => _KingTableState();
}

class _KingTableState extends State<KingTable> {
  late KingDataSource _source;

  @override
  void initState() {
    super.initState();
    _source = KingDataSource(context, widget.totalRecords, widget.initialData);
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
                colors: [Colors.blueAccent, Colors.blue.shade700],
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
                    Icons.assessment,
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
                        "Kingdom Assessment Records",
                        style: TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                          color: Colors.white,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        "Total Records: ${widget.totalRecords}",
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
                columnSpacing: 20,
                horizontalMargin: 16,
                showFirstLastButtons: true,
                headingRowColor: MaterialStateProperty.all(
                  Colors.blueAccent.withOpacity(0.1),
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
    "Assessment ID",
    "Assessment Code",
    "Assessment Date",
    "Assessment Results",
    "Interview Results",
    "Pass/Fail",
    "Unique Code",
    "Serving Group",
  ];

  return labels
      .map(
        (label) => DataColumn(
          label: Text(
            label,
            style: const TextStyle(
              fontWeight: FontWeight.w600,
              fontSize: 13,
              color: Colors.blueAccent,
            ),
          ),
        ),
      )
      .toList();
}

class KingDataSource extends DataTableSource {
  final List<Assessment?> _data = [];
  int _totalCount = 0;
  bool _isLoading = false;
  final BuildContext context;

  KingDataSource(this.context, int totalCount, List<Assessment> initialData) {
    _totalCount = totalCount;
    _data.addAll(List.generate(_totalCount, (index) => null));

    for (int i = 0; i < initialData.length; i++) {
      _data[i] = initialData[i];
    }
  }

  @override
  DataRow? getRow(int index) {
    if (index >= _data.length) return null;

    final assessment = _data[index];

    if (assessment == null) {
      _fetchPage(index);
      return DataRow.byIndex(
        index: index,
        color: MaterialStateProperty.all(Colors.grey.shade50),
        cells: List.generate(
          11,
          (i) => DataCell(
            Center(
              child: SizedBox(
                width: 24,
                height: 24,
                child: CircularProgressIndicator(
                  strokeWidth: 2,
                  valueColor: AlwaysStoppedAnimation<Color>(
                    Colors.blueAccent.shade100,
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
        _buildDataCell(assessment.name),
        _buildDataCell(assessment.surname),
        _buildDataCell(assessment.membershipNumber),
        _buildDataCell(assessment.assessmentId),
        _buildDataCell(assessment.assessmentCode),
        _buildDataCell(assessment.assessmentDate),
        _buildDataCell(assessment.assessmentResult.toString(), isNumeric: true),
        _buildDataCell(assessment.interviewResult),
        _buildStatusCell(assessment.passFail),
        _buildDataCell(assessment.uniqueCode),
        _buildDataCell(assessment.servingGroup),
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

  DataCell _buildStatusCell(String status) {
    final isPass = status.toUpperCase() == 'PASS';
    return DataCell(
      Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
        decoration: BoxDecoration(
          color: isPass ? Colors.green.shade100 : Colors.red.shade100,
          borderRadius: BorderRadius.circular(6),
        ),
        child: Text(
          status,
          style: TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.w600,
            color: isPass ? Colors.green.shade700 : Colors.red.shade700,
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
      final response = await RemoteServices().getAssessments(page: page);

      if (response != null) {
        List<dynamic> dataList = response['data'];
        List<Assessment> newItems = dataList
            .map((json) => Assessment.fromJson(json))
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
