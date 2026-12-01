import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';

import '../models/job.dart';
import '../providers/auth_provider.dart';
import '../services/api_client.dart';
import '../widgets/error_view.dart';
import 'board_screen.dart';
import 'create_job_screen.dart';
import 'job_applications_screen.dart';

class CompanyHomeScreen extends StatefulWidget {
  const CompanyHomeScreen({super.key});

  @override
  State<CompanyHomeScreen> createState() => _CompanyHomeScreenState();
}

class _CompanyHomeScreenState extends State<CompanyHomeScreen> {
  int _tabIndex = 0;
  int _boardVersion = 0;
  List<Job> _myJobs = [];
  bool _loading = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    _loadMyJobs();
  }

  Future<void> _loadMyJobs() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final api = context.read<ApiClient>();
      final data = await api.get('/api/company/jobs') as List;
      if (!mounted) return;
      setState(() {
        _myJobs = data
            .map((e) => Job.fromJson((e as Map).cast<String, dynamic>()))
            .toList();
        _loading = false;
      });
    } on ApiException catch (e) {
      if (!mounted) return;
      setState(() {
        _error = e.message;
        _loading = false;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _error = 'Errore nel caricamento dei tuoi annunci.';
        _loading = false;
      });
    }
  }

  Future<void> _openCreateJob() async {
    final created = await Navigator.of(context)
        .push<bool>(MaterialPageRoute(builder: (_) => const CreateJobScreen()));
    if (created == true) {
      setState(() => _boardVersion++);
      await _loadMyJobs();
    }
  }

  Future<void> _logout() async {
    final auth = context.read<AuthProvider>();
    await auth.logout();
    if (!mounted) return;
    Navigator.of(context).pushNamedAndRemoveUntil('/', (route) => false);
  }

  Widget _buildMyJobsTab() {
    if (_error != null) {
      return ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        children: [
          SizedBox(
            height: 420,
            child: ErrorView(message: _error!, onRetry: _loadMyJobs),
          ),
        ],
      );
    }
    if (_loading && _myJobs.isEmpty) {
      return const Center(child: CircularProgressIndicator());
    }
    if (_myJobs.isEmpty) {
      return ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        children: const [
          SizedBox(height: 140),
          Icon(Icons.post_add, size: 56, color: Colors.grey),
          SizedBox(height: 12),
          Center(child: Text('Non hai ancora pubblicato annunci.')),
        ],
      );
    }

    final dateFmt = DateFormat('dd MMM yyyy', 'it_IT');
    return ListView.builder(
      physics: const AlwaysScrollableScrollPhysics(),
      padding: const EdgeInsets.fromLTRB(12, 12, 12, 88),
      itemCount: _myJobs.length,
      itemBuilder: (context, index) {
        final job = _myJobs[index];
        return Card(
          margin: const EdgeInsets.only(bottom: 10),
          child: ListTile(
            contentPadding: const EdgeInsets.symmetric(
              horizontal: 16,
              vertical: 8,
            ),
            title: Text(
              job.title,
              style: const TextStyle(fontWeight: FontWeight.bold),
            ),
            subtitle: Padding(
              padding: const EdgeInsets.only(top: 4),
              child: Text(
                'Pubblicato il ${dateFmt.format(job.createdAt.toLocal())}',
              ),
            ),
            trailing: Chip(
              avatar: const Icon(Icons.people, size: 16),
              label: Text('${job.applicationsCount}'),
            ),
            onTap: () => Navigator.of(context).push(
              MaterialPageRoute(
                builder: (_) => JobApplicationsScreen(job: job),
              ),
            ),
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final company = context.watch<AuthProvider>().company;
    return Scaffold(
      appBar: AppBar(
        title: Text(
          _tabIndex == 0
              ? (company?.name ?? 'Area Azienda')
              : 'Bacheca Pubblica',
        ),
        actions: [
          IconButton(
            tooltip: 'Logout',
            icon: const Icon(Icons.logout),
            onPressed: _logout,
          ),
        ],
      ),
      body: _tabIndex == 0
          ? Column(
              children: [
                if (_loading && _myJobs.isNotEmpty)
                  const LinearProgressIndicator(minHeight: 2),
                Expanded(
                  child: RefreshIndicator(
                    onRefresh: _loadMyJobs,
                    child: _buildMyJobsTab(),
                  ),
                ),
              ],
            )
          : BoardScreen(key: ValueKey(_boardVersion), embedded: true),
      floatingActionButton: _tabIndex == 0
          ? FloatingActionButton.extended(
              onPressed: _openCreateJob,
              icon: const Icon(Icons.add),
              label: const Text('Nuovo annuncio'),
            )
          : null,
      bottomNavigationBar: NavigationBar(
        selectedIndex: _tabIndex,
        onDestinationSelected: (i) => setState(() => _tabIndex = i),
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.work_outline),
            selectedIcon: Icon(Icons.work),
            label: 'I miei annunci',
          ),
          NavigationDestination(
            icon: Icon(Icons.public_outlined),
            selectedIcon: Icon(Icons.public),
            label: 'Bacheca',
          ),
        ],
      ),
    );
  }
}
