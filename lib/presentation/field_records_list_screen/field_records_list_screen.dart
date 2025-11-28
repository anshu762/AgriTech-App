import 'package:flutter/material.dart';
import 'package:share_plus/share_plus.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../../core/app_export.dart';
import '../../services/firestore_service.dart';
import './widgets/empty_state_widget.dart';
import './widgets/field_record_card_widget.dart';
import './widgets/filter_chip_widget.dart';
import './widgets/search_bar_widget.dart';

class FieldRecordsListScreen extends StatefulWidget {
  const FieldRecordsListScreen({Key? key}) : super(key: key);

  @override
  State<FieldRecordsListScreen> createState() => _FieldRecordsListScreenState();
}

class _FieldRecordsListScreenState extends State<FieldRecordsListScreen>
    with TickerProviderStateMixin {
  late AnimationController _fabAnimationController;
  final TextEditingController _searchController = TextEditingController();
  final FirestoreService _firestoreService = FirestoreService();
  
  String _selectedFilter = 'All Records';   
  String _searchQuery = '';
  bool _isMultiSelectMode = false;
  Set<String> _selectedRecords = {};
  bool _isLoading = true;
  
  List<Map<String, dynamic>> _allRecords = [];
  List<Map<String, dynamic>> _filteredRecords = [];

  @override
  void initState() {
    super.initState();
    _fabAnimationController = AnimationController(
      vsync: this,
      duration: Duration(milliseconds: 300),
    );
    _loadRecordsFromFirestore();
  }

  Future<void> _loadRecordsFromFirestore() async {
  setState(() => _isLoading = true);
  
  try {
    final records = await _firestoreService.getFieldRecords();
    
    if (!mounted) return; // ADD THIS CHECK
    
    setState(() {
      _allRecords = records;
      _filteredRecords = List.from(records);
      _isLoading = false;
    });
    _fabAnimationController.forward();
  } catch (e) {
    if (!mounted) return; // ADD THIS CHECK
    
    setState(() => _isLoading = false);
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Error loading records: ${e.toString()}'),
        backgroundColor: Colors.red,
      ),
    );
  }
}


  @override
  void dispose() {
    _searchController.dispose();
    _fabAnimationController.dispose();
    super.dispose();
  }

  void _filterRecords() {
    setState(() {
      _filteredRecords = _allRecords.where((record) {
        bool matchesSearch = _searchQuery.isEmpty ||
            (record['cropType'] as String)
                .toLowerCase()
                .contains(_searchQuery.toLowerCase()) ||
            (record['diseaseName'] as String)
                .toLowerCase()
                .contains(_searchQuery.toLowerCase()) ||
            (record['notes'] as String? ?? '')
                .toLowerCase()
                .contains(_searchQuery.toLowerCase());

        bool matchesFilter = true;
        switch (_selectedFilter) {
          case 'This Week':
            matchesFilter = _isThisWeek(record['createdAt']);
            break;
          case 'Treated':
            matchesFilter = record['isTreated'] == true;
            break;
          case 'Untreated':
            matchesFilter = record['isTreated'] == false;
            break;
          case 'Tomato':
          case 'Wheat':
          case 'Rice':
          case 'Corn':
          case 'Potato':
            matchesFilter = record['cropType'] == _selectedFilter;
            break;
          default:
            matchesFilter = true;
        }

        return matchesSearch && matchesFilter;
      }).toList();
    });
  }

  bool _isThisWeek(dynamic timestamp) {
    if (timestamp == null) return false;
    try {
      final Timestamp ts = timestamp as Timestamp;
      final date = ts.toDate();
      final now = DateTime.now();
      final weekAgo = now.subtract(Duration(days: 7));
      return date.isAfter(weekAgo);
    } catch (e) {
      return false;
    }
  }

  void _onSearchChanged(String query) {
    setState(() => _searchQuery = query);
    _filterRecords();
  }

  void _onFilterSelected(String filter) {
    setState(() => _selectedFilter = filter);
    _filterRecords();
  }

  void _toggleMultiSelect() {
    setState(() {
      _isMultiSelectMode = !_isMultiSelectMode;
      if (!_isMultiSelectMode) {
        _selectedRecords.clear();
      }
    });
  }

  void _toggleRecordSelection(String recordId) {
    setState(() {
      if (_selectedRecords.contains(recordId)) {
        _selectedRecords.remove(recordId);
      } else {
        _selectedRecords.add(recordId);
      }
      if (_selectedRecords.isEmpty) {
        _isMultiSelectMode = false;
      }
    });
  }

  Future<void> _refreshRecords() async {
  await _loadRecordsFromFirestore();
  
  if (!mounted) return; // ADD THIS CHECK
  
  ScaffoldMessenger.of(context).showSnackBar(
    SnackBar(
      content: Row(
        children: [
          Icon(Icons.check_circle, color: Colors.white, size: 20),
          SizedBox(width: 12),
          Text('Records refreshed successfully'),
        ],
      ),
      backgroundColor: Colors.green,
      duration: Duration(seconds: 2),
      behavior: SnackBarBehavior.floating,
    ),
  );
}

  void _shareRecord(Map<String, dynamic> record) async {
    try {
      final shareText = '''
🌱 Disease Detection Report

Crop: ${record['cropType']}
Disease: ${record['diseaseName']}
Confidence: ${record['confidence']}%
Date: ${record['date']}
Location: ${record['location']}
Notes: ${record['notes']}

Generated by AgriTech AI
''';

      await Share.share(
        shareText,
        subject: 'Field Record - ${record['cropType']}',
      );
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Sharing record for ${record['cropType']}'),
          behavior: SnackBarBehavior.floating,
        ),
      );
    }
  }

  void _deleteRecord(String recordId) {
  showDialog(
    context: context,
    builder: (context) => AlertDialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      title: Row(
        children: [
          Icon(Icons.delete_outline, color: Colors.red, size: 24),
          SizedBox(width: 12),
          Text('Delete Record'),
        ],
      ),
      content: Text('Are you sure you want to delete this field record?'),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: Text('Cancel'),
        ),
        ElevatedButton(
          onPressed: () async {
            Navigator.pop(context);
            
            final success = await _firestoreService.deleteFieldRecord(recordId);
            
            if (!mounted) return; // ADD THIS CHECK
            
            if (success) {
              await _loadRecordsFromFirestore();
              
              if (!mounted) return; // ADD THIS CHECK
              
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Row(
                    children: [
                      Icon(Icons.check_circle, color: Colors.white, size: 20),
                      SizedBox(width: 12),
                      Text('Record deleted successfully'),
                    ],
                  ),
                  backgroundColor: Colors.green,
                  behavior: SnackBarBehavior.floating,
                ),
              );
            } else {
              if (!mounted) return; // ADD THIS CHECK
              
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text('Failed to delete record'),
                  backgroundColor: Colors.red,
                ),
              );
            }
          },
          style: ElevatedButton.styleFrom(
            backgroundColor: Colors.red,
            foregroundColor: Colors.white,
          ),
          child: Text('Delete'),
        ),
      ],
    ),
  );
}

  void _deleteSelectedRecords() {
  showDialog(
    context: context,
    builder: (context) => AlertDialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      title: Row(
        children: [
          Icon(Icons.delete_sweep, color: Colors.red, size: 24),
          SizedBox(width: 12),
          Text('Delete Records'),
        ],
      ),
      content: Text(
          'Are you sure you want to delete ${_selectedRecords.length} selected records?'),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: Text('Cancel'),
        ),
        ElevatedButton(
          onPressed: () async {
            Navigator.pop(context);
            
            final success = await _firestoreService.deleteMultipleRecords(
              _selectedRecords.toList(),
            );
            
            if (!mounted) return; // ADD THIS CHECK
            
            if (success) {
              setState(() {
                _selectedRecords.clear();
                _isMultiSelectMode = false;
              });
              await _loadRecordsFromFirestore();
              
              if (!mounted) return; // ADD THIS CHECK
              
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Row(
                    children: [
                      Icon(Icons.check_circle, color: Colors.white, size: 20),
                      SizedBox(width: 12),
                      Text('Records deleted successfully'),
                    ],
                  ),
                  backgroundColor: Colors.green,
                  behavior: SnackBarBehavior.floating,
                ),
              );
            }
          },
          style: ElevatedButton.styleFrom(
            backgroundColor: Colors.red,
            foregroundColor: Colors.white,
          ),
          child: Text('Delete'),
        ),
      ],
    ),
  );
}

  int _getFilterCount(String filter) {
    switch (filter) {
      case 'This Week':
        return _allRecords.where((r) => _isThisWeek(r['createdAt'])).length;
      case 'Treated':
        return _allRecords.where((r) => r['isTreated'] == true).length;
      case 'Untreated':
        return _allRecords.where((r) => r['isTreated'] == false).length;
      case 'Tomato':
      case 'Wheat':
      case 'Rice':
      case 'Corn':
      case 'Potato':
        return _allRecords.where((r) => r['cropType'] == filter).length;
      default:
        return _allRecords.length;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Color(0xFFF5F5F5),
      body: _isLoading
          ? Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  CircularProgressIndicator(
                    color: AppTheme.lightTheme.primaryColor,
                  ),
                  SizedBox(height: 16),
                  Text(
                    'Loading records from cloud...',
                    style: TextStyle(
                      fontSize: 14,
                      color: Colors.grey[600],
                    ),
                  ),
                ],
              ),
            )
          : Column(
              children: [
                // Top Action Bar
                Container(
                  padding: EdgeInsets.fromLTRB(16, 16, 16, 12),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withValues(alpha: 0.05),
                        blurRadius: 4,
                        offset: Offset(0, 2),
                      ),
                    ],
                  ),
                  child: Row(
                    children: [
                      if (ModalRoute.of(context)?.canPop ?? false) ...[
                        IconButton(
                          onPressed: () => Navigator.pop(context),
                          icon: Icon(Icons.arrow_back),
                          color: AppTheme.lightTheme.primaryColor,
                          padding: EdgeInsets.zero,
                        ),
                        SizedBox(width: 4),
                      ],
                      if (_isMultiSelectMode) ...[
                        if (!(ModalRoute.of(context)?.canPop ?? false))
                          IconButton(
                            onPressed: _toggleMultiSelect,
                            icon: Icon(Icons.close),
                            color: AppTheme.lightTheme.primaryColor,
                          ),
                        SizedBox(width: 8),
                        Text(
                          '${_selectedRecords.length} Selected',
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                            color: Colors.black87,
                          ),
                        ),
                        Spacer(),
                        IconButton(
                          onPressed: _selectedRecords.isNotEmpty
                              ? _deleteSelectedRecords
                              : null,
                          icon: Icon(
                            Icons.delete,
                            color: _selectedRecords.isNotEmpty
                                ? Colors.red
                                : Colors.grey,
                          ),
                        ),
                      ] else ...[
                        Icon(
                          Icons.cloud,
                          color: AppTheme.lightTheme.primaryColor,
                          size: 28,
                        ),
                        SizedBox(width: 12),
                        Text(
                          'Field Records',
                          style: TextStyle(
                            fontSize: 20,
                            fontWeight: FontWeight.bold,
                            color: Colors.black87,
                          ),
                        ),
                        Spacer(),
                        Text(
                          '${_filteredRecords.length} records',
                          style: TextStyle(
                            fontSize: 14,
                            color: Colors.grey[600],
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ],
                    ],
                  ),
                ),

                SearchBarWidget(
                  controller: _searchController,
                  onSearchChanged: _onSearchChanged,
                  hintText: 'Search by crop, disease, or notes...',
                ),

                // Filter Chips
                Container(
                  height: 60,
                  padding: EdgeInsets.symmetric(vertical: 8),
                  child: ListView(
                    scrollDirection: Axis.horizontal,
                    padding: EdgeInsets.symmetric(horizontal: 16),
                    children: [
                      FilterChipWidget(
                        label: 'All Records',
                        isSelected: _selectedFilter == 'All Records',
                        onTap: () => _onFilterSelected('All Records'),
                        count: _getFilterCount('All Records'),
                      ),
                      FilterChipWidget(
                        label: 'This Week',
                        isSelected: _selectedFilter == 'This Week',
                        onTap: () => _onFilterSelected('This Week'),
                        count: _getFilterCount('This Week'),
                      ),
                      FilterChipWidget(
                        label: 'Treated',
                        isSelected: _selectedFilter == 'Treated',
                        onTap: () => _onFilterSelected('Treated'),
                        count: _getFilterCount('Treated'),
                      ),
                      FilterChipWidget(
                        label: 'Untreated',
                        isSelected: _selectedFilter == 'Untreated',
                        onTap: () => _onFilterSelected('Untreated'),
                        count: _getFilterCount('Untreated'),
                      ),
                    ],
                  ),
                ),

                // Records List
                Expanded(
                  child: _filteredRecords.isEmpty
                      ? EmptyStateWidget(
                          onStartScan: () {
                            Navigator.pushNamed(
                                context, '/camera-interface-screen');
                          },
                        )
                      : RefreshIndicator(
                          onRefresh: _refreshRecords,
                          color: AppTheme.lightTheme.primaryColor,
                          child: ListView.builder(
                            physics: AlwaysScrollableScrollPhysics(),
                            padding: EdgeInsets.only(bottom: 80),
                            itemCount: _filteredRecords.length,
                            itemBuilder: (context, index) {
                              final record = _filteredRecords[index];
                              final recordId = record['id'] as String;
                              
                              return FieldRecordCardWidget(
                                record: record,
                                isSelected: _selectedRecords.contains(recordId),
                                onTap: () {
                                  if (_isMultiSelectMode) {
                                    _toggleRecordSelection(recordId);
                                  } else {
                                    Navigator.pushNamed(
                                      context,
                                      '/disease-analysis-results-screen',
                                      // arguments: record,
                                      arguments: {
                                        'imageUrl': record['imageUrl'],
                                        'semanticLabel': '${record['plantName'] ?? record['cropType']} plant with ${record['diseaseName']}',
                                        'cropType': record['cropType'],
                                        'diseaseName': record['diseaseName'],
                                        'plantName': record['plantName'] ?? 'Unknown',          // ✅ ADD THIS
                                        'scientificName': record['scientificName'] ?? 'Unknown', // ✅ ADD THIS
                                        'confidence': record['confidence'],
                                        'severity': record['severity'],
                                        'location': record['location'],
                                        'notes': record['notes'],
                                        'timestamp': record['createdAt']?.toString() ?? DateTime.now().toIso8601String(),
                                        'recordId': record['id'],
                                        'diseaseInfo': record['diseaseInfo'],
                                        'analysisComplete': true,
                                        'isAlreadySaved': true,  // ✅ ADD THIS - Already saved in Firestore
                                      },
                                    );
                                  }
                                },
                                onSelectionChanged: () {
                                  if (!_isMultiSelectMode) {
                                    setState(() {
                                      _isMultiSelectMode = true;
                                    });
                                  }
                                  _toggleRecordSelection(recordId);
                                },
                                onViewDetails: () {
                                  Navigator.pushNamed(
                                    context,
                                    '/disease-analysis-results-screen',
                                    // arguments: record,
                                    arguments: {
                                      'imageUrl': record['imageUrl'],
                                      'semanticLabel': '${record['plantName'] ?? record['cropType']} plant with ${record['diseaseName']}',
                                      'cropType': record['cropType'],
                                      'diseaseName': record['diseaseName'],
                                      'plantName': record['plantName'] ?? 'Unknown',          // ✅ ADD THIS
                                      'scientificName': record['scientificName'] ?? 'Unknown', // ✅ ADD THIS
                                      'confidence': record['confidence'],
                                      'severity': record['severity'],
                                      'location': record['location'],
                                      'notes': record['notes'],
                                      'timestamp': record['createdAt']?.toString() ?? DateTime.now().toIso8601String(),
                                      'recordId': record['id'],
                                      'diseaseInfo': record['diseaseInfo'],
                                      'analysisComplete': true,
                                      'isAlreadySaved': true,  // ✅ ADD THIS - Already saved in Firestore
                                    },
                                  );
                                },
                                onShare: () => _shareRecord(record),
                                onDelete: () => _deleteRecord(recordId),
                                onAddNotes: () async {
                                  final notesController = TextEditingController(
                                    text: record['notes'] ?? '',
                                  );
                                  
                                  showDialog(
                                    context: context,
                                    builder: (context) => AlertDialog(
                                      shape: RoundedRectangleBorder(
                                        borderRadius: BorderRadius.circular(16),
                                      ),
                                      title: Text('Add Notes'),
                                      content: TextField(
                                        controller: notesController,
                                        decoration: InputDecoration(
                                          hintText: 'Enter your notes...',
                                          border: OutlineInputBorder(
                                            borderRadius:
                                                BorderRadius.circular(8),
                                          ),
                                        ),
                                        maxLines: 3,
                                      ),
                                      actions: [
                                        TextButton(
                                          onPressed: () =>
                                              Navigator.pop(context),
                                          child: Text('Cancel'),
                                        ),
                                        ElevatedButton(
                                          onPressed: () async {
                                            final success =
                                                await _firestoreService.addNotes(
                                              recordId,
                                              notesController.text,
                                            );
                                            
                                            Navigator.pop(context);
                                            
                                            if (success) {
                                              await _loadRecordsFromFirestore();
                                              ScaffoldMessenger.of(context)
                                                  .showSnackBar(
                                                SnackBar(
                                                  content: Text(
                                                      'Notes added successfully'),
                                                  behavior:
                                                      SnackBarBehavior.floating,
                                                ),
                                              );
                                            }
                                          },
                                          child: Text('Save'),
                                        ),
                                      ],
                                    ),
                                  );
                                  
                                  notesController.dispose();
                                },
                                onMarkTreated: () async {
                                  final success = await _firestoreService
                                      .markAsTreated(recordId);
                                  
                                  if (success) {
                                    await _loadRecordsFromFirestore();
                                    ScaffoldMessenger.of(context).showSnackBar(
                                      SnackBar(
                                        content: Text('Marked as treated'),
                                        behavior: SnackBarBehavior.floating,
                                      ),
                                    );
                                  }
                                },
                                onDuplicate: () {
                                  Navigator.pushNamed(
                                    context,
                                    '/camera-interface-screen',
                                    arguments: {'duplicateFrom': record},
                                  );
                                },
                              );
                            },
                          ),
                        ),
                ),
              ],
            ),
    );
  }
}






