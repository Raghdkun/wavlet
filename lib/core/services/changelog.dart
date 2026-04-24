/// Changelog entries shown in the "What's New" popup after a Shorebird update.
///
/// Add new entries at the TOP of the list so the latest version appears first.
/// The [version] string is stored in SharedPreferences to track which changelog
/// the user has already seen.
class ChangelogEntry {
  final String version;
  final String title;
  final List<String> changes;

  const ChangelogEntry({
    required this.version,
    required this.title,
    required this.changes,
  });
}

const kChangelog = <ChangelogEntry>[
  // ── Latest first ──────────────────────────────────────────
  ChangelogEntry(
    version: '1.1.0',
    title: "What's New in Wavlet",
    changes: [
      '💰 Budget Management – Set spending limits per category and track them in real time',
      '🔁 Recurring Transactions – Automate repeating income & expenses (daily / weekly / monthly)',
      '📊 Trend Comparison – See how your income & spending compare to the previous period',
      '📂 Custom Categories – Create your own categories for both income and expenses',
      '🔍 Advanced Filters – Filter by date range, category, and min/max amount',
      '🍩 Income Breakdown – Donut chart showing income distribution by category',
      '📤 CSV Export – Export all transactions to a CSV file from Settings',
      '⚙️ Settings Screen – Edit your name, currency, and access budgets & recurring rules',
      '🛡️ Improved Stability – Better error handling across the app',
    ],
  ),
];

/// The version string of the latest changelog entry.
String get latestChangelogVersion =>
    kChangelog.isNotEmpty ? kChangelog.first.version : '';
