import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../models/tuning.dart';
import '../theme/app_theme.dart';

class StringSelector extends StatelessWidget {
  const StringSelector({
    super.key,
    required this.selected,
    required this.onSelected,
  });

  final GuitarString? selected;
  final ValueChanged<GuitarString?> onSelected;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            Text(
              'CORDA',
              style: GoogleFonts.dmSans(
                fontSize: 12,
                letterSpacing: 1.6,
                fontWeight: FontWeight.w600,
                color: AppTheme.muted,
              ),
            ),
            const Spacer(),
            TextButton(
              onPressed: selected == null ? null : () => onSelected(null),
              child: Text(
                'Automático',
                style: GoogleFonts.dmSans(
                  color: selected == null ? AppTheme.amber : AppTheme.muted,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 8),
        Row(
          children: StandardTuning.strings.map((string) {
            final isSelected = selected?.id == string.id;
            return Expanded(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 3),
                child: Material(
                  color: isSelected ? AppTheme.amber : AppTheme.panel,
                  borderRadius: BorderRadius.circular(12),
                  child: InkWell(
                    borderRadius: BorderRadius.circular(12),
                    onTap: () => onSelected(isSelected ? null : string),
                    child: Container(
                      padding: const EdgeInsets.symmetric(vertical: 14),
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(
                          color: isSelected ? AppTheme.amber : AppTheme.line,
                        ),
                      ),
                      child: Column(
                        children: [
                          Text(
                            '${string.stringNumber}',
                            style: GoogleFonts.dmSans(
                              fontSize: 11,
                              color: isSelected
                                  ? AppTheme.ink.withValues(alpha: 0.7)
                                  : AppTheme.muted,
                            ),
                          ),
                          Text(
                            string.label,
                            style: GoogleFonts.bebasNeue(
                              fontSize: 26,
                              height: 1,
                              color: isSelected
                                  ? AppTheme.ink
                                  : AppTheme.amberSoft,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            );
          }).toList(),
        ),
      ],
    );
  }
}
