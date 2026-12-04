import 'package:flutter/material.dart';

import '../features/search/universal_search_bar.dart';

/// Search + help row shown on all main shell tabs (mobile).
class ShellTopBar extends StatelessWidget {
  const ShellTopBar({super.key});

  @override
  Widget build(BuildContext context) {
    final top = MediaQuery.paddingOf(context).top;
    return Padding(
      padding: EdgeInsets.fromLTRB(16, top + 2, 16, 0),
      child: const UniversalSearchBar(),
    );
  }
}