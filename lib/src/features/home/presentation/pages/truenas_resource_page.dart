import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../../core/network/api_client.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/widgets/sci_fi_card.dart';

class TrueNasResourcePage extends StatefulWidget {
  const TrueNasResourcePage({
    super.key,
    required this.title,
    required this.endpoint,
    required this.emptyMessage,
  });

  final String title;
  final String endpoint;
  final String emptyMessage;

  @override
  State<TrueNasResourcePage> createState() => _TrueNasResourcePageState();
}

class _TrueNasResourcePageState extends State<TrueNasResourcePage> {
  late Future<dynamic> _future;

  @override
  void initState() {
    super.initState();
    _future = _load();
  }

  Future<dynamic> _load() => Get.find<ApiClient>().get(widget.endpoint);

  String _itemTitle(Map<String, dynamic> item) {
    const keys = ['name', 'dataset', 'id', 'description', 'alias'];
    for (final key in keys) {
      final value = item[key];
      if (value != null && value.toString().trim().isNotEmpty) {
        return value.toString();
      }
    }
    return 'Item';
  }

  String _itemSubtitle(Map<String, dynamic> item) {
    const keys = ['path', 'type', 'state', 'comment', 'description'];
    for (final key in keys) {
      final value = item[key];
      if (value != null && value.toString().trim().isNotEmpty) {
        return value.toString();
      }
    }
    return 'No details';
  }

  @override
  Widget build(BuildContext context) {
    final tt = Theme.of(context).textTheme;
    return RefreshIndicator(
      color: AppColors.primary,
      onRefresh: () async {
        setState(() {
          _future = _load();
        });
        await _future;
      },
      child: FutureBuilder<dynamic>(
        future: _future,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          if (snapshot.hasError) {
            return ListView(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
              children: [
                SciFiCard(
                  accent: AppColors.danger,
                  child: Text(
                    'Unable to load ${widget.title}. Pull to retry.\n${snapshot.error}',
                    style: tt.bodyMedium,
                  ),
                ),
              ],
            );
          }

          final data = snapshot.data;
          final rows = data is List ? data : const [];
          if (rows.isEmpty) {
            return ListView(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
              children: [
                SciFiCard(
                  accent: AppColors.primary,
                  child: Text(widget.emptyMessage, style: tt.bodyMedium),
                ),
              ],
            );
          }

          return ListView.separated(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
            itemCount: rows.length,
            separatorBuilder: (_, __) => const SizedBox(height: 10),
            itemBuilder: (context, index) {
              final row = rows[index];
              if (row is! Map) {
                return SciFiCard(
                  child: Text(jsonEncode(row), style: tt.bodySmall),
                );
              }
              final item = Map<String, dynamic>.from(row);
              return SciFiCard(
                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                child: ListTile(
                  contentPadding: EdgeInsets.zero,
                  leading: const Icon(Icons.chevron_right_rounded),
                  title: Text(_itemTitle(item)),
                  subtitle: Text(_itemSubtitle(item), maxLines: 1, overflow: TextOverflow.ellipsis),
                ),
              );
            },
          );
        },
      ),
    );
  }
}
