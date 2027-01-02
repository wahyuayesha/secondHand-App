import 'package:flutter/material.dart';

import '../../../../core/constants/app_colors.dart';

/// Pop up bawah untuk mengedit satu isian.
/// [onSave] mengembalikan pesan error, atau null kalau berhasil.
Future<void> showEditFieldSheet(
  BuildContext context, {
  required String title,
  required String initial,
  required String? Function(String value) validate,
  required Future<String?> Function(String value) onSave,
  TextInputType? keyboard,
}) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    showDragHandle: true,
    backgroundColor: AppColors.white,
    builder: (_) => _EditFieldSheet(title, initial, validate, onSave, keyboard),
  );
}

class _EditFieldSheet extends StatefulWidget {
  const _EditFieldSheet(
    this.title,
    this.initial,
    this.validate,
    this.onSave,
    this.keyboard,
  );

  final String title;
  final String initial;
  final String? Function(String) validate;
  final Future<String?> Function(String) onSave;
  final TextInputType? keyboard;

  @override
  State<_EditFieldSheet> createState() => _EditFieldSheetState();
}

class _EditFieldSheetState extends State<_EditFieldSheet> {
  late final _controller = TextEditingController(text: widget.initial);
  String? _error;
  bool _saving = false;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (_saving) return;
    final value = _controller.text.trim();
    final invalid = widget.validate(value);
    if (invalid != null) {
      setState(() => _error = invalid);
      return;
    }
    setState(() {
      _saving = true;
      _error = null;
    });
    final error = await widget.onSave(value);
    if (!mounted) return;
    if (error == null) {
      Navigator.pop(context);
      return;
    }
    setState(() {
      _saving = false;
      _error = error;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      // Naik mengikuti keyboard
      padding: EdgeInsets.fromLTRB(
        20,
        0,
        20,
        20 + MediaQuery.viewInsetsOf(context).bottom,
      ),
      child: SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              widget.title,
              textAlign: TextAlign.center,
              style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
            ),
            const SizedBox(height: 16),
            // Garis tepi bergradasi
            Container(
              padding: const EdgeInsets.all(1.2),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(16),
                gradient: AppGradients.inputBorder,
              ),
              child: TextField(
                controller: _controller,
                autofocus: true,
                keyboardType: widget.keyboard,
                onSubmitted: (_) => _save(),
                decoration: InputDecoration(
                  filled: true,
                  fillColor: AppColors.white,
                  contentPadding: const EdgeInsets.symmetric(
                    horizontal: 24,
                    vertical: 14,
                  ),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(15),
                    borderSide: BorderSide.none,
                  ),
                ),
              ),
            ),
            if (_error != null)
              Padding(
                padding: const EdgeInsets.only(top: 8),
                child: Text(
                  _error!,
                  style: const TextStyle(
                    color: AppColors.primary,
                    fontSize: 12,
                  ),
                ),
              ),
            const SizedBox(height: 16),
            DecoratedBox(
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(14),
                gradient: AppGradients.button,
              ),
              child: TextButton(
                onPressed: _save,
                style: TextButton.styleFrom(
                  foregroundColor: AppColors.white,
                  minimumSize: const Size.fromHeight(48),
                ),
                child: Text(_saving ? 'Menyimpan...' : 'Simpan'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
