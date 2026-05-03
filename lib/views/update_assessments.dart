import 'package:ahv_data_center_ui/models/assessment.dart';
import 'package:ahv_data_center_ui/services/remote_services,.dart';
import 'package:flutter/material.dart';

class UpdateAssessments extends StatefulWidget {
  const UpdateAssessments({super.key});

  @override
  State<UpdateAssessments> createState() => _UpdateAssessmentsState();
}

class _UpdateAssessmentsState extends State<UpdateAssessments> {
  final _formKey = GlobalKey<FormState>();
  final _assessmentResultsController = TextEditingController();
  final _interviewResultsController = TextEditingController();
  final _membershipNumberController = TextEditingController();

  bool isStartVisible = true;
  bool isResultVisible = false;
  bool isNextVisible = false;
  bool isLoading = false;

  Assessment? selectRecord;
  List<Assessment>? foundSelectRecords = [];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        elevation: 0,
        backgroundColor: Colors.purpleAccent,
        leading: IconButton(
          onPressed: () {
            Navigator.popAndPushNamed(context, '/');
          },
          icon: const Icon(Icons.arrow_back),
          tooltip: 'Back to Home',
        ),
        title: const Text(
          'Update Assessment Results',
          style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
        ),
        centerTitle: true,
      ),
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [Colors.purple.shade50, Colors.white],
          ),
        ),
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Form(
            key: _formKey,
            child: Column(
              children: [
                _buildUpdateSection(),
                _buildFirstSection(),
                _buildSearchResults(),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildFirstSection() {
    return Visibility(
      visible: isStartVisible,
      child: Column(
        children: [
          Card(
            elevation: 4,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
            child: Padding(
              padding: const EdgeInsets.all(24.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Search Assessment',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: Colors.black87,
                    ),
                  ),
                  const SizedBox(height: 16),
                  TextFormField(
                    controller: _membershipNumberController,
                    decoration: InputDecoration(
                      labelText: 'Membership Number',
                      prefixIcon: const Icon(Icons.badge),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(8),
                      ),
                      focusedBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(8),
                        borderSide: const BorderSide(
                          color: Colors.purpleAccent,
                          width: 2,
                        ),
                      ),
                    ),
                    validator: (value) {
                      if (value == null || value.isEmpty) {
                        return 'Please enter a membership number';
                      }
                      return null;
                    },
                  ),
                  const SizedBox(height: 20),
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton.icon(
                      onPressed: isLoading ? null : _searchAssessment,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.purpleAccent,
                        padding: const EdgeInsets.symmetric(vertical: 14),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(8),
                        ),
                      ),
                      icon: isLoading
                          ? const SizedBox(
                              width: 20,
                              height: 20,
                              child: CircularProgressIndicator(
                                strokeWidth: 2,
                                valueColor: AlwaysStoppedAnimation<Color>(
                                  Colors.white,
                                ),
                              ),
                            )
                          : const Icon(Icons.search),
                      label: Text(
                        isLoading ? 'Searching...' : 'Search',
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 24),
        ],
      ),
    );
  }

  Widget _buildSearchResults() {
    return Expanded(
      child: Visibility(
        visible: isResultVisible,
        child: foundSelectRecords == null
            ? const Center(
                child: CircularProgressIndicator(
                  valueColor: AlwaysStoppedAnimation<Color>(
                    Colors.purpleAccent,
                  ),
                ),
              )
            : foundSelectRecords!.isEmpty
            ? Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(
                      Icons.search_off,
                      size: 64,
                      color: Colors.grey.shade300,
                    ),
                    const SizedBox(height: 16),
                    Text(
                      'No records found',
                      style: TextStyle(
                        fontSize: 16,
                        color: Colors.grey.shade600,
                      ),
                    ),
                  ],
                ),
              )
            : ListView.builder(
                itemCount: foundSelectRecords!.length,
                itemBuilder: (context, index) {
                  final record = foundSelectRecords![index];
                  return Padding(
                    padding: const EdgeInsets.only(bottom: 12.0),
                    child: Card(
                      elevation: 2,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: ListTile(
                        onTap: () => _selectRecord(record),
                        leading: Container(
                          padding: const EdgeInsets.all(8),
                          decoration: BoxDecoration(
                            color: Colors.purpleAccent.withOpacity(0.1),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: const Icon(
                            Icons.person,
                            color: Colors.purpleAccent,
                          ),
                        ),
                        title: Text(
                          '${record.name} ${record.surname}',
                          style: const TextStyle(
                            fontWeight: FontWeight.w600,
                            fontSize: 14,
                          ),
                        ),
                        subtitle: Text(
                          'Membership: ${record.membershipNumber}',
                          style: TextStyle(
                            color: Colors.grey.shade600,
                            fontSize: 12,
                          ),
                        ),
                        trailing: const Icon(
                          Icons.arrow_forward_ios,
                          size: 16,
                          color: Colors.purpleAccent,
                        ),
                      ),
                    ),
                  );
                },
              ),
      ),
    );
  }

  Widget _buildUpdateSection() {
    if (selectRecord == null) {
      return const SizedBox.shrink();
    }

    return Visibility(
      visible: isNextVisible,
      child: SingleChildScrollView(
        child: Column(
          children: [
            // Record Info Card
            Card(
              elevation: 4,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
              child: Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(12),
                  gradient: LinearGradient(
                    colors: [
                      Colors.purpleAccent.withOpacity(0.1),
                      Colors.white,
                    ],
                  ),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Member Information',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                        color: Colors.black87,
                      ),
                    ),
                    const SizedBox(height: 16),
                    _buildInfoRow(
                      'Name',
                      selectRecord!.name,
                      'Surname',
                      selectRecord!.surname,
                    ),
                    const SizedBox(height: 12),
                    _buildInfoRow(
                      'Membership',
                      selectRecord!.membershipNumber,
                      'Unique Code',
                      selectRecord!.uniqueCode,
                    ),
                    const SizedBox(height: 12),
                    _buildInfoRow(
                      'Serving Group',
                      selectRecord!.servingGroup,
                      'Current Results',
                      selectRecord!.assessmentResult.toString(),
                    ),
                    const SizedBox(height: 12),
                    _buildInfoRow(
                      'Interview Result',
                      selectRecord!.interviewResult,
                      'Pass/Fail',
                      selectRecord!.passFail,
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 24),

            // Update Form
            Card(
              elevation: 4,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
              child: Padding(
                padding: const EdgeInsets.all(20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Update Assessment',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                        color: Colors.black87,
                      ),
                    ),
                    const SizedBox(height: 16),
                    TextFormField(
                      controller: _assessmentResultsController,
                      decoration: InputDecoration(
                        labelText: 'Assessment Result',
                        prefixIcon: const Icon(Icons.score),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(8),
                        ),
                        focusedBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(8),
                          borderSide: const BorderSide(
                            color: Colors.purpleAccent,
                            width: 2,
                          ),
                        ),
                      ),
                      keyboardType: TextInputType.number,
                      validator: (value) {
                        if (value != null && value.isNotEmpty) {
                          try {
                            int.parse(value);
                          } catch (e) {
                            return 'Please enter a valid integer';
                          }
                        }
                        return null;
                      },
                    ),
                    const SizedBox(height: 16),
                    TextFormField(
                      controller: _interviewResultsController,
                      decoration: InputDecoration(
                        labelText: 'Interview Result (PASS/FAIL)',
                        prefixIcon: const Icon(Icons.check_circle),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(8),
                        ),
                        focusedBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(8),
                          borderSide: const BorderSide(
                            color: Colors.purpleAccent,
                            width: 2,
                          ),
                        ),
                      ),
                      validator: (value) {
                        if (value != null && value.isNotEmpty) {
                          if (!['PASS', 'FAIL'].contains(value.toUpperCase())) {
                            return 'Please enter PASS or FAIL';
                          }
                        }
                        return null;
                      },
                    ),
                    const SizedBox(height: 24),
                    Row(
                      children: [
                        Expanded(
                          child: ElevatedButton.icon(
                            onPressed: _goBack,
                            style: ElevatedButton.styleFrom(
                              backgroundColor: Colors.grey.shade300,
                              padding: const EdgeInsets.symmetric(vertical: 12),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(8),
                              ),
                            ),
                            icon: const Icon(Icons.arrow_back),
                            label: const Text(
                              'Back',
                              style: TextStyle(
                                color: Colors.black87,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: ElevatedButton.icon(
                            onPressed: _submitUpdate,
                            style: ElevatedButton.styleFrom(
                              backgroundColor: Colors.purpleAccent,
                              padding: const EdgeInsets.symmetric(vertical: 12),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(8),
                              ),
                            ),
                            icon: const Icon(Icons.save),
                            label: const Text(
                              'Submit',
                              style: TextStyle(fontWeight: FontWeight.w600),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildInfoRow(
    String label1,
    String value1,
    String label2,
    String value2,
  ) {
    return Row(
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label1,
                style: const TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  color: Colors.grey,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                value1,
                style: const TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                  color: Colors.black87,
                ),
              ),
            ],
          ),
        ),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label2,
                style: const TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  color: Colors.grey,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                value2,
                style: const TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                  color: Colors.black87,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Future<void> _searchAssessment() async {
    if (_formKey.currentState?.validate() != true) return;

    setState(() => isLoading = true);

    try {
      final membership = _membershipNumberController.text;
      final result = await RemoteServices().getAssessemnt(membership);

      setState(() {
        foundSelectRecords = result;
        isLoading = false;

        if (foundSelectRecords!.isNotEmpty) {
          isStartVisible = false;
          isResultVisible = true;
          _membershipNumberController.clear();
          _showSuccessSnackbar('Successfully found user data!');
        } else {
          _showErrorSnackbar('No records found for this membership number');
        }
      });
    } catch (e) {
      setState(() => isLoading = false);
      _showErrorSnackbar('Error searching: $e');
    }
  }

  void _selectRecord(Assessment record) {
    setState(() {
      selectRecord = record;
      foundSelectRecords!.clear();
      isNextVisible = true;
      isResultVisible = false;
    });
  }

  void _goBack() {
    setState(() {
      isNextVisible = false;
      isResultVisible = false;
      isStartVisible = true;
      selectRecord = null;
      _interviewResultsController.clear();
      _assessmentResultsController.clear();
    });
  }

  void _submitUpdate() async {
    if (_formKey.currentState?.validate() != true) {
      _showErrorSnackbar("Failed to update the record");
      return;
    }

    final assessmentResult = _assessmentResultsController.text;
    final interviewResult = _interviewResultsController.text;

    if (assessmentResult.isEmpty && interviewResult.isEmpty) {
      _showErrorSnackbar('Please add values to update');
      return;
    }

    Map<String, dynamic> data = {
      'assessment_results': int.parse(assessmentResult),
      'interview_results': interviewResult,
    };

    final response = await RemoteServices().updateResults(
      selectRecord!.membershipNumber,
      data,
    );

    if (response != null) {
      _showSuccessSnackbar(response['message']);
      _goBack();
    } else {
      _showErrorSnackbar('Failed to update record');
    }
  }

  void _showSuccessSnackbar(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: Colors.green,
        duration: const Duration(seconds: 2),
      ),
    );
  }

  void _showErrorSnackbar(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: Colors.red,
        duration: const Duration(seconds: 3),
      ),
    );
  }

  @override
  void dispose() {
    _assessmentResultsController.dispose();
    _interviewResultsController.dispose();
    _membershipNumberController.dispose();
    super.dispose();
  }
}
