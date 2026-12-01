import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';

import '../models/job.dart';
import '../providers/auth_provider.dart';
import '../services/api_client.dart';
import '../widgets/error_view.dart';
import 'job_detail_screen.dart';
import 'login_screen.dart';

class BoardScreen extends StatefulWidget {
  final bool embedded;

  const BoardScreen({super.key, this.embedded = false});

  @override
  State<BoardScreen> createState() => _BoardScreenState();
}

class _BoardScreenState extends State<BoardScreen> {
  List<Job> _jobs = [];
  bool _loading = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final api = context.read<ApiClient>();
      final data = await api.get('/api/jobs') as List;
      if (!mounted) return;
      setState(() {
        _jobs = data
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
        _error = 'Risposta non valida dal server.';
        _loading = false;
      });
    }
  }

  Widget _buildBody() {
    if (_error != null) {
      return ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        children: [
          SizedBox(
            height: 420,
            child: ErrorView(message: _error!, onRetry: _load),
          ),
        ],
      );
    }
    if (_loading && _jobs.isEmpty) {
      return const Center(child: CircularProgressIndicator());
    }
    if (_jobs.isEmpty) {
      return ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        children: const [
          SizedBox(height: 140),
          Icon(Icons.work_outline, size: 56, color: Colors.grey),
          SizedBox(height: 12),
          Center(child: Text('Nessun annuncio pubblicato al momento.')),
        ],
      );
    }

    final dateFmt = DateFormat('dd MMM yyyy', 'it_IT');
    return ListView.builder(
      physics: const AlwaysScrollableScrollPhysics(),
      padding: const EdgeInsets.all(12),
      itemCount: _jobs.length,
      itemBuilder: (context, index) {
        final job = _jobs[index];
        return Card(
          margin: const EdgeInsets.only(bottom: 10),
          child: InkWell(
            borderRadius: BorderRadius.circular(12),
            onTap: () => Navigator.of(context).push(
              MaterialPageRoute(builder: (_) => JobDetailScreen(job: job)),
            ),
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    job.title,
                    style: Theme.of(context).textTheme.titleMedium
                        ?.copyWith(fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 4),
                  Row(
                    children: [
                      const Icon(Icons.business, size: 16),
                      const SizedBox(width: 6),
                      Expanded(
                        child: Text(
                          job.companyName,
                          style: Theme.of(context).textTheme.bodySmall,
                        ),
                      ),
                      Text(
                        dateFmt.format(job.createdAt.toLocal()),
                        style: Theme.of(context).textTheme.bodySmall,
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Text(
                    job.description,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final content = Column(
      children: [
        if (_loading && _jobs.isNotEmpty)
          const LinearProgressIndicator(minHeight: 2),
        Expanded(
          child: RefreshIndicator(onRefresh: _load, child: _buildBody()),
        ),
      ],
    );

    if (widget.embedded) {
      return content;
    }

    final isLoggedIn = context.watch<AuthProvider>().isLoggedIn;
    return Scaffold(
      appBar: AppBar(
        title: const Text('Bacheca Annunci'),
        actions: [
          TextButton.icon(
            onPressed: () {
              if (isLoggedIn) {
                Navigator.of(context).pushNamed('/company');
              } else {
                Navigator.of(
                  context,
                ).push(MaterialPageRoute(builder: (_) => const LoginScreen()));
              }
            },
            icon: Icon(isLoggedIn ? Icons.dashboard : Icons.business),
            label: Text(isLoggedIn ? 'Area Azienda' : 'Accedi Azienda'),
          ),
        ],
      ),
      body: content,
    );
  }
}
