import 'package:flutter/material.dart';
import 'package:fl_chart/fl_chart.dart';
import '../models/place.dart';
import '../services/api_service.dart';
import 'edit_place_screen.dart';

class PropertyDashboardScreen extends StatefulWidget {
  final Place place;

  const PropertyDashboardScreen({
    super.key,
    required this.place,
  });

  @override
  State<PropertyDashboardScreen> createState() => _PropertyDashboardScreenState();
}

class _PropertyDashboardScreenState extends State<PropertyDashboardScreen> {
  final _apiService = ApiService();
  
  // Reviews data
  List<dynamic> _allReviews = [];
  List<dynamic> _filteredReviews = [];
  bool _isLoadingReviews = true;
  String? _reviewsError;
  
  // Filter state
  int? _selectedRatingFilter;
  String _sortBy = 'newest';
  
  // Statistics
  Map<int, int> _ratingCounts = {5: 0, 4: 0, 3: 0, 2: 0, 1: 0};
  double _averageRating = 0.0;
  int _totalReviews = 0;
  
  // Analytics data
  Map<String, int> _reviewsPerDay = {};
  List<double> _ratingTrend = [];

  @override
  void initState() {
    super.initState();
    _loadReviews();
  }

  Future<void> _loadReviews() async {
    setState(() {
      _isLoadingReviews = true;
      _reviewsError = null;
    });

    try {
      final data = await _apiService.getPlaceReviews(widget.place.id);
      final reviews = data['reviews'] as List;
      
      setState(() {
        _allReviews = reviews;
        _totalReviews = data['totalReviews'] ?? reviews.length;
        _averageRating = (data['averageRating'] ?? 0.0).toDouble();
        _calculateRatingCounts();
        _calculateAnalytics();
        _applyFilters();
        _isLoadingReviews = false;
      });
    } catch (e) {
      setState(() {
        _reviewsError = e.toString();
        _isLoadingReviews = false;
      });
    }
  }

  void _calculateRatingCounts() {
    _ratingCounts = {5: 0, 4: 0, 3: 0, 2: 0, 1: 0};
    for (var review in _allReviews) {
      final rating = review['rating'] as int;
      _ratingCounts[rating] = (_ratingCounts[rating] ?? 0) + 1;
    }
  }

  void _calculateAnalytics() {
    // Reviews per day
    _reviewsPerDay = {};
    for (var review in _allReviews) {
      final date = DateTime.parse(review['createdAt']);
      final dateKey = '${date.year}-${date.month.toString().padLeft(2, '0')}-${date.day.toString().padLeft(2, '0')}';
      _reviewsPerDay[dateKey] = (_reviewsPerDay[dateKey] ?? 0) + 1;
    }
    
    // Rating trend (last 30 days)
    _ratingTrend = [];
    final sortedReviews = List.from(_allReviews)
      ..sort((a, b) => DateTime.parse(a['createdAt']).compareTo(DateTime.parse(b['createdAt'])));
    
    for (var i = 0; i < sortedReviews.length; i++) {
      final rating = sortedReviews[i]['rating'] as int;
      if (i == 0) {
        _ratingTrend.add(rating.toDouble());
      } else {
        final prevAvg = _ratingTrend.last;
        final newAvg = ((prevAvg * i) + rating) / (i + 1);
        _ratingTrend.add(newAvg);
      }
    }
  }

  void _applyFilters() {
    List<dynamic> filtered = List.from(_allReviews);
    
    if (_selectedRatingFilter != null) {
      filtered = filtered.where((review) => review['rating'] == _selectedRatingFilter).toList();
    }
    
    filtered.sort((a, b) {
      switch (_sortBy) {
        case 'newest':
          return DateTime.parse(b['createdAt']).compareTo(DateTime.parse(a['createdAt']));
        case 'oldest':
          return DateTime.parse(a['createdAt']).compareTo(DateTime.parse(b['createdAt']));
        case 'highest':
          return (b['rating'] as int).compareTo(a['rating'] as int);
        case 'lowest':
          return (a['rating'] as int).compareTo(b['rating'] as int);
        default:
          return 0;
      }
    });
    
    setState(() {
      _filteredReviews = filtered;
    });
  }

