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

class _AdminDashboardScreenState extends State<AdminDashboardScreen> {
  final _apiService = ApiService();
  Map<String, dynamic>? _stats;
  bool _isLoading = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    _loadStats();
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
    elevation: 4,
    child: Padding(
      padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 8),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(icon, size: 36, color: color),
          const SizedBox(height: 6),
          Text(
            value.toString(),
            style: TextStyle(
              fontSize: 28,
              fontWeight: FontWeight.bold,
              color: color,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            title,
            textAlign: TextAlign.center,
            style: const TextStyle(
              fontSize: 13,
              color: Colors.grey,
            ),
          ),
        ],
      ),
    ),
  );
}


  @override
  Widget build(BuildContext context) {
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
              : RefreshIndicator(
                  onRefresh: _loadStats,
                  child: SingleChildScrollView(
                    physics: const AlwaysScrollableScrollPhysics(),
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        const Text(
                          'Overview',
                          style: TextStyle(
                            fontSize: 24,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 16),
                        
                        // Stats Grid
                        GridView.count(
                          crossAxisCount: 2,
                          shrinkWrap: true,
                          physics: const NeverScrollableScrollPhysics(),
                          crossAxisSpacing: 16,
                          mainAxisSpacing: 16,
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
                              Icons.person,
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
                            _buildStatCard(
                              'Pending',
                              _stats!['pendingSubmissions'] ?? 0,
                              Icons.hourglass_empty,
                              Colors.amber,
                            ),
                            _buildStatCard(
                              'Approved',
                              _stats!['approvedSubmissions'] ?? 0,
                              Icons.check_circle,
                              Colors.green,
                            ),
                            _buildStatCard(
                              'Pending Updates',
                              _stats!['pendingUpdates'] ?? 0,
                              Icons.update,
                              Colors.purple,
                            ),
                          ],
                        ),
                        
                        const SizedBox(height: 24),
                        
                        // Places by Category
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
                            child: Padding(
                              padding: const EdgeInsets.all(16),
                              child: Column(
                                children: (_stats!['placesByCategory'] as List).map((item) {
                                  return Padding(
                                    padding: const EdgeInsets.symmetric(vertical: 8),
                                    child: Row(
                                      children: [
                                        Expanded(
                                          child: Text(
                                            item['_id'] ?? 'Unknown',
                                            style: const TextStyle(fontSize: 16),
                                          ),
                                        ),
                                        Container(
                                          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                                          decoration: BoxDecoration(
                                            color: Colors.blue.shade100,
                                            borderRadius: BorderRadius.circular(12),
                                          ),
                                          child: Text(
                                            '${item['count']}',
                                            style: const TextStyle(
                                              fontWeight: FontWeight.bold,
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
                        
                        const SizedBox(height: 24),
                        
                        // Places by City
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
                            child: Padding(
                              padding: const EdgeInsets.all(16),
                              child: Column(
                                children: (_stats!['placesByCity'] as List).take(5).map((item) {
                                  return Padding(
                                    padding: const EdgeInsets.symmetric(vertical: 8),
                                    child: Row(
                                      children: [
                                        Expanded(
                                          child: Text(
                                            item['_id'] ?? 'Unknown',
                                            style: const TextStyle(fontSize: 16),
                                          ),
                                        ),
                                        Container(
                                          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                                          decoration: BoxDecoration(
                                            color: Colors.orange.shade100,
                                            borderRadius: BorderRadius.circular(12),
                                          ),
                                          child: Text(
                                            '${item['count']}',
                                            style: const TextStyle(
                                              fontWeight: FontWeight.bold,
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
                        
                        const SizedBox(height: 24),
                        
                        // Management Options
                        const Text(
                          'Management',
                          style: TextStyle(
                            fontSize: 24,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 16),
                        
                        Card(
                          child: ListTile(
                            leading: const Icon(Icons.people, color: Colors.blue),
                            title: const Text('Manage Users'),
                            subtitle: const Text('View, ban, or delete users'),
                            trailing: const Icon(Icons.arrow_forward_ios),
                            onTap: () {
                              Navigator.of(context).push(
                                MaterialPageRoute(
                                  builder: (context) => const AdminUsersScreen(),
                                ),
                              ).then((_) => _loadStats());
                            },
                          ),
                        ),
                        const SizedBox(height: 8),
                        
                        Card(
                          child: ListTile(
                            leading: const Icon(Icons.place, color: Colors.green),
                            title: const Text('Manage Places'),
                            subtitle: const Text('View and delete places'),
                            trailing: const Icon(Icons.arrow_forward_ios),
                            onTap: () {
                              Navigator.of(context).push(
                                MaterialPageRoute(
                                  builder: (context) => const AdminPlacesScreen(),
                                ),
                              ).then((_) => _loadStats());
                            },
                          ),
                        ),
                        const SizedBox(height: 8),
                        
                        Card(
                          child: ListTile(
                            leading: const Icon(Icons.pending_actions, color: Colors.orange),
                            title: const Text('Review Submissions'),
                            subtitle: Text('${_stats!['pendingSubmissions'] ?? 0} pending reviews'),
                            trailing: const Icon(Icons.arrow_forward_ios),
                            onTap: () {
                              Navigator.of(context).push(
                                MaterialPageRoute(
                                  builder: (context) => const AdminSubmissionsScreen(),
                                ),
                              ).then((_) => _loadStats());
                            },
                          ),
                        ),
                        const SizedBox(height: 8),
                        
                        Card(
                          child: ListTile(
                            leading: const Icon(Icons.update, color: Colors.purple),
                            title: const Text('Review Update Requests'),
                            subtitle: Text('${_stats!['pendingUpdates'] ?? 0} pending updates'),
                            trailing: const Icon(Icons.arrow_forward_ios),
                            onTap: () {
                              Navigator.of(context).push(
                                MaterialPageRoute(
                                  builder: (context) => const AdminUpdateRequestsScreen(),
                                ),
                              ).then((_) => _loadStats());
                            },
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
    );
  }
}
