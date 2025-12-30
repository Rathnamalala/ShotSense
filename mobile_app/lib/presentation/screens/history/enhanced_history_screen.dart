// Temporary: suppress deprecated Radio API warnings while we migrate to RadioGroup
// ignore_for_file: deprecated_member_use

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../../providers/history_provider.dart';
import '../../../data/models/analysis_model.dart';
import '../analysis/analysis_results_screen.dart';

/// Enhanced History Screen matching web design
/// Features: Grid layout, search, filters, sorting, pagination
class EnhancedHistoryScreen extends StatefulWidget {
  const EnhancedHistoryScreen({super.key});

  @override
  State<EnhancedHistoryScreen> createState() => _EnhancedHistoryScreenState();
}

class _EnhancedHistoryScreenState extends State<EnhancedHistoryScreen> {
  // Filter & Sort State
  String _sortBy = 'date'; // 'date', 'score', 'shot'
  String _sortOrder = 'desc'; // 'asc', 'desc'
  String _filterBy = 'all'; // 'all', or specific shot type
  String _searchTerm = '';

  // Pagination
  final int _itemsPerPage = 10;
  int _currentPage = 1;

  // Controllers
  final TextEditingController _searchController = TextEditingController();

  @override
  void initState() {
    super.initState();
    // Fetch initial data
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final provider = Provider.of<HistoryProvider>(context, listen: false);
      if (provider.history.isEmpty && !provider.isLoading) {
        provider.fetchHistory();
      }
    });
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('History'),
        elevation: 0,
        backgroundColor: Colors.white,
        foregroundColor: Colors.black,
        centerTitle: false,
      ),
      body: Consumer<HistoryProvider>(
        builder: (context, provider, _) {
          final analyses = provider.history;

          // apply local filters/search
          final filtered = _filterAndSortAnalyses(analyses);
          final totalPages = (filtered.length / _itemsPerPage).ceil();
          final paginated = _paginateAnalyses(filtered);

          return RefreshIndicator(
            onRefresh: () async {
              await provider.refreshHistory();
              setState(() {
                _currentPage = 1;
              });
            },
            child: Column(
              children: [
                // Filters
                _buildFiltersSection(_getUniqueShotTypes(analyses)),

                // Results count and clear
                Padding(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                  child: Row(
                    children: [
                      Text(
                        '${filtered.length} ${filtered.length == 1 ? 'analysis' : 'analyses'} found',
                        style: TextStyle(
                          color: Colors.grey[600],
                          fontSize: 14,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                      const Spacer(),
                      if (filtered.length != analyses.length)
                        TextButton.icon(
                          onPressed: () {
                            setState(() {
                              _searchTerm = '';
                              _filterBy = 'all';
                              _searchController.clear();
                              _currentPage = 1;
                            });
                          },
                          icon: const Icon(Icons.clear, size: 18),
                          label: const Text('Clear filters'),
                        ),
                    ],
                  ),
                ),

                // Grid / List
                Expanded(
                  child: paginated.isEmpty
                      ? _buildEmptyState()
                      : _buildAnalysisGrid(paginated),
                ),

                // Pagination
                if (totalPages > 1) _buildPagination(totalPages),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _buildFiltersSection(List<String> shotTypes) {
    return Container(
      color: Colors.white,
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Search Bar
          TextField(
            controller: _searchController,
            decoration: InputDecoration(
              hintText: 'Search by shot type or title...',
              prefixIcon: const Icon(Icons.search, size: 20),
              suffixIcon: _searchTerm.isNotEmpty
                  ? IconButton(
                      icon: const Icon(Icons.clear, size: 20),
                      onPressed: () {
                        setState(() {
                          _searchTerm = '';
                          _searchController.clear();
                          _currentPage = 1;
                        });
                      },
                    )
                  : null,
              filled: true,
              fillColor: Colors.grey[100],
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: BorderSide.none,
              ),
              contentPadding:
                  const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            ),
            onChanged: (value) {
              setState(() {
                _searchTerm = value;
                _currentPage = 1; // Reset to first page
              });
            },
          ),
          const SizedBox(height: 12),

          // Filter & Sort Row
          Row(
            children: [
              // Shot Type Filter
              Expanded(
                child: _buildFilterChip(
                  icon: Icons.filter_list,
                  label: _filterBy == 'all' ? 'All Shots' : _filterBy,
                  onTap: () => _showFilterDialog(shotTypes),
                ),
              ),
              const SizedBox(width: 8),

              // Sort Button
              Expanded(
                child: _buildFilterChip(
                  icon: Icons.sort,
                  label: _getSortLabel(),
                  onTap: _showSortDialog,
                ),
              ),
            ],
          ),

          // Shot Type Chips (Quick Filters)
          if (shotTypes.isNotEmpty) ...[
            const SizedBox(height: 12),
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: [
                  FilterChip(
                    label: const Text('All'),
                    selected: _filterBy == 'all',
                    onSelected: (selected) {
                      setState(() {
                        _filterBy = 'all';
                        _currentPage = 1;
                      });
                    },
                    selectedColor: Theme.of(context)
                        .primaryColor
                        .withAlpha((0.2 * 255).round()),
                  ),
                  const SizedBox(width: 8),
                  ...shotTypes.map((shotType) => Padding(
                        padding: const EdgeInsets.only(right: 8),
                        child: FilterChip(
                          label: Text(shotType),
                          selected: _filterBy == shotType,
                          onSelected: (selected) {
                            setState(() {
                              _filterBy = selected ? shotType : 'all';
                              _currentPage = 1;
                            });
                          },
                          selectedColor: Theme.of(context)
                              .primaryColor
                              .withAlpha((0.2 * 255).round()),
                        ),
                      )),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildFilterChip({
    required IconData icon,
    required String label,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
        decoration: BoxDecoration(
          color: Colors.grey[100],
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: Colors.grey[300]!),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, size: 18, color: Colors.grey[700]),
            const SizedBox(width: 6),
            Flexible(
              child: Text(
                label,
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w500,
                  color: Colors.grey[800],
                ),
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildAnalysisGrid(List<AnalysisModel> analyses) {
    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: analyses.length,
      itemBuilder: (context, index) => _buildAnalysisCard(analyses[index]),
    );
  }

  Widget _buildAnalysisCard(AnalysisModel analysis) {
    final shotType =
        analysis.shotClassification?.predictedShot ?? 'Unknown Shot';
    final confidence = analysis.shotClassification?.confidence ?? 0;
    final score = (analysis.overallScore ?? 0).toInt();
    final relativeTime = _getRelativeTime(analysis.createdAt);
    final status = analysis.status;
    final statusColor = _getStatusColor(status);
    final scoreColor = _getScoreColor(score);

    return Card(
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: BorderSide(color: Colors.grey[200]!),
      ),
      child: InkWell(
        onTap: () {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) => AnalysisResultsScreen(analysis: analysis),
            ),
          );
        },
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Row(
            children: [
              // Shot Icon/Score Circle
              Container(
                width: 56,
                height: 56,
                decoration: BoxDecoration(
                  color: scoreColor.withAlpha((0.1 * 255).round()),
                  shape: BoxShape.circle,
                  border: Border.all(
                      color: scoreColor.withAlpha((0.3 * 255).round()),
                      width: 2),
                ),
                child: Center(
                  child: analysis.isCompleted && score > 0
                      ? Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Text(
                              '$score',
                              style: TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.bold,
                                color: scoreColor,
                              ),
                            ),
                            Text(
                              'pts',
                              style: TextStyle(
                                fontSize: 9,
                                color:
                                    scoreColor.withAlpha((0.7 * 255).round()),
                              ),
                            ),
                          ],
                        )
                      : Text(
                          _getShotTypeEmoji(shotType),
                          style: const TextStyle(fontSize: 24),
                        ),
                ),
              ),

              const SizedBox(width: 12),

              // Details
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      analysis.title ?? shotType,
                      style: const TextStyle(
                          fontWeight: FontWeight.bold, fontSize: 16),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 6),
                    Row(
                      children: [
                        Icon(Icons.access_time,
                            size: 12, color: Colors.grey[600]),
                        const SizedBox(width: 6),
                        Text(
                          relativeTime,
                          style:
                              TextStyle(fontSize: 12, color: Colors.grey[600]),
                        ),
                        if (confidence > 0) ...[
                          const SizedBox(width: 8),
                          Container(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 6, vertical: 2),
                            decoration: BoxDecoration(
                              color: Colors.blue.shade50,
                              borderRadius: BorderRadius.circular(4),
                            ),
                            child: Text(
                              '${(confidence * 100).toStringAsFixed(0)}%',
                              style: TextStyle(
                                fontSize: 10,
                                fontWeight: FontWeight.w600,
                                color: Colors.blue.shade700,
                              ),
                            ),
                          ),
                        ],
                      ],
                    ),
                    const SizedBox(height: 8),
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 8, vertical: 4),
                      decoration: BoxDecoration(
                        color: statusColor.withAlpha((0.1 * 255).round()),
                        borderRadius: BorderRadius.circular(4),
                        border: Border.all(
                            color: statusColor.withAlpha((0.3 * 255).round())),
                      ),
                      child: Text(
                        _getStatusLabel(status),
                        style: TextStyle(
                            fontSize: 10,
                            fontWeight: FontWeight.w600,
                            color: statusColor),
                      ),
                    ),
                  ],
                ),
              ),

              // Chevron
              Icon(Icons.chevron_right, color: Colors.grey[400], size: 20),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            _searchTerm.isNotEmpty || _filterBy != 'all'
                ? Icons.search_off
                : Icons.history,
            size: 64,
            color: Colors.grey.withAlpha((0.5 * 255).round()),
          ),
          const SizedBox(height: 16),
          Text(
            _searchTerm.isNotEmpty || _filterBy != 'all'
                ? 'No analyses match your filters'
                : 'No analyses yet',
            style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                  color: Colors.grey,
                  fontWeight: FontWeight.w500,
                ),
          ),
          const SizedBox(height: 8),
          Text(
            _searchTerm.isNotEmpty || _filterBy != 'all'
                ? 'Try adjusting your search or filters'
                : 'Start analyzing your cricket shots',
            style: Theme.of(context).textTheme.bodySmall?.copyWith(
                  color: Colors.grey,
                ),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }

  Widget _buildPagination(int totalPages) {
    return Container(
      color: Colors.white,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          // Previous Button
          OutlinedButton.icon(
            onPressed: _currentPage > 1
                ? () {
                    setState(() {
                      _currentPage--;
                    });
                  }
                : null,
            icon: const Icon(Icons.chevron_left, size: 18),
            label: const Text('Previous'),
          ),

          // Page Indicator
          Text(
            'Page $_currentPage of $totalPages',
            style: TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w500,
                color: Colors.grey[700]),
          ),

          // Next Button
          OutlinedButton.icon(
            onPressed: _currentPage < totalPages
                ? () {
                    setState(() {
                      _currentPage++;
                    });
                  }
                : null,
            icon: const Icon(Icons.chevron_right, size: 18),
            label: const Text('Next'),
          ),
        ],
      ),
    );
  }

  // Helper Methods

  List<String> _getUniqueShotTypes(List<AnalysisModel> analyses) {
    final types = analyses
        .where((a) => a.shotClassification?.predictedShot != null)
        .map((a) => a.shotClassification!.predictedShot)
        .toSet()
        .toList();
    types.sort();
    return types;
  }

  List<AnalysisModel> _filterAndSortAnalyses(List<AnalysisModel> analyses) {
    var filtered = analyses.where((analysis) {
      // Filter by shot type
      final shotType = analysis.shotClassification?.predictedShot;
      final shotMatch = _filterBy == 'all' || shotType == _filterBy;

      // Filter by search term
      final searchMatch = _searchTerm.isEmpty ||
          (shotType?.toLowerCase().contains(_searchTerm.toLowerCase()) ??
              false) ||
          (analysis.title?.toLowerCase().contains(_searchTerm.toLowerCase()) ??
              false);

      return shotMatch && searchMatch;
    }).toList();

    // Sort
    filtered.sort((a, b) {
      int comparison;

      switch (_sortBy) {
        case 'score':
          comparison = (a.overallScore ?? 0).compareTo(b.overallScore ?? 0);
          break;
        case 'shot':
          comparison = (a.shotClassification?.predictedShot ?? '')
              .compareTo(b.shotClassification?.predictedShot ?? '');
          break;
        case 'date':
        default:
          comparison = a.createdAt.compareTo(b.createdAt);
          break;
      }

      return _sortOrder == 'desc' ? -comparison : comparison;
    });

    return filtered;
  }

  List<AnalysisModel> _paginateAnalyses(List<AnalysisModel> analyses) {
    final start = (_currentPage - 1) * _itemsPerPage;
    final end = start + _itemsPerPage;

    if (start >= analyses.length) {
      return [];
    }

    return analyses.sublist(
        start, end > analyses.length ? analyses.length : end);
  }

  String _getRelativeTime(DateTime date) {
    final now = DateTime.now();
    final diff = now.difference(date);

    if (diff.inDays == 0) {
      if (diff.inHours == 0) {
        if (diff.inMinutes == 0) return 'Just now';
        return '${diff.inMinutes}m ago';
      }
      return '${diff.inHours}h ago';
    }
    if (diff.inDays == 1) return 'Yesterday';
    if (diff.inDays < 7) return '${diff.inDays}d ago';
    if (diff.inDays < 30) return '${(diff.inDays / 7).floor()}w ago';

    return DateFormat('MMM d, y').format(date);
  }

  String _getShotTypeEmoji(String shotType) {
    final lower = shotType.toLowerCase();
    if (lower.contains('pull')) return '🏏';
    if (lower.contains('drive')) return '⚡';
    if (lower.contains('glance') || lower.contains('leg')) return '🎯';
    if (lower.contains('sweep')) return '🌊';
    if (lower.contains('cut')) return '✂️';
    if (lower.contains('hook')) return '🪝';
    return '🏏';
  }

  Color _getScoreColor(int score) {
    if (score >= 90) return Colors.green.shade600;
    if (score >= 80) return Colors.blue.shade600;
    if (score >= 70) return Colors.amber.shade700;
    if (score >= 60) return Colors.orange.shade600;
    return Colors.red.shade600;
  }

  Color _getStatusColor(String status) {
    switch (status) {
      case 'completed':
        return Colors.green.shade600;
      case 'processing':
        return Colors.blue.shade600;
      case 'failed':
        return Colors.red.shade600;
      default:
        return Colors.grey.shade600;
    }
  }

  String _getStatusLabel(String status) {
    switch (status) {
      case 'completed':
        return 'Completed';
      case 'processing':
        return 'Processing';
      case 'failed':
        return 'Failed';
      case 'pending':
        return 'Pending';
      default:
        return status;
    }
  }

  String _getSortLabel() {
    String label = '';
    switch (_sortBy) {
      case 'score':
        label = 'Score';
        break;
      case 'shot':
        label = 'Shot Type';
        break;
      case 'date':
      default:
        label = 'Date';
        break;
    }
    return '$label (${_sortOrder == 'desc' ? '↓' : '↑'})';
  }

  void _showFilterDialog(List<String> shotTypes) {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) => Container(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Filter by Shot Type',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 16),
            _buildFilterOption('All Shots', 'all'),
            ...shotTypes
                .map((shotType) => _buildFilterOption(shotType, shotType)),
            const SizedBox(height: 8),
          ],
        ),
      ),
    );
  }

  Widget _buildFilterOption(String label, String value) {
    return RadioListTile<String>(
      title: Text(label),
      value: value,
      groupValue: _filterBy,
      onChanged: (newValue) {
        setState(() {
          _filterBy = newValue!;
          _currentPage = 1;
        });
        Navigator.pop(context);
      },
    );
  }

  void _showSortDialog() {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) => Container(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Sort By',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 16),
            _buildSortOption('Date (Newest First)', 'date', 'desc'),
            _buildSortOption('Date (Oldest First)', 'date', 'asc'),
            _buildSortOption('Score (Highest First)', 'score', 'desc'),
            _buildSortOption('Score (Lowest First)', 'score', 'asc'),
            _buildSortOption('Shot Type (A-Z)', 'shot', 'asc'),
            _buildSortOption('Shot Type (Z-A)', 'shot', 'desc'),
            const SizedBox(height: 8),
          ],
        ),
      ),
    );
  }

  Widget _buildSortOption(String label, String sortBy, String sortOrder) {
    final isSelected = _sortBy == sortBy && _sortOrder == sortOrder;

    return RadioListTile<String>(
      title: Text(label),
      value: '$sortBy:$sortOrder',
      groupValue: '$_sortBy:$_sortOrder',
      onChanged: (value) {
        setState(() {
          _sortBy = sortBy;
          _sortOrder = sortOrder;
          _currentPage = 1;
        });
        Navigator.pop(context);
      },
      selected: isSelected,
    );
  }
}
