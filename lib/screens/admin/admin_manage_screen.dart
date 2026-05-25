 /// Admin Manage Screen - List, search, add, edit, delete items in a category
library;

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/admin_provider.dart';
import '../../widgets/network_image_box.dart';

class AdminManageScreen extends StatefulWidget {
  final AdminCategory category;

  const AdminManageScreen({super.key, required this.category});

  @override
  State<AdminManageScreen> createState() => _AdminManageScreenState();
}

class _AdminManageScreenState extends State<AdminManageScreen> {
  final _searchController = TextEditingController();
  List<AdminItem> _filtered = [];
  bool _searched = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      Provider.of<AdminProvider>(context, listen: false)
          .fetchItems(widget.category.collectionName);
    });
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _filterItems(String query, List<AdminItem> items) {
    setState(() {
      _searched = query.isNotEmpty;
      _filtered = items
          .where((item) =>
              item.name.toLowerCase().contains(query.toLowerCase()) ||
              item.marathiName.toLowerCase().contains(query.toLowerCase()))
          .toList();
    });
  }

  @override
  Widget build(BuildContext context) {
    final cat = widget.category;

    return Scaffold(
      appBar: AppBar(
        title: Text(cat.name),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh_rounded),
            onPressed: () {
              Provider.of<AdminProvider>(context, listen: false)
                  .fetchItems(cat.collectionName);
            },
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _openForm(context, cat, null),
        icon: const Icon(Icons.add_rounded),
        label: Text('Add ${cat.name}'),
        backgroundColor: cat.color,
        foregroundColor: Colors.white,
      ),
      body: Consumer<AdminProvider>(
        builder: (context, admin, _) {
          if (admin.isLoading && admin.items.isEmpty) {
            return const Center(child: CircularProgressIndicator());
          }

          if (admin.error != null && admin.items.isEmpty) {
            return Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(Icons.error_outline_rounded,
                      size: 48, color: Colors.red.shade300),
                  const SizedBox(height: 12),
                  Text('Failed to load items',
                      style: TextStyle(color: Colors.grey.shade600)),
                  const SizedBox(height: 8),
                  ElevatedButton(
                    onPressed: () => admin.fetchItems(cat.collectionName),
                    child: const Text('Retry'),
                  ),
                ],
              ),
            );
          }

          final displayItems = _searched ? _filtered : admin.items;

          return Column(
            children: [
              // Search bar
              Padding(
                padding: const EdgeInsets.all(12),
                child: TextField(
                  controller: _searchController,
                  onChanged: (q) => _filterItems(q, admin.items),
                  decoration: InputDecoration(
                    hintText: 'Search ${cat.name}...',
                    prefixIcon: const Icon(Icons.search_rounded),
                    suffixIcon: _searchController.text.isNotEmpty
                        ? IconButton(
                            icon: const Icon(Icons.clear_rounded),
                            onPressed: () {
                              _searchController.clear();
                              _filterItems('', admin.items);
                            },
                          )
                        : null,
                    border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(14)),
                    filled: true,
                    fillColor: Theme.of(context)
                        .colorScheme
                        .surfaceContainerHighest
                        .withValues(alpha: 0.3),
                  ),
                ),
              ),

              // Count badge
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 10, vertical: 4),
                      decoration: BoxDecoration(
                        color: cat.color.withValues(alpha: 0.1),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Text(
                        '${displayItems.length} item${displayItems.length != 1 ? 's' : ''}',
                        style: TextStyle(
                            color: cat.color,
                            fontWeight: FontWeight.w600,
                            fontSize: 12),
                      ),
                    ),
                    const Spacer(),
                    if (admin.isLoading)
                      const SizedBox(
                        width: 16,
                        height: 16,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      ),
                  ],
                ),
              ),

              const SizedBox(height: 8),

              // Items list
              Expanded(
                child: displayItems.isEmpty
                    ? Center(
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(cat.icon,
                                size: 56,
                                color: cat.color.withValues(alpha: 0.3)),
                            const SizedBox(height: 12),
                            Text(
                              _searched
                                  ? 'No results found'
                                  : 'No ${cat.name.toLowerCase()} added yet',
                              style: TextStyle(color: Colors.grey.shade500),
                            ),
                            if (!_searched) ...[
                              const SizedBox(height: 8),
                              Text('Tap + to add the first one',
                                  style: TextStyle(
                                      color: Colors.grey.shade400,
                                      fontSize: 12)),
                            ],
                          ],
                        ),
                      )
                    : RefreshIndicator(
                        onRefresh: () => admin.fetchItems(cat.collectionName),
                        child: ListView.builder(
                          padding: const EdgeInsets.symmetric(horizontal: 12),
                          itemCount: displayItems.length,
                          itemBuilder: (context, index) {
                            final item = displayItems[index];
                            return _buildItemCard(context, item, cat, admin);
                          },
                        ),
                      ),
              ),
            ],
          );
        },
      ),
    );
  }

  Widget _buildItemCard(BuildContext context, AdminItem item,
      AdminCategory cat, AdminProvider admin) {
    return Dismissible(
      key: Key(item.id),
      direction: DismissDirection.endToStart,
      confirmDismiss: (direction) async {
        return await showDialog<bool>(
          context: context,
          builder: (ctx) => AlertDialog(
            title: const Text('Delete Item'),
            content: Text('Delete "${item.name}"? This cannot be undone.'),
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
      },
      onDismissed: (_) {
        admin.deleteItem(cat.collectionName, item.id);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('${item.name} deleted')),
        );
      },
      background: Container(
        alignment: Alignment.centerRight,
        padding: const EdgeInsets.only(right: 20),
        margin: const EdgeInsets.symmetric(vertical: 4),
        decoration: BoxDecoration(
          color: Colors.red.shade400,
          borderRadius: BorderRadius.circular(14),
        ),
        child: const Icon(Icons.delete_rounded, color: Colors.white),
      ),
      child: Card(
        margin: const EdgeInsets.symmetric(vertical: 4),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
        child: InkWell(
          borderRadius: BorderRadius.circular(14),
          onTap: () => _showDetailsDialog(context, cat, item),
          child: Padding(
            padding: const EdgeInsets.all(12),
            child: Row(
              children: [
                NetworkImageBox(
                  imageUrl: item.imageUrl,
                  width: 52,
                  height: 52,
                  borderRadius: 12,
                  fallbackIcon: cat.icon,
                  fallbackColor: cat.color,
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(item.name,
                          style: const TextStyle(
                              fontWeight: FontWeight.w600, fontSize: 14)),
                      if (item.marathiName.isNotEmpty)
                        Text(item.marathiName,
                            style: TextStyle(
                                color: Colors.green.shade700, fontSize: 12)),
                      // Show price if available
                      if (item.data['price'] != null && item.data['price'].toString().isNotEmpty)
                        Text(
                          '₹ ${item.data['price']}',
                          style: TextStyle(
                              color: cat.color,
                              fontSize: 12,
                              fontWeight: FontWeight.w600),
                        ),
                      if (item.data['priceRange'] != null && item.data['priceRange'].toString().isNotEmpty)
                        Text(
                          item.data['priceRange'],
                          style: TextStyle(
                              color: cat.color,
                              fontSize: 12,
                              fontWeight: FontWeight.w600),
                        ),
                      if (item.data['costRange'] != null && item.data['costRange'].toString().isNotEmpty)
                        Text(
                          item.data['costRange'],
                          style: TextStyle(
                              color: cat.color,
                              fontSize: 12,
                              fontWeight: FontWeight.w600),
                        ),
                      if (item.description.isNotEmpty)
                        Text(
                          item.description,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                              color: Colors.grey.shade500, fontSize: 11),
                        ),
                    ],
                  ),
                ),
                Column(
                  children: [
                    IconButton(
                      icon: Icon(Icons.edit_rounded,
                          size: 18, color: cat.color),
                      onPressed: () => _openForm(context, cat, item),
                      tooltip: 'Edit',
                      visualDensity: VisualDensity.compact,
                    ),
                    IconButton(
                      icon: Icon(Icons.delete_outline_rounded,
                          size: 18, color: Colors.red.shade400),
                      onPressed: () => _confirmDelete(context, item, cat),
                      tooltip: 'Delete',
                      visualDensity: VisualDensity.compact,
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  void _openForm(
      BuildContext context, AdminCategory cat, AdminItem? item) {
    Navigator.pushNamed(context, '/admin/form',
        arguments: {'category': cat, 'item': item});
  }

  void _showDetailsDialog(BuildContext context, AdminCategory cat, AdminItem item) {
    showDialog(
      context: context,
      builder: (ctx) => Dialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        child: Container(
          constraints: const BoxConstraints(maxWidth: 500, maxHeight: 600),
          child: Column(
            children: [
              // Header
              Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: cat.color.withValues(alpha: 0.1),
                  borderRadius: const BorderRadius.only(
                    topLeft: Radius.circular(20),
                    topRight: Radius.circular(20),
                  ),
                ),
                child: Row(
                  children: [
                    Icon(cat.icon, color: cat.color, size: 28),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            item.name,
                            style: TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                              color: cat.color,
                            ),
                          ),
                          if (item.marathiName.isNotEmpty)
                            Text(
                              item.marathiName,
                              style: TextStyle(
                                fontSize: 14,
                                color: Colors.grey.shade700,
                              ),
                            ),
                        ],
                      ),
                    ),
                    IconButton(
                      icon: const Icon(Icons.close),
                      onPressed: () => Navigator.pop(ctx),
                    ),
                  ],
                ),
              ),
              
              // Content - All fields
              Expanded(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.all(20),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Image
                      if (item.imageUrl.isNotEmpty)
                        Center(
                          child: ClipRRect(
                            borderRadius: BorderRadius.circular(16),
                            child: Image.network(
                              item.imageUrl,
                              height: 200,
                              width: double.infinity,
                              fit: BoxFit.cover,
                              errorBuilder: (_, _, _) => Container(
                                height: 200,
                                decoration: BoxDecoration(
                                  color: cat.color.withValues(alpha: 0.1),
                                  borderRadius: BorderRadius.circular(16),
                                ),
                                child: Icon(cat.icon, size: 64, color: cat.color),
                              ),
                            ),
                          ),
                        ),
                      if (item.imageUrl.isNotEmpty) const SizedBox(height: 20),
                      
                      // All fields
                      ...cat.fields.map((field) {
                        final value = item.data[field.key];
                        if (value == null || value.toString().trim().isEmpty) {
                          return const SizedBox.shrink();
                        }
                        
                        return Padding(
                          padding: const EdgeInsets.only(bottom: 16),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  Icon(
                                    _getFieldIcon(field.key),
                                    size: 16,
                                    color: cat.color,
                                  ),
                                  const SizedBox(width: 8),
                                  Text(
                                    field.label,
                                    style: TextStyle(
                                      fontSize: 12,
                                      fontWeight: FontWeight.w600,
                                      color: Colors.grey.shade600,
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 4),
                              Text(
                                value.toString(),
                                style: const TextStyle(
                                  fontSize: 14,
                                  height: 1.5,
                                ),
                              ),
                            ],
                          ),
                        );
                      }),
                    ],
                  ),
                ),
              ),
              
              // Action buttons
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Colors.grey.shade50,
                  borderRadius: const BorderRadius.only(
                    bottomLeft: Radius.circular(20),
                    bottomRight: Radius.circular(20),
                  ),
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: OutlinedButton.icon(
                        onPressed: () {
                          Navigator.pop(ctx);
                          _openForm(context, cat, item);
                        },
                        icon: const Icon(Icons.edit_rounded, size: 18),
                        label: const Text('Edit'),
                        style: OutlinedButton.styleFrom(
                          foregroundColor: cat.color,
                          side: BorderSide(color: cat.color),
                          padding: const EdgeInsets.symmetric(vertical: 12),
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: OutlinedButton.icon(
                        onPressed: () {
                          Navigator.pop(ctx);
                          _confirmDelete(context, item, cat);
                        },
                        icon: const Icon(Icons.delete_rounded, size: 18),
                        label: const Text('Delete'),
                        style: OutlinedButton.styleFrom(
                          foregroundColor: Colors.red,
                          side: const BorderSide(color: Colors.red),
                          padding: const EdgeInsets.symmetric(vertical: 12),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  IconData _getFieldIcon(String fieldKey) {
    switch (fieldKey) {
      case 'season': return Icons.calendar_today_rounded;
      case 'soilType': return Icons.terrain_rounded;
      case 'waterNeeds': return Icons.water_drop_rounded;
      case 'sowingTime': return Icons.schedule_rounded;
      case 'harvestTime': return Icons.agriculture_rounded;
      case 'yield': return Icons.inventory_2_rounded;
      case 'price':
      case 'priceRange':
      case 'costRange': return Icons.currency_rupee_rounded;
      case 'phRange': return Icons.science_rounded;
      case 'color': return Icons.palette_rounded;
      case 'regions': return Icons.location_on_rounded;
      case 'category': return Icons.category_rounded;
      case 'powerSource': return Icons.power_rounded;
      case 'subsidy': return Icons.discount_rounded;
      case 'efficiency': return Icons.water_damage_rounded;
      case 'type': return Icons.label_rounded;
      case 'target': return Icons.bug_report_rounded;
      case 'dose': return Icons.medication_rounded;
      case 'description':
      case 'marathiDescription': return Icons.description_rounded;
      default: return Icons.info_rounded;
    }
  }

  Future<void> _confirmDelete(
      BuildContext context, AdminItem item, AdminCategory cat) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Delete Item'),
        content: Text('Delete "${item.name}"? This cannot be undone.'),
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

    if (confirm == true && context.mounted) {
      final admin = Provider.of<AdminProvider>(context, listen: false);
      final success = await admin.deleteItem(cat.collectionName, item.id);
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(success ? '${item.name} deleted' : 'Delete failed'),
            backgroundColor: success ? Colors.green : Colors.red,
          ),
        );
      }
    }
  }
}
