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
            bgHex: defaults?.string(forKey: kKeyBgHex) ?? "#18110B",
            accentHex: defaults?.string(forKey: kKeyAccentHex) ?? "#F5A623",
            textHex: defaults?.string(forKey: kKeyTextHex) ?? "#FAF4EA"
        )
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
}

struct GitaShlokProvider: TimelineProvider {
    func placeholder(in context: Context) -> GitaShlokEntry {
        GitaShlokEntry(date: Date(), shlok: GitaWidgetStore.sample, theme: GitaWidgetStore.loadTheme())
    }

    func getSnapshot(in context: Context, completion: @escaping (GitaShlokEntry) -> Void) {
        completion(GitaShlokEntry(
            date: Date(),
            shlok: GitaWidgetStore.loadActiveShlok(),
            theme: GitaWidgetStore.loadTheme()
        ))
    }

    func getTimeline(in context: Context, completion: @escaping (Timeline<GitaShlokEntry>) -> Void) {
        let entry = GitaShlokEntry(
            date: Date(),
            shlok: GitaWidgetStore.loadActiveShlok(),
            theme: GitaWidgetStore.loadTheme()
        )
        let nextRefresh = Calendar.current.date(byAdding: .hour, value: 2, to: Date()) ?? Date()
        completion(Timeline(entries: [entry], policy: .after(nextRefresh)))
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
                    Text("ॐ BG \(entry.shlok.id)")
                        .font(.system(size: 11, weight: .bold))
                    Text(entry.shlok.translation)
                        .font(.system(size: 12))
                        .lineLimit(3)
                }
                .widgetURL(deepLink)

            case .systemSmall:
                VStack(alignment: .leading, spacing: 6) {
                    HStack {
                        Text("ॐ BG \(entry.shlok.id)")
                            .font(.system(size: 10.5, weight: .heavy))
                            .foregroundColor(accent)
                            .lineLimit(1)
                            .minimumScaleFactor(0.8)
                            .padding(.horizontal, 7)
                            .padding(.vertical, 3)
                            .background(accent.opacity(0.18))
                            .clipShape(RoundedRectangle(cornerRadius: 8))

                        Spacer(minLength: 4)

                        if #available(iOS 17.0, *) {
                            Button(intent: NextShlokIntent()) {
                                Image(systemName: "arrow.right")
                                    .font(.system(size: 11, weight: .bold))
                                    .foregroundColor(accent)
                                    .frame(width: 24, height: 24)
                                    .background(accent.opacity(0.18))
                                    .clipShape(RoundedRectangle(cornerRadius: 7))
                            }
                            .buttonStyle(.plain)
                        }
                    }

                    Text(entry.shlok.translation)
                        .font(.system(size: 12.5, weight: .medium))
                        .foregroundColor(textPrimary)
                        .lineSpacing(2)
                        .lineLimit(5)

                    Spacer(minLength: 0)

                    Text("Bhagavad Gita · \(entry.shlok.language)")
                        .font(.system(size: 9.5, weight: .medium))
                        .foregroundColor(textPrimary.opacity(0.55))
                        .lineLimit(1)
                }
                .padding(2)
                .widgetURL(deepLink)
                .gitaWidgetBackground(bg)

            default:
                // Medium & Large Home Screen Widget
                VStack(alignment: .leading, spacing: family == .systemLarge ? 12 : 7) {
                    HStack(spacing: 8) {
                        Text("ॐ  BG \(entry.shlok.id)")
                            .font(.system(size: 11, weight: .heavy))
                            .foregroundColor(accent)
                            .padding(.horizontal, 8)
                            .padding(.vertical, 4)
                            .background(accent.opacity(0.18))
                            .clipShape(RoundedRectangle(cornerRadius: 9))

                        Text(entry.shlok.chapter_title)
                            .font(.system(size: 11.5, weight: .semibold))
                            .foregroundColor(textPrimary.opacity(0.65))
                            .lineLimit(1)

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

                    if !entry.shlok.sanskrit.isEmpty {
                        Text(entry.shlok.sanskrit)
                            .font(.system(size: family == .systemLarge ? 15 : 12.5, weight: .semibold))
                            .foregroundColor(accent.opacity(0.92))
                            .lineLimit(family == .systemLarge ? 4 : 1)
                    }

                    Text(entry.shlok.translation)
                        .font(.system(size: family == .systemLarge ? 16 : 13.5, weight: .medium))
                        .foregroundColor(textPrimary)
                        .lineSpacing(3)
                        .lineLimit(family == .systemLarge ? 9 : 4)

                    Spacer(minLength: 0)

                    HStack {
                        Text("Bhagavad Gita · \(entry.shlok.language)")
                            .font(.system(size: 10.5, weight: .medium))
                            .foregroundColor(textPrimary.opacity(0.55))
                        Spacer()
                        Text(entry.shlok.speaker)
                            .font(.system(size: 10.5, weight: .semibold))
                            .foregroundColor(accent.opacity(0.85))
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
        .configurationDisplayName("Bhagavad Gita Shlok")
        .description("Display one Bhagavad Gita shlok at a time on your Home or Lock Screen.")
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