// import 'package:flutter/material.dart';
// import 'package:share_plus/share_plus.dart';

// import '../../core/app_export.dart';
// import './widgets/empty_state_widget.dart';
// import './widgets/field_record_card_widget.dart';
// import './widgets/filter_chip_widget.dart';
// import './widgets/search_bar_widget.dart';

// class FieldRecordsListScreen extends StatefulWidget {
//   const FieldRecordsListScreen({Key? key}) : super(key: key);

//   @override
//   State<FieldRecordsListScreen> createState() => _FieldRecordsListScreenState();
// }

// class _FieldRecordsListScreenState extends State<FieldRecordsListScreen>
//     with TickerProviderStateMixin {
//   late AnimationController _fabAnimationController;
//   final TextEditingController _searchController = TextEditingController();
//   String _selectedFilter = 'All Records';
//   String _searchQuery = '';
//   bool _isMultiSelectMode = false;
//   Set<int> _selectedRecords = {};
//   bool _isLoading = true;

//   final List<Map<String, dynamic>> _allRecords = [
//     {
//       'id': 1,
//       'cropType': 'Tomato',
//       'diseaseName': 'Late Blight',
//       'confidence': 87,
//       'date': '12 Oct 2025',
//       'location': 'Field A, North Section',
//       'imageUrl': 'https://images.unsplash.com/photo-1675406265301-35ca608ad2be',
//       'semanticLabel':
//           'Close-up of tomato plant leaves showing brown spots and yellowing indicating late blight disease',
//       'isTreated': false,
//       'notes': 'Severe infection observed in lower leaves',
//       'severity': 'High',
//     },
//     {
//       'id': 2,
//       'cropType': 'Wheat',
//       'diseaseName': 'Rust Disease',
//       'confidence': 92,
//       'date': '11 Oct 2025',
//       'location': 'Field B, East Section',
//       'imageUrl': 'https://images.unsplash.com/photo-1625522095322-8ddd02bac771',
//       'semanticLabel':
//           'Wheat stalks in golden field showing orange-brown rust pustules on leaf surfaces',
//       'isTreated': true,
//       'notes': 'Treatment applied successfully',
//       'severity': 'Medium',
//     },
//     {
//       'id': 3,
//       'cropType': 'Rice',
//       'diseaseName': 'Bacterial Leaf Blight',
//       'confidence': 78,
//       'date': '10 Oct 2025',
//       'location': 'Field C, South Section',
//       'imageUrl': 'https://images.unsplash.com/photo-1635510575680-7f579cc2f36c',
//       'semanticLabel':
//           'Green rice plants in paddy field with water, showing yellowing leaf edges characteristic of bacterial blight',
//       'isTreated': false,
//       'notes': 'Early stage detection',
//       'severity': 'Low',
//     },
//     {
//       'id': 4,
//       'cropType': 'Corn',
//       'diseaseName': 'Northern Corn Leaf Blight',
//       'confidence': 85,
//       'date': '09 Oct 2025',
//       'location': 'Field D, West Section',
//       'imageUrl': 'https://images.unsplash.com/photo-1602015697766-4b03b70b84f1',
//       'semanticLabel':
//           'Tall corn stalks with large green leaves showing elongated gray-green lesions typical of northern leaf blight',
//       'isTreated': false,
//       'notes': 'Monitoring required',
//       'severity': 'Medium',
//     },
//     {
//       'id': 5,
//       'cropType': 'Potato',
//       'diseaseName': 'Early Blight',
//       'confidence': 94,
//       'date': '08 Oct 2025',
//       'location': 'Field E, Central Section',
//       'imageUrl': 'https://images.unsplash.com/photo-1592659819051-6ea7223de0a1',
//       'semanticLabel':
//           'Potato plant with dark green foliage showing circular brown spots with concentric rings indicating early blight',
//       'isTreated': true,
//       'notes': 'Fungicide treatment completed',
//       'severity': 'High',
//     },
//   ];

