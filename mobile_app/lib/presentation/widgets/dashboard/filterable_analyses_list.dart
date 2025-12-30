import 'package:flutter/material.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/text_styles.dart';
import '../../../data/models/analysis_model.dart';
import '../../screens/analysis/analysis_results_screen.dart';

/// Filterable Analyses List Widget
///
/// Displays a list of cricket shot analyses with search, filter, and sort
/// capabilities matching the web dashboard functionality.
///
/// Features:
/// - Search by title/description
/// - Filter by shot type
/// - Sort by date/score/shot type
/// - Sort order toggle (ascending/descending)
/// - Results count display
/// - Clear filters functionality
/// - Tap to view analysis details
/// - Empty and loading states
///
/// Usage:
/// ```dart
/// FilterableAnalysesList(
///   analyses: analysesList,
///   onAnalysisTap: (analysis) => Navigator.push(...),
/// )
/// ```
///
/// @author Cricket Analysis Team
/// @version 2.0.0 - Matches web dashboard FilterableAnalysesList.tsx
class FilterableAnalysesList extends StatefulWidget {
  /// List of analyses to display and filter
  final List<AnalysisModel> analyses;

  /// Callback when analysis card is tapped
  final Function(AnalysisModel)? onAnalysisTap;

  /// Show loading state
  final bool isLoading;

  /// Custom empty state message
  final String? emptyMessage;

  const FilterableAnalysesList({
    super.key,
    required this.analyses,
    this.onAnalysisTap,
    this.isLoading = false,
    this.emptyMessage,
  });

  @override
  State<FilterableAnalysesList> createState() => _FilterableAnalysesListState();
}

class _FilterableAnalysesListState extends State<FilterableAnalysesList> {
  // Filter state
  String _searchQuery = '';
  String? _selectedShotType;
  String _sortBy = 'date'; // 'date', 'score', 'shot'
  bool _sortAscending = false;

  // Available shot types for filter (matches AppColors.shotTypeColors)
  final List<String> _shotTypes = [
    'Pull Shot',
    'Drive',
    'Leg Glance',
    'Sweep Shot',
    'Cover Drive',
    'Cut Shot',
    'Hook Shot',
    'Defensive',
  ];

  /// Get filtered and sorted analyses based on current filter state
  List<AnalysisModel> get _filteredAnalyses {
    var filtered = widget.analyses.where((analysis) {
      // Search filter
      if (_searchQuery.isNotEmpty) {
        final query = _searchQuery.toLowerCase();
        final matchesTitle =
            (analysis.title ?? '').toLowerCase().contains(query);
        final matchesDescription =
            (analysis.description ?? '').toLowerCase().contains(query);
        final matchesShot =
            (analysis.shotType ?? '').toLowerCase().contains(query);
        if (!matchesTitle && !matchesDescription && !matchesShot) {
          return false;
        }
      }

      // Shot type filter
      if (_selectedShotType != null && analysis.shotType != _selectedShotType) {
        return false;
      }

      return true;
    }).toList();

    // Sort
    filtered.sort((a, b) {
      int comparison = 0;
      switch (_sortBy) {
        case 'score':
          comparison = (a.overallScore ?? 0).compareTo(b.overallScore ?? 0);
          break;
        case 'shot':
          comparison = (a.shotType ?? '').compareTo(b.shotType ?? '');
          break;
        case 'date':
        default:
          comparison = a.createdAt.compareTo(b.createdAt);
          break;
      }
      return _sortAscending ? comparison : -comparison;
    });

    return filtered;
  }

  /// Clear all filters
  void _clearFilters() {
    setState(() {
      _searchQuery = '';
      _selectedShotType = null;
      _sortBy = 'date';
      _sortAscending = false;
    });
  }

  /// Check if any filters are active
  bool get _hasActiveFilters {
    return _searchQuery.isNotEmpty || _selectedShotType != null;
  }

