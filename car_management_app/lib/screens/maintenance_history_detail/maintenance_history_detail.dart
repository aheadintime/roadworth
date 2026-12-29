import 'package:car_management_app/l10n/generated/app_localizations.dart';
import 'package:car_management_app/models/maintenance_history.dart';
import 'package:car_management_app/widgets/app_content.dart';
import 'package:flutter/material.dart';

class MaintenanceHistoryDetailScreen extends StatelessWidget {
  const MaintenanceHistoryDetailScreen({required this.record, super.key});

  final MaintenanceHistory record;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final date = MaterialLocalizations.of(context)
        .formatMediumDate(record.date.toLocal());

    return Scaffold(
      appBar: AppBar(title: Text(record.category)),
      body: AppContent(
        maxWidth: 760,
        child: ListView(
          padding: const EdgeInsets.all(24),
          children: [
            _DetailCard(
              children: [
                _DetailRow(label: l10n.date, value: date),
                _DetailRow(label: l10n.category, value: record.category),
                _DetailRow(label: l10n.cost, value: record.cost.toString()),
                _DetailRow(label: l10n.note, value: record.note),
              ],
            ),
            const SizedBox(height: 24),
            Text(
              l10n.attachments,
              style: Theme.of(context).textTheme.titleLarge,
            ),
            const SizedBox(height: 12),
            if (record.attachmentReferences.isEmpty)
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Text(l10n.noAttachments),
                ),
              )
            else
              ...record.attachmentReferences.map(
                (reference) => Padding(
                  padding: const EdgeInsets.only(bottom: 12),
                  child: _AttachmentCard(reference: reference),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _DetailCard extends StatelessWidget {
  const _DetailCard({required this.children});

  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: children,
        ),
      ),
    );
  }
}

class _DetailRow extends StatelessWidget {
  const _DetailRow({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label, style: Theme.of(context).textTheme.labelLarge),
          const SizedBox(height: 4),
          SelectableText(value),
        ],
      ),
    );
  }
}

class _AttachmentCard extends StatelessWidget {
  const _AttachmentCard({required this.reference});

  final String reference;

  @override
  Widget build(BuildContext context) {
    final fileName = _fileNameFromReference(reference);
    final extension = fileName.contains('.')
        ? fileName.split('.').last.toLowerCase()
        : '';
    final icon = switch (extension) {
      'pdf' => Icons.picture_as_pdf_outlined,
      'jpg' || 'jpeg' || 'png' || 'gif' || 'webp' => Icons.image_outlined,
      _ => Icons.attach_file,
    };

    return Card(
      child: ListTile(
        leading: Icon(icon),
        title: Text(fileName),
        subtitle: SelectableText(reference),
      ),
    );
  }

  String _fileNameFromReference(String reference) {
    final path = Uri.tryParse(reference)?.path ?? reference;
    final parts = path.split(RegExp(r'[/\\]')).where((part) => part.isNotEmpty);
    return parts.isEmpty ? reference : parts.last;
  }
}