//   List<Map<String, dynamic>> _filteredRecords = [];

//   @override
//   void initState() {
//     super.initState();
//     _fabAnimationController = AnimationController(
//       vsync: this,
//       duration: Duration(milliseconds: 300),
//     );
//     _loadInitialData();
//   }

//   Future<void> _loadInitialData() async {
//     setState(() {
//       _isLoading = true;
//     });
//     await Future.delayed(Duration(milliseconds: 1500));
//     setState(() {
//       _filteredRecords = List.from(_allRecords);
//       _isLoading = false;
//     });
//     _fabAnimationController.forward();
//   }

//   @override
//   void dispose() {
//     _searchController.dispose();
//     _fabAnimationController.dispose();
//     super.dispose();
//   }

//   void _filterRecords() {
//     setState(() {
//       _filteredRecords = _allRecords.where((record) {
//         bool matchesSearch = _searchQuery.isEmpty ||
//             (record['cropType'] as String)
//                 .toLowerCase()
//                 .contains(_searchQuery.toLowerCase()) ||
//             (record['diseaseName'] as String)
//                 .toLowerCase()
//                 .contains(_searchQuery.toLowerCase()) ||
//             (record['notes'] as String)
//                 .toLowerCase()
//                 .contains(_searchQuery.toLowerCase());

