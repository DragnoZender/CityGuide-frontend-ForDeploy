import 'package:flutter/material.dart';
import '../../services/api_service.dart';

class AdminUpdateRequestsScreen extends StatefulWidget {
  const AdminUpdateRequestsScreen({super.key});

  @override
  State<AdminUpdateRequestsScreen> createState() => _AdminUpdateRequestsScreenState();
}

class _AdminUpdateRequestsScreenState extends State<AdminUpdateRequestsScreen> with SingleTickerProviderStateMixin {
  final _apiService = ApiService();
  late TabController _tabController;
  
  List<dynamic> _pendingUpdates = [];
  List<dynamic> _approvedUpdates = [];
  List<dynamic> _rejectedUpdates = [];
  
  bool _isLoading = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
    _loadUpdates();
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  Future<void> _loadUpdates() async {
    setState(() {
      _isLoading = true;
      _error = null;
    });

    try {
      final pending = await _apiService.getAllUpdateRequests(status: 'pending');
      final approved = await _apiService.getAllUpdateRequests(status: 'approved');
      final rejected = await _apiService.getAllUpdateRequests(status: 'rejected');
      
      setState(() {
        _pendingUpdates = pending;
        _approvedUpdates = approved;
        _rejectedUpdates = rejected;
        _isLoading = false;
      });
    } catch (e) {
      setState(() {
        _error = e.toString();
        _isLoading = false;
      });
    }
  }

  Future<void> _reviewUpdate(String updateId, String status) async {
    final notesController = TextEditingController();
    
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('${status == 'approved' ? 'Approve' : 'Reject'} Update'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text('Are you sure you want to ${status} this update request?'),
            const SizedBox(height: 16),
            TextField(
              controller: notesController,
              decoration: const InputDecoration(
                labelText: 'Admin Notes (Optional)',
                border: OutlineInputBorder(),
              ),
              maxLines: 3,
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(context, true),
            style: ElevatedButton.styleFrom(
              backgroundColor: status == 'approved' ? Colors.green : Colors.red,
            ),
            child: Text(status == 'approved' ? 'Approve' : 'Reject'),
          ),
        ],
      ),
    );

    if (confirmed == true) {
      try {
        await _apiService.reviewUpdateRequest(
          updateId,
          status,
          notesController.text.trim().isEmpty ? null : notesController.text.trim(),
        );
        
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('Update request $status successfully'),
              backgroundColor: Colors.green,
            ),
          );
          _loadUpdates();
        }
      } catch (e) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('Error: $e'), backgroundColor: Colors.red),
          );
        }
      }
    }
  }

  Widget _buildUpdateCard(dynamic update) {
    final placeName = update['placeName'] ?? 'Unknown Place';
    final updates = update['updates'] ?? {};
    final submittedBy = update['submittedBy'];
    final userName = submittedBy != null ? submittedBy['name'] : 'Unknown';
    final userEmail = submittedBy != null ? submittedBy['email'] : '';
    final status = update['status'] ?? 'pending';
    final adminNotes = update['adminNotes'];

    return Card(
      margin: const EdgeInsets.only(bottom: 16),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              placeName,
              style: const TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                const Icon(Icons.person, size: 16, color: Colors.grey),
                const SizedBox(width: 4),
                Text('$userName ($userEmail)', style: const TextStyle(fontSize: 12)),
              ],
            ),
            const SizedBox(height: 12),
            const Text(
              'Requested Changes:',
              style: TextStyle(
                fontWeight: FontWeight.bold,
                fontSize: 14,
              ),
            ),
            const SizedBox(height: 8),
            if (updates['name'] != null) ...[
              _buildChangeItem('Name', updates['name']),
              const SizedBox(height: 4),
            ],
            if (updates['category'] != null) ...[
              _buildChangeItem('Category', updates['category']),
              const SizedBox(height: 4),
            ],
            if (updates['description'] != null) ...[
              _buildChangeItem('Description', updates['description']),
              const SizedBox(height: 4),
            ],
            if (updates['image'] != null) ...[
              _buildChangeItem('Image URL', updates['image']),
            ],
            if (status == 'pending') ...[
              const SizedBox(height: 16),
              Row(
                children: [
                  Expanded(
                    child: ElevatedButton.icon(
                      onPressed: () => _reviewUpdate(update['_id'], 'approved'),
                      icon: const Icon(Icons.check),
                      label: const Text('Approve'),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.green,
                        foregroundColor: Colors.white,
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: ElevatedButton.icon(
                      onPressed: () => _reviewUpdate(update['_id'], 'rejected'),
                      icon: const Icon(Icons.close),
                      label: const Text('Reject'),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.red,
                        foregroundColor: Colors.white,
                      ),
                    ),
                  ),
                ],
              ),
            ],
            if (adminNotes != null && adminNotes.isNotEmpty) ...[
              const SizedBox(height: 12),
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: Colors.grey.shade100,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  'Notes: $adminNotes',
                  style: const TextStyle(fontSize: 12),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildChangeItem(String label, String value) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SizedBox(
          width: 100,
          child: Text(
            '$label:',
            style: const TextStyle(
              color: Colors.grey,
              fontSize: 13,
            ),
          ),
        ),
        Expanded(
          child: Text(
            value,
            style: const TextStyle(fontSize: 13),
          ),
        ),
      ],
    );
  }

  Widget _buildUpdatesList(List<dynamic> updates) {
    if (updates.isEmpty) {
      return const Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.inbox, size: 64, color: Colors.grey),
            SizedBox(height: 16),
            Text('No update requests'),
          ],
        ),
      );
    }

    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: updates.length,
      itemBuilder: (context, index) => _buildUpdateCard(updates[index]),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Review Update Requests'),
        backgroundColor: Colors.purple,
        foregroundColor: Colors.white,
        bottom: TabBar(
          controller: _tabController,
          indicatorColor: Colors.white,
          labelColor: Colors.white,
          tabs: [
            Tab(text: 'Pending (${_pendingUpdates.length})'),
            Tab(text: 'Approved (${_approvedUpdates.length})'),
            Tab(text: 'Rejected (${_rejectedUpdates.length})'),
          ],
        ),
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : _error != null
              ? Center(child: Text(_error!))
              : RefreshIndicator(
                  onRefresh: _loadUpdates,
                  child: TabBarView(
                    controller: _tabController,
                    children: [
                      _buildUpdatesList(_pendingUpdates),
                      _buildUpdatesList(_approvedUpdates),
                      _buildUpdatesList(_rejectedUpdates),
                    ],
                  ),
                ),
    );
  }
}
