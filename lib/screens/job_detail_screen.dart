import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';

import '../models/job.dart';
import '../providers/auth_provider.dart';
import 'apply_screen.dart';

class JobDetailScreen extends StatelessWidget {
  final Job job;

  const JobDetailScreen({super.key, required this.job});

  @override
  Widget build(BuildContext context) {
    final isCompanyLoggedIn = context.watch<AuthProvider>().isLoggedIn;
    final dateFmt = DateFormat('dd MMMM yyyy, HH:mm', 'it_IT');

    return Scaffold(
      appBar: AppBar(title: const Text('Dettaglio Annuncio')),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          Text(
            job.title,
            style: Theme.of(context).textTheme.headlineSmall
                ?.copyWith(fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              const Icon(Icons.business, size: 18),
              const SizedBox(width: 6),
              Text(
                job.companyName,
                style: Theme.of(context).textTheme.titleSmall,
              ),
            ],
          ),
          const SizedBox(height: 4),
          Text(
            'Pubblicato il ${dateFmt.format(job.createdAt.toLocal())}',
            style: Theme.of(context).textTheme.bodySmall,
          ),
          const Divider(height: 32),
          Text(
            'Descrizione',
            style: Theme.of(context).textTheme.titleMedium
                ?.copyWith(fontWeight: FontWeight.w600),
          ),
          const SizedBox(height: 8),
          Text(job.description, style: Theme.of(context).textTheme.bodyLarge),
          const SizedBox(height: 32),
          if (!isCompanyLoggedIn)
            FilledButton.icon(
              onPressed: () => Navigator.of(
                context,
              ).push(MaterialPageRoute(builder: (_) => ApplyScreen(job: job))),
              icon: const Icon(Icons.send),
              label: const Text('Candidati a questo annuncio'),
            )
          else
            Card(
              child: Padding(
                padding: const EdgeInsets.all(14),
                child: Row(
                  children: [
                    const Icon(Icons.info_outline),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        'Sei autenticato come azienda: le aziende pubblicano annunci e non inviano candidature.',
                        style: Theme.of(context).textTheme.bodySmall,
                      ),
                    ),
                  ],
                ),
              ),
            ),
        ],
      ),
    );
  }
}
