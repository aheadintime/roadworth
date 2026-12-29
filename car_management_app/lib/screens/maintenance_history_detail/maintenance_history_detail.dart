import 'dart:typed_data';

import 'package:car_management_app/l10n/generated/app_localizations.dart';
import 'package:car_management_app/models/maintenance_history.dart';
import 'package:car_management_app/providers/providers.dart';
import 'package:car_management_app/widgets/app_content.dart';
import 'package:car_management_data/car_management_data.dart';
import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:url_launcher/url_launcher.dart';

class MaintenanceHistoryDetailScreen extends ConsumerStatefulWidget {
  const MaintenanceHistoryDetailScreen({required this.record, super.key});

  final MaintenanceHistory record;

  @override
  ConsumerState<MaintenanceHistoryDetailScreen> createState() =>
      _MaintenanceHistoryDetailScreenState();
}

class _MaintenanceHistoryDetailScreenState
    extends ConsumerState<MaintenanceHistoryDetailScreen> {
  static const _maximumFileSize = 50 * 1024 * 1024;
  static const _contentTypes = {
    'pdf': 'application/pdf',
    'jpg': 'image/jpeg',
    'jpeg': 'image/jpeg',
    'png': 'image/png',
    'webp': 'image/webp',
  };

  _PendingMaintenanceDocument? _pendingFile;
  String? _documentError;
  bool _isUploading = false;

  Future<void> _pickDocument() async {
    final l10n = AppLocalizations.of(context);
    try {
      final file = await FilePicker.pickFile(
        type: FileType.custom,
        allowedExtensions: const ['pdf', 'jpg', 'jpeg', 'png', 'webp'],
      );
      if (!mounted || file == null) {
        return;
      }

      setState(() {
        _pendingFile = null;
        _documentError = null;
      });
      final fileSize = await file.length();
      if (!mounted) {
        return;
      }
      if (fileSize == null) {
        setState(() {
          _documentError = l10n.maintenanceDocumentUnavailable;
        });
        return;
      }
      if (fileSize == 0 || fileSize > _maximumFileSize) {
        setState(() {
          _documentError = l10n.maintenanceDocumentTooLarge;
        });
        return;
      }
      final contentType = _contentTypes[file.extension?.toLowerCase()];
      if (contentType == null) {
        setState(() {
          _documentError = l10n.maintenanceDocumentUnsupportedType;
        });
        return;
      }
      final bytes = await file.readAsBytes();
      if (!mounted) {
        return;
      }
      if (bytes.isEmpty || bytes.length > _maximumFileSize) {
        setState(() {
          _documentError = l10n.maintenanceDocumentTooLarge;
        });
        return;
      }

      setState(() {
        _pendingFile = _PendingMaintenanceDocument(
          name: file.name,
          contentType: contentType,
          bytes: bytes,
        );
        _documentError = null;
      });
      await _uploadPendingFile();
    } catch (error) {
      if (mounted) {
        setState(() {
          _documentError = l10n.couldNotUploadMaintenanceDocument('$error');
        });
      }
    }
  }

  Future<void> _uploadPendingFile() async {
    final file = _pendingFile;
    if (file == null) {
      return;
    }

    final l10n = AppLocalizations.of(context);
    setState(() {
      _isUploading = true;
      _documentError = null;
    });
    try {
      await ref
          .read(maintenanceDocumentRepositoryProvider)
          .upload(
            vehicleId: widget.record.vehicleId,
            maintenanceHistoryId: widget.record.id,
            fileName: file.name,
            contentType: file.contentType,
            bytes: file.bytes,
          );
      if (mounted) {
        ref.invalidate(maintenanceDocumentListProvider(widget.record.id));
        setState(() {
          _pendingFile = null;
          _isUploading = false;
        });
      }
    } catch (error) {
      if (mounted) {
        setState(() {
          _isUploading = false;
          _documentError = l10n.couldNotUploadMaintenanceDocument('$error');
        });
      }
    }
  }

  Future<void> _openDocument(MaintenanceDocumentItemDto document) async {
    final l10n = AppLocalizations.of(context);
    try {
      final url = await ref
          .read(maintenanceDocumentRepositoryProvider)
          .createSignedUrl(document.storagePath);
      if (!await launchUrl(url, mode: LaunchMode.externalApplication)) {
        throw StateError('The signed document link could not be opened.');
      }
    } catch (error) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(l10n.couldNotOpenMaintenanceDocument('$error')),
          ),
        );
      }
    }
  }

  Future<void> _deleteDocument(MaintenanceDocumentItemDto document) async {
    final l10n = AppLocalizations.of(context);
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        content: Text(l10n.confirmDeleteMaintenanceDocument(document.fileName)),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: Text(l10n.close),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: Text(l10n.deleteMaintenanceDocument),
          ),
        ],
      ),
    );
    if (confirmed != true || !mounted) {
      return;
    }

    try {
      await ref.read(maintenanceDocumentRepositoryProvider).delete(document);
      if (mounted) {
        ref.invalidate(maintenanceDocumentListProvider(widget.record.id));
        setState(() => _documentError = null);
      }
    } catch (error) {
      if (mounted) {
        setState(() {
          _documentError = l10n.couldNotDeleteMaintenanceDocument('$error');
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final date = MaterialLocalizations.of(context)
        .formatMediumDate(widget.record.date.toLocal());
    final documents = ref.watch(
      maintenanceDocumentListProvider(widget.record.id),
    );

    return Scaffold(
      appBar: AppBar(title: Text(widget.record.category)),
      body: AppContent(
        maxWidth: 760,
        child: ListView(
          padding: const EdgeInsets.all(24),
          children: [
            _DetailCard(
              children: [
                _DetailRow(label: l10n.date, value: date),
                _DetailRow(label: l10n.category, value: widget.record.category),
                _DetailRow(
                  label: l10n.cost,
                  value: widget.record.cost.toString(),
                ),
                _DetailRow(label: l10n.note, value: widget.record.note),
              ],
            ),
            const SizedBox(height: 24),
            Text(
              l10n.attachments,
              style: Theme.of(context).textTheme.titleLarge,
            ),
            const SizedBox(height: 8),
            Text(l10n.maintenanceDocumentsPrivate),
            const SizedBox(height: 12),
            OutlinedButton.icon(
              onPressed: _isUploading
                  ? null
                  : _pendingFile == null
                  ? _pickDocument
                  : _uploadPendingFile,
              icon: _isUploading
                  ? const SizedBox(
                      width: 18,
                      height: 18,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : Icon(
                      _pendingFile == null
                          ? Icons.upload_file_outlined
                          : Icons.refresh,
                    ),
              label: Text(
                _isUploading
                    ? l10n.uploadingMaintenanceDocument
                    : _pendingFile == null
                    ? l10n.addMaintenanceDocument
                    : l10n.retryDocumentUpload,
              ),
            ),
            if (_pendingFile != null && !_isUploading)
              TextButton(
                onPressed: _pickDocument,
                child: Text(l10n.chooseAnotherDocument),
              ),
            if (_documentError case final error?) ...[
              const SizedBox(height: 8),
              Text(
                error,
                style: TextStyle(color: Theme.of(context).colorScheme.error),
              ),
            ],
            if (_isUploading) ...[
              const SizedBox(height: 8),
              const LinearProgressIndicator(),
            ],
            const SizedBox(height: 12),
            for (final reference in widget.record.attachmentReferences)
              Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: _AttachmentCard(reference: reference),
              ),
            documents.when(
              data: (items) => _MaintenanceDocumentList(
                documents: items,
                hasLegacyReferences:
                    widget.record.attachmentReferences.isNotEmpty,
                onOpen: _openDocument,
                onDelete: _deleteDocument,
              ),
              error: (error, stackTrace) => Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(l10n.couldNotLoadMaintenanceDocuments),
                  TextButton.icon(
                    onPressed: () => ref.invalidate(
                      maintenanceDocumentListProvider(widget.record.id),
                    ),
                    icon: const Icon(Icons.refresh),
                    label: Text(l10n.tryAgain),
                  ),
                ],
              ),
              loading: () => const LinearProgressIndicator(),
            ),
          ],
        ),
      ),
    );
  }
}