//         bool matchesFilter = true;
//         switch (_selectedFilter) {
//           case 'This Week':
//             matchesFilter = true;
//             break;
//           case 'Treated':
//             matchesFilter = record['isTreated'] == true;
//             break;
//           case 'Untreated':
//             matchesFilter = record['isTreated'] == false;
//             break;
//           case 'Tomato':
//           case 'Wheat':
//           case 'Rice':
//           case 'Corn':
//           case 'Potato':
//             matchesFilter = record['cropType'] == _selectedFilter;
//             break;
//           default:
//             matchesFilter = true;
//         }

//         return matchesSearch && matchesFilter;
//       }).toList();
//     });
//   }

//   void _onSearchChanged(String query) {
//     setState(() {
//       _searchQuery = query;
//     });
//     _filterRecords();
//   }

//   void _onFilterSelected(String filter) {
//     setState(() {
//       _selectedFilter = filter;
//     });
//     _filterRecords();
//   }

//   void _toggleMultiSelect() {
//     setState(() {
//       _isMultiSelectMode = !_isMultiSelectMode;
//       if (!_isMultiSelectMode) {
//         _selectedRecords.clear();
//       }
//     });
//   }

//   void _toggleRecordSelection(int recordId) {
//     setState(() {
//       if (_selectedRecords.contains(recordId)) {
//         _selectedRecords.remove(recordId);
//       } else {
//         _selectedRecords.add(recordId);
//       }

