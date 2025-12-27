import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'dart:convert';

class DatabaseViewerPage extends StatefulWidget {
  const DatabaseViewerPage({super.key});

  @override
  State<DatabaseViewerPage> createState() => _DatabaseViewerPageState();
}

class _DatabaseViewerPageState extends State<DatabaseViewerPage> {
  Map<String, dynamic> _allData = {};
  bool _isLoading = true;
  String _selectedKey = '';

  @override
  void initState() {
    super.initState();
    _loadAllData();
  }

  Future<void> _loadAllData() async {
    setState(() => _isLoading = true);

    final prefs = await SharedPreferences.getInstance();
    final keys = prefs.getKeys();

    Map<String, dynamic> data = {};
    for (String key in keys) {
      final value = prefs.get(key);

      // Try to parse JSON strings
      if (value is String && (value.startsWith('[') || value.startsWith('{'))) {
        try {
          data[key] = json.decode(value);
        } catch (e) {
          data[key] = value;
        }
      } else {
        data[key] = value;
      }
    }

    setState(() {
      _allData = data;
      _isLoading = false;
    });
  }

  Future<void> _exportData() async {
    final jsonString = const JsonEncoder.withIndent('  ').convert(_allData);
    await Clipboard.setData(ClipboardData(text: jsonString));

    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Database exported to clipboard!'),
          backgroundColor: Color(0xFF10B981),
        ),
      );
    }
  }

  Future<void> _clearDatabase() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Clear Database'),
        content: const Text(
            'Are you sure you want to clear all data? This cannot be undone!'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(context, true),
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFFEF4444),
            ),
            child: const Text('Clear All'),
          ),
        ],
      ),
    );

    if (confirmed == true) {
      final prefs = await SharedPreferences.getInstance();

      // Save auth data before clearing
      final adminLoggedIn = prefs.getBool('admin_logged_in');
      final adminEmail = prefs.getString('admin_email');
      final userEmail = prefs.getString('user_email');
      final isAuthenticated = prefs.getBool('is_authenticated');

      // Clear all data
      await prefs.clear();

      // Restore auth data
      if (adminLoggedIn != null)
        await prefs.setBool('admin_logged_in', adminLoggedIn);
      if (adminEmail != null) await prefs.setString('admin_email', adminEmail);
      if (userEmail != null) await prefs.setString('user_email', userEmail);
      if (isAuthenticated != null)
        await prefs.setBool('is_authenticated', isAuthenticated);

      await _loadAllData();

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Database cleared! Authentication preserved.'),
            backgroundColor: Color(0xFFEF4444),
          ),
        );
      }
    }
  }

  Future<void> _deleteKey(String key) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete Key'),
        content: Text('Are you sure you want to delete "$key"?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(context, true),
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFFEF4444),
            ),
            child: const Text('Delete'),
          ),
        ],
      ),
    );

    if (confirmed == true) {
      final prefs = await SharedPreferences.getInstance();
      await prefs.remove(key);
      await _loadAllData();
      setState(() => _selectedKey = '');

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Deleted "$key"'),
            backgroundColor: const Color(0xFFEF4444),
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Database Viewer'),
        backgroundColor: const Color(0xFF14B8A6),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: _loadAllData,
            tooltip: 'Refresh',
          ),
          IconButton(
            icon: const Icon(Icons.copy),
            onPressed: _exportData,
            tooltip: 'Export to Clipboard',
          ),
          IconButton(
            icon: const Icon(Icons.delete_forever),
            onPressed: _clearDatabase,
            tooltip: 'Clear Database',
          ),
        ],
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : _allData.isEmpty
              ? const Center(
                  child: Text(
                    'No data in database',
                    style: TextStyle(fontSize: 18, color: Colors.grey),
                  ),
                )
              : Row(
                  children: [
                    // Keys List
                    Expanded(
                      flex: 1,
                      child: Container(
                        decoration: BoxDecoration(
                          border: Border(
                            right: BorderSide(color: Colors.grey.shade300),
                          ),
                        ),
                        child: Column(
                          children: [
                            Container(
                              padding: const EdgeInsets.all(16),
                              decoration: BoxDecoration(
                                color: Colors.grey.shade100,
                                border: Border(
                                  bottom:
                                      BorderSide(color: Colors.grey.shade300),
                                ),
                              ),
                              child: Row(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                children: [
                                  const Text(
                                    'Keys',
                                    style: TextStyle(
                                      fontSize: 16,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                  Text(
                                    '${_allData.length}',
                                    style: TextStyle(
                                      fontSize: 14,
                                      color: Colors.grey.shade600,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            Expanded(
                              child: ListView.builder(
                                itemCount: _allData.keys.length,
                                itemBuilder: (context, index) {
                                  final key = _allData.keys.elementAt(index);
                                  final isSelected = _selectedKey == key;

                                  return ListTile(
                                    title: Text(
                                      key,
                                      style: TextStyle(
                                        fontSize: 14,
                                        fontWeight: isSelected
                                            ? FontWeight.bold
                                            : FontWeight.normal,
                                      ),
                                    ),
                                    selected: isSelected,
                                    selectedTileColor: const Color(0xFF14B8A6)
                                        .withOpacity(0.1),
                                    onTap: () =>
                                        setState(() => _selectedKey = key),
                                    trailing: IconButton(
                                      icon: const Icon(Icons.delete, size: 18),
                                      onPressed: () => _deleteKey(key),
                                      color: const Color(0xFFEF4444),
                                    ),
                                  );
                                },
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    // Value Display
                    Expanded(
                      flex: 2,
                      child: _selectedKey.isEmpty
                          ? const Center(
                              child: Text(
                                'Select a key to view its value',
                                style:
                                    TextStyle(fontSize: 16, color: Colors.grey),
                              ),
                            )
                          : Column(
                              children: [
                                Container(
                                  padding: const EdgeInsets.all(16),
                                  decoration: BoxDecoration(
                                    color: Colors.grey.shade100,
                                    border: Border(
                                      bottom: BorderSide(
                                          color: Colors.grey.shade300),
                                    ),
                                  ),
                                  child: Row(
                                    mainAxisAlignment:
                                        MainAxisAlignment.spaceBetween,
                                    children: [
                                      Expanded(
                                        child: Text(
                                          _selectedKey,
                                          style: const TextStyle(
                                            fontSize: 16,
                                            fontWeight: FontWeight.bold,
                                          ),
                                        ),
                                      ),
                                      IconButton(
                                        icon: const Icon(Icons.copy, size: 20),
                                        onPressed: () async {
                                          final value = _allData[_selectedKey];
                                          final text = value is String
                                              ? value
                                              : const JsonEncoder.withIndent(
                                                      '  ')
                                                  .convert(value);
                                          await Clipboard.setData(
                                              ClipboardData(text: text));

                                          if (mounted) {
                                            ScaffoldMessenger.of(context)
                                                .showSnackBar(
                                              const SnackBar(
                                                content: Text(
                                                    'Copied to clipboard!'),
                                                duration: Duration(seconds: 1),
                                              ),
                                            );
                                          }
                                        },
                                        tooltip: 'Copy value',
                                      ),
                                    ],
                                  ),
                                ),
                                Expanded(
                                  child: SingleChildScrollView(
                                    padding: const EdgeInsets.all(16),
                                    child: SelectableText(
                                      _formatValue(_allData[_selectedKey]),
                                      style: const TextStyle(
                                        fontFamily: 'monospace',
                                        fontSize: 13,
                                      ),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                    ),
                  ],
                ),
    );
  }

  String _formatValue(dynamic value) {
    if (value is String) {
      return value;
    } else if (value is Map || value is List) {
      return const JsonEncoder.withIndent('  ').convert(value);
    } else {
      return value.toString();
    }
  }
}
