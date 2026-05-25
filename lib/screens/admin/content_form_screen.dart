/// Content Form Screen - Add or edit a static content card
library;

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/static_content_provider.dart';

class ContentFormScreen extends StatefulWidget {
  final ContentSection section;
  final ContentCard? card; // null = add new, non-null = edit

  const ContentFormScreen({super.key, required this.section, this.card});

  @override
  State<ContentFormScreen> createState() => _ContentFormScreenState();
}

class _ContentFormScreenState extends State<ContentFormScreen> {
  final _formKey = GlobalKey<FormState>();
  final Map<String, TextEditingController> _controllers = {};
  bool _saving = false;

  bool get _isEditing => widget.card != null;

  @override
  void initState() {
    super.initState();
    for (final field in widget.section.fields) {
      final initial = widget.card?.data[field.key]?.toString() ?? '';
      _controllers[field.key] = TextEditingController(text: initial);
    }
  }

  @override
  void dispose() {
    for (final c in _controllers.values) {
      c.dispose();
    }
    super.dispose();
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _saving = true);

    final data = <String, dynamic>{};
    for (final field in widget.section.fields) {
      final value = _controllers[field.key]?.text.trim() ?? '';
      if (value.isNotEmpty) {
        data[field.key] = value;
      }
    }

    final provider =
        Provider.of<StaticContentProvider>(context, listen: false);
    bool success;

    if (_isEditing) {
      success = await provider.updateCard(
          widget.card!.id, widget.section.id, data);
    } else {
      success = await provider.addCard(widget.section.id, data);
    }

    if (mounted) {
      setState(() => _saving = false);
      if (success) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
                _isEditing ? 'Updated successfully!' : 'Added successfully!'),
            backgroundColor: Colors.green,
          ),
        );
        Navigator.pop(context, true);
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(provider.error ?? 'Operation failed'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final sec = widget.section;

    return Scaffold(
      appBar: AppBar(
        title: Text(_isEditing ? 'Edit ${sec.name}' : 'Add ${sec.name}'),
        actions: [
          if (_isEditing)
            IconButton(
              icon: const Icon(Icons.delete_outline_rounded),
              color: Colors.red,
              onPressed: _confirmDelete,
              tooltip: 'Delete',
            ),
        ],
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            // Section badge
            Center(
              child: Container(
                margin: const EdgeInsets.only(bottom: 16),
                padding:
                    const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
                decoration: BoxDecoration(
                  color: sec.color.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(sec.icon, size: 16, color: sec.color),
                    const SizedBox(width: 6),
                    Text(sec.marathiName,
                        style: TextStyle(
                            color: sec.color,
                            fontWeight: FontWeight.w600,
                            fontSize: 13)),
                  ],
                ),
              ),
            ),

            // Description
            if (sec.description.isNotEmpty)
              Padding(
                padding: const EdgeInsets.only(bottom: 16),
                child: Text(
                  sec.description,
                  textAlign: TextAlign.center,
                  style: TextStyle(
                      color: Colors.grey.shade600, fontSize: 12),
                ),
              ),

            // Dynamic fields
            ...widget.section.fields.map((field) {
              return Padding(
                padding: const EdgeInsets.only(bottom: 14),
                child: _buildField(field),
              );
            }),

            const SizedBox(height: 8),

            // Save button
            SizedBox(
              height: 50,
              child: ElevatedButton(
                onPressed: _saving ? null : _save,
                style: ElevatedButton.styleFrom(
                  backgroundColor: sec.color,
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14)),
                ),
                child: _saving
                    ? const SizedBox(
                        width: 22,
                        height: 22,
                        child: CircularProgressIndicator(
                            strokeWidth: 2, color: Colors.white),
                      )
                    : Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(_isEditing
                              ? Icons.save_rounded
                              : Icons.add_circle_outline_rounded),
                          const SizedBox(width: 8),
                          Text(
                            _isEditing ? 'Update' : 'Add Item',
                            style: const TextStyle(
                                fontSize: 16, fontWeight: FontWeight.w600),
                          ),
                        ],
                      ),
              ),
            ),

            const SizedBox(height: 24),
          ],
        ),
      ),
    );
  }

  Widget _buildField(ContentFieldDef field) {
    final controller = _controllers[field.key]!;

    return TextFormField(
      controller: controller,
      maxLines: field.multiline ? 4 : 1,
      minLines: field.multiline ? 2 : 1,
      keyboardType: field.multiline
          ? TextInputType.multiline
          : TextInputType.text,
      decoration: InputDecoration(
        labelText: field.label,
        hintText: field.hint,
        alignLabelWithHint: field.multiline,
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
        filled: true,
        fillColor: Theme.of(context)
            .colorScheme
            .surfaceContainerHighest
            .withValues(alpha: 0.15),
        suffixIcon: field.required
            ? Icon(Icons.star, size: 10, color: Colors.red.shade300)
            : null,
      ),
      validator: field.required
          ? (value) {
              if (value == null || value.trim().isEmpty) {
                return '${field.label} is required';
              }
              return null;
            }
          : null,
    );
  }

  Future<void> _confirmDelete() async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Delete Item'),
        content:
            Text('Delete "${widget.card?.name}"? This cannot be undone.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(ctx, true),
            style: TextButton.styleFrom(foregroundColor: Colors.red),
            child: const Text('Delete'),
          ),
        ],
      ),
    );

    if (confirm == true && mounted) {
      final provider =
          Provider.of<StaticContentProvider>(context, listen: false);
      await provider.deleteCard(widget.card!.id, widget.section.id);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
              content: Text('Deleted'), backgroundColor: Colors.red),
        );
        Navigator.pop(context, true);
      }
    }
  }
}
