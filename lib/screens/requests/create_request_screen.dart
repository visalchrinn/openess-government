import 'package:flutter/material.dart';
import 'package:openess/l10n/app_localizations.dart';

class CreateRequestScreen extends StatelessWidget {
  const CreateRequestScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.createRequest),
      ),
      body: const Center(
        child: Text('Create Request Form'),
      ),
    );
  }
}

