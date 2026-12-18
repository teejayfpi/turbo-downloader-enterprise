import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:url_launcher/url_launcher.dart';

import '../coopvest.dart';
import '../state.dart';
import '../theme.dart';

/// The partner card shown above the download queue.
///
/// It is an advert, so it carries a visible "Sponsored" label and a dismiss
/// control rather than pretending to be app content. Dismissing it hides it for
/// good; Settings can bring it back, which is why the card never nags with a
/// re-show timer.
class PartnerCard extends StatelessWidget {
  const PartnerCard({super.key});

  Future<void> _open(BuildContext context) async {
    final messenger = ScaffoldMessenger.maybeOf(context);
    try {
      final launched =
          await launchUrl(Coopvest.uri, mode: LaunchMode.externalApplication);
      if (launched) return;
    } catch (_) {
      // Fall through to the message below.
    }
    messenger?.showSnackBar(
      const SnackBar(content: Text('Could not open ${Coopvest.displayUrl}.')),
    );
  }

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final state = context.watch<TurboState>();
    if (!state.showPartnerCard) return const SizedBox.shrink();

    return Padding(
      padding: const EdgeInsets.fromLTRB(12, 12, 12, 0),
      child: Container(
        decoration: BoxDecoration(
          color: p.bgSecondary,
          borderRadius: TurboRadius.all(TurboRadius.md),
          border: Border.all(color: p.accent.withOpacity(0.35)),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(12, 10, 6, 0),
              child: Row(
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 6, vertical: 2),
                    decoration: BoxDecoration(
                      color: p.bgTertiary,
                      borderRadius: TurboRadius.all(TurboRadius.sm),
                      border: Border.all(color: p.borderSubtle),
                    ),
                    child: Text(
                      'SPONSORED',
                      style: TextStyle(
                        fontFamily: TurboFonts.mono,
                        color: p.textMuted,
                        fontSize: 8.5,
                        letterSpacing: 1.2,
                      ),
                    ),
                  ),
                  const Spacer(),
                  IconButton(
                    onPressed: () => state.setShowPartnerCard(false),
                    icon: const Icon(Icons.close_rounded, size: 16),
                    color: p.textMuted,
                    tooltip: 'Hide this card',
                    visualDensity: VisualDensity.compact,
                    constraints: const BoxConstraints(),
                    padding: const EdgeInsets.all(6),
                  ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(12, 2, 12, 12),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    padding: const EdgeInsets.all(6),
                    decoration: BoxDecoration(
                      color: p.bgElevated,
                      borderRadius: TurboRadius.all(TurboRadius.sm),
                    ),
                    child: Image.asset(
                      'assets/img/coopvest-logo.png',
                      width: 34,
                      height: 34,
                      fit: BoxFit.contain,
                      // The logo has no transparency contract and the palette
                      // flips with the theme, so a failed decode must not take
                      // the whole queue down with it.
                      errorBuilder: (_, __, ___) => Icon(
                        Icons.account_balance_rounded,
                        color: p.accent,
                        size: 22,
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          Coopvest.headline,
                          style: TextStyle(
                            fontFamily: TurboFonts.body,
                            color: p.textPrimary,
                            fontSize: 13,
                            fontWeight: FontWeight.w600,
                            height: 1.35,
                          ),
                        ),
                        const SizedBox(height: 3),
                        Text(
                          Coopvest.body,
                          style: TextStyle(
                            fontFamily: TurboFonts.body,
                            color: p.textSecondary,
                            fontSize: 11,
                            height: 1.45,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Align(
                          alignment: Alignment.centerLeft,
                          child: TextButton(
                            onPressed: () => _open(context),
                            style: TextButton.styleFrom(
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 12, vertical: 6),
                              minimumSize: Size.zero,
                              tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                              backgroundColor: p.accent.withOpacity(0.12),
                              shape: RoundedRectangleBorder(
                                borderRadius:
                                    TurboRadius.all(TurboRadius.sm),
                                side: BorderSide(
                                    color: p.accent.withOpacity(0.4)),
                              ),
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Text(
                                  Coopvest.ctaLabel,
                                  style: TextStyle(
                                    fontFamily: TurboFonts.body,
                                    color: p.accent,
                                    fontSize: 11.5,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                                const SizedBox(width: 5),
                                Icon(Icons.open_in_new_rounded,
                                    color: p.accent, size: 12),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