//       if (_selectedRecords.isEmpty) {
//         _isMultiSelectMode = false;
//       }
//     });
//   }

//   Future<void> _refreshRecords() async {
//     await Future.delayed(Duration(seconds: 2));
//     if (mounted) {
//       ScaffoldMessenger.of(context).showSnackBar(
//         SnackBar(
//           content: Row(
//             children: [
//               Icon(Icons.check_circle, color: Colors.white, size: 20),
//               SizedBox(width: 12),
//               Text('Records refreshed successfully'),
//             ],
//           ),
//           backgroundColor: Colors.green,
//           duration: Duration(seconds: 2),
//           behavior: SnackBarBehavior.floating,
//         ),
//       );
//     }
//   }

//   void _shareRecord(Map<String, dynamic> record) async {
//     try {
//       final shareText = '''
// Disease Detection Report
// Crop: ${record['cropType']}
// Disease: ${record['diseaseName']}
// Confidence: ${record['confidence']}%
// Date: ${record['date']}
// Location: ${record['location']}
// Notes: ${record['notes']}
// ''';

//       await Share.share(
//         shareText,
//         subject: 'Field Record - ${record['cropType']}',
//       );
//     } catch (e) {
//       ScaffoldMessenger.of(context).showSnackBar(
//         SnackBar(
//           content: Text('Sharing record for ${record['cropType']}'),
//           behavior: SnackBarBehavior.floating,
//         ),
//       );
//     }
//   }

