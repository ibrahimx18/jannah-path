import WidgetKit
import SwiftUI
import Intents

struct QuranWidgetEntry: TimelineEntry {
    let date: Date
    let verseArabic: String
    let verseSurah: String
    let verseNumber: String
    let hadithText: String
    let hadithSource: String
    let nextPrayer: String
    let nextPrayerTime: String
    let timeRemaining: String
}

struct QuranWidgetProvider: TimelineProvider {
    func placeholder(in context: Context) -> QuranWidgetEntry {
        QuranWidgetEntry(
            date: Date(),
            verseArabic: "بِسْمِ اللَّهِ الرَّحْمَٰنِ الرَّحِيمِ",
            verseSurah: "Al-Fatiha",
            verseNumber: "1:1",
            hadithText: "Actions are judged by intentions.",
            hadithSource: "Sahih Bukhari",
            nextPrayer: "Fajr",
            nextPrayerTime: "5:30 AM",
            timeRemaining: ""
        )
    }
    
    func getSnapshot(in context: Context, completion: @escaping (QuranWidgetEntry) -> Void) {
        let entry = QuranWidgetEntry(
            date: Date(),
            verseArabic: "بِسْمِ اللَّهِ الرَّحْمَٰنِ الرَّحِيمِ",
            verseSurah: "Al-Fatiha",
            verseNumber: "1:1",
            hadithText: "Actions are judged by intentions.",
            hadithSource: "Sahih Bukhari",
            nextPrayer: "Fajr",
            nextPrayerTime: "5:30 AM",
            timeRemaining: ""
        )
        completion(entry)
    }
    
    func getTimeline(in context: Context, completion: @escaping (Timeline<QuranWidgetEntry>) -> Void) {
        // Get data from shared UserDefaults
        let defaults = UserDefaults(suiteName: "group.quranwidget")
        
        let entry = QuranWidgetEntry(
            date: Date(),
            verseArabic: defaults?.string(forKey: "verse_arabic") ?? "بِسْمِ اللَّهِ الرَّحْمَٰنِ الرَّحِيمِ",
            verseSurah: defaults?.string(forKey: "verse_surah") ?? "Al-Fatiha",
            verseNumber: defaults?.string(forKey: "verse_number") ?? "1:1",
            hadithText: defaults?.string(forKey: "hadith_text") ?? "Actions are judged by intentions.",
            hadithSource: defaults?.string(forKey: "hadith_source") ?? "Sahih Bukhari",
            nextPrayer: defaults?.string(forKey: "next_prayer") ?? "Fajr",
            nextPrayerTime: defaults?.string(forKey: "next_prayer_time") ?? "--:--",
            timeRemaining: defaults?.string(forKey: "time_remaining") ?? ""
        )
        
        // Refresh every 30 minutes
        let nextUpdate = Date().addingTimeInterval(30 * 60)
        let timeline = Timeline(entries: [entry], policy: .after(nextUpdate))
        completion(timeline)
    }
}

struct QuranWidgetView: View {
    var entry: QuranWidgetEntry
    
    var body: some View {
        VStack(alignment: .trailing, spacing: 8) {
            // Quran Verse
            Text(entry.verseArabic)
                .font(.system(size: 16))
                .multilineTextAlignment(.trailing)
                .lineLimit(2)
            
            Text("\(entry.verseSurah) \(entry.verseNumber)")
                .font(.system(size: 11))
                .foregroundColor(.white.opacity(0.7))
            
            Divider()
                .background(Color.white.opacity(0.3))
            
            // Hadith
            Text(entry.hadithText)
                .font(.system(size: 12))
                .lineLimit(2)
            
            Text(entry.hadithSource)
                .font(.system(size: 10))
                .foregroundColor(.white.opacity(0.7))
            
            Divider()
                .background(Color.white.opacity(0.3))
            
            // Prayer Time
            HStack {
                Image(systemName: "clock")
                    .font(.system(size: 14))
                Text(entry.nextPrayer)
                    .fontWeight(.semibold)
                    .font(.system(size: 14))
                Text(entry.nextPrayerTime)
                    .font(.system(size: 14))
                    .foregroundColor(.white.opacity(0.8))
                
                Spacer()
                
                Text(entry.timeRemaining)
                    .font(.system(size: 12))
                    .foregroundColor(.white.opacity(0.6))
            }
        }
        .padding()
        .background(
            LinearGradient(
                gradient: Gradient(colors: [Color(red: 0.1, green: 0.37, blue: 0.13), Color(red: 0.18, green: 0.5, blue: 0.22)]),
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )
        )
        .cornerRadius(20)
    }
}

struct QuranWidget: Widget {
    let kind: String = "QuranWidget"
    
    var body: some WidgetConfiguration {
        StaticConfiguration(kind: kind, provider: QuranWidgetProvider()) { entry in
            QuranWidgetView(entry: entry)
        }
        .configurationDisplayName("Quran Widget")
        .description("Daily Quran verse, hadith, and prayer times.")
        .supportedFamilies([.systemSmall, .systemMedium])
    }
}

struct QuranWidget_Previews: PreviewProvider {
    static var previews: some View {
        QuranWidgetView(entry: QuranWidgetEntry(
            date: Date(),
            verseArabic: "بِسْمِ اللَّهِ الرَّحْمَٰنِ الرَّحِيمِ",
            verseSurah: "Al-Fatiha",
            verseNumber: "1:1",
            hadithText: "Actions are judged by intentions.",
            hadithSource: "Sahih Bukhari",
            nextPrayer: "Fajr",
            nextPrayerTime: "5:30 AM",
            timeRemaining: "in 2h 30m"
        ))
        .previewContext(WidgetPreviewContext(family: .systemMedium))
    }
}