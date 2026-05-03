import 'package:flutter/material.dart';

class CodePickerWidget extends StatefulWidget {
  const CodePickerWidget({
    super.key,
    required this.label,
    this.onCodeSelected,
    this.initialCode,
    this.icon = Icons.code,
  });

  final String label;
  final Function(String)? onCodeSelected;
  final String? initialCode;
  final IconData icon;

  @override
  State<CodePickerWidget> createState() => _CodePickerWidgetState();
}

class _CodePickerWidgetState extends State<CodePickerWidget> {
  late String _selectedCode;
  late TextEditingController _codeController;
  late FocusNode _focusNode;
  bool _isFocused = false;

  final List<String> _codes = [
    'TSHK - 01',
    'TSHK - 02',
    'TSHK - 03',
    'TSHK - 04',
    'TSHK - 05',
  ];

  @override
  void initState() {
    super.initState();
    _selectedCode = widget.initialCode ?? _codes.first;
    _codeController = TextEditingController(text: _selectedCode);
    _focusNode = FocusNode();
    _focusNode.addListener(_handleFocusChange);
  }

  void _handleFocusChange() {
    setState(() {
      _isFocused = _focusNode.hasFocus;
    });
  }

  void _selectCode(String code) {
    setState(() {
      _selectedCode = code;
      _codeController.text = code;
    });
    widget.onCodeSelected?.call(code);
    Navigator.pop(context);
  }

  void _showCodePicker() {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) => Container(
        decoration: const BoxDecoration(
          borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // Header
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [Colors.blueAccent, Colors.blue.shade700],
                ),
                borderRadius: const BorderRadius.vertical(
                  top: Radius.circular(20),
                ),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text(
                    'Select Code',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                  ),
                  IconButton(
                    icon: const Icon(Icons.close, color: Colors.white),
                    onPressed: () => Navigator.pop(context),
                  ),
                ],
              ),
            ),
            // Code list
            Expanded(
              child: ListView.builder(
                padding: const EdgeInsets.symmetric(vertical: 8),
                itemCount: _codes.length,
                itemBuilder: (context, index) {
                  final code = _codes[index];
                  final isSelected = code == _selectedCode;
                  return Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 6,
                    ),
                    child: Container(
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(
                          color: isSelected
                              ? Colors.blueAccent
                              : Colors.grey.shade200,
                          width: isSelected ? 2 : 1.5,
                        ),
                        color: isSelected
                            ? Colors.blueAccent.withOpacity(0.1)
                            : Colors.white,
                      ),
                      child: ListTile(
                        onTap: () => _selectCode(code),
                        leading: Container(
                          padding: const EdgeInsets.all(8),
                          decoration: BoxDecoration(
                            color: isSelected
                                ? Colors.blueAccent
                                : Colors.grey.shade200,
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Icon(
                            Icons.code,
                            color: isSelected ? Colors.white : Colors.grey,
                            size: 20,
                          ),
                        ),
                        title: Text(
                          code,
                          style: TextStyle(
                            fontSize: 14,
                            fontWeight: isSelected
                                ? FontWeight.w700
                                : FontWeight.w600,
                            color: isSelected
                                ? Colors.blueAccent
                                : Colors.black87,
                          ),
                        ),
                        trailing: isSelected
                            ? const Icon(
                                Icons.check_circle,
                                color: Colors.blueAccent,
                              )
                            : null,
                      ),
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedContainer(
      duration: const Duration(milliseconds: 300),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: _isFocused
                ? Colors.blueAccent.withOpacity(0.3)
                : Colors.grey.withOpacity(0.1),
            blurRadius: _isFocused ? 12 : 6,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: TextField(
        controller: _codeController,
        focusNode: _focusNode,
        readOnly: true,
        onTap: _showCodePicker,
        decoration: InputDecoration(
          labelText: widget.label,
          labelStyle: TextStyle(
            color: _isFocused ? Colors.blueAccent : Colors.grey.shade600,
            fontWeight: FontWeight.w600,
            fontSize: 13,
          ),
          hintText: 'Select a code',
          hintStyle: TextStyle(color: Colors.grey.shade400, fontSize: 13),
          prefixIcon: Icon(
            widget.icon,
            color: _isFocused ? Colors.blueAccent : Colors.grey.shade400,
          ),
          suffixIcon: Icon(
            Icons.arrow_drop_down,
            color: _isFocused ? Colors.blueAccent : Colors.grey.shade400,
          ),
          filled: true,
          fillColor: _isFocused
              ? Colors.blueAccent.withOpacity(0.05)
              : Colors.grey.shade50,
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: BorderSide.none,
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: BorderSide(color: Colors.grey.shade200, width: 1.5),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: const BorderSide(color: Colors.blueAccent, width: 2.0),
          ),
          contentPadding: const EdgeInsets.symmetric(
            horizontal: 16,
            vertical: 14,
          ),
        ),
        style: const TextStyle(
          fontSize: 14,
          fontWeight: FontWeight.w500,
          color: Colors.black87,
        ),
      ),
    );
  }

  @override
  void dispose() {
    _focusNode.removeListener(_handleFocusChange);
    _focusNode.dispose();
    _codeController.dispose();
    super.dispose();
  }
}
