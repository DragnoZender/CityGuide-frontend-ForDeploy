import 'package:flutter/material.dart';
import '../../services/api_service.dart';
import 'admin_users_screen.dart';
import 'admin_submissions_screen.dart';
import 'admin_places_screen.dart';
import 'admin_update_requests_screen.dart';

class AdminDashboardScreen extends StatefulWidget {
  const AdminDashboardScreen({super.key});

  @override
  State<AdminDashboardScreen> createState() => _AdminDashboardScreenState();
}

class _AdminDashboardScreenState extends State<AdminDashboardScreen>
    with SingleTickerProviderStateMixin {
  final _apiService = ApiService();
  Map<String, dynamic>? _stats;
  bool _isLoading = true;
  String? _error;
  late TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
    _loadStats();
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  Future<void> _loadStats() async {
    setState(() {
      _isLoading = true;
      _error = null;
    });

    try {
      final stats = await _apiService.getAdminStats();
      setState(() {
        _stats = stats;
        _isLoading = false;
      });
    } catch (e) {
      setState(() {
        _error = e.toString();
        _isLoading = false;
      });
    }
  }

  Widget _buildStatCard(String title, int value, IconData icon, Color color) {
    return Card(
      elevation: 2,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: color.withOpacity(0.1),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(icon, size: 32, color: color),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: const TextStyle(
                      fontSize: 14,
                      color: Colors.grey,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    value.toString(),
                    style: TextStyle(
                      fontSize: 28,
                      fontWeight: FontWeight.bold,
                      color: color,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }


  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;
    final isWideScreen = screenWidth > 900;
    final isMediumScreen = screenWidth > 600 && screenWidth <= 900;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Admin Dashboard'),
        backgroundColor: Colors.purple,
        foregroundColor: Colors.white,
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: _loadStats,
          ),
        ],
        bottom: TabBar(
          controller: _tabController,
          indicatorColor: Colors.white,
          labelColor: Colors.white,
          unselectedLabelColor: Colors.white70,
          tabs: const [
            Tab(
              icon: Icon(Icons.dashboard),
              text: 'Overview',
            ),
            Tab(
              icon: Icon(Icons.place),
              text: 'Places',
            ),
            Tab(
              icon: Icon(Icons.settings),
              text: 'Management',
            ),
          ],
        ),
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : _error != null
              ? Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const Icon(Icons.error, size: 64, color: Colors.red),
                      const SizedBox(height: 16),
                      Text(_error!),
                      const SizedBox(height: 16),
                      ElevatedButton(
                        onPressed: _loadStats,
                        child: const Text('Retry'),
                      ),
                    ],
                  ),
                )
              : TabBarView(
                  controller: _tabController,
                  children: [
                    _buildOverviewTab(isWideScreen, isMediumScreen),
                    _buildPlacesTab(isWideScreen, isMediumScreen),
                    _buildManagementTab(isWideScreen, isMediumScreen),
                  ],
                ),
    );
  }

  Widget _buildOverviewTab(bool isWideScreen, bool isMediumScreen) {
    return RefreshIndicator(
      onRefresh: _loadStats,
      child: SingleChildScrollView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: EdgeInsets.all(isWideScreen ? 32 : 16),
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 1400),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                _buildSectionHeader(
                  'System Overview',
                  Icons.dashboard,
                  Colors.blue,
                ),
                const SizedBox(height: 24),
                
                // Stats Grid
                LayoutBuilder(
                  builder: (context, constraints) {
                    int crossAxisCount = 2;
                    if (isWideScreen) {
                      crossAxisCount = 4;
                    } else if (isMediumScreen) {
                      crossAxisCount = 3;
                    }
                    
                    return GridView.count(
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      crossAxisCount: crossAxisCount,
                      crossAxisSpacing: 16,
                      mainAxisSpacing: 16,
                      childAspectRatio: isWideScreen ? 1.5 : 1.3,
                      children: [
                        _buildStatCard(
                          'Total Users',
                          _stats!['totalUsers'] ?? 0,
                          Icons.people,
                          Colors.blue,
                        ),
                        _buildStatCard(
                          'Active Users',
                          _stats!['activeUsers'] ?? 0,
                          Icons.person_outline,
                          Colors.green,
                        ),
                        _buildStatCard(
                          'Banned Users',
                          _stats!['bannedUsers'] ?? 0,
                          Icons.block,
                          Colors.red,
                        ),
                        _buildStatCard(
                          'Total Places',
                          _stats!['totalPlaces'] ?? 0,
                          Icons.place,
                          Colors.orange,
                        ),
                      ],
                    );
                  },
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildPlacesTab(bool isWideScreen, bool isMediumScreen) {
    return RefreshIndicator(
      onRefresh: _loadStats,
      child: SingleChildScrollView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: EdgeInsets.all(isWideScreen ? 32 : 16),
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 1400),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                _buildSectionHeader(
                  'Places Analytics',
                  Icons.place,
                  Colors.orange,
                ),
                const SizedBox(height: 24),
                
                // Submissions Stats
                LayoutBuilder(
                  builder: (context, constraints) {
                    int crossAxisCount = 2;
                    if (isWideScreen) {
                      crossAxisCount = 3;
                    } else if (isMediumScreen) {
                      crossAxisCount = 2;
                    }
                    
                    return GridView.count(
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      crossAxisCount: crossAxisCount,
                      crossAxisSpacing: 16,
                      mainAxisSpacing: 16,
                      childAspectRatio: isWideScreen ? 1.5 : 1.3,
                      children: [
                        _buildStatCard(
                          'Pending Submissions',
                          _stats!['pendingSubmissions'] ?? 0,
                          Icons.hourglass_empty,
                          Colors.amber,
                        ),
                        _buildStatCard(
                          'Approved Submissions',
                          _stats!['approvedSubmissions'] ?? 0,
                          Icons.check_circle,
                          Colors.teal,
                        ),
                        _buildStatCard(
                          'Pending Updates',
                          _stats!['pendingUpdates'] ?? 0,
                          Icons.update,
                          Colors.purple,
                        ),
                      ],
                    );
                  },
                ),
                
                const SizedBox(height: 32),
                
                // Analytics Section
                if (isWideScreen)
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        child: _buildCategorySection(),
                      ),
                      const SizedBox(width: 24),
                      Expanded(
                        child: _buildCitySection(),
                      ),
                    ],
                  )
                else
                  Column(
                    children: [
                      _buildCategorySection(),
                      const SizedBox(height: 16),
                      _buildCitySection(),
                    ],
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildManagementTab(bool isWideScreen, bool isMediumScreen) {
    return RefreshIndicator(
      onRefresh: _loadStats,
      child: SingleChildScrollView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: EdgeInsets.all(isWideScreen ? 32 : 16),
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 1400),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                _buildSectionHeader(
                  'Management Tools',
                  Icons.settings,
                  Colors.purple,
                ),
                const SizedBox(height: 24),
                
                // Management Cards
                if (isWideScreen || isMediumScreen)
                  GridView.count(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    crossAxisCount: isMediumScreen ? 2 : 4,
                    crossAxisSpacing: 16,
                    mainAxisSpacing: 16,
                    childAspectRatio: isWideScreen ? 1.8 : 1.5,
                    children: [
                      _buildManagementCard(
                        icon: Icons.people,
                        color: Colors.blue,
                        title: 'Manage Users',
                        subtitle: 'View, ban, or delete users',
                        onTap: () {
                          Navigator.of(context).push(
                            MaterialPageRoute(
                              builder: (context) => const AdminUsersScreen(),
                            ),
                          ).then((_) => _loadStats());
                        },
                      ),
                      _buildManagementCard(
                        icon: Icons.place,
                        color: Colors.green,
                        title: 'Manage Places',
                        subtitle: 'View and delete places',
                        onTap: () {
                          Navigator.of(context).push(
                            MaterialPageRoute(
                              builder: (context) => const AdminPlacesScreen(),
                            ),
                          ).then((_) => _loadStats());
                        },
                      ),
                      _buildManagementCard(
                        icon: Icons.pending_actions,
                        color: Colors.orange,
                        title: 'Review Submissions',
                        subtitle: '${_stats!['pendingSubmissions'] ?? 0} pending',
                        onTap: () {
                          Navigator.of(context).push(
                            MaterialPageRoute(
                              builder: (context) => const AdminSubmissionsScreen(),
                            ),
                          ).then((_) => _loadStats());
                        },
                      ),
                      _buildManagementCard(
                        icon: Icons.update,
                        color: Colors.purple,
                        title: 'Update Requests',
                        subtitle: '${_stats!['pendingUpdates'] ?? 0} pending',
                        onTap: () {
                          Navigator.of(context).push(
                            MaterialPageRoute(
                              builder: (context) => const AdminUpdateRequestsScreen(),
                            ),
                          ).then((_) => _loadStats());
                        },
                      ),
                    ],
                  )
                else
                  Column(
                    children: [
                      _buildManagementListTile(
                        icon: Icons.people,
                        color: Colors.blue,
                        title: 'Manage Users',
                        subtitle: 'View, ban, or delete users',
                        onTap: () {
                          Navigator.of(context).push(
                            MaterialPageRoute(
                              builder: (context) => const AdminUsersScreen(),
                            ),
                          ).then((_) => _loadStats());
                        },
                      ),
                      const SizedBox(height: 8),
                      _buildManagementListTile(
                        icon: Icons.place,
                        color: Colors.green,
                        title: 'Manage Places',
                        subtitle: 'View and delete places',
                        onTap: () {
                          Navigator.of(context).push(
                            MaterialPageRoute(
                              builder: (context) => const AdminPlacesScreen(),
                            ),
                          ).then((_) => _loadStats());
                        },
                      ),
                      const SizedBox(height: 8),
                      _buildManagementListTile(
                        icon: Icons.pending_actions,
                        color: Colors.orange,
                        title: 'Review Submissions',
                        subtitle: '${_stats!['pendingSubmissions'] ?? 0} pending reviews',
                        onTap: () {
                          Navigator.of(context).push(
                            MaterialPageRoute(
                              builder: (context) => const AdminSubmissionsScreen(),
                            ),
                          ).then((_) => _loadStats());
                        },
                      ),
                      const SizedBox(height: 8),
                      _buildManagementListTile(
                        icon: Icons.update,
                        color: Colors.purple,
                        title: 'Review Update Requests',
                        subtitle: '${_stats!['pendingUpdates'] ?? 0} pending updates',
                        onTap: () {
                          Navigator.of(context).push(
                            MaterialPageRoute(
                              builder: (context) => const AdminUpdateRequestsScreen(),
                            ),
                          ).then((_) => _loadStats());
                        },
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

  Widget _buildSectionHeader(String title, IconData icon, Color color) {
    return Row(
      children: [
        Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: color.withOpacity(0.2),
            borderRadius: BorderRadius.circular(12),
          ),
          child: Icon(icon, size: 28, color: color),
        ),
        const SizedBox(width: 16),
        Text(
          title,
          style: TextStyle(
            fontSize: 24,
            fontWeight: FontWeight.bold,
            color: Colors.grey.shade800,
          ),
        ),
      ],
    );
  }

  Widget _buildCategorySection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Places by Category',
          style: TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 12),
        if (_stats!['placesByCategory'] != null && (_stats!['placesByCategory'] as List).isNotEmpty)
          Card(
            elevation: 2,
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                children: (_stats!['placesByCategory'] as List).map((item) {
                  return Padding(
                    padding: const EdgeInsets.symmetric(vertical: 10),
                    child: Row(
                      children: [
                        Expanded(
                          child: Text(
                            item['_id'] ?? 'Unknown',
                            style: const TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                          decoration: BoxDecoration(
                            color: Colors.blue.shade100,
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: Text(
                            '${item['count']}',
                            style: const TextStyle(
                              fontWeight: FontWeight.bold,
                              fontSize: 16,
                              color: Colors.blue,
                            ),
                          ),
                        ),
                      ],
                    ),
                  );
                }).toList(),
              ),
            ),
          ),
      ],
    );
  }

  Widget _buildCitySection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Places by City',
          style: TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 12),
        if (_stats!['placesByCity'] != null && (_stats!['placesByCity'] as List).isNotEmpty)
          Card(
            elevation: 2,
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                children: (_stats!['placesByCity'] as List).take(5).map((item) {
                  return Padding(
                    padding: const EdgeInsets.symmetric(vertical: 10),
                    child: Row(
                      children: [
                        Expanded(
                          child: Text(
                            item['_id'] ?? 'Unknown',
                            style: const TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                          decoration: BoxDecoration(
                            color: Colors.orange.shade100,
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: Text(
                            '${item['count']}',
                            style: const TextStyle(
                              fontWeight: FontWeight.bold,
                              fontSize: 16,
                              color: Colors.orange,
                            ),
                          ),
                        ),
                      ],
                    ),
                  );
                }).toList(),
              ),
            ),
          ),
      ],
    );
  }

  Widget _buildManagementCard({
    required IconData icon,
    required Color color,
    required String title,
    required String subtitle,
    required VoidCallback onTap,
  }) {
    return Card(
      elevation: 2,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: color.withOpacity(0.1),
                  shape: BoxShape.circle,
                ),
                child: Icon(icon, size: 32, color: color),
              ),
              const SizedBox(height: 12),
              Text(
                title,
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 4),
              Text(
                subtitle,
                style: TextStyle(
                  fontSize: 12,
                  color: Colors.grey.shade600,
                ),
                textAlign: TextAlign.center,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildManagementListTile({
    required IconData icon,
    required Color color,
    required String title,
    required String subtitle,
    required VoidCallback onTap,
  }) {
    return Card(
      child: ListTile(
        leading: Icon(icon, color: color),
        title: Text(title),
        subtitle: Text(subtitle),
        trailing: const Icon(Icons.arrow_forward_ios),
        onTap: onTap,
      ),
    );
  }
}
