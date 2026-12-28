import 'package:flutter/material.dart';

class RecordSection<T> extends StatelessWidget {
  const RecordSection({
    required this.title,
    required this.records,
    required this.emptyMessage,
    required this.builder,
  });

  final String title;
  final List<T> records;
  final String emptyMessage;
  final Widget Function(BuildContext, T) builder;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(title, style: Theme.of(context).textTheme.titleLarge),
        const SizedBox(height: 8),
        if (records.isEmpty)
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: SizedBox(
                width: double.infinity,
                child: Text(emptyMessage),
              ),
            ),
          )
        else
          ...records.map((record) => builder(context, record)),
      ],
    );
  }
}