//   void _deleteRecord(int recordId) {
//     showDialog(
//       context: context,
//       builder: (context) => AlertDialog(
//         shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
//         title: Row(
//           children: [
//             Icon(Icons.delete_outline, color: Colors.red, size: 24),
//             SizedBox(width: 12),
//             Text('Delete Record'),
//           ],
//         ),
//         content: Text('Are you sure you want to delete this field record?'),
//         actions: [
//           TextButton(
//             onPressed: () => Navigator.pop(context),
//             child: Text('Cancel'),
//           ),
//           ElevatedButton(
//             onPressed: () {
//               setState(() {
//                 _allRecords.removeWhere((record) => record['id'] == recordId);
//                 _filterRecords();
//               });
//               Navigator.pop(context);
//               ScaffoldMessenger.of(context).showSnackBar(
//                 SnackBar(
//                   content: Row(
//                     children: [
//                       Icon(Icons.check_circle, color: Colors.white, size: 20),
//                       SizedBox(width: 12),
//                       Text('Record deleted successfully'),
//                     ],
//                   ),
//                   backgroundColor: Colors.green,
//                   behavior: SnackBarBehavior.floating,
//                 ),
//               );
//             },
//             style: ElevatedButton.styleFrom(
//               backgroundColor: Colors.red,
//               foregroundColor: Colors.white,
//             ),
//             child: Text('Delete'),
//           ),
//         ],
//       ),
//     );
//   }

//   void _deleteSelectedRecords() {
//     showDialog(
//       context: context,
//       builder: (context) => AlertDialog(
//         shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
//         title: Row(
//           children: [
//             Icon(Icons.delete_sweep, color: Colors.red, size: 24),
//             SizedBox(width: 12),
//             Text('Delete Records'),
//           ],
//         ),
//         content: Text(
//             'Are you sure you want to delete ${_selectedRecords.length} selected records?'),
//         actions: [
//           TextButton(
//             onPressed: () => Navigator.pop(context),
//             child: Text('Cancel'),
//           ),
//           ElevatedButton(
//             onPressed: () {
//               setState(() {
//                 _allRecords.removeWhere(
//                     (record) => _selectedRecords.contains(record['id']));
//                 _selectedRecords.clear();
//                 _isMultiSelectMode = false;
//                 _filterRecords();
//               });
//               Navigator.pop(context);
//               ScaffoldMessenger.of(context).showSnackBar(
//                 SnackBar(
//                   content: Row(
//                     children: [
//                       Icon(Icons.check_circle, color: Colors.white, size: 20),
//                       SizedBox(width: 12),
//                       Text('Records deleted successfully'),
//                     ],
//                   ),
//                   backgroundColor: Colors.green,
//                   behavior: SnackBarBehavior.floating,
//                 ),
//               );
//             },
//             style: ElevatedButton.styleFrom(
//               backgroundColor: Colors.red,
//               foregroundColor: Colors.white,
//             ),
//             child: Text('Delete'),
//           ),
//         ],
//       ),
//     );
//   }

//   int _getFilterCount(String filter) {
//     switch (filter) {
//       case 'This Week':
//         return _allRecords.length;
//       case 'Treated':
//         return _allRecords.where((r) => r['isTreated'] == true).length;
//       case 'Untreated':
//         return _allRecords.where((r) => r['isTreated'] == false).length;
//       case 'Tomato':
//       case 'Wheat':
//       case 'Rice':
//       case 'Corn':
//       case 'Potato':
//         return _allRecords.where((r) => r['cropType'] == filter).length;
//       default:
//         return _allRecords.length;
//     }
//   }