class _PendingMaintenanceDocument {
  const _PendingMaintenanceDocument({
    required this.name,
    required this.contentType,
    required this.bytes,
  });

  final String name;
  final String contentType;
  final Uint8List bytes;
}

class _MaintenanceDocumentList extends StatelessWidget {
  const _MaintenanceDocumentList({
    required this.documents,
    required this.hasLegacyReferences,
    required this.onOpen,
    required this.onDelete,
  });

  final List<MaintenanceDocumentItemDto> documents;
  final bool hasLegacyReferences;
  final ValueChanged<MaintenanceDocumentItemDto> onOpen;
  final ValueChanged<MaintenanceDocumentItemDto> onDelete;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    if (documents.isEmpty && !hasLegacyReferences) {
      return Card(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Text(l10n.noAttachments),
        ),
      );
    }

    return Column(
      children: [
        for (final document in documents)
          Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: _MaintenanceDocumentCard(
              document: document,
              onOpen: () => onOpen(document),
              onDelete: () => onDelete(document),
            ),
          ),
      ],
    );
  }
}

class _MaintenanceDocumentCard extends StatelessWidget {
  const _MaintenanceDocumentCard({
    required this.document,
    required this.onOpen,
    required this.onDelete,
  });

  final MaintenanceDocumentItemDto document;
  final VoidCallback onOpen;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final icon = document.contentType == 'application/pdf'
        ? Icons.picture_as_pdf_outlined
        : Icons.image_outlined;
    return Card(
      child: ListTile(
        leading: Icon(icon),
        title: Text(document.fileName),
        subtitle: Text(
          l10n.maintenanceDocumentSize(
            (document.fileSize / 1024).toStringAsFixed(1),
          ),
        ),
        onTap: onOpen,
        trailing: IconButton(
          tooltip: l10n.deleteMaintenanceDocument,
          onPressed: onDelete,
          icon: const Icon(Icons.delete_outline),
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
