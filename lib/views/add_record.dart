import 'package:ahv_data_center_ui/components/code_picker_widget.dart';
import 'package:ahv_data_center_ui/components/date_picker_widget.dart';
import 'package:ahv_data_center_ui/components/input_box.dart';
import 'package:ahv_data_center_ui/services/remote_services,.dart';
import 'package:flutter/material.dart';

class AddRecord extends StatefulWidget {
  const AddRecord({super.key});

  @override
  State<AddRecord> createState() => _AddRecordState();
}

class _AddRecordState extends State<AddRecord> {
  final _formKey = GlobalKey<FormState>();
  int _selectedTable = 0; // 0: Members, 1: Institution, 2: Kingdom
  late final TextEditingController _nameController;
  late final TextEditingController _surnameController;
  late final TextEditingController _membershipController;
  late final TextEditingController _servingGroupController;
  late final TextEditingController _cellNumberController;
  late final TextEditingController _provinceController;
  late final TextEditingController _countryController;
  late final TextEditingController _branchController;
  late final TextEditingController _genderController;
  String _dateOfBirth = '';
  late final TextEditingController _yearOfArrival;
  String _selectedCode = '';
  String _assessmentDate = '';
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController();
    _surnameController = TextEditingController();
    _membershipController = TextEditingController();
    _servingGroupController = TextEditingController();
    _cellNumberController = TextEditingController();
    _provinceController = TextEditingController();
    _countryController = TextEditingController();
    _branchController = TextEditingController();
    _genderController = TextEditingController();
    _yearOfArrival = TextEditingController();
  }

  @override
  void dispose() {
    _nameController.dispose();
    _surnameController.dispose();
    _membershipController.dispose();
    _servingGroupController.dispose();
    _cellNumberController.dispose();
    _provinceController.dispose();
    _countryController.dispose();
    _branchController.dispose();
    _genderController.dispose();
    _yearOfArrival.dispose();
    super.dispose();
  }

  Future<void> _submitRecord() async {
    if (_formKey.currentState?.validate() != true) return;

    setState(() => _isLoading = true);

    try {
      final data = {
        'name': _nameController.text,
        'surname': _surnameController.text,
        'membership_number': _membershipController.text,
        'serving_group': _servingGroupController.text,
        'cell_number': _cellNumberController.text,
        'date_of_birth': _dateOfBirth,
        'province': _provinceController.text,
        'country': _countryController.text,
        'branch': _branchController.text,
        'year_of_arrival': _yearOfArrival.text,
        'gender': _genderController.text,
        'assessment_code': _selectedCode,
        'assessment_date': _assessmentDate,
      };

      final result = await RemoteServices().addMember(data);

      if (result != null) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Record added successfully!'),
            backgroundColor: Colors.limeAccent,
            duration: Duration(seconds: 2),
          ),
        );
        _resetForm();
      } else {
        _showErrorSnackbar(result.toString());
      }
    } catch (e) {
      _showErrorSnackbar('Failed to add record');
    } finally {
      setState(() => _isLoading = false);
    }
  }

  void _showErrorSnackbar(String error) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(error),
        backgroundColor: Colors.red,
        duration: Duration(seconds: 2),
      ),
    );
  }

  bool isValidMembershipNumber(String number) {
    final regex = RegExp(r'^[A-Z]{2} - \d{4} - \d{5}$');
    return regex.hasMatch(number);
  }

  String _formatDate(DateTime date) {
    return '${date.day.toString().padLeft(2, '0')}/${date.month.toString().padLeft(2, '0')}/${date.year}';
  }

  void _resetForm() {
    setState(() {
      _nameController.clear();
      _surnameController.clear();
      _cellNumberController.clear();
      _countryController.clear();
      _provinceController.clear();
      _branchController.clear();
      _servingGroupController.clear();
      _membershipController.clear();

      // Reset date & code state
      _dateOfBirth = '';
      _assessmentDate = '';
      _yearOfArrival.clear();
      _selectedCode = '';

      // Reset form validation
      _formKey.currentState?.reset();

      // Reset table selection
      _selectedTable = 0;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        elevation: 0,
        backgroundColor: Colors.limeAccent,
        leading: IconButton(
          onPressed: () {
            Navigator.popAndPushNamed(context, '/');
          },
          icon: const Icon(Icons.arrow_back, color: Colors.black87),
          tooltip: 'Back to Home',
        ),
        title: const Text(
          'Add New Record',
          style: TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.bold,
            color: Colors.black87,
          ),
        ),
        centerTitle: true,
      ),
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [Colors.lime.shade50, Colors.white],
          ),
        ),
        child: SingleChildScrollView(
          child: Column(
            children: [
              _buildTableSelector(),
              _buildMembersForm(),
              // _selectedTable == 0
              //     ? _buildMembersForm()
              //     : _selectedTable == 1
              //     ? _buildInstitutionForm()
              //     : _buildKingdomForm(),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildTableSelector() {
    return Container(
      padding: const EdgeInsets.all(16),
      margin: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [Colors.limeAccent, Colors.lime.shade700],
        ),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Select Table',
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.bold,
              color: Colors.black87,
            ),
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(
                child: _buildTableButton(
                  label: 'Members',
                  icon: Icons.people,
                  index: 0,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildTableButton({
    required String label,
    required IconData icon,
    required int index,
  }) {
    final isSelected = _selectedTable == index;
    return GestureDetector(
      onTap: () => setState(() => _selectedTable = index),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 300),
        padding: const EdgeInsets.symmetric(vertical: 12),
        decoration: BoxDecoration(
          color: isSelected ? Colors.white : Colors.white.withOpacity(0.2),
          borderRadius: BorderRadius.circular(8),
          border: Border.all(
            color: isSelected ? Colors.limeAccent : Colors.white30,
            width: 2,
          ),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              icon,
              color: isSelected ? Colors.limeAccent : Colors.white,
              size: 24,
            ),
            const SizedBox(height: 4),
            Text(
              label,
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w600,
                color: isSelected ? Colors.limeAccent : Colors.white,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildMembersForm() {
    return Padding(
      padding: const EdgeInsets.all(16.0),
      child: Form(
        key: _formKey,
        child: Column(
          children: [
            _buildFormCard(
              title: 'Personal Information',
              icon: Icons.person,
              children: [
                InputBox(
                  controller: _nameController,
                  text: 'Name',
                  validator: (p0) {
                    if (p0 == null || p0.isEmpty) {
                      return 'Please enter a name';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 16),
                InputBox(
                  controller: _surnameController,
                  text: 'Surname',
                  validator: (p0) {
                    if (p0 == null || p0.isEmpty) {
                      return 'Please enter surname';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 16),
                DatePickerWidget(
                  label: 'Date of Birth',
                  onDateSelected: (p0) {
                    _dateOfBirth = _formatDate(p0);
                  },
                ),
                const SizedBox(height: 16),
                InputBox(
                  controller: _genderController,
                  text: 'Gender',
                  validator: (p0) {
                    if (p0 == null || p0.isEmpty) {
                      return 'Please enter Gender';
                    }
                    return null;
                  },
                ),
              ],
            ),
            const SizedBox(height: 20),
            _buildFormCard(
              title: 'Location Information',
              icon: Icons.location_on,
              children: [
                InputBox(
                  controller: _countryController,
                  text: 'Country',
                  validator: (p0) {
                    if (p0 == null || p0.isEmpty) {
                      return 'Please enter Country';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 16),
                InputBox(
                  controller: _provinceController,
                  text: 'Province',
                  validator: (p0) {
                    if (p0 == null || p0.isEmpty) {
                      return 'Please enter Province';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 16),
                InputBox(
                  controller: _branchController,
                  text: 'Branch',
                  validator: (p0) {
                    if (p0 == null || p0.isEmpty) {
                      return 'Please enter Branch';
                    }
                    return null;
                  },
                ),
              ],
            ),
            const SizedBox(height: 20),
            _buildFormCard(
              title: 'Contact & Organization',
              icon: Icons.contact_mail,
              children: [
                InputBox(
                  controller: _cellNumberController,
                  text: 'Cell Number',
                  validator: (p0) {
                    if (p0 == null || p0.isEmpty) {
                      return 'Please enter Cell Number';
                    } else if (p0.length < 10) {
                      return 'Please enter a 10 digit number';
                    } else if (int.tryParse(p0) == null) {
                      return 'Please enter cell as a number not text';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 16),
                InputBox(
                  controller: _servingGroupController,
                  text: 'Serving Group',
                  validator: (p0) {
                    if (p0 == null || p0.isEmpty) {
                      return 'Please enter Serving Group';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 16),
                InputBox(
                  controller: _yearOfArrival,
                  text: 'Arrival Year',
                  validator: (p0) {
                    if (p0 == null || p0.isEmpty) {
                      return 'Please enter Arrival Year';
                    } else if (p0.length != 4) {
                      return 'Please enter a valid year';
                    } else if (int.tryParse(p0) == null) {
                      return 'Please enter year as a number not text';
                    }
                    return null;
                  },
                ),
              ],
            ),
            const SizedBox(height: 20),
            _buildFormCard(
              title: 'Membership Information',
              icon: Icons.card_membership,
              children: [
                InputBox(
                  controller: _membershipController,
                  text: 'Membership Number',
                  validator: (p0) {
                    if (p0 == null || p0.isEmpty) {
                      return 'Please enter Membership Number';
                    }

                    if (!isValidMembershipNumber(p0)) {
                      return 'Invalid format. Should be: GP - 0000 - 00000';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 16),
                CodePickerWidget(
                  label: 'Assessment Code',
                  onCodeSelected: (code) {
                    setState(() => _selectedCode = code);
                  },
                ),
                const SizedBox(height: 16),
                DatePickerWidget(
                  label: 'Assessment Date',
                  onDateSelected: (p0) {
                    setState(() {
                      _assessmentDate = _formatDate(p0);
                    });
                  },
                ),
              ],
            ),
            const SizedBox(height: 24),
            _buildSubmitButton(),
            const SizedBox(height: 24),
          ],
        ),
      ),
    );
  }

  Widget _buildFormCard({
    required String title,
    required IconData icon,
    required List<Widget> children,
  }) {
    return Card(
      elevation: 4,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(12),
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [Colors.white, Colors.lime.shade50],
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: Colors.limeAccent.withOpacity(0.2),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Icon(icon, color: Colors.limeAccent, size: 20),
                ),
                const SizedBox(width: 12),
                Text(
                  title,
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: Colors.black87,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            ...children,
          ],
        ),
      ),
    );
  }

  Widget _buildSubmitButton() {
    return Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.limeAccent.withOpacity(0.4),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: _isLoading
          ? CircularProgressIndicator()
          : ElevatedButton.icon(
              onPressed: () async {
                if (_formKey.currentState?.validate() == true) {
                  await _submitRecord();
                }
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.limeAccent,
                padding: const EdgeInsets.symmetric(
                  horizontal: 48,
                  vertical: 16,
                ),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              icon: const Icon(Icons.save, size: 20, color: Colors.black87),
              label: const Text(
                'Submit Record',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                  color: Colors.black87,
                ),
              ),
            ),
    );
  }
}