  Future<void> _replyToReview(String reviewId, String currentReply) async {
    final controller = TextEditingController(text: currentReply);
    
    final reply = await showDialog<String>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Reply to Review'),
        content: TextField(
          controller: controller,
          decoration: const InputDecoration(
            labelText: 'Your Reply',
            hintText: 'Thank you for your feedback...',
            border: OutlineInputBorder(),
          ),
          maxLines: 4,
          maxLength: 500,
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(context, controller.text.trim()),
            child: const Text('Send Reply'),
          ),
        ],
      ),
    );

    if (reply != null && reply.isNotEmpty && mounted) {
      try {
        await _apiService.replyToReview(widget.place.id, reviewId, reply);
        
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Reply sent successfully'),
              backgroundColor: Colors.green,
            ),
          );
          _loadReviews();
        }
      } catch (e) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(e.toString()),
              backgroundColor: Colors.red,
            ),
          );
        }
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Property Dashboard'),
        backgroundColor: Colors.blue,
        foregroundColor: Colors.white,
      ),
      body: LayoutBuilder(
        builder: (context, constraints) {
          final isWideScreen = constraints.maxWidth > 1200;
          final isMediumScreen = constraints.maxWidth > 800 && constraints.maxWidth <= 1200;
          
          if (isWideScreen || isMediumScreen) {
            return _buildWebLayout(isWideScreen);
          } else {
            return _buildMobileLayout();
          }
        },
      ),
    );
  }


  Widget _buildWebLayout(bool isWideScreen) {
    return Center(
      child: ConstrainedBox(
        constraints: BoxConstraints(maxWidth: isWideScreen ? 1400 : 1100),
        child: _isLoadingReviews
            ? const Center(child: CircularProgressIndicator())
            : _reviewsError != null
                ? _buildErrorState()
                : SingleChildScrollView(
                    padding: const EdgeInsets.all(24),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // Header Section
                        _buildHeaderSection(),
                        const SizedBox(height: 32),
                        
                        // Analytics Grid
                        _buildAnalyticsGrid(isWideScreen),
                        const SizedBox(height: 32),
                        
                        // Charts Section
                        _buildChartsSection(isWideScreen),
                        const SizedBox(height: 32),
                        
                        // Reviews Section
                        _buildReviewsSection(),
                      ],
                    ),
                  ),
      ),
    );
  }

  Widget _buildMobileLayout() {
    return _isLoadingReviews
        ? const Center(child: CircularProgressIndicator())
        : _reviewsError != null
            ? _buildErrorState()
            : SingleChildScrollView(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _buildHeaderSection(),
                    const SizedBox(height: 24),
                    _buildAnalyticsGrid(false),
                    const SizedBox(height: 24),
                    _buildChartsSection(false),
                    const SizedBox(height: 24),
                    _buildReviewsSection(),
                  ],
                ),
              );
  }

  Widget _buildErrorState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Icon(Icons.error, size: 64, color: Colors.red),
          const SizedBox(height: 16),
          Text(_reviewsError!),
          const SizedBox(height: 16),
          ElevatedButton(
            onPressed: _loadReviews,
            child: const Text('Retry'),
          ),
        ],
      ),
    );
  }

  Widget _buildHeaderSection() {
    return Card(
      elevation: 2,
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Row(
          children: [
            // Property Image
            ClipRRect(
              borderRadius: BorderRadius.circular(12),
              child: Image.network(
                widget.place.image,
                width: 120,
                height: 120,
                fit: BoxFit.cover,
                errorBuilder: (context, error, stackTrace) {
                  return Container(
                    width: 120,
                    height: 120,
                    color: Colors.grey.shade300,
                    child: const Icon(Icons.image, size: 48, color: Colors.grey),
                  );
                },
              ),
            ),
            const SizedBox(width: 24),
            
            // Property Info
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    widget.place.name,
                    style: const TextStyle(
                      fontSize: 28,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      Chip(
                        avatar: const Icon(Icons.category, size: 16),
                        label: Text(widget.place.category),
                        backgroundColor: Colors.purple.shade50,
                        visualDensity: VisualDensity.compact,
                      ),
                      Chip(
                        avatar: const Icon(Icons.location_city, size: 16),
                        label: Text(widget.place.city),
                        backgroundColor: Colors.blue.shade50,
                        visualDensity: VisualDensity.compact,
                      ),
                    ],
                  ),
                ],
              ),
            ),
            
            // Edit Button
            ElevatedButton.icon(
              onPressed: () async {
                final result = await Navigator.of(context).push(
                  MaterialPageRoute(
                    builder: (context) => EditPlaceScreen(place: widget.place),
                  ),
                );
                
                if (result == true && mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text('Update request submitted'),
                      backgroundColor: Colors.green,
                    ),
                  );
                  Navigator.pop(context, true);
                }
              },
              icon: const Icon(Icons.edit),
              label: const Text('Request Update'),
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.blue,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
              ),
            ),
          ],
        ),
      ),
    );
  }


  Widget _buildAnalyticsGrid(bool isWideScreen) {
    return GridView.count(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      crossAxisCount: isWideScreen ? 4 : 2,
      crossAxisSpacing: 16,
      mainAxisSpacing: 16,
      childAspectRatio: isWideScreen ? 1.5 : 1.3,
      children: [
        _buildStatCard(
          'Average Rating',
          _averageRating.toStringAsFixed(1),
          Icons.star,
          Colors.amber,
          '⭐',
        ),
        _buildStatCard(
          'Total Reviews',
          _totalReviews.toString(),
          Icons.rate_review,
          Colors.blue,
          '📝',
        ),
        _buildStatCard(
          'Positive Reviews',
          '${_ratingCounts[5]! + _ratingCounts[4]!}',
          Icons.thumb_up,
          Colors.green,
          '👍',
        ),
        _buildStatCard(
          'Needs Attention',
          '${_ratingCounts[1]! + _ratingCounts[2]!}',
          Icons.warning,
          Colors.orange,
          '⚠️',
        ),
      ],
    );
  }

  Widget _buildStatCard(String title, String value, IconData icon, Color color, String emoji) {
    return Card(
      elevation: 2,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  emoji,
                  style: const TextStyle(fontSize: 32),
                ),
                const SizedBox(width: 8),
                Icon(icon, size: 32, color: color),
              ],
            ),
            const SizedBox(height: 12),
            Text(
              value,
              style: TextStyle(
                fontSize: 32,
                fontWeight: FontWeight.bold,
                color: color,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              title,
              style: TextStyle(
                fontSize: 14,
                color: Colors.grey.shade600,
              ),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildChartsSection(bool isWideScreen) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Analytics & Insights',
          style: TextStyle(
            fontSize: 24,
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 16),
        
        if (isWideScreen)
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(child: _buildRatingDistributionChart()),
              const SizedBox(width: 16),
              Expanded(child: _buildRatingTrendChart()),
            ],
          )
        else
          Column(
            children: [
              _buildRatingDistributionChart(),
              const SizedBox(height: 16),
              _buildRatingTrendChart(),
            ],
          ),
        
        const SizedBox(height: 16),
        _buildReviewsTimelineChart(),
      ],
    );
  }

  Widget _buildRatingDistributionChart() {
    return Card(
      elevation: 2,
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const Text(
                  '📊 Rating Distribution',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 24),
            SizedBox(
              height: 250,
              child: _totalReviews > 0
                  ? BarChart(
                      BarChartData(
                        alignment: BarChartAlignment.spaceAround,
                        maxY: _ratingCounts.values.reduce((a, b) => a > b ? a : b).toDouble() * 1.2,
                        barTouchData: BarTouchData(
                          enabled: true,
                          touchTooltipData: BarTouchTooltipData(
                            getTooltipItem: (group, groupIndex, rod, rodIndex) {
                              final rating = 5 - group.x.toInt();
                              return BarTooltipItem(
                                '$rating⭐\n${rod.toY.toInt()} reviews',
                                const TextStyle(color: Colors.white),
                              );
                            },
                          ),
                        ),
                        titlesData: FlTitlesData(
                          show: true,
                          bottomTitles: AxisTitles(
                            sideTitles: SideTitles(
                              showTitles: true,
                              getTitlesWidget: (value, meta) {
                                final rating = 5 - value.toInt();
                                return Text('$rating⭐');
                              },
                            ),
                          ),
                          leftTitles: AxisTitles(
                            sideTitles: SideTitles(
                              showTitles: true,
                              reservedSize: 40,
                            ),
                          ),
                          topTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                          rightTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                        ),
                        gridData: FlGridData(
                          show: true,
                          drawVerticalLine: false,
                        ),
                        borderData: FlBorderData(show: false),
                        barGroups: List.generate(5, (index) {
                          final rating = 5 - index;
                          final count = _ratingCounts[rating] ?? 0;
                          return BarChartGroupData(
                            x: index,
                            barRods: [
                              BarChartRodData(
                                toY: count.toDouble(),
                                color: _getRatingColor(rating),
                                width: 40,
                                borderRadius: const BorderRadius.vertical(top: Radius.circular(4)),
                              ),
                            ],
                          );
                        }),
                      ),
                    )
                  : const Center(child: Text('No data available')),
            ),
          ],
        ),
      ),
    );
  }


  Widget _buildRatingTrendChart() {
    return Card(
      elevation: 2,
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              '📈 Average Rating Over Time',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 24),
            SizedBox(
              height: 250,
              child: _ratingTrend.isNotEmpty
                  ? LineChart(
                      LineChartData(
                        minY: 0,
                        maxY: 5,
                        lineBarsData: [
                          LineChartBarData(
                            spots: List.generate(
                              _ratingTrend.length,
                              (index) => FlSpot(index.toDouble(), _ratingTrend[index]),
                            ),
                            isCurved: true,
                            color: Colors.blue,
                            barWidth: 3,
                            dotData: FlDotData(
                              show: _ratingTrend.length < 20,
                            ),
                            belowBarData: BarAreaData(
                              show: true,
                              color: Colors.blue.withOpacity(0.1),
                            ),
                          ),
                        ],
                        titlesData: FlTitlesData(
                          bottomTitles: AxisTitles(
                            sideTitles: SideTitles(
                              showTitles: true,
                              reservedSize: 30,
                              getTitlesWidget: (value, meta) {
                                if (value.toInt() % (_ratingTrend.length ~/ 5 + 1) == 0) {
                                  return Text('${value.toInt() + 1}');
                                }
                                return const Text('');
                              },
                            ),
                          ),
                          leftTitles: AxisTitles(
                            sideTitles: SideTitles(
                              showTitles: true,
                              reservedSize: 40,
                              getTitlesWidget: (value, meta) {
                                return Text('${value.toStringAsFixed(1)}⭐');
                              },
                            ),
                          ),
                          topTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                          rightTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                        ),
                        gridData: FlGridData(
                          show: true,
                          drawVerticalLine: false,
                        ),
                        borderData: FlBorderData(show: true),
                      ),
                    )
                  : const Center(child: Text('No data available')),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildReviewsTimelineChart() {
    if (_reviewsPerDay.isEmpty) {
      return const SizedBox.shrink();
    }

    final sortedDates = _reviewsPerDay.keys.toList()..sort();
    final last30Days = sortedDates.length > 30 ? sortedDates.sublist(sortedDates.length - 30) : sortedDates;
    
    return Card(
      elevation: 2,
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              '🗓 Reviews Timeline (Last 30 Days)',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 24),
            SizedBox(
              height: 200,
              child: BarChart(
                BarChartData(
                  alignment: BarChartAlignment.spaceAround,
                  maxY: _reviewsPerDay.values.reduce((a, b) => a > b ? a : b).toDouble() * 1.2,
                  barTouchData: BarTouchData(
                    enabled: true,
                    touchTooltipData: BarTouchTooltipData(
                      getTooltipItem: (group, groupIndex, rod, rodIndex) {
                        final date = last30Days[group.x.toInt()];
                        return BarTooltipItem(
                          '$date\n${rod.toY.toInt()} reviews',
                          const TextStyle(color: Colors.white, fontSize: 12),
                        );
                      },
                    ),
                  ),
                  titlesData: FlTitlesData(
                    show: true,
                    bottomTitles: AxisTitles(
                      sideTitles: SideTitles(
                        showTitles: true,
                        reservedSize: 30,
                        getTitlesWidget: (value, meta) {
                          if (value.toInt() % 5 == 0 && value.toInt() < last30Days.length) {
                            final date = DateTime.parse(last30Days[value.toInt()]);
                            return Text('${date.month}/${date.day}', style: const TextStyle(fontSize: 10));
                          }
                          return const Text('');
                        },
                      ),
                    ),
                    leftTitles: AxisTitles(
                      sideTitles: SideTitles(
                        showTitles: true,
                        reservedSize: 40,
                      ),
                    ),
                    topTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                    rightTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                  ),
                  gridData: FlGridData(
                    show: true,
                    drawVerticalLine: false,
                  ),
                  borderData: FlBorderData(show: false),
                  barGroups: List.generate(last30Days.length, (index) {
                    final date = last30Days[index];
                    final count = _reviewsPerDay[date] ?? 0;
                    return BarChartGroupData(
                      x: index,
                      barRods: [
                        BarChartRodData(
                          toY: count.toDouble(),
                          color: Colors.green,
                          width: 8,
                          borderRadius: const BorderRadius.vertical(top: Radius.circular(2)),
                        ),
                      ],
                    );
                  }),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Color _getRatingColor(int rating) {
    switch (rating) {
      case 5:
        return Colors.green;
      case 4:
        return Colors.lightGreen;
      case 3:
        return Colors.amber;
      case 2:
        return Colors.orange;
      case 1:
        return Colors.red;
      default:
        return Colors.grey;
    }
  }


  Widget _buildReviewsSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Reviews Management',
          style: TextStyle(
            fontSize: 24,
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 16),
        
        // Filters Card
        Card(
          elevation: 2,
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Filter & Sort',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 12),
                
                // Rating filter chips
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    FilterChip(
                      label: const Text('All'),
                      selected: _selectedRatingFilter == null,
                      onSelected: (selected) {
                        setState(() {
                          _selectedRatingFilter = null;
                          _applyFilters();
                        });
                      },
                    ),
                    ...List.generate(5, (index) {
                      final rating = 5 - index;
                      return FilterChip(
                        label: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text('$rating'),
                            const SizedBox(width: 4),
                            const Icon(Icons.star, size: 14, color: Colors.amber),
                            const SizedBox(width: 4),
                            Text('(${_ratingCounts[rating]})'),
                          ],
                        ),
                        selected: _selectedRatingFilter == rating,
                        onSelected: (selected) {
                          setState(() {
                            _selectedRatingFilter = selected ? rating : null;
                            _applyFilters();
                          });
                        },
                      );
                    }),
                  ],
                ),
                const SizedBox(height: 12),
                
                // Sort dropdown
                Row(
                  children: [
                    const Text('Sort by: '),
                    const SizedBox(width: 8),
                    Expanded(
                      child: DropdownButton<String>(
                        value: _sortBy,
                        isExpanded: true,
                        items: const [
                          DropdownMenuItem(value: 'newest', child: Text('Newest First')),
                          DropdownMenuItem(value: 'oldest', child: Text('Oldest First')),
                          DropdownMenuItem(value: 'highest', child: Text('Highest Rating')),
                          DropdownMenuItem(value: 'lowest', child: Text('Lowest Rating')),
                        ],
                        onChanged: (value) {
                          if (value != null) {
                            setState(() {
                              _sortBy = value;
                              _applyFilters();
                            });
                          }
                        },
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 16),
        
        // Reviews count
        Text(
          'Showing ${_filteredReviews.length} of $_totalReviews reviews',
          style: TextStyle(
            color: Colors.grey.shade600,
            fontWeight: FontWeight.w500,
          ),
        ),
        const SizedBox(height: 16),
        
        // Reviews list in a fixed-height scrollable container
        SizedBox(
          height: 600, // Fixed height for the reviews section
          child: _filteredReviews.isEmpty
              ? Card(
                  child: Center(
                    child: Padding(
                      padding: const EdgeInsets.all(48),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(Icons.rate_review_outlined, size: 64, color: Colors.grey.shade400),
                          const SizedBox(height: 16),
                          Text(
                            _selectedRatingFilter != null
                                ? 'No reviews with $_selectedRatingFilter stars'
                                : 'No reviews yet',
                            style: const TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                )
              : ListView.builder(
                  itemCount: _filteredReviews.length,
                  itemBuilder: (context, index) {
                    return _buildReviewCard(_filteredReviews[index]);
                  },
                ),
        ),
      ],
    );
  }

  Widget _buildReviewCard(dynamic review) {
    final rating = review['rating'] as int;
    final userName = review['userName'] as String;
    final comment = review['comment'] as String;
    final createdAt = DateTime.parse(review['createdAt']);
    final ownerReply = review['ownerReply'] as String?;
    final reviewId = review['_id'] as String;
    
    return Card(
      margin: const EdgeInsets.only(bottom: 16),
      elevation: 2,
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Header
            Row(
              children: [
                CircleAvatar(
                  backgroundColor: Colors.blue,
                  radius: 24,
                  child: Text(
                    userName[0].toUpperCase(),
                    style: const TextStyle(color: Colors.white, fontSize: 20),
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        userName,
                        style: const TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 16,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        _formatDate(createdAt),
                        style: TextStyle(
                          color: Colors.grey.shade600,
                          fontSize: 13,
                        ),
                      ),
                    ],
                  ),
                ),
                // Rating stars
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                  decoration: BoxDecoration(
                    color: _getRatingColor(rating).withOpacity(0.1),
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(color: _getRatingColor(rating)),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        '$rating',
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          color: _getRatingColor(rating),
                        ),
                      ),
                      const SizedBox(width: 4),
                      Icon(Icons.star, size: 16, color: _getRatingColor(rating)),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            
            // Comment
            Text(
              comment,
              style: const TextStyle(fontSize: 15, height: 1.5),
            ),
            
            // Owner Reply
            if (ownerReply != null) ...[
              const SizedBox(height: 16),
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Colors.blue.shade50,
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: Colors.blue.shade200),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        const Icon(Icons.business, size: 18, color: Colors.blue),
                        const SizedBox(width: 8),
                        const Text(
                          'Owner Reply',
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                            color: Colors.blue,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Text(ownerReply),
                  ],
                ),
              ),
            ],
            
            // Reply Button
            const SizedBox(height: 12),
            Align(
              alignment: Alignment.centerRight,
              child: TextButton.icon(
                onPressed: () => _replyToReview(reviewId, ownerReply ?? ''),
                icon: Icon(ownerReply != null ? Icons.edit : Icons.reply),
                label: Text(ownerReply != null ? 'Edit Reply' : 'Reply'),
                style: TextButton.styleFrom(
                  foregroundColor: Colors.blue,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  String _formatDate(DateTime date) {
    final now = DateTime.now();
    final difference = now.difference(date);
    
    if (difference.inDays == 0) {
      if (difference.inHours == 0) {
        return '${difference.inMinutes} minutes ago';
      }
      return '${difference.inHours} hours ago';
    } else if (difference.inDays < 7) {
      return '${difference.inDays} days ago';
    } else if (difference.inDays < 30) {
      return '${(difference.inDays / 7).floor()} weeks ago';
    } else if (difference.inDays < 365) {
      return '${(difference.inDays / 30).floor()} months ago';
    } else {
      return '${(difference.inDays / 365).floor()} years ago';
    }
  }
}
