import 'package:flutter/material.dart';
import 'package:uniconnect/core/l10n/l10n.dart';
import 'package:uniconnect/core/widgets/empty_state.dart';

/// Temporary screen used by routes whose feature is not implemented yet.
class PlaceholderPage extends StatelessWidget {
  const PlaceholderPage({super.key, required this.title});

  final String title;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(title)),
      body: EmptyState(
        icon: Icons.construction_outlined,
        title: context.l10n.commonComingSoonTitle,
        message: context.l10n.commonComingSoonMessage,
      ),
    );
  }
}
