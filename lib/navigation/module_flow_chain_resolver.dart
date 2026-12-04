import 'flow_page_config.dart';

typedef ModuleFlowChains = ({
  Map<String, List<FlowPageConfig>> heads,
  Map<String, String> redirectToHead,
});

/// Groups multi-step module wizards so the first screen can show every step.
ModuleFlowChains resolveModuleFlowChains(List<FlowPageConfig> pages) {
  final byPath = {for (final p in pages) p.path: p};
  final heads = <String, List<FlowPageConfig>>{};
  final redirectToHead = <String, String>{};

  for (final page in pages) {
    if (!_isWizardEntry(page)) continue;
    final chain = _collectChain(page.path, byPath);
    if (chain.length < 2) continue;
    heads[page.path] = chain;
    for (var i = 1; i < chain.length; i++) {
      redirectToHead[chain[i].path] = page.path;
    }
  }

  return (heads: heads, redirectToHead: redirectToHead);
}

bool _isWizardEntry(FlowPageConfig page) {
  if (page.continueRoute == null) return false;
  return page.path.contains('/create') ||
      page.path.contains('/add') ||
      page.title.startsWith('Create') ||
      page.title.startsWith('Add ');
}

List<FlowPageConfig> _collectChain(String start, Map<String, FlowPageConfig> byPath) {
  final steps = <FlowPageConfig>[];
  String? next = start;
  final visited = <String>{};

  while (next != null && !visited.contains(next)) {
    visited.add(next);
    final page = byPath[next];
    if (page == null) break;
    steps.add(page);

    final targetPath = page.continueRoute;
    if (targetPath == null) break;
    final target = byPath[targetPath];
    if (target != null && target.links.length >= 3) break;
    next = targetPath;
  }

  return steps;
}