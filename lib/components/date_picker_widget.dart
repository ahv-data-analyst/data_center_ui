import 'package:flutter/material.dart';

class DatePickerWidget extends StatefulWidget {
  const DatePickerWidget({
    super.key,
    required this.label,
    this.onDateSelected,
    this.initialDate,
    this.firstDate,
    this.lastDate,
    this.icon = Icons.calendar_today,
  });

  final String label;
  final Function(DateTime)? onDateSelected;
  final DateTime? initialDate;
  final DateTime? firstDate;
  final DateTime? lastDate;
  final IconData icon;

  @override
  State<DatePickerWidget> createState() => _DatePickerWidgetState();
}

class _DatePickerWidgetState extends State<DatePickerWidget> {
  late DateTime _selectedDate;
  late TextEditingController _dateController;
  late FocusNode _focusNode;
  bool _isFocused = false;

  @override
  void initState() {
    super.initState();
    _selectedDate = widget.initialDate ?? DateTime.now();
    _dateController = TextEditingController(text: _formatDate(_selectedDate));
    _focusNode = FocusNode();
    _focusNode.addListener(_handleFocusChange);

    WidgetsBinding.instance.addPersistentFrameCallback((_) {
      widget.onDateSelected?.call(_selectedDate);
    });
  }

  void _handleFocusChange() {
    setState(() {
      _isFocused = _focusNode.hasFocus;
    });
  }

  String _formatDate(DateTime date) {
    return '${date.day.toString().padLeft(2, '0')}/${date.month.toString().padLeft(2, '0')}/${date.year}';
  }

  Future<void> _selectDate() async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: _selectedDate,
      firstDate: widget.firstDate ?? DateTime(1900),
      lastDate: widget.lastDate ?? DateTime(2026, 6, 1),
      builder: (context, child) {
        return Theme(
          data: Theme.of(context).copyWith(
            colorScheme: ColorScheme.light(
              primary: Colors.blueAccent,
              onPrimary: Colors.white,
              onSurface: Colors.blueAccent,
            ),
          ),
          child: child!,
        );
      },
    );

    if (picked != null) {
      setState(() {
        _selectedDate = picked;
        _dateController.text = _formatDate(_selectedDate);
      });
      widget.onDateSelected?.call(_selectedDate);
    }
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
        controller: _dateController,
        focusNode: _focusNode,
        readOnly: true,
        onTap: _selectDate,
        decoration: InputDecoration(
          labelText: widget.label,
          labelStyle: TextStyle(
            color: _isFocused ? Colors.blueAccent : Colors.grey.shade600,
            fontWeight: FontWeight.w600,
            fontSize: 13,
          ),
          hintText: 'DD/MM/YYYY',
          hintStyle: TextStyle(color: Colors.grey.shade400, fontSize: 13),
          prefixIcon: Icon(
            widget.icon,
            color: _isFocused ? Colors.blueAccent : Colors.grey.shade400,
          ),
          suffixIcon: IconButton(
            icon: Icon(Icons.clear, color: Colors.grey.shade400),
            onPressed: () {
              setState(() {
                _selectedDate = DateTime.now();
                _dateController.text = _formatDate(_selectedDate);
              });
              widget.onDateSelected?.call(_selectedDate);
            },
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
    _dateController.dispose();
    super.dispose();
  }
}
