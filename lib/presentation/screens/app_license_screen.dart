import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../core/widgets/branding/chembuddy_logo.dart';
import '../../core/widgets/glow_card.dart';
import '../../data/models/beta_analytics_models.dart';

/// Canonical MIT License text for ChemBuddy.
const String kChemBuddyMitLicenseText = '''MIT License

Copyright (c) 2026 Prajwal A Kambar

Permission is hereby granted, free of charge, to any person obtaining a copy
of this software and associated documentation files (the "Software"), to deal
in the Software without restriction, including without limitation the rights
to use, copy, modify, merge, publish, distribute, sublicense, and/or sell
copies of the Software, and to permit persons to whom the Software is
furnished to do so, subject to the following conditions:

The above copyright notice and this permission notice shall be included in all
copies or substantial portions of the Software.

THE SOFTWARE IS PROVIDED "AS IS", WITHOUT WARRANTY OF ANY KIND, EXPRESS OR
IMPLIED, INCLUDING BUT NOT LIMITED TO THE WARRANTIES OF MERCHANTABILITY,
FITNESS FOR A PARTICULAR PURPOSE AND NONINFRINGEMENT. IN NO EVENT SHALL THE
AUTHORS OR COPYRIGHT HOLDERS BE LIABLE FOR ANY CLAIM, DAMAGES OR OTHER
LIABILITY, WHETHER IN AN ACTION OF CONTRACT, TORT OR OTHERWISE, ARISING FROM,
OUT OF OR IN CONNECTION WITH THE SOFTWARE OR THE USE OR OTHER DEALINGS IN THE
SOFTWARE.''';

bool _chemBuddyLicenseRegistered = false;

/// Registers ChemBuddy's MIT license with Flutter's [LicenseRegistry] once.
void registerChemBuddyLicense() {
  if (_chemBuddyLicenseRegistered) return;
  _chemBuddyLicenseRegistered = true;
  LicenseRegistry.addLicense(() async* {
    yield const LicenseEntryWithLineBreaks(
      <String>['ChemBuddy'],
      kChemBuddyMitLicenseText,
    );
  });
}

/// Dedicated in-app Software License & Open-Source Attributions screen.
class AppLicenseScreen extends StatelessWidget {
  const AppLicenseScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    return Scaffold(
      appBar: AppBar(
        title: const Text('License & Attributions'),
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 36),
        children: [
          GlowCard(
            child: Row(
              children: [
                const ChemBuddyLogo(size: 46, animated: false),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'ChemBuddy v${AppVersionConfig.versionName} (${AppVersionConfig.buildNumber})',
                        style: textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        'Copyright © 2026 Prajwal A Kambar · MIT License',
                        style: textTheme.bodySmall?.copyWith(
                          color: colors.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 14),
          GlowCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Icon(Icons.gavel_rounded, size: 18, color: colors.primary),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        'MIT Software License',
                        style: textTheme.titleSmall?.copyWith(
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                    TextButton.icon(
                      style: TextButton.styleFrom(
                        visualDensity: VisualDensity.compact,
                      ),
                      onPressed: () async {
                        await Clipboard.setData(
                          const ClipboardData(text: kChemBuddyMitLicenseText),
                        );
                        if (context.mounted) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(
                              content: Text('License text copied to clipboard'),
                              behavior: SnackBarBehavior.floating,
                            ),
                          );
                        }
                      },
                      icon: const Icon(Icons.copy_rounded, size: 15),
                      label: const Text('Copy'),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: colors.surfaceContainerLowest,
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(
                      color: colors.outlineVariant.withValues(alpha: 0.45),
                    ),
                  ),
                  child: SelectableText(
                    kChemBuddyMitLicenseText,
                    style: TextStyle(
                      fontFamily: 'monospace',
                      fontSize: 12,
                      height: 1.5,
                      color: colors.onSurface,
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 14),
          GlowCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Scientific Data & Third-Party Notices',
                  style: textTheme.titleSmall?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  '• Chemical structures & 3D conformers looked up online are courtesy of PubChem (NCBI / NIH) and RCSB Protein Data Bank.\n'
                  '• Journalism feeds inside the Newsletter link directly to their original publishers (Nature Chemistry, ACS, RSC, C&EN, and Indian scientific journals) with full source attribution.\n'
                  '• Built with Flutter, Dart, Riverpod, Hive, and open-source community packages.',
                  style: textTheme.bodySmall?.copyWith(
                    color: colors.onSurfaceVariant,
                    height: 1.48,
                  ),
                ),
                const SizedBox(height: 14),
                SizedBox(
                  width: double.infinity,
                  child: FilledButton.tonalIcon(
                    key: const ValueKey('open-oss-licenses-btn'),
                    onPressed: () => showLicensePage(
                      context: context,
                      applicationName: 'ChemBuddy',
                      applicationVersion:
                          '${AppVersionConfig.versionName} (${AppVersionConfig.buildNumber})',
                      applicationIcon: const Padding(
                        padding: EdgeInsets.only(top: 8, bottom: 4),
                        child: ChemBuddyLogo(size: 48, animated: false),
                      ),
                      applicationLegalese:
                          'Copyright © 2026 Prajwal A Kambar · Released under the MIT License.',
                    ),
                    icon: const Icon(Icons.article_outlined, size: 18),
                    label: const Text('View Open-Source Package Licenses'),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
