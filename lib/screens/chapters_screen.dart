import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../models/gita_models.dart';
import '../services/gita_controller.dart';
import '../widgets/ambient_canvas.dart';
import '../widgets/completion_badge_screen.dart';

/// All 18 chapters with reading progress, harmonious subordinate typography,
/// minimalist Key Shlok border highlights, and instant full-text search.
class ChaptersScreen extends StatefulWidget {
  const ChaptersScreen({
    super.key,
    required this.controller,
    required this.onSelectShlok,
  });

  final GitaController controller;
  final ValueChanged<String> onSelectShlok;

  @override
  State<ChaptersScreen> createState() => _ChaptersScreenState();
}

class _ChaptersScreenState extends State<ChaptersScreen> {
  final TextEditingController _searchController = TextEditingController();
  String _query = '';
  int? _expandedChapter;

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final c = widget.controller;
    final p = c.palette;
    final st = c.strings;
    final searchResults =
        _query.trim().isEmpty ? const <GitaShlok>[] : c.search(_query);

    return AmbientCanvas(
      palette: p,
      chapterSeed: _expandedChapter ?? 4,
      child: SafeArea(
        bottom: false,
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 680),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Harmonized calm header (subordinate to the main Shlok screen typography)
                Padding(
                  padding: const EdgeInsets.fromLTRB(20, 14, 20, 8),
                  child: Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              st.navChapters,
                              style: TextStyle(
                                color: p.textPrimary,
                                fontSize: 22,
                                fontWeight: FontWeight.w700,
                                letterSpacing: -0.4,
                              ),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              st.shloksExplored(
                                c.readIds.length,
                                c.allShloks.length,
                              ),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                color: p.textMuted,
                                fontSize: 12.5,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 10),
                      GestureDetector(
                        onTap: c.isAllChaptersCompleted
                            ? () {
                                HapticFeedback.selectionClick();
                                showCompletionBadgeScreen(context, c);
                              }
                            : null,
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 11,
                            vertical: 5,
                          ),
                          decoration: BoxDecoration(
                            color: c.isAllChaptersCompleted
                                ? p.accent
                                : p.accentSoft,
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              if (c.isAllChaptersCompleted) ...[
                                Icon(
                                  Icons.workspace_premium_rounded,
                                  size: 14,
                                  color: p.isDark
                                      ? const Color(0xFF140E07)
                                      : Colors.white,
                                ),
                                const SizedBox(width: 4),
                              ],
                              Text(
                                '${(c.overallProgress * 100).round()}%',
                                style: TextStyle(
                                  color: c.isAllChaptersCompleted
                                      ? (p.isDark
                                          ? const Color(0xFF140E07)
                                          : Colors.white)
                                      : p.accent,
                                  fontSize: 12.5,
                                  fontWeight: FontWeight.w800,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                ),

                // Earned All-Chapters Completion Badge Card (shown once all 18 chapters are read)
                if (c.isAllChaptersCompleted && _query.trim().isEmpty)
                  Padding(
                    padding: const EdgeInsets.fromLTRB(20, 2, 20, 8),
                    child: InkWell(
                      key: const ValueKey('earned_completion_badge_banner'),
                      borderRadius: BorderRadius.circular(18),
                      onTap: () {
                        HapticFeedback.selectionClick();
                        showCompletionBadgeScreen(context, c);
                      },
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 14,
                          vertical: 12,
                        ),
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            colors: [
                              p.accent.withValues(alpha: p.isDark ? 0.22 : 0.16),
                              p.surface,
                            ],
                            begin: Alignment.topLeft,
                            end: Alignment.bottomRight,
                          ),
                          borderRadius: BorderRadius.circular(18),
                          border: Border.all(
                            color: p.accent.withValues(alpha: 0.72),
                            width: 1.3,
                          ),
                        ),
                        child: Row(
                          children: [
                            Container(
                              width: 44,
                              height: 44,
                              decoration: BoxDecoration(
                                color: p.accent,
                                shape: BoxShape.circle,
                              ),
                              child: Icon(
                                Icons.workspace_premium_rounded,
                                color: p.isDark
                                    ? const Color(0xFF140E07)
                                    : Colors.white,
                                size: 24,
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    st.completionBadgeBannerTitle,
                                    style: TextStyle(
                                      color: p.textPrimary,
                                      fontSize: 14.5,
                                      fontWeight: FontWeight.w800,
                                    ),
                                  ),
                                  const SizedBox(height: 2),
                                  Text(
                                    st.completionBadgeBannerSubtitle,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: TextStyle(
                                      color: p.textMuted,
                                      fontSize: 12,
                                      fontWeight: FontWeight.w500,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            Icon(
                              Icons.chevron_right_rounded,
                              color: p.accent,
                              size: 22,
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),

                // Search bar
                Padding(
                  padding: const EdgeInsets.fromLTRB(20, 4, 20, 12),
                  child: TextField(
                    controller: _searchController,
                    onChanged: (v) => setState(() => _query = v),
                    style: TextStyle(color: p.textPrimary, fontSize: 14),
                    decoration: InputDecoration(
                      hintText: st.searchHint,
                      hintStyle: TextStyle(color: p.textMuted, fontSize: 13.5),
                      prefixIcon: Icon(
                        Icons.search_rounded,
                        color: p.textMuted,
                        size: 20,
                      ),
                      suffixIcon: _query.isNotEmpty
                          ? IconButton(
                              icon: Icon(
                                Icons.close_rounded,
                                color: p.textMuted,
                                size: 19,
                              ),
                              onPressed: () {
                                _searchController.clear();
                                setState(() => _query = '');
                              },
                            )
                          : null,
                      filled: true,
                      fillColor: p.surface,
                      contentPadding: const EdgeInsets.symmetric(
                        horizontal: 14,
                        vertical: 10,
                      ),
                      enabledBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(15),
                        borderSide: BorderSide(color: p.surfaceBorder),
                      ),
                      focusedBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(15),
                        borderSide: BorderSide(color: p.accent, width: 1.3),
                      ),
                    ),
                  ),
                ),

                // Search results or 18-chapter list
                Expanded(
                  child: _query.trim().isNotEmpty
                      ? _buildSearchResults(searchResults, c, p)
                      : ListView.separated(
                          padding: EdgeInsets.fromLTRB(
                            20,
                            2,
                            20,
                            MediaQuery.of(context).padding.bottom + 96,
                          ),
                          itemCount: c.chapters.length,
                          separatorBuilder: (_, _) => const SizedBox(height: 10),
                          itemBuilder: (context, index) {
                            final ch = c.chapters[index];
                            final readCount = c.readCountForChapter(ch.chapter);
                            final progress = ch.versesCount == 0
                                ? 0.0
                                : readCount / ch.versesCount;
                            final isExpanded = _expandedChapter == ch.chapter;
                            final isCurrentChapter =
                                c.currentShlok.chapter == ch.chapter;
                            final verses = c.shloksForChapter(ch.chapter);

                            return AnimatedContainer(
                              duration: const Duration(milliseconds: 220),
                              decoration: BoxDecoration(
                                color: p.surface,
                                borderRadius: BorderRadius.circular(18),
                                border: Border.all(
                                  color: isExpanded
                                      ? p.accent
                                      : isCurrentChapter
                                          ? p.accent.withValues(alpha: 0.42)
                                          : p.surfaceBorder,
                                ),
                              ),
                              child: Column(
                                children: [
                                  InkWell(
                                    borderRadius: BorderRadius.circular(18),
                                    onTap: () {
                                      HapticFeedback.selectionClick();
                                      setState(() {
                                        _expandedChapter =
                                            isExpanded ? null : ch.chapter;
                                      });
                                    },
                                    child: Padding(
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 15,
                                        vertical: 14,
                                      ),
                                      child: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          Row(
                                            children: [
                                              Container(
                                                width: 34,
                                                height: 34,
                                                decoration: BoxDecoration(
                                                  color: p.accentSoft,
                                                  borderRadius:
                                                      BorderRadius.circular(10),
                                                ),
                                                child: Center(
                                                  child: Text(
                                                    '${ch.chapter}',
                                                    style: TextStyle(
                                                      color: p.accent,
                                                      fontSize: 14,
                                                      fontWeight:
                                                          FontWeight.w700,
                                                    ),
                                                  ),
                                                ),
                                              ),
                                              const SizedBox(width: 12),
                                              Expanded(
                                                child: Column(
                                                  crossAxisAlignment:
                                                      CrossAxisAlignment.start,
                                                  children: [
                                                    Text(
                                                      c.chapterTitleFor(
                                                        ch.chapter,
                                                      ),
                                                      style: TextStyle(
                                                        color: p.textPrimary,
                                                        fontSize: 15,
                                                        fontWeight:
                                                            FontWeight.w600,
                                                      ),
                                                    ),
                                                    const SizedBox(height: 2),
                                                    Text(
                                                      '${ch.sanskritName} · ${ch.versesCount} ${st.shloksCountSuffix}',
                                                      style: TextStyle(
                                                        color: p.textMuted,
                                                        fontSize: 12,
                                                      ),
                                                    ),
                                                  ],
                                                ),
                                              ),
                                              Icon(
                                                isExpanded
                                                    ? Icons.expand_less_rounded
                                                    : Icons.expand_more_rounded,
                                                color: p.textMuted,
                                                size: 20,
                                              ),
                                            ],
                                          ),
                                          const SizedBox(height: 10),
                                          ClipRRect(
                                            borderRadius:
                                                BorderRadius.circular(3),
                                            child: LinearProgressIndicator(
                                              value: progress,
                                              minHeight: 3,
                                              backgroundColor: p.surfaceBorder,
                                              valueColor:
                                                  AlwaysStoppedAnimation(
                                                p.accent,
                                              ),
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                  ),
                                  if (isExpanded) ...[
                                    Divider(height: 1, color: p.surfaceBorder),
                                    Padding(
                                      padding: const EdgeInsets.fromLTRB(
                                        15,
                                        12,
                                        15,
                                        15,
                                      ),
                                      child: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          Text(
                                            c.chapterSummaryFor(ch.chapter),
                                            maxLines: 3,
                                            overflow: TextOverflow.ellipsis,
                                            style: TextStyle(
                                              color: p.textSecondary,
                                              fontSize: 13,
                                              height: 1.48,
                                            ),
                                          ),
                                          const SizedBox(height: 12),
                                          // Minimalist Key Shlok micro-legend
                                          Row(
                                            children: [
                                              Container(
                                                width: 11,
                                                height: 11,
                                                decoration: BoxDecoration(
                                                  color: p.accent.withValues(
                                                    alpha: 0.14,
                                                  ),
                                                  borderRadius:
                                                      BorderRadius.circular(4),
                                                  border: Border.all(
                                                    color: p.accent,
                                                    width: 1.3,
                                                  ),
                                                ),
                                              ),
                                              const SizedBox(width: 6),
                                              Text(
                                                st.keyShlokLegend,
                                                style: TextStyle(
                                                  color: p.textMuted,
                                                  fontSize: 11.5,
                                                  fontWeight: FontWeight.w600,
                                                ),
                                              ),
                                            ],
                                          ),
                                          const SizedBox(height: 10),
                                          Wrap(
                                            spacing: 8,
                                            runSpacing: 8,
                                            children: verses.map((s) {
                                              final read = c.isRead(s.id);
                                              final isCurrent =
                                                  c.currentShlok.id == s.id;
                                              final isKey =
                                                  c.isImportantShlok(s.id);
                                              return GestureDetector(
                                                onTap: () {
                                                  HapticFeedback.lightImpact();
                                                  widget.onSelectShlok(s.id);
                                                },
                                                child: Container(
                                                  width: 48,
                                                  height: 44,
                                                  decoration: BoxDecoration(
                                                    color: isCurrent
                                                        ? p.accent
                                                        : read
                                                            ? p.accentSoft
                                                            : isKey
                                                                ? p.accent
                                                                    .withValues(
                                                                    alpha: 0.10,
                                                                  )
                                                                : p.bgBottom
                                                                    .withValues(
                                                                    alpha: 0.35,
                                                                  ),
                                                    borderRadius:
                                                        BorderRadius.circular(
                                                      11,
                                                    ),
                                                    border: Border.all(
                                                      color: isCurrent
                                                          ? p.accent
                                                          : isKey
                                                              ? p.accent
                                                                  .withValues(
                                                                  alpha: 0.85,
                                                                )
                                                              : read
                                                                  ? p.accent
                                                                      .withValues(
                                                                      alpha:
                                                                          0.4,
                                                                    )
                                                                  : p.surfaceBorder,
                                                      width: isKey || isCurrent
                                                          ? 1.4
                                                          : 1.0,
                                                    ),
                                                  ),
                                                  child: Center(
                                                    child: Text(
                                                      '${s.verse}',
                                                      style: TextStyle(
                                                        color: isCurrent
                                                            ? (p.isDark
                                                                ? Colors.black
                                                                : Colors.white)
                                                            : isKey || read
                                                                ? p.accent
                                                                : p.textPrimary,
                                                        fontSize: 13,
                                                        fontWeight: isKey ||
                                                                isCurrent
                                                            ? FontWeight.w800
                                                            : FontWeight.w600,
                                                      ),
                                                    ),
                                                  ),
                                                ),
                                              );
                                            }).toList(),
                                          ),
                                        ],
                                      ),
                                    ),
                                  ],
                                ],
                              ),
                            );
                          },
                        ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildSearchResults(
    List<GitaShlok> results,
    GitaController c,
    dynamic p,
  ) {
    if (results.isEmpty) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(Icons.search_off_rounded, size: 32, color: p.textMuted),
              const SizedBox(height: 10),
              Text(
                c.strings.noSearchResults(_query),
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: p.textPrimary,
                  fontSize: 14.5,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 8),
              TextButton(
                onPressed: () {
                  _searchController.clear();
                  setState(() => _query = '');
                },
                child: Text(
                  c.strings.clearSearch,
                  style: TextStyle(
                    color: p.accent,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ],
          ),
        ),
      );
    }

    return ListView.separated(
      padding: EdgeInsets.fromLTRB(
        20,
        2,
        20,
        MediaQuery.of(context).padding.bottom + 96,
      ),
      itemCount: results.length,
      separatorBuilder: (_, _) => const SizedBox(height: 10),
      itemBuilder: (context, index) {
        final s = results[index];
        final isKey = c.isImportantShlok(s.id);
        return GestureDetector(
          onTap: () {
            HapticFeedback.lightImpact();
            widget.onSelectShlok(s.id);
          },
          child: Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: p.surface,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(
                color: isKey
                    ? p.accent.withValues(alpha: 0.55)
                    : p.surfaceBorder,
              ),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'BG ${s.id} · ${c.chapterTitleFor(s.chapter)}',
                  style: TextStyle(
                    color: p.accent,
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 5),
                Text(
                  c.translationFor(s),
                  maxLines: 3,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    color: p.textPrimary,
                    fontSize: 13.5,
                    height: 1.45,
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