//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       backgroundColor: Color(0xFFF5F5F5),
//       body: _isLoading
//           ? Center(
//               child: Column(
//                 mainAxisAlignment: MainAxisAlignment.center,
//                 children: [
//                   CircularProgressIndicator(
//                     color: AppTheme.lightTheme.primaryColor,
//                   ),
//                   SizedBox(height: 16),
//                   Text(
//                     'Loading records...',
//                     style: TextStyle(
//                       fontSize: 14,
//                       color: Colors.grey[600],
//                     ),
//                   ),
//                 ],
//               ),
//             )
//           : Column(
//               children: [
//                 // Top Action Bar with smart back button
//                 Container(
//                   padding: EdgeInsets.fromLTRB(16, 16, 16, 12),
//                   decoration: BoxDecoration(
//                     color: Colors.white,
//                     boxShadow: [
//                       BoxShadow(
//                         color: Colors.black.withValues(alpha: 0.05),
//                         blurRadius: 4,
//                         offset: Offset(0, 2),
//                       ),
//                     ],
//                   ),
//                   child: Row(
//                     children: [
//                       // Smart back button - only shows when navigated
//                       if (ModalRoute.of(context)?.canPop ?? false) ...[
//                         IconButton(
//                           onPressed: () => Navigator.pop(context),
//                           icon: Icon(Icons.arrow_back),
//                           color: AppTheme.lightTheme.primaryColor,
//                           padding: EdgeInsets.zero,
//                         ),
//                         SizedBox(width: 4),
//                       ],
                      
//                       if (_isMultiSelectMode) ...[
//                         if (!(ModalRoute.of(context)?.canPop ?? false))
//                           IconButton(
//                             onPressed: _toggleMultiSelect,
//                             icon: Icon(Icons.close),
//                             color: AppTheme.lightTheme.primaryColor,
//                           ),
//                         SizedBox(width: 8),
//                         Text(
//                           '${_selectedRecords.length} Selected',
//                           style: TextStyle(
//                             fontSize: 18,
//                             fontWeight: FontWeight.bold,
//                             color: Colors.black87,
//                           ),
//                         ),
//                         Spacer(),
//                         IconButton(
//                           onPressed: _selectedRecords.isNotEmpty
//                               ? _deleteSelectedRecords
//                               : null,
//                           icon: Icon(
//                             Icons.delete,
//                             color: _selectedRecords.isNotEmpty
//                                 ? Colors.red
//                                 : Colors.grey,
//                           ),
//                         ),
//                         IconButton(
//                           onPressed: _selectedRecords.isNotEmpty
//                               ? () {
//                                   ScaffoldMessenger.of(context).showSnackBar(
//                                     SnackBar(
//                                       content: Text(
//                                           'Sharing ${_selectedRecords.length} records'),
//                                       behavior: SnackBarBehavior.floating,
//                                     ),
//                                   );
//                                 }
//                               : null,
//                           icon: Icon(
//                             Icons.share,
//                             color: _selectedRecords.isNotEmpty
//                                 ? AppTheme.lightTheme.primaryColor
//                                 : Colors.grey,
//                           ),
//                         ),
//                       ] else ...[
//                         Icon(
//                           Icons.folder_outlined,
//                           color: AppTheme.lightTheme.primaryColor,
//                           size: 28,
//                         ),
//                         SizedBox(width: 12),
//                         Text(
//                           'Field Records',
//                           style: TextStyle(
//                             fontSize: 20,
//                             fontWeight: FontWeight.bold,
//                             color: Colors.black87,
//                           ),
//                         ),
//                         Spacer(),
//                         Text(
//                           '${_filteredRecords.length} records',
//                           style: TextStyle(
//                             fontSize: 14,
//                             color: Colors.grey[600],
//                             fontWeight: FontWeight.w500,
//                           ),
//                         ),
//                       ],
//                     ],
//                   ),
//                 ),

//                 SearchBarWidget(
//                   controller: _searchController,
//                   onSearchChanged: _onSearchChanged,
//                   hintText: 'Search by crop, disease, or notes...',
//                 ),

//                 Container(
//                   height: 60,
//                   padding: EdgeInsets.symmetric(vertical: 8),
//                   child: ListView(
//                     scrollDirection: Axis.horizontal,
//                     padding: EdgeInsets.symmetric(horizontal: 16),
//                     children: [
//                       FilterChipWidget(
//                         label: 'All Records',
//                         isSelected: _selectedFilter == 'All Records',
//                         onTap: () => _onFilterSelected('All Records'),
//                         count: _getFilterCount('All Records'),
//                       ),
//                       FilterChipWidget(
//                         label: 'This Week',
//                         isSelected: _selectedFilter == 'This Week',
//                         onTap: () => _onFilterSelected('This Week'),
//                         count: _getFilterCount('This Week'),
//                       ),
//                       FilterChipWidget(
//                         label: 'Treated',
//                         isSelected: _selectedFilter == 'Treated',
//                         onTap: () => _onFilterSelected('Treated'),
//                         count: _getFilterCount('Treated'),
//                       ),
//                       FilterChipWidget(
//                         label: 'Untreated',
//                         isSelected: _selectedFilter == 'Untreated',
//                         onTap: () => _onFilterSelected('Untreated'),
//                         count: _getFilterCount('Untreated'),
//                       ),
//                       FilterChipWidget(
//                         label: 'Tomato',
//                         isSelected: _selectedFilter == 'Tomato',
//                         onTap: () => _onFilterSelected('Tomato'),
//                         count: _getFilterCount('Tomato'),
//                       ),
//                       FilterChipWidget(
//                         label: 'Wheat',
//                         isSelected: _selectedFilter == 'Wheat',
//                         onTap: () => _onFilterSelected('Wheat'),
//                         count: _getFilterCount('Wheat'),
//                       ),
//                       FilterChipWidget(
//                         label: 'Rice',
//                         isSelected: _selectedFilter == 'Rice',
//                         onTap: () => _onFilterSelected('Rice'),
//                         count: _getFilterCount('Rice'),
//                       ),
//                     ],
//                   ),
//                 ),

