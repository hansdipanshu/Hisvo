import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/app_radius.dart';
import '../../core/theme/app_text_styles.dart';
import '../../navigation/app_routes.dart';
import 'app_search_catalog.dart';
import 'search_entry.dart';
import 'search_providers.dart';

class UniversalSearchBar extends ConsumerStatefulWidget {
  const UniversalSearchBar({
    super.key,
    this.onHelpTap,
  });

  final VoidCallback? onHelpTap;

  @override
  ConsumerState<UniversalSearchBar> createState() => _UniversalSearchBarState();
}

class _UniversalSearchBarState extends ConsumerState<UniversalSearchBar> {
  final _focusNode = FocusNode();
  final _controller = TextEditingController();
  bool _expanded = false;

  @override
  void dispose() {
    _focusNode.dispose();
    _controller.dispose();
    super.dispose();
  }

  void _openResult(SearchEntry entry) {
    ref.read(recentSearchesProvider.notifier).add(entry.title);
    _controller.clear();
    _focusNode.unfocus();
    setState(() => _expanded = false);
    context.push(entry.route);
  }

  @override
  Widget build(BuildContext context) {
    final query = _controller.text;
    final results = AppSearchCatalog.query(query);
    final recents = ref.watch(recentSearchesProvider);

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Material(
          color: AppColors.white,
          elevation: 0,
          borderRadius: BorderRadius.circular(AppRadius.card),
          child: InkWell(
            onTap: () {
              setState(() => _expanded = true);
              _focusNode.requestFocus();
            },
            borderRadius: BorderRadius.circular(AppRadius.card),
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 220),
              curve: Curves.easeOutCubic,
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(AppRadius.card),
                border: Border.all(
                  color: _expanded ? AppColors.primary.withValues(alpha: 0.45) : AppColors.border,
                ),
                boxShadow: _expanded
                    ? [
                        BoxShadow(
                          color: AppColors.primary.withValues(alpha: 0.08),
                          blurRadius: 12,
                          offset: const Offset(0, 4),
                        ),
                      ]
                    : const [
                        BoxShadow(
                          color: Color(0x08102D50),
                          blurRadius: 8,
                          offset: Offset(0, 2),
                        ),
                      ],
              ),
              child: Row(
                children: [
                  const Icon(LucideIcons.search, size: 20, color: AppColors.secondaryText),
                  const SizedBox(width: 10),
                  Expanded(
                    child: TextField(
                      controller: _controller,
                      focusNode: _focusNode,
                      onChanged: (_) => setState(() {}),
                      onTap: () => setState(() => _expanded = true),
                      style: AppTextStyles.body(color: AppColors.primaryText).copyWith(fontSize: 14),
                      decoration: InputDecoration(
                        isDense: true,
                        border: InputBorder.none,
                        hintText: 'Search pages, modules, customers…',
                        hintStyle: AppTextStyles.bodySecondary().copyWith(fontSize: 13),
                      ),
                    ),
                  ),
                  if (_controller.text.isNotEmpty)
                    CupertinoButton(
                      padding: EdgeInsets.zero,
                      minSize: 28,
                      onPressed: () {
                        _controller.clear();
                        setState(() {});
                      },
                      child: const Icon(LucideIcons.x, size: 18, color: AppColors.mutedText),
                    ),
                  Container(
                    width: 1,
                    height: 22,
                    margin: const EdgeInsets.symmetric(horizontal: 6),
                    color: AppColors.border.withValues(alpha: 0.8),
                  ),
                  CupertinoButton(
                    padding: EdgeInsets.zero,
                    minSize: 36,
                    onPressed: widget.onHelpTap ?? () => context.push(AppRoutes.helpSupportDashboard),
                    child: const Icon(LucideIcons.circleHelp, size: 22, color: AppColors.primary),
                  ),
                ],
              ),
            ),
          ),
        ),
        AnimatedCrossFade(
          duration: const Duration(milliseconds: 200),
          crossFadeState: _expanded ? CrossFadeState.showSecond : CrossFadeState.showFirst,
          firstChild: const SizedBox.shrink(),
          secondChild: Padding(
            padding: const EdgeInsets.only(top: 10),
            child: Material(
              elevation: 8,
              shadowColor: const Color(0x14102D50),
              color: AppColors.white,
              borderRadius: BorderRadius.circular(AppRadius.card),
              child: Container(
                constraints: BoxConstraints(
                  maxHeight: MediaQuery.sizeOf(context).height * 0.42,
                ),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(AppRadius.card),
                  border: Border.all(color: AppColors.border),
                ),
                child: _SearchResultsPanel(
                  query: query,
                  results: results,
                  recents: recents,
                  onSelect: _openResult,
                  onRecentTap: (title) {
                    _controller.text = title;
                    setState(() {});
                  },
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class _SearchResultsPanel extends StatelessWidget {
  const _SearchResultsPanel({
    required this.query,
    required this.results,
    required this.recents,
    required this.onSelect,
    required this.onRecentTap,
  });

  final String query;
  final List<SearchEntry> results;
  final List<String> recents;
  final void Function(SearchEntry) onSelect;
  final void Function(String) onRecentTap;

  @override
  Widget build(BuildContext context) {
    if (query.trim().isEmpty && recents.isEmpty) {
      return Padding(
        padding: const EdgeInsets.all(20),
        child: Text(
          'Type to search invoices, products, reports, settings, and more.',
          style: AppTextStyles.bodySecondary(),
        ),
      );
    }

    if (query.trim().isEmpty) {
      return ListView(
        shrinkWrap: true,
        padding: const EdgeInsets.symmetric(vertical: 8),
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 4),
            child: Text('Recent searches', style: AppTextStyles.label(color: AppColors.mutedText)),
          ),
          for (final title in recents)
            ListTile(
              dense: true,
              leading: const Icon(LucideIcons.history, size: 18, color: AppColors.secondaryText),
              title: Text(title, style: AppTextStyles.body().copyWith(fontSize: 14)),
              onTap: () => onRecentTap(title),
            ),
        ],
      );
    }

    if (results.isEmpty) {
      return Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(LucideIcons.searchX, size: 32, color: AppColors.mutedText),
            const SizedBox(height: 12),
            Text('No results for "$query"', style: AppTextStyles.cardHeading().copyWith(fontSize: 15)),
            const SizedBox(height: 6),
            Text('Try another keyword or check spelling.', style: AppTextStyles.bodySecondary()),
          ],
        ),
      );
    }

    return ListView.separated(
      shrinkWrap: true,
      padding: const EdgeInsets.symmetric(vertical: 6),
      itemCount: results.length.clamp(0, 20),
      separatorBuilder: (_, __) => Divider(height: 1, color: AppColors.border.withValues(alpha: 0.6)),
      itemBuilder: (context, index) {
        final e = results[index];
        return ListTile(
          dense: true,
          leading: Icon(e.icon, size: 20, color: AppColors.primary),
          title: Text(e.title, style: AppTextStyles.body().copyWith(fontSize: 14, fontWeight: FontWeight.w500)),
          subtitle: Text(e.category, style: AppTextStyles.label().copyWith(fontSize: 11)),
          trailing: const Icon(LucideIcons.chevronRight, size: 16, color: AppColors.mutedText),
          onTap: () => onSelect(e),
        );
      },
    );
  }
}