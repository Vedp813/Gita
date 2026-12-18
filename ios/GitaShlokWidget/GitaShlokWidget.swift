import AppIntents
import SwiftUI
import WidgetKit

// MARK: - Shared App Group Store

private let kGitaAppGroupId = "group.com.app.gita.shlok"

private let kKeyShlokId = "gita_shlok_id"
private let kKeyChapter = "gita_shlok_chapter"
private let kKeyVerse = "gita_shlok_verse"
private let kKeyChapterTitle = "gita_shlok_chapter_title"
private let kKeySanskrit = "gita_shlok_sanskrit"
private let kKeyTranslation = "gita_shlok_translation"
private let kKeyLanguageLabel = "gita_shlok_language"
private let kKeySpeaker = "gita_shlok_speaker"
private let kKeyBgHex = "gita_widget_bg_hex"
private let kKeyAccentHex = "gita_widget_accent_hex"
private let kKeyTextHex = "gita_widget_text_hex"
private let kKeyQueueJson = "gita_widget_queue_json"
private let kKeyQueueIndex = "gita_widget_queue_index"
private let kKeyStreakCount = "gita_streak_count"
private let kKeyReadTodayDone = "gita_read_today_done"

struct WidgetShlokModel: Codable, Hashable {
    let id: String
    let chapter: Int
    let verse: Int
    let chapter_title: String
    let sanskrit: String
    let translation: String
    let speaker: String
    let language: String
}

struct WidgetThemeColors {
    let bgHex: String
    let accentHex: String
    let textHex: String
}

enum GitaWidgetStore {
    static let sample = WidgetShlokModel(
        id: "2.47",
        chapter: 2,
        verse: 47,
        chapter_title: "Sankhya Yoga",
        sanskrit: "कर्मण्येवाधिकारस्ते मा फलेषु कदाचन |",
        translation: "You have a right to perform your prescribed duty, but you are not entitled to the fruits of action.",
        speaker: "Lord Krishna",
        language: "English"
    )

    static func loadTheme() -> WidgetThemeColors {
        let defaults = UserDefaults(suiteName: kGitaAppGroupId)
        return WidgetThemeColors(
            bgHex: defaults?.string(forKey: kKeyBgHex) ?? "#0F211B",
            accentHex: defaults?.string(forKey: kKeyAccentHex) ?? "#E6C184",
            textHex: defaults?.string(forKey: kKeyTextHex) ?? "#F2F6F2"
        )
    }

    static func loadStreakCount() -> Int {
        let defaults = UserDefaults(suiteName: kGitaAppGroupId)
        let raw = defaults?.integer(forKey: kKeyStreakCount) ?? 1
        return max(1, raw)
    }

    static func loadReadTodayDone() -> Bool {
        let defaults = UserDefaults(suiteName: kGitaAppGroupId)
        if let val = defaults?.object(forKey: kKeyReadTodayDone) as? Bool {
            return val
        }
        return true
    }

    static func loadActiveShlok() -> WidgetShlokModel {
        guard let defaults = UserDefaults(suiteName: kGitaAppGroupId) else {
            return sample
        }
        guard let id = defaults.string(forKey: kKeyShlokId), !id.isEmpty else {
            return sample
        }
        return WidgetShlokModel(
            id: id,
            chapter: defaults.integer(forKey: kKeyChapter),
            verse: defaults.integer(forKey: kKeyVerse),
            chapter_title: defaults.string(forKey: kKeyChapterTitle) ?? "Bhagavad Gita",
            sanskrit: defaults.string(forKey: kKeySanskrit) ?? "",
            translation: defaults.string(forKey: kKeyTranslation) ?? sample.translation,
            speaker: defaults.string(forKey: kKeySpeaker) ?? "Lord Krishna",
            language: defaults.string(forKey: kKeyLanguageLabel) ?? "English"
        )
    }

    static func advanceToNextShlok() {
        guard let defaults = UserDefaults(suiteName: kGitaAppGroupId),
              let raw = defaults.string(forKey: kKeyQueueJson),
              let data = raw.data(using: .utf8),
              let queue = try? JSONDecoder().decode([WidgetShlokModel].self, from: data),
              !queue.isEmpty
        else { return }

        let currentIdx = defaults.integer(forKey: kKeyQueueIndex)
        let nextIdx = (currentIdx + 1) % queue.count
        let next = queue[nextIdx]

        defaults.set(nextIdx, forKey: kKeyQueueIndex)
        defaults.set(next.id, forKey: kKeyShlokId)
        defaults.set(next.chapter, forKey: kKeyChapter)
        defaults.set(next.verse, forKey: kKeyVerse)
        defaults.set(next.chapter_title, forKey: kKeyChapterTitle)
        defaults.set(next.sanskrit, forKey: kKeySanskrit)
        defaults.set(next.translation, forKey: kKeyTranslation)
        defaults.set(next.speaker, forKey: kKeySpeaker)
        defaults.set(next.language, forKey: kKeyLanguageLabel)
    }
}