  @override
  Widget build(BuildContext context) {
    final filteredAnalyses = _filteredAnalyses;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Search bar
        _buildSearchBar(),
        const SizedBox(height: 12),

        // Filters and sort controls
        _buildFilterControls(),
        const SizedBox(height: 16),

        // Results count and clear filters
        _buildResultsHeader(filteredAnalyses.length),
        const SizedBox(height: 12),

        // Analyses list or empty state
        Expanded(
          child: widget.isLoading
              ? _buildLoadingState()
              : filteredAnalyses.isEmpty
                  ? _buildEmptyState()
                  : _buildAnalysesList(filteredAnalyses),
        ),
      ],
    );
  }

  /// Search bar widget
  Widget _buildSearchBar() {
    return TextField(
      onChanged: (value) => setState(() => _searchQuery = value),
      decoration: InputDecoration(
        hintText: 'Search analyses...',
        prefixIcon: const Icon(Icons.search, color: AppColors.textSecondary),
        suffixIcon: _searchQuery.isNotEmpty
            ? IconButton(
                icon: const Icon(Icons.clear, color: AppColors.textSecondary),
                onPressed: () => setState(() => _searchQuery = ''),
              )
            : null,
        filled: true,
        fillColor: AppColors.surface,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: AppColors.border),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: AppColors.border),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: AppColors.primary, width: 2),
        ),
        contentPadding:
            const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      ),
    );
  }

  /// Filter and sort controls
  Widget _buildFilterControls() {
    return Row(
      children: [
        // Shot type filter dropdown
        Expanded(
          child: _buildDropdown(
            value: _selectedShotType,
            hint: 'Shot Type',
            icon: Icons.sports_cricket,
            items: _shotTypes,
            onChanged: (value) => setState(() => _selectedShotType = value),
          ),
        ),
        const SizedBox(width: 8),

        // Sort by dropdown
        Expanded(
          child: _buildDropdown(
            value: _sortBy,
            hint: 'Sort By',
            icon: Icons.sort,
            items: const ['date', 'score', 'shot'],
            displayNames: const {
              'date': 'Date',
              'score': 'Score',
              'shot': 'Shot Type',
            },
            onChanged: (value) => setState(() => _sortBy = value ?? 'date'),
          ),
        ),
        const SizedBox(width: 8),

        // Sort order toggle
        Container(
          decoration: BoxDecoration(
            color: AppColors.surface,
            border: Border.all(color: AppColors.border),
            borderRadius: BorderRadius.circular(12),
          ),
          child: IconButton(
            icon: Icon(
              _sortAscending ? Icons.arrow_upward : Icons.arrow_downward,
              color: AppColors.primary,
            ),
            onPressed: () => setState(() => _sortAscending = !_sortAscending),
            tooltip: _sortAscending ? 'Ascending' : 'Descending',
          ),
        ),
      ],
    );
  }

  /// Generic dropdown builder
  Widget _buildDropdown({
    required String? value,
    required String hint,
    required IconData icon,
    required List<String> items,
    Map<String, String>? displayNames,
    required Function(String?) onChanged,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12),
      decoration: BoxDecoration(
        color: AppColors.surface,
        border: Border.all(color: AppColors.border),
        borderRadius: BorderRadius.circular(12),
      ),
      child: DropdownButtonHideUnderline(
        child: DropdownButton<String>(
          value: value,
          hint: Row(
            children: [
              Icon(icon, size: 18, color: AppColors.textSecondary),
              const SizedBox(width: 8),
              Text(hint,
                  style: TextStyles.body2
                      .copyWith(color: AppColors.textSecondary)),
            ],
          ),
          isExpanded: true,
          icon:
              const Icon(Icons.arrow_drop_down, color: AppColors.textSecondary),
          items: items.map((item) {
            final displayName = displayNames?[item] ?? item;
            return DropdownMenuItem(
              value: item,
              child: Text(displayName, style: TextStyles.body2),
            );
          }).toList(),
          onChanged: onChanged,
        ),
      ),
    );
  }

  /// Results header with count and clear button
  Widget _buildResultsHeader(int count) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          '$count ${count == 1 ? 'result' : 'results'}',
          style: TextStyles.body2.copyWith(
            color: AppColors.textSecondary,
            fontWeight: FontWeight.w500,
          ),
        ),
        if (_hasActiveFilters)
          TextButton(
            onPressed: _clearFilters,
            child: Text(
              'Clear filters',
              style: TextStyles.body2.copyWith(
                color: AppColors.primary,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
      ],
    );
  }

  /// Analyses list view
  Widget _buildAnalysesList(List<AnalysisModel> analyses) {
    return ListView.separated(
      itemCount: analyses.length,
      separatorBuilder: (context, index) => const SizedBox(height: 12),
      itemBuilder: (context, index) {
        return _AnalysisCard(
          analysis: analyses[index],
          onTap: () {
            if (widget.onAnalysisTap != null) {
              widget.onAnalysisTap!(analyses[index]);
            } else {
              // Default navigation
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) =>
                      AnalysisResultsScreen(analysis: analyses[index]),
                ),
              );
            }
          },
        );
      },
    );
  }

  /// Loading state
  Widget _buildLoadingState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const CircularProgressIndicator(color: AppColors.primary),
          const SizedBox(height: 16),
          Text(
            'Loading analyses...',
            style: TextStyles.body1.copyWith(color: AppColors.textSecondary),
          ),
        ],
      ),
    );
  }

  /// Empty state
  Widget _buildEmptyState() {
    final message = widget.emptyMessage ??
        (_hasActiveFilters
            ? 'No analyses match your filters'
            : 'No analyses yet. Upload your first video!');

    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            _hasActiveFilters ? Icons.search_off : Icons.video_library_outlined,
            size: 64,
            color: AppColors.textTertiary,
          ),
          const SizedBox(height: 16),
          Text(
            message,
            style: TextStyles.body1.copyWith(color: AppColors.textSecondary),
            textAlign: TextAlign.center,
          ),
          if (_hasActiveFilters) ...[
            const SizedBox(height: 16),
            TextButton(
              onPressed: _clearFilters,
              child: Text(
                'Clear filters',
                style: TextStyles.button.copyWith(color: AppColors.primary),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

/// Analysis Card Widget
///
/// Individual card displaying analysis summary
class _AnalysisCard extends StatelessWidget {
  final AnalysisModel analysis;
  final VoidCallback onTap;

  const _AnalysisCard({
    required this.analysis,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final score = analysis.overallScore ?? 0;
    final scoreColor = AppColors.getScoreColor(score);
    final shotType = analysis.shotType ?? 'Unknown';
    final shotColor = AppColors.getShotTypeColor(shotType);

    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: const BorderSide(color: AppColors.borderLight),
      ),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Header: Shot type and score
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  // Shot type badge
                  Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                    decoration: BoxDecoration(
                      color: shotColor.withAlpha((0.1 * 255).round()),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Text(
                      shotType,
                      style: TextStyles.caption.copyWith(
                        color: shotColor,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),

                  // Score badge
                  Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                    decoration: BoxDecoration(
                      color: scoreColor.withAlpha((0.1 * 255).round()),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Text(
                      '${score.toInt()}',
                      style: TextStyles.h3.copyWith(
                        color: scoreColor,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),

              // Title or default text
              Text(
                analysis.title ?? 'Analysis #${analysis.id.substring(0, 8)}',
                style: TextStyles.h4.copyWith(fontWeight: FontWeight.w600),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
              const SizedBox(height: 4),

              // Date
              Text(
                _formatDate(analysis.createdAt),
                style:
                    TextStyles.body2.copyWith(color: AppColors.textSecondary),
              ),
            ],
          ),
        ),
      ),
    );
  }

  /// Format date for display
  String _formatDate(DateTime? date) {
    if (date == null) return 'Unknown date';
    final now = DateTime.now();
    final difference = now.difference(date);

    if (difference.inDays == 0) return 'Today';
    if (difference.inDays == 1) return 'Yesterday';
    if (difference.inDays < 7) return '${difference.inDays} days ago';
    if (difference.inDays < 30)
      return '${(difference.inDays / 7).floor()} weeks ago';
    if (difference.inDays < 365)
      return '${(difference.inDays / 30).floor()} months ago';
    return '${date.day}/${date.month}/${date.year}';
  }
}
