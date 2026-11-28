import Foundation

@main struct MangaHubActivityChecks {
    static func main() throws {
        var calendar = Calendar(identifier: .gregorian)
        calendar.timeZone = TimeZone(identifier: "Europe/Istanbul")!
        let now = calendar.date(from: DateComponents(year: 2026, month: 10, day: 27, hour: 15))!
        func day(_ offset: Int) -> Date { calendar.date(byAdding: .day, value: offset, to: now)! }
        var first = ComicBook(title: "Original Atlas Cilt 1", storedFileName: "one.cbz", type: .cbz, pageCount: 20, contentKind: .manga, readingStatus: .completed)
        let second = ComicBook(title: "Original Atlas Cilt 2", storedFileName: "two.cbz", type: .cbz, pageCount: 20, contentKind: .manga, readingStatus: .reading)
        var archived = ComicBook(title: "Archived Cilt 1", storedFileName: "old.cbz", type: .cbz, pageCount: 20, contentKind: .manga)
        archived.isArchived = true
        let comic = ComicBook(title: "Comic", storedFileName: "comic.cbz", type: .cbz, pageCount: 20, contentKind: .comic)
        let novel = ComicBook(title: "Book", storedFileName: "book.pdf", type: .pdf, pageCount: 20, contentKind: .book)
        func session(_ book: ComicBook, _ date: Date, _ pages: Int, _ seconds: Double = 60) -> ReadingHistoryEntry {
            .init(bookID: book.id, date: date, startPage: 0, endPage: 2, pagesRead: pages, seconds: seconds)
        }
        let a = session(first, day(-2), 20)
        let history = [a, a, session(second, day(-1), 30), session(archived, day(0), 0), session(comic, now, 900), session(novel, now, 800), session(first, day(1), 999), session(first, now, -7, -10), ReadingHistoryEntry(bookID: UUID(), date: now, startPage: 0, endPage: 1, pagesRead: 500, seconds: 60)]
        let books = [first, second, archived, comic, novel]
        let snapshot = MangaReadingSnapshot(books: books, history: history, goal: 20, now: now, calendar: calendar)
        precondition(snapshot.pages == 50 && snapshot.sessions == 3 && snapshot.seconds == 180)
        precondition(snapshot.activeDays == 3 && snapshot.currentStreak == 3 && snapshot.longestStreak == 3)
        precondition(snapshot.goalDays == 2 && snapshot.completedFiles == 1 && snapshot.completedShelfSeries == 0)
        precondition(snapshot.daily[calendar.startOfDay(for: now)]?.pages == 0)
        let expired = MangaReadingSnapshot(books: books, history: history, goal: 20, now: day(4), calendar: calendar)
        precondition(expired.currentStreak == 0)
        let midnight = calendar.date(from: DateComponents(year: 2026, month: 10, day: 27, hour: 0, minute: 5))!
        let local = MangaReadingSnapshot(books: [first], history: [session(first, midnight, 4)], goal: 20, now: now, calendar: calendar)
        precondition(local.daily[calendar.startOfDay(for: now)]?.pages == 4)
        first.favorite = true
        let series = MangaHubLibrary.series(in: [second, first])
        let completed = MangaHubLibrary.visibleVolumes(in: series, books: [second, first], query: MangaHubSearchQuery(""), filter: .completed)
        precondition(completed.map(\.id) == [first.id], "Completed volumes in a partially read series remain visible")
        let favorites = MangaHubLibrary.visibleVolumes(in: series, books: [second, first], query: MangaHubSearchQuery("Cilt 1"), filter: .favorites)
        precondition(favorites.map(\.id) == [first.id])
        precondition(MangaHubLibrary.visibleVolumes(in: series, books: [second, first], query: MangaHubSearchQuery("Cilt 2"), filter: .favorites).isEmpty)
        var finished = second; finished.readingStatus = .completed
        let finishedSnapshot = MangaReadingSnapshot(books: [first, finished], history: [], goal: 20, now: now, calendar: calendar)
        precondition(finishedSnapshot.completedShelfSeries == 1)
        var gap = finished; gap.title = "Original Atlas Cilt 3"
        precondition(MangaReadingSnapshot(books: [first, gap], history: [], goal: 20, now: now, calendar: calendar).completedShelfSeries == 0)
        var analytics = ReadingAnalytics(); analytics.dailyGoalPages = 100; analytics.history = [a]
        analytics.mangaHub.dailyGoalPages = 35
        analytics.mangaHub.unlockedAt["manga-session-1"] = now
        let encoded = try JSONEncoder().encode(analytics)
        let restored = try JSONDecoder().decode(ReadingAnalytics.self, from: encoded)
        precondition(restored.dailyGoalPages == 100 && restored.mangaHub.dailyGoalPages == 35 && restored.mangaHub.unlockedAt["manga-session-1"] == now)
        var legacy = try JSONSerialization.jsonObject(with: encoded) as! [String: Any]
        legacy.removeValue(forKey: "mangaHub")
        let old = try JSONDecoder().decode(ReadingAnalytics.self, from: JSONSerialization.data(withJSONObject: legacy))
        precondition(old.history == analytics.history && old.dailyGoalPages == 100 && old.mangaHub.dailyGoalPages == 50)
        precondition(Set(MangaBadge.all.map(\.id)).count == MangaBadge.all.count)
        precondition(MangaBadge.all.first { $0.id == "manga-streak-3" }!.value(in: snapshot) == 3)
        print("PASS: manga-only sessions, archived history, local midnight, deduplication, future/invalid sessions, streaks, goals, volume filtering, series gaps and legacy/persistent analytics")
    }
}
