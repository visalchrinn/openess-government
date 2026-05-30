import 'package:flutter/material.dart';
import 'package:openess/l10n/app_localizations.dart';
import '../../models/request.dart';

class RequestDetailScreen extends StatelessWidget {
  final Request request;

  const RequestDetailScreen({super.key, required this.request});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.requestDetails),
      ),
      body: Center(
        child: Text('Request Detail: ${request.title}'),
      ),
    );
  }
}

