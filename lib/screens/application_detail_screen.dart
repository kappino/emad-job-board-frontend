import 'dart:io';

import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:open_filex/open_filex.dart';
import 'package:path_provider/path_provider.dart';
import 'package:provider/provider.dart';

import '../models/application.dart';
import '../services/api_client.dart';
import '../widgets/error_view.dart';

class ApplicationDetailScreen extends StatefulWidget {
  final Application application;
  final String jobTitle;

  const ApplicationDetailScreen({
    super.key,
    required this.application,
    required this.jobTitle,
  });

  @override
  State<ApplicationDetailScreen> createState() =>
      _ApplicationDetailScreenState();
}

class _ApplicationDetailScreenState extends State<ApplicationDetailScreen> {
  bool _opening = false;
  String? _error;

  /// R7 (ADR-003): Scarica il CV PDF protetto da Bearer auth in cache temp e lo apre con OpenFilex.
  Future<void> _openCv() async {
    setState(() {
      _opening = true;
      _error = null;
    });
    try {
      final api = context.read<ApiClient>();
      final bytes = await api.getBytes(
        '/api/company/applications/${widget.application.id}/cv',
      );
      final dir = await getTemporaryDirectory();
      final file = File('${dir.path}/cv_${widget.application.id}.pdf');
      await file.writeAsBytes(bytes, flush: true);
      final result = await OpenFilex.open(file.path);
      if (!mounted) return;
      if (result.type != ResultType.done) {
        setState(() => _error = 'Impossibile aprire il PDF: ${result.message}');
      }
    } on ApiException catch (e) {
      if (!mounted) return;
      setState(() => _error = e.message);
    } catch (_) {
      if (!mounted) return;
      setState(() => _error = 'Errore durante il download del curriculum.');
    } finally {
      if (mounted) setState(() => _opening = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final app = widget.application;
    final dateFmt = DateFormat('dd MMMM yyyy, HH:mm', 'it_IT');

    return Scaffold(
      appBar: AppBar(title: const Text('Dettaglio Candidatura')),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          if (_error != null) InlineErrorBanner(message: _error!),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    app.fullName,
                    style: Theme.of(context).textTheme.headlineSmall
                        ?.copyWith(fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    'Per: ${widget.jobTitle}',
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
                  const Divider(height: 24),
                  ListTile(
                    contentPadding: EdgeInsets.zero,
                    leading: const Icon(Icons.email),
                    title: const Text('Email'),
                    subtitle: Text(app.email),
                  ),
                  ListTile(
                    contentPadding: EdgeInsets.zero,
                    leading: const Icon(Icons.calendar_today),
                    title: const Text('Inviata il'),
                    subtitle: Text(dateFmt.format(app.createdAt.toLocal())),
                  ),
                  ListTile(
                    contentPadding: EdgeInsets.zero,
                    leading: const Icon(Icons.picture_as_pdf),
                    title: const Text('Curriculum allegato'),
                    subtitle: Text(app.cvOriginalName),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 24),
          FilledButton.icon(
            onPressed: _opening ? null : _openCv,
            icon: _opening
                ? const SizedBox(
                    height: 18,
                    width: 18,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                : const Icon(Icons.open_in_new),
            label: const Text('Apri Curriculum (PDF)'),
          ),
        ],
      ),
    );
  }
}