// MARK: - Interactive iOS 17+ Next Shlok Intent

@available(iOS 17.0, *)
struct NextShlokIntent: AppIntent {
    static var title: LocalizedStringResource = "Next Shlok"
    static var description = IntentDescription("Show the next Bhagavad Gita shlok on the widget.")

    func perform() async throws -> some IntentResult {
        GitaWidgetStore.advanceToNextShlok()
        WidgetCenter.shared.reloadAllTimelines()
        return .result()
    }
}

// MARK: - Timeline Provider

struct GitaShlokEntry: TimelineEntry {
    let date: Date
    let shlok: WidgetShlokModel
    let theme: WidgetThemeColors
    let streakCount: Int
    let readTodayDone: Bool
}

struct GitaShlokProvider: TimelineProvider {
    func placeholder(in context: Context) -> GitaShlokEntry {
        GitaShlokEntry(
            date: Date(),
            shlok: GitaWidgetStore.sample,
            theme: GitaWidgetStore.loadTheme(),
            streakCount: 1,
            readTodayDone: true
        )
    }

    func getSnapshot(in context: Context, completion: @escaping (GitaShlokEntry) -> Void) {
        completion(GitaShlokEntry(
            date: Date(),
            shlok: GitaWidgetStore.loadActiveShlok(),
            theme: GitaWidgetStore.loadTheme(),
            streakCount: GitaWidgetStore.loadStreakCount(),
            readTodayDone: GitaWidgetStore.loadReadTodayDone()
        ))
    }

    func getTimeline(in context: Context, completion: @escaping (Timeline<GitaShlokEntry>) -> Void) {
        let entry = GitaShlokEntry(
            date: Date(),
            shlok: GitaWidgetStore.loadActiveShlok(),
            theme: GitaWidgetStore.loadTheme(),
            streakCount: GitaWidgetStore.loadStreakCount(),
            readTodayDone: GitaWidgetStore.loadReadTodayDone()
        )
        let nextRefresh = Calendar.current.date(byAdding: .hour, value: 2, to: Date()) ?? Date()
        completion(Timeline(entries: [entry], policy: .after(nextRefresh)))
    }
}

// MARK: - ReusableMascot & Streak Subviews

private struct MascotHaloView: View {
    let size: CGFloat
    let accent: Color

    var body: some View {
        Image("LittleKrishnaMascot")
            .resizable()
            .scaledToFit()
            .padding(size * 0.08)
            .frame(width: size, height: size)
            .background(accent.opacity(0.16))
            .clipShape(Circle())
            .overlay(
                Circle()
                    .stroke(accent.opacity(0.38), lineWidth: 1)
            )
    }
}

private struct StreakBadgeView: View {
    let streak: Int
    let compact: Bool

    var body: some View {
        let flameColor = Color(hex: "#F59E0B")
        HStack(spacing: 3) {
            Image(systemName: "flame.fill")
                .font(.system(size: compact ? 10 : 11, weight: .bold))
                .foregroundColor(flameColor)
            Text("\(streak)")
                .font(.system(size: compact ? 11 : 12, weight: .heavy))
                .foregroundColor(Color(hex: "#FDE68A"))
        }
        .padding(.horizontal, compact ? 7 : 9)
        .padding(.vertical, compact ? 3.5 : 4.5)
        .background(flameColor.opacity(0.20))
        .clipShape(Capsule())
        .overlay(
            Capsule()
                .stroke(flameColor.opacity(0.45), lineWidth: 0.9)
        )
    }
}

// MARK: - SwiftUI Widget Views

struct GitaShlokWidgetView: View {
    @Environment(\.widgetFamily) var family
    let entry: GitaShlokEntry

