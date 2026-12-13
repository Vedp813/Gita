import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../models/gita_models.dart';
import '../services/gita_controller.dart';
import '../widgets/ambient_canvas.dart';

/// All 18 chapters with reading progress, verse jump picker,
/// and instant offline full-text search across all 701 shloks.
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
    final searchResults = _query.trim().isEmpty ? const <GitaShlok>[] : c.search(_query);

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
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 14, 20, 10),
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
                              fontSize: 28,
                              fontWeight: FontWeight.w800,
                              letterSpacing: -0.6,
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
                              fontSize: 13,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 10),
                    Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 6,
                    ),
                    decoration: BoxDecoration(
                      color: p.accentSoft,
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: Text(
                      '${(c.overallProgress * 100).round()}%',
                      style: TextStyle(
                        color: p.accent,
                        fontSize: 13.5,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ),
                ],
              ),
            ),

            // Offline Search bar
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 4, 20, 14),
              child: TextField(
                controller: _searchController,
                onChanged: (v) => setState(() => _query = v),
                style: TextStyle(color: p.textPrimary, fontSize: 14.5),
                decoration: InputDecoration(
                  hintText: st.searchHint,
                  hintStyle: TextStyle(color: p.textMuted, fontSize: 14),
                  prefixIcon: Icon(Icons.search_rounded, color: p.textMuted),
                  suffixIcon: _query.isNotEmpty
                      ? IconButton(
                          icon: Icon(Icons.close_rounded, color: p.textMuted),
                          onPressed: () {
                            _searchController.clear();
                            setState(() => _query = '');
                          },
                        )
                      : null,
                  filled: true,
                  fillColor: p.surface,
                  contentPadding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 12,
                  ),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(16),
                    borderSide: BorderSide(color: p.surfaceBorder),
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(16),
                    borderSide: BorderSide(color: p.accent, width: 1.4),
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
                        MediaQuery.of(context).padding.bottom + 100,
                      ),
                      itemCount: c.chapters.length,
                      separatorBuilder: (_, _) => const SizedBox(height: 12),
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
                            borderRadius: BorderRadius.circular(20),
                            border: Border.all(
                              color: isExpanded
                                  ? p.accent
                                  : isCurrentChapter
                                      ? p.accent.withValues(alpha: 0.45)
                                      : p.surfaceBorder,
                            ),
                          ),
                          child: Column(
                            children: [
                              InkWell(
                                borderRadius: BorderRadius.circular(20),
                                onTap: () {
                                  HapticFeedback.selectionClick();
                                  setState(() {
                                    _expandedChapter =
                                        isExpanded ? null : ch.chapter;
                                  });
                                },
                                child: Padding(
                                  padding: const EdgeInsets.all(16),
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Row(
                                        children: [
                                          Container(
                                            width: 38,
                                            height: 38,
                                            decoration: BoxDecoration(
                                              color: p.accentSoft,
                                              borderRadius:
                                                  BorderRadius.circular(12),
                                            ),
                                            child: Center(
                                              child: Text(
                                                '${ch.chapter}',
                                                style: TextStyle(
                                                  color: p.accent,
                                                  fontSize: 16,
                                                  fontWeight: FontWeight.w800,
                                                ),
                                              ),
                                            ),
                                          ),
                                          const SizedBox(width: 14),
                                          Expanded(
                                            child: Column(
                                              crossAxisAlignment:
                                                  CrossAxisAlignment.start,
                                              children: [
                                                Text(
                                                  c.chapterTitleFor(ch.chapter),
                                                  style: TextStyle(
                                                    color: p.textPrimary,
                                                    fontSize: 16,
                                                    fontWeight: FontWeight.w700,
                                                  ),
                                                ),
                                                const SizedBox(height: 2),
                                                Text(
                                                  '${ch.sanskritName} · ${ch.versesCount} ${st.shloksCountSuffix}',
                                                  style: TextStyle(
                                                    color: p.textMuted,
                                                    fontSize: 12.5,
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
                                          ),
                                        ],
                                      ),
                                      const SizedBox(height: 12),
                                      ClipRRect(
                                        borderRadius: BorderRadius.circular(4),
                                        child: LinearProgressIndicator(
                                          value: progress,
                                          minHeight: 4,
                                          backgroundColor: p.surfaceBorder,
                                          valueColor:
                                              AlwaysStoppedAnimation(p.accent),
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
                                    16,
                                    12,
                                    16,
                                    16,
                                  ),
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        c.chapterSummaryFor(ch.chapter),
                                        maxLines: 4,
                                        overflow: TextOverflow.ellipsis,
                                        style: TextStyle(
                                          color: p.textSecondary,
                                          fontSize: 13.5,
                                          height: 1.5,
                                        ),
                                      ),
                                      const SizedBox(height: 14),
                                      Wrap(
                                        spacing: 8,
                                        runSpacing: 8,
                                        children: verses.map((s) {
                                          final read = c.isRead(s.id);
                                          final isCurrent =
                                              c.currentShlok.id == s.id;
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
                                                        : p.bgBottom
                                                            .withValues(
                                                              alpha: 0.45,
                                                            ),
                                                borderRadius:
                                                    BorderRadius.circular(12),
                                                border: Border.all(
                                                  color: isCurrent || read
                                                      ? p.accent
                                                      : p.surfaceBorder,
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
                                                        : read
                                                            ? p.accent
                                                            : p.textPrimary,
                                                    fontSize: 13.5,
                                                    fontWeight: FontWeight.w700,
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
              Icon(Icons.search_off_rounded, size: 34, color: p.textMuted),
              const SizedBox(height: 10),
              Text(
                c.strings.noSearchResults(_query),
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: p.textPrimary,
                  fontSize: 15,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 10),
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
        MediaQuery.of(context).padding.bottom + 100,
      ),
      itemCount: results.length,
      separatorBuilder: (_, _) => const SizedBox(height: 10),
      itemBuilder: (context, index) {
        final s = results[index];
        return GestureDetector(
          onTap: () {
            HapticFeedback.lightImpact();
            widget.onSelectShlok(s.id);
          },
          child: Container(
            padding: const EdgeInsets.all(15),
            decoration: BoxDecoration(
              color: p.surface,
              borderRadius: BorderRadius.circular(18),
              border: Border.all(color: p.surfaceBorder),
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
                const SizedBox(height: 6),
                Text(
                  c.translationFor(s),
                  maxLines: 3,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    color: p.textPrimary,
                    fontSize: 14,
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
