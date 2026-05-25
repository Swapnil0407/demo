/// Admin Form Screen - Add or edit an item in any category
library;

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/admin_provider.dart';
import '../../widgets/network_image_box.dart';

class AdminFormScreen extends StatefulWidget {
  final AdminCategory category;
  final AdminItem? item; // null = add new, non-null = edit

  const AdminFormScreen({super.key, required this.category, this.item});

  @override
  State<AdminFormScreen> createState() => _AdminFormScreenState();
}

class _AdminFormScreenState extends State<AdminFormScreen> {
  final _formKey = GlobalKey<FormState>();
  final Map<String, TextEditingController> _controllers = {};
  bool _saving = false;

  bool get _isEditing => widget.item != null;

  @override
  void initState() {
    super.initState();
    for (final field in widget.category.fields) {
      final initial = widget.item?.data[field.key]?.toString() ?? '';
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
    for (final field in widget.category.fields) {
      final value = _controllers[field.key]?.text.trim() ?? '';
      if (value.isNotEmpty) {
        data[field.key] = value;
      }
    }

    final admin = Provider.of<AdminProvider>(context, listen: false);
    bool success;

    if (_isEditing) {
      success = await admin.updateItem(
          widget.category.collectionName, widget.item!.id, data);
    } else {
      success = await admin.addItem(widget.category.collectionName, data);
    }

    if (mounted) {
      setState(() => _saving = false);
      if (success) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(_isEditing ? 'Updated successfully!' : 'Added successfully!'),
            backgroundColor: Colors.green,
          ),
        );
        Navigator.pop(context, true);
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(admin.error ?? 'Operation failed'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final cat = widget.category;
    final imageUrl = _controllers['imageUrl']?.text ?? '';

    return Scaffold(
      appBar: AppBar(
        title: Text(_isEditing ? 'Edit ${cat.name}' : 'Add ${cat.name}'),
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
            // Image preview
            if (imageUrl.isNotEmpty)
              Center(
                child: Padding(
                  padding: const EdgeInsets.only(bottom: 16),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(16),
                    child: NetworkImageBox(
                      imageUrl: imageUrl,
                      width: 120,
                      height: 120,
                      borderRadius: 16,
                      fallbackIcon: cat.icon,
                      fallbackColor: cat.color,
                    ),
                  ),
                ),
              ),

            // Category badge
            Center(
              child: Container(
                margin: const EdgeInsets.only(bottom: 16),
                padding:
                    const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
                decoration: BoxDecoration(
                  color: cat.color.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(cat.icon, size: 16, color: cat.color),
                    const SizedBox(width: 6),
                    Text(cat.marathiName,
                        style: TextStyle(
                            color: cat.color,
                            fontWeight: FontWeight.w600,
                            fontSize: 13)),
                  ],
                ),
              ),
            ),

            // Dynamic fields
            ...widget.category.fields.map((field) {
              return Padding(
                padding: const EdgeInsets.only(bottom: 14),
                child: _buildField(field),
              );
            }),

            const SizedBox(height: 8),

            // Preview image button
            if (_controllers.containsKey('imageUrl'))
              Padding(
                padding: const EdgeInsets.only(bottom: 14),
                child: OutlinedButton.icon(
                  onPressed: () => setState(() {}),
                  icon: const Icon(Icons.preview_rounded),
                  label: const Text('Preview Image'),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: cat.color,
                    side: BorderSide(color: cat.color.withValues(alpha: 0.5)),
                  ),
                ),
              ),

            // Save button
            SizedBox(
              height: 50,
              child: ElevatedButton(
                onPressed: _saving ? null : _save,
                style: ElevatedButton.styleFrom(
                  backgroundColor: cat.color,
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
                            _isEditing ? 'Update' : 'Add ${cat.name}',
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

  Widget _buildField(AdminField field) {
    final controller = _controllers[field.key]!;

    return TextFormField(
      controller: controller,
      maxLines: field.type == FieldType.multiline ? 4 : 1,
      minLines: field.type == FieldType.multiline ? 2 : 1,
      keyboardType: field.type == FieldType.number
          ? TextInputType.number
          : field.type == FieldType.multiline
              ? TextInputType.multiline
              : TextInputType.text,
      decoration: InputDecoration(
        labelText: field.label,
        hintText: field.hint,
        alignLabelWithHint: field.type == FieldType.multiline,
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
        filled: true,
        fillColor: Theme.of(context)
            .colorScheme
            .surfaceContainerHighest
            .withValues(alpha: 0.15),
        suffixIcon: field.key == 'imageUrl'
            ? const Icon(Icons.link_rounded)
            : field.required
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
      onChanged: field.key == 'imageUrl' ? (_) => setState(() {}) : null,
    );
  }

  Future<void> _confirmDelete() async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Delete Item'),
        content: Text(
            'Delete "${widget.item?.name}"? This cannot be undone.'),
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
      final admin = Provider.of<AdminProvider>(context, listen: false);
      await admin.deleteItem(
          widget.category.collectionName, widget.item!.id);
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
