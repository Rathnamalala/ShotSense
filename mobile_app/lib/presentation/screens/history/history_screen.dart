// ignore_for_file: deprecated_member_use

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../../providers/analysis_history_provider.dart';
import '../../providers/auth_provider.dart';
import '../../../data/models/analysis_model.dart';
import '../analysis/analysis_results_screen.dart';
import '../../../core/theme/app_colors.dart';

/// Production-Ready History Screen
/// 100% backend integration, no dummy data
/// Matches web design with proper error/loading states
class HistoryScreen extends StatefulWidget {
  const HistoryScreen({super.key});

  @override
  State<HistoryScreen> createState() => _HistoryScreenState();
}

class _HistoryScreenState extends State<HistoryScreen> {
  // Filter & Sort State
  String _sortBy = 'date';
  String _sortOrder = 'desc';
  String _filterBy = 'all';
  String _searchTerm = '';

  // Pagination (client-side for simplicity)
  int _currentPage = 1;
  final int _itemsPerPage = 12;

  final TextEditingController _searchController = TextEditingController();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _loadData();
    });
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _loadData() async {
    final authProvider = Provider.of<AuthProvider>(context, listen: false);
    final provider =
        Provider.of<AnalysisHistoryProvider>(context, listen: false);
    final userId = authProvider.currentUser?.id;
    await provider.fetchAnalyses(userId: userId);
  }

  Future<void> _onRefresh() async {
    final authProvider = Provider.of<AuthProvider>(context, listen: false);
    final provider =
        Provider.of<AnalysisHistoryProvider>(context, listen: false);
    final userId = authProvider.currentUser?.id;
    await provider.fetchAnalyses(forceRefresh: true, userId: userId);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text('Analysis History'),
        centerTitle: false,
        elevation: 0,
        backgroundColor: AppColors.surface,
        foregroundColor: AppColors.textPrimary,
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: _onRefresh,
            tooltip: 'Refresh',
          ),
        ],
      ),
      body: Consumer<AnalysisHistoryProvider>(
        builder: (context, provider, _) {
          // Loading state (first load)
          if (provider.isLoading && provider.analyses.isEmpty) {
            return const Center(
              child: CircularProgressIndicator(),
            );
          }

          // Error state
          if (provider.hasError && provider.analyses.isEmpty) {
            return _buildErrorState(provider.errorMessage!);
          }

          final analyses = provider.analyses;

          // Empty state (no analyses at all)
          if (analyses.isEmpty) {
            return _buildEmptyState();
          }

          // Get unique shot types from real data
          final shotTypes = provider.getUniqueShotTypes();

          // Filter and sort
          final filteredAnalyses = _filterAndSortAnalyses(analyses);

          // Paginate
          final totalPages = (filteredAnalyses.length / _itemsPerPage).ceil();
          final paginatedAnalyses = _paginateAnalyses(filteredAnalyses);

          return RefreshIndicator(
            onRefresh: _onRefresh,
            child: Column(
              children: [
                // Filters Section
                _buildFiltersSection(shotTypes),

                // Loading overlay (when refreshing with data)
                if (provider.isLoading) const LinearProgressIndicator(),

                // Error banner (when error occurs with existing data)
                if (provider.hasError)
                  _buildErrorBanner(provider.errorMessage!),

                // Results Count
                Padding(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                  child: Row(
                    children: [
                      Text(
                        '${filteredAnalyses.length} ${filteredAnalyses.length == 1 ? 'analysis' : 'analyses'}',
                        style: const TextStyle(
                          color: AppColors.textSecondary,
                          fontSize: 14,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                      const Spacer(),
                      if (filteredAnalyses.length != analyses.length)
                        TextButton.icon(
                          onPressed: () {
                            setState(() {
                              _searchTerm = '';
                              _filterBy = 'all';
                              _searchController.clear();
                              _currentPage = 1;
                            });
                          },
                          icon: const Icon(Icons.clear, size: 16),
                          label: const Text('Clear'),
                          style: TextButton.styleFrom(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 8, vertical: 4),
                          ),
                        ),
                    ],
                  ),
                ),

                // Analysis Grid
                Expanded(
                  child: paginatedAnalyses.isEmpty
                      ? _buildNoResultsState()
                      : _buildAnalysisGrid(paginatedAnalyses),
                ),

                // Pagination
                if (totalPages > 1)
                  _buildPagination(totalPages, filteredAnalyses.length),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _buildFiltersSection(List<String> shotTypes) {
    return Container(
      color: AppColors.surface,
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Search Bar
          TextField(
            controller: _searchController,
            decoration: InputDecoration(
              hintText: 'Search by shot type or title...',
              prefixIcon: const Icon(Icons.search,
                  size: 20, color: AppColors.textTertiary),
              suffixIcon: _searchTerm.isNotEmpty
                  ? IconButton(
                      icon: const Icon(Icons.clear,
                          size: 20, color: AppColors.textTertiary),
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
              fillColor: AppColors.background,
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
                _currentPage = 1;
              });
            },
          ),
          const SizedBox(height: 12),

          // Filter & Sort Row
          Row(
            children: [
              Expanded(
                child: _buildFilterButton(shotTypes),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: _buildSortButton(),
              ),
            ],
          ),

          // Shot Type Quick Filters
          if (shotTypes.isNotEmpty) ...[
            const SizedBox(height: 12),
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: [
                  _buildQuickFilterChip('All', 'all', null),
                  const SizedBox(width: 8),
                  ...shotTypes.map((shotType) => Padding(
                        padding: const EdgeInsets.only(right: 8),
                        child: _buildQuickFilterChip(
                          shotType,
                          shotType,
                          AppColors.getShotTypeColor(shotType),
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

  Widget _buildQuickFilterChip(String label, String value, Color? color) {
    final isSelected = _filterBy == value;

    return FilterChip(
      label: Text(label),
      selected: isSelected,
      onSelected: (selected) {
        setState(() {
          _filterBy = value;
          _currentPage = 1;
        });
      },
      selectedColor: color?.withValues(alpha: 0.2) ??
          AppColors.primary.withValues(alpha: 0.2),
      checkmarkColor: color ?? AppColors.primary,
      labelStyle: TextStyle(
        fontSize: 13,
        fontWeight: isSelected ? FontWeight.w600 : FontWeight.normal,
        color:
            isSelected ? (color ?? AppColors.primary) : AppColors.textSecondary,
      ),
    );
  }

  Widget _buildFilterButton(List<String> shotTypes) {
    return InkWell(
      onTap: () => _showFilterDialog(shotTypes),
      borderRadius: BorderRadius.circular(12),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
        decoration: BoxDecoration(
          color: AppColors.background,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: AppColors.border),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.filter_list,
                size: 18, color: AppColors.textSecondary),
            const SizedBox(width: 6),
            Flexible(
              child: Text(
                _filterBy == 'all' ? 'All Shots' : _filterBy,
                style: const TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w500,
                  color: AppColors.textPrimary,
                ),
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSortButton() {
    return InkWell(
      onTap: _showSortDialog,
      borderRadius: BorderRadius.circular(12),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
        decoration: BoxDecoration(
          color: AppColors.background,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: AppColors.border),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.sort, size: 18, color: AppColors.textSecondary),
            const SizedBox(width: 6),
            Flexible(
              child: Text(
                _getSortLabel(),
                style: const TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w500,
                  color: AppColors.textPrimary,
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
    return GridView.builder(
      padding: const EdgeInsets.all(16),
      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: MediaQuery.of(context).size.width > 600 ? 2 : 1,
        crossAxisSpacing: 12,
        mainAxisSpacing: 12,
        childAspectRatio: MediaQuery.of(context).size.width > 600 ? 2.5 : 3.5,
      ),
      itemCount: analyses.length,
      itemBuilder: (context, index) => _buildAnalysisCard(analyses[index]),
    );
  }

  Widget _buildAnalysisCard(AnalysisModel analysis) {
    final shotType =
        analysis.shotClassification?.predictedShot ?? 'Unknown Shot';
    final confidence = analysis.shotClassification?.confidence ?? 0;
    final score = analysis.overallScore?.toInt() ?? 0;
    final relativeTime = _getRelativeTime(analysis.createdAt);
    final status = analysis.status;
    final scoreColor = AppColors.getScoreColor(score.toDouble());
    final statusColor = AppColors.getStatusColor(status);

    return Card(
      elevation: 0,
      color: AppColors.surface,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: const BorderSide(color: AppColors.border),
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
              // Score/Icon Circle
              Container(
                width: 56,
                height: 56,
                decoration: BoxDecoration(
                  color: scoreColor.withValues(alpha: 0.1),
                  shape: BoxShape.circle,
                  border: Border.all(
                    color: scoreColor.withValues(alpha: 0.3),
                    width: 2,
                  ),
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
                                color: scoreColor.withValues(alpha: 0.7),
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

              // Info
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      shotType,
                      style: const TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w600,
                        color: AppColors.textPrimary,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 4),
                    Row(
                      children: [
                        const Icon(Icons.access_time,
                            size: 12, color: AppColors.textTertiary),
                        const SizedBox(width: 4),
                        Text(
                          relativeTime,
                          style: const TextStyle(
                            fontSize: 12,
                            color: AppColors.textTertiary,
                          ),
                        ),
                        if (confidence > 0) ...[
                          const SizedBox(width: 8),
                          Container(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 6, vertical: 2),
                            decoration: BoxDecoration(
                              color: AppColors.info.withValues(alpha: 0.1),
                              borderRadius: BorderRadius.circular(4),
                            ),
                            child: Text(
                              '${(confidence * 100).toStringAsFixed(0)}%',
                              style: const TextStyle(
                                fontSize: 10,
                                fontWeight: FontWeight.w600,
                                color: AppColors.info,
                              ),
                            ),
                          ),
                        ],
                      ],
                    ),
                    const SizedBox(height: 4),
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 8, vertical: 3),
                      decoration: BoxDecoration(
                        color: statusColor.withValues(alpha: 0.1),
                        borderRadius: BorderRadius.circular(4),
                        border: Border.all(
                            color: statusColor.withValues(alpha: 0.3)),
                      ),
                      child: Text(
                        _getStatusLabel(status),
                        style: TextStyle(
                          fontSize: 10,
                          fontWeight: FontWeight.w600,
                          color: statusColor,
                        ),
                      ),
                    ),
                  ],
                ),
              ),

              const Icon(Icons.chevron_right,
                  color: AppColors.textDisabled, size: 20),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildPagination(int totalPages, int totalItems) {
    return Container(
      color: AppColors.surface,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          OutlinedButton.icon(
            onPressed:
                _currentPage > 1 ? () => setState(() => _currentPage--) : null,
            icon: const Icon(Icons.chevron_left, size: 18),
            label: const Text('Previous'),
            style: OutlinedButton.styleFrom(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
            ),
          ),
          Text(
            'Page $_currentPage of $totalPages',
            style: const TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w500,
              color: AppColors.textSecondary,
            ),
          ),
          OutlinedButton.icon(
            onPressed: _currentPage < totalPages
                ? () => setState(() => _currentPage++)
                : null,
            icon: const Icon(Icons.chevron_right, size: 18),
            label: const Text('Next'),
            style: OutlinedButton.styleFrom(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.history, size: 80, color: AppColors.textDisabled),
            const SizedBox(height: 24),
            const Text(
              'No Analyses Yet',
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
                color: AppColors.textPrimary,
              ),
            ),
            const SizedBox(height: 12),
            const Text(
              'Start analyzing your cricket shots to see your history here',
              style: TextStyle(
                fontSize: 14,
                color: AppColors.textSecondary,
                height: 1.5,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 24),
            ElevatedButton.icon(
              onPressed: () {
                // Navigate to analyze tab
                DefaultTabController.of(context).animateTo(1);
              },
              icon: const Icon(Icons.add_a_photo),
              label: const Text('Start Analyzing'),
              style: ElevatedButton.styleFrom(
                padding:
                    const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildNoResultsState() {
    return const Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.search_off, size: 64, color: AppColors.textDisabled),
          SizedBox(height: 16),
          Text(
            'No analyses match your filters',
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w500,
              color: AppColors.textPrimary,
            ),
          ),
          SizedBox(height: 8),
          Text(
            'Try adjusting your search or filters',
            style: TextStyle(
              fontSize: 14,
              color: AppColors.textSecondary,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildErrorState(String message) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.error_outline, size: 80, color: AppColors.error),
            const SizedBox(height: 24),
            const Text(
              'Error Loading History',
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
                color: AppColors.textPrimary,
              ),
            ),
            const SizedBox(height: 12),
            Text(
              message,
              style: const TextStyle(
                fontSize: 14,
                color: AppColors.textSecondary,
                height: 1.5,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 24),
            ElevatedButton.icon(
              onPressed: _onRefresh,
              icon: const Icon(Icons.refresh),
              label: const Text('Try Again'),
              style: ElevatedButton.styleFrom(
                padding:
                    const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildErrorBanner(String message) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(12),
      color: AppColors.error.withValues(alpha: 0.1),
      child: Row(
        children: [
          const Icon(Icons.error_outline, size: 20, color: AppColors.error),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              message,
              style: const TextStyle(
                fontSize: 13,
                color: AppColors.error,
              ),
            ),
          ),
          IconButton(
            icon: const Icon(Icons.close, size: 20, color: AppColors.error),
            onPressed: () {
              Provider.of<AnalysisHistoryProvider>(context, listen: false)
                  .clearError();
            },
            padding: EdgeInsets.zero,
            constraints: const BoxConstraints(),
          ),
        ],
      ),
    );
  }

  // Helper Methods

  List<AnalysisModel> _filterAndSortAnalyses(List<AnalysisModel> analyses) {
    var filtered = analyses.where((analysis) {
      // Filter by shot type
      final shotType = analysis.shotClassification?.predictedShot;
      final shotMatch = _filterBy == 'all' || shotType == _filterBy;

      // Filter by search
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

    if (start >= analyses.length) return [];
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
        label = 'Shot';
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
            ListTile(
              title: const Text('All Shots'),
              leading: Radio<String>(
                value: 'all',
                groupValue: _filterBy,
                onChanged: (value) {
                  setState(() {
                    _filterBy = value!;
                    _currentPage = 1;
                  });
                  Navigator.pop(context);
                },
              ),
            ),
            ...shotTypes.map((shotType) => ListTile(
                  title: Text(shotType),
                  leading: Radio<String>(
                    value: shotType,
                    groupValue: _filterBy,
                    onChanged: (value) {
                      setState(() {
                        _filterBy = value!;
                        _currentPage = 1;
                      });
                      Navigator.pop(context);
                    },
                  ),
                )),
          ],
        ),
      ),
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
          ],
        ),
      ),
    );
  }

  Widget _buildSortOption(String label, String sortBy, String sortOrder) {
    final isSelected = _sortBy == sortBy && _sortOrder == sortOrder;

    return ListTile(
      title: Text(label),
      leading: Radio<String>(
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
      ),
      selected: isSelected,
    );
  }
}
