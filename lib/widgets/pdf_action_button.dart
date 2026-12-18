import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

class PdfActionButton extends StatefulWidget {
  const PdfActionButton({super.key, required this.label, required this.onSave});
  final String label;
  final Future<bool> Function() onSave;
  @override
  State<PdfActionButton> createState() => _PdfActionButtonState();
}

class _PdfActionButtonState extends State<PdfActionButton> {
  bool _saving = false;
  Future<void> _save() async {
    setState(() => _saving = true);
    try {
      final saved = await widget.onSave();
      if (!mounted || !saved) return;
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(
        kIsWeb ? 'PDF download requested. Check your browser downloads.' : 'PDF saved.')));
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
          content: Text('Could not save PDF. Please retry.')));
      }
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }
  @override
  Widget build(BuildContext context) => FilledButton.icon(
    onPressed: _saving ? null : _save,
    icon: _saving ? const SizedBox(width: 18, height: 18,
      child: CircularProgressIndicator(strokeWidth: 2)) : const Icon(Icons.download_rounded),
    label: Text(_saving ? 'Preparing PDF…' : widget.label),
  );
}