//                 Expanded(
//                   child: _filteredRecords.isEmpty
//                       ? EmptyStateWidget(
//                           onStartScan: () {
//                             Navigator.pushNamed(
//                                 context, '/camera-interface-screen');
//                           },
//                         )
//                       : RefreshIndicator(
//                           onRefresh: _refreshRecords,
//                           color: AppTheme.lightTheme.primaryColor,
//                           child: ListView.builder(
//                             physics: AlwaysScrollableScrollPhysics(),
//                             padding: EdgeInsets.only(bottom: 80),
//                             itemCount: _filteredRecords.length,
//                             itemBuilder: (context, index) {
//                               final record = _filteredRecords[index];
//                               final recordId = record['id'] as int;
//                               return FieldRecordCardWidget(
//                                 record: record,
//                                 isSelected: _selectedRecords.contains(recordId),
//                                 onTap: () {
//                                   if (_isMultiSelectMode) {
//                                     _toggleRecordSelection(recordId);
//                                   } else {
//                                     Navigator.pushNamed(
//                                       context,
//                                       '/disease-analysis-results-screen',
//                                       arguments: record,
//                                     );
//                                   }
//                                 },
//                                 onSelectionChanged: () {
//                                   if (!_isMultiSelectMode) {
//                                     setState(() {
//                                       _isMultiSelectMode = true;
//                                     });
//                                   }
//                                   _toggleRecordSelection(recordId);
//                                 },
//                                 onViewDetails: () {
//                                   Navigator.pushNamed(
//                                     context,
//                                     '/disease-analysis-results-screen',
//                                     arguments: record,
//                                   );
//                                 },
//                                 onShare: () => _shareRecord(record),
//                                 onDelete: () => _deleteRecord(recordId),
//                                 onAddNotes: () {
//                                   showDialog(
//                                     context: context,
//                                     builder: (context) => AlertDialog(
//                                       shape: RoundedRectangleBorder(
//                                         borderRadius: BorderRadius.circular(16),
//                                       ),
//                                       title: Text('Add Notes'),
//                                       content: TextField(
//                                         decoration: InputDecoration(
//                                           hintText: 'Enter your notes...',
//                                           border: OutlineInputBorder(
//                                             borderRadius:
//                                                 BorderRadius.circular(8),
//                                           ),
//                                         ),
//                                         maxLines: 3,
//                                       ),
//                                       actions: [
//                                         TextButton(
//                                           onPressed: () =>
//                                               Navigator.pop(context),
//                                           child: Text('Cancel'),
//                                         ),
//                                         ElevatedButton(
//                                           onPressed: () {
//                                             Navigator.pop(context);
//                                             ScaffoldMessenger.of(context)
//                                                 .showSnackBar(
//                                               SnackBar(
//                                                 content: Text(
//                                                     'Notes added successfully'),
//                                                 behavior:
//                                                     SnackBarBehavior.floating,
//                                               ),
//                                             );
//                                           },
//                                           child: Text('Save'),
//                                         ),
//                                       ],
//                                     ),
//                                   );
//                                 },
//                                 onMarkTreated: () {
//                                   setState(() {
//                                     record['isTreated'] = true;
//                                   });
//                                   ScaffoldMessenger.of(context).showSnackBar(
//                                     SnackBar(
//                                       content: Text('Marked as treated'),
//                                       behavior: SnackBarBehavior.floating,
//                                     ),
//                                   );
//                                 },
//                                 onDuplicate: () {
//                                   Navigator.pushNamed(
//                                     context,
//                                     '/camera-interface-screen',
//                                     arguments: {'duplicateFrom': record},
//                                   );
//                                 },
//                               );
//                             },
//                           ),
//                         ),
//                 ),
//               ],
//             ),
//       // floatingActionButton: _isMultiSelectMode || _isLoading
//       //     ? null
//       //     : ScaleTransition(
//       //         scale: _fabAnimationController,
//       //         child: FloatingActionButton.extended(
//       //           onPressed: () {
//       //             Navigator.pushNamed(context, '/camera-interface-screen');
//       //           },
//       //           backgroundColor: AppTheme.lightTheme.primaryColor,
//       //           icon: Icon(Icons.camera_alt, size: 24, color: Colors.white),
//       //           label: Text(
//       //             'New Scan',
//       //             style: TextStyle(
//       //               color: Colors.white,
//       //               fontWeight: FontWeight.bold,
//       //               fontSize: 15,
//       //             ),
//       //           ),
//       //           elevation: 4,
//       //         ),
//       //       ),
//     );
//   }
// }