    var body: some View {
        let bg = Color(hex: entry.theme.bgHex)
        let accent = Color(hex: entry.theme.accentHex)
        let textPrimary = Color(hex: entry.theme.textHex)
        let deepLink = URL(string: "gita://shlok?id=\(entry.shlok.id)")

        Group {
            switch family {
            case .accessoryRectangular:
                VStack(alignment: .leading, spacing: 2) {
                    HStack(spacing: 5) {
                        Image(systemName: "flame.fill")
                            .font(.system(size: 10, weight: .bold))
                        Text("\(entry.streakCount) · BG \(entry.shlok.id)")
                            .font(.system(size: 11, weight: .bold))
                    }
                    Text(entry.shlok.translation)
                        .font(.system(size: 12))
                        .lineLimit(3)
                }
                .widgetURL(deepLink)

            case .systemSmall:
                VStack(alignment: .leading, spacing: 7) {
                    HStack(spacing: 6) {
                        MascotHaloView(size: 32, accent: accent)
                        StreakBadgeView(streak: entry.streakCount, compact: true)
                        Spacer(minLength: 2)
                        if #available(iOS 17.0, *) {
                            Button(intent: NextShlokIntent()) {
                                Image(systemName: "arrow.right")
                                    .font(.system(size: 10.5, weight: .bold))
                                    .foregroundColor(accent)
                                    .frame(width: 24, height: 24)
                                    .background(accent.opacity(0.18))
                                    .clipShape(RoundedRectangle(cornerRadius: 8))
                            }
                            .buttonStyle(.plain)
                        }
                    }

                    Text(entry.shlok.translation)
                        .font(.system(size: 12.5, weight: .medium))
                        .foregroundColor(textPrimary)
                        .lineSpacing(2)
                        .lineLimit(4)

                    Spacer(minLength: 0)

                    Text("BG \(entry.shlok.id)")
                        .font(.system(size: 10, weight: .bold))
                        .foregroundColor(accent.opacity(0.88))
                        .lineLimit(1)
                }
                .padding(2)
                .widgetURL(deepLink)
                .gitaWidgetBackground(bg)

            default:
                // Medium & Large Home Screen Widget
                VStack(alignment: .leading, spacing: family == .systemLarge ? 12 : 8) {
                    HStack(spacing: 8) {
                        MascotHaloView(
                            size: family == .systemLarge ? 42 : 36,
                            accent: accent
                        )
                        StreakBadgeView(streak: entry.streakCount, compact: false)

                        Text("BG \(entry.shlok.id)")
                            .font(.system(size: 11, weight: .heavy))
                            .foregroundColor(accent)
                            .padding(.horizontal, 8)
                            .padding(.vertical, 4)
                            .background(accent.opacity(0.16))
                            .clipShape(Capsule())

                        Spacer(minLength: 4)

                        if #available(iOS 17.0, *) {
                            Button(intent: NextShlokIntent()) {
                                Image(systemName: "arrow.right")
                                    .font(.system(size: 12, weight: .bold))
                                    .foregroundColor(accent)
                                    .frame(width: 28, height: 28)
                                    .background(accent.opacity(0.18))
                                    .clipShape(RoundedRectangle(cornerRadius: 9))
                            }
                            .buttonStyle(.plain)
                        }
                    }

                    if family == .systemLarge && !entry.shlok.sanskrit.isEmpty {
                        Text(entry.shlok.sanskrit)
                            .font(.system(size: 15, weight: .semibold))
                            .foregroundColor(accent.opacity(0.92))
                            .lineLimit(4)
                    }

                    Text(entry.shlok.translation)
                        .font(.system(size: family == .systemLarge ? 16 : 13.5, weight: .medium))
                        .foregroundColor(textPrimary)
                        .lineSpacing(3)
                        .lineLimit(family == .systemLarge ? 9 : 4)

                    Spacer(minLength: 0)

                    HStack {
                        Text(entry.shlok.chapter_title)
                            .font(.system(size: 10.5, weight: .semibold))
                            .foregroundColor(textPrimary.opacity(0.58))
                            .lineLimit(1)
                        Spacer()
                        Text(entry.shlok.speaker)
                            .font(.system(size: 10.5, weight: .semibold))
                            .foregroundColor(accent.opacity(0.85))
                            .lineLimit(1)
                    }
                }
                .padding(3)
                .widgetURL(deepLink)
                .gitaWidgetBackground(bg)
            }
        }
    }
}

private extension View {
    @ViewBuilder
    func gitaWidgetBackground(_ color: Color) -> some View {
        if #available(iOS 17.0, *) {
            containerBackground(color, for: .widget)
        } else {
            padding(14).background(color)
        }
    }
}

// MARK: - Widget Declaration

struct GitaShlokWidget: Widget {
    let kind: String = "GitaShlokWidget"

    var body: some WidgetConfiguration {
        StaticConfiguration(kind: kind, provider: GitaShlokProvider()) { entry in
            GitaShlokWidgetView(entry: entry)
        }
        .configurationDisplayName("Bhagavad Gita Streak & Shlok")
        .description("Keep your daily Gita streak alive with Little Krishna and one shlok at a time.")
        .supportedFamilies([.systemSmall, .systemMedium, .systemLarge, .accessoryRectangular])
    }
}

private extension Color {
    init(hex: String) {
        let cleaned = hex.trimmingCharacters(in: CharacterSet.alphanumerics.inverted)
        var int: UInt64 = 0
        Scanner(string: cleaned).scanHexInt64(&int)
        let r = Double((int >> 16) & 0xFF) / 255.0
        let g = Double((int >> 8) & 0xFF) / 255.0
        let b = Double(int & 0xFF) / 255.0
        self.init(red: r, green: g, blue: b)
    }
}
