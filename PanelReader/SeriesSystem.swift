import Foundation

private final class ParsedSeriesInfoBox: NSObject {
    let value: ParsedComicSeriesInfo
    init(_ value: ParsedComicSeriesInfo) { self.value = value }
}


enum ComicEdition: String, Codable, CaseIterable, Identifiable, Hashable, Sendable {
    case standard = "Standard"
    case omnibus = "Omnibus"
    case deluxe = "Deluxe"
    case absolute = "Absolute"
    case complete = "Complete"
    case collection = "Collection"

    var id: String { rawValue }
}

struct ParsedComicSeriesInfo: Hashable, Sendable {
    var seriesTitle: String
    var issueNumber: Double?
    var volume: Int?
    var year: Int?
    var edition: ComicEdition
}

struct ComicSeries: Identifiable, Hashable {
    var id: String
    var title: String
    var bookIDs: [UUID]
    var editions: Set<ComicEdition>
}

struct StoryArc: Identifiable, Codable, Hashable, Sendable {
    var id: UUID = UUID()
    var name: String
    var bookIDs: [UUID]
    var createdAt: Date = .now
}


struct SeriesMissingIssue: Identifiable, Hashable, Sendable {
    let seriesID: String
    let seriesTitle: String
    let volume: Int?
    let issueNumber: Int

    var id: String { "\(seriesID)|\(volume ?? 0)|\(issueNumber)" }
}

struct SeriesDuplicateIssue: Identifiable, Hashable, Sendable {
    let seriesID: String
    let seriesTitle: String
    let volume: Int?
    let issueNumber: Double
    let bookIDs: [UUID]

    var id: String { "\(seriesID)|\(volume ?? 0)|\(issueNumber)" }
}

struct RelatedReadingBook: Sendable {
    let id: UUID
    let title: String
}

struct RelatedReadingSuggestion: Identifiable, Hashable, Sendable {
    let bookID: UUID
    let title: String
    let score: Double
    let reason: String

    var id: UUID { bookID }
}

enum ReadingOrder2Service {
    static func relatedSuggestions(
        seriesTitles: [String],
        candidates: [RelatedReadingBook],
        limit: Int = 8
    ) -> [RelatedReadingSuggestion] {
        let sourceMatches = seriesTitles.compactMap { LocalComicDatabase.bestMatch(title: $0)?.record }
        guard !sourceMatches.isEmpty else { return [] }

        let sourceCharacters = Set(sourceMatches.flatMap(\.characters).map(normalize))
        let sourceTags = Set(sourceMatches.flatMap(\.tags).map(normalize))
        let sourceCreators = Set(sourceMatches.flatMap(\.creators).map(normalize))
        let sourcePublishers = Set(sourceMatches.map { normalize($0.publisher) })

        var output: [RelatedReadingSuggestion] = []
        for candidate in candidates {
            guard let record = LocalComicDatabase.bestMatch(title: candidate.title)?.record else { continue }

            let characters = Set(record.characters.map(normalize))
            let tags = Set(record.tags.map(normalize))
            let creators = Set(record.creators.map(normalize))

            let sharedCharacters = sourceCharacters.intersection(characters)
            let sharedTags = sourceTags.intersection(tags)
            let sharedCreators = sourceCreators.intersection(creators)
            let samePublisher = sourcePublishers.contains(normalize(record.publisher))

            var score = Double(sharedCharacters.count) * 5.0
            score += Double(sharedTags.count) * 2.0
            score += Double(sharedCreators.count) * 1.4
            if samePublisher { score += 0.6 }
            guard score >= 2.5 else { continue }

            let reason: String
            if let character = sharedCharacters.sorted().first {
                reason = String(localized: "Shared character: \(display(character))")
            } else if let tag = sharedTags.sorted().first {
                reason = String(localized: "Shared theme: \(display(tag))")
            } else if let creator = sharedCreators.sorted().first {
                reason = String(localized: "Shared creator: \(display(creator))")
            } else {
                reason = String(localized: "Close to the same publishing universe")
            }

            output.append(
                RelatedReadingSuggestion(
                    bookID: candidate.id,
                    title: candidate.title,
                    score: score,
                    reason: reason
                )
            )
        }

        return Array(
            output.sorted {
                if abs($0.score - $1.score) > 0.01 { return $0.score > $1.score }
                return $0.title.localizedCaseInsensitiveCompare($1.title) == .orderedAscending
            }.prefix(limit)
        )
    }

    private static func normalize(_ value: String) -> String {
        value
            .folding(options: [.diacriticInsensitive, .caseInsensitive], locale: .current)
            .lowercased()
            .replacingOccurrences(of: #"[^a-z0-9]+"#, with: " ", options: .regularExpression)
            .replacingOccurrences(of: #"\s+"#, with: " ", options: .regularExpression)
            .trimmingCharacters(in: .whitespacesAndNewlines)
    }

    private static func display(_ value: String) -> String {
        value.split(separator: " ").map { $0.prefix(1).uppercased() + $0.dropFirst() }.joined(separator: " ")
    }
}

enum SeriesService {
    private static let parseCache: NSCache<NSString, ParsedSeriesInfoBox> = {
        let cache = NSCache<NSString, ParsedSeriesInfoBox>()
        cache.countLimit = 4000
        return cache
    }()

    static func parse(_ title: String) -> ParsedComicSeriesInfo {
        let cacheKey = title as NSString
        if let cached = parseCache.object(forKey: cacheKey) {
            return cached.value
        }

        var working = title
            .replacingOccurrences(of: "_", with: " ")
            .replacingOccurrences(of: #"(?<!\d)\.|\.(?!\d)"#, with: " ", options: .regularExpression)

        let lower = working.lowercased()
        let edition: ComicEdition
        if lower.contains("omnibus") { edition = .omnibus }
        else if lower.contains("absolute") { edition = .absolute }
        else if lower.contains("deluxe") { edition = .deluxe }
        else if lower.contains("complete") { edition = .complete }
        else if lower.contains("collection") || lower.contains("tpb") { edition = .collection }
        else { edition = .standard }

        let year = firstIntMatch(in: working, pattern: #"\(((?:19|20)\d{2})\)"#)
            ?? firstIntMatch(in: working, pattern: #"\b((?:19|20)\d{2})\b"#)

        let volume = firstIntMatch(in: working, pattern: #"(?i)\b(?:vol(?:ume)?|cilt|tome)\.?\s*(\d{1,3})\b"#)

        var issue: Double?
        if let value = firstStringMatch(in: working, pattern: #"(?i)#\s*(\d+(?:\.\d+)?)"#) {
            issue = Double(value)
        } else if let value = firstStringMatch(in: working, pattern: #"(?i)\b(?:issue|chapter|ch|bölüm|bolum)\.?\s*#?\s*(\d+(?:\.\d+)?)\b"#) {
            issue = Double(value)
        }

        // Remove metadata-like parts to derive a stable series name.
        let removalPatterns = [
            #"\((?:19|20)\d{2}\)"#,
            #"(?i)#\s*\d+(?:\.\d+)?"#,
            #"(?i)\b(?:issue|chapter|ch|bölüm|bolum)\.?\s*#?\s*\d+(?:\.\d+)?\b"#,
            #"(?i)\b(?:vol(?:ume)?|cilt|tome)\.?\s*\d{1,3}\b"#,
            #"(?i)\b(omnibus|absolute|deluxe|complete|collection|edition|hardcover|paperback|hc|tpb)\b"#,
            #"(?i)\b(?:digital|web|scan)\b"#
        ]
        for pattern in removalPatterns {
            working = working.replacingOccurrences(of: pattern, with: " ", options: .regularExpression)
        }

        working = working
            .replacingOccurrences(of: #"[\[\]\(\)\{\}_\-–—]+"#, with: " ", options: .regularExpression)
            .replacingOccurrences(of: #"\s+"#, with: " ", options: .regularExpression)
            .trimmingCharacters(in: .whitespacesAndNewlines.union(.punctuationCharacters))

        if working.isEmpty {
            working = title.trimmingCharacters(in: .whitespacesAndNewlines)
        }

        let result = ParsedComicSeriesInfo(
            seriesTitle: working,
            issueNumber: issue,
            volume: volume,
            year: year,
            edition: edition
        )
        parseCache.setObject(ParsedSeriesInfoBox(result), forKey: cacheKey)
        return result
    }

    static func info(for book: ComicBook) -> ParsedComicSeriesInfo {
        var result = parse(book.title)
        guard book.contentKind == .manga, let manual = book.mangaSeriesOverride else { return result }
        if let title = manual.seriesTitle?.trimmingCharacters(in: .whitespacesAndNewlines), !title.isEmpty { result.seriesTitle = title }
        if let volume = manual.volume, (1...9999).contains(volume) { result.volume = volume }
        if let chapter = manual.chapter, chapter.isFinite, (0...999999).contains(chapter) { result.issueNumber = chapter }
        return result
    }

    static func series(from books: [ComicBook]) -> [ComicSeries] {
        var buckets: [String: (title: String, books: [ComicBook], editions: Set<ComicEdition>)] = [:]

        for book in books {
            let info = info(for: book)
            let key = normalizedKey(info.seriesTitle)
            guard !key.isEmpty else { continue }

            var bucket = buckets[key] ?? (info.seriesTitle, [], [])
            bucket.books.append(book)
            bucket.editions.insert(info.edition)
            buckets[key] = bucket
        }

        return buckets.map { key, bucket in
            let sorted = bucket.books.sorted(by: readingOrder)
            return ComicSeries(id: key, title: bucket.title, bookIDs: sorted.map(\.id), editions: bucket.editions)
        }
        .sorted { lhs, rhs in
            if lhs.bookIDs.count == rhs.bookIDs.count {
                return lhs.title.localizedCaseInsensitiveCompare(rhs.title) == .orderedAscending
            }
            return lhs.bookIDs.count > rhs.bookIDs.count
        }
    }

    static func books(in series: ComicSeries, from books: [ComicBook]) -> [ComicBook] {
        let ids = Set(series.bookIDs)
        return books.filter { ids.contains($0.id) }.sorted(by: readingOrder)
    }

    static func series(containing bookID: UUID, in books: [ComicBook]) -> ComicSeries? {
        guard let current = books.first(where: { $0.id == bookID }) else { return nil }
        let parsed = info(for: current)
        let key = normalizedKey(parsed.seriesTitle)
        guard !key.isEmpty else { return nil }

        let matching = books.filter { normalizedKey(info(for: $0).seriesTitle) == key }
            .sorted(by: readingOrder)
        guard !matching.isEmpty else { return nil }

        return ComicSeries(
            id: key,
            title: parsed.seriesTitle,
            bookIDs: matching.map(\.id),
            editions: Set(matching.map { info(for: $0).edition })
        )
    }

    static func nextIssue(after bookID: UUID, in books: [ComicBook]) -> ComicBook? {
        guard let series = series(containing: bookID, in: books) else { return nil }
        let ordered = self.books(in: series, from: books)
        guard let index = ordered.firstIndex(where: { $0.id == bookID }),
              ordered.indices.contains(index + 1) else { return nil }
        return ordered[index + 1]
    }

    static func previousIssue(before bookID: UUID, in books: [ComicBook]) -> ComicBook? {
        guard let series = series(containing: bookID, in: books) else { return nil }
        let ordered = self.books(in: series, from: books)
        guard let index = ordered.firstIndex(where: { $0.id == bookID }), index > 0 else { return nil }
        return ordered[index - 1]
    }

    static func missingIssues(in series: ComicSeries, from books: [ComicBook]) -> [SeriesMissingIssue] {
        let seriesBooks = self.books(in: series, from: books)
        var byVolume: [Int: Set<Int>] = [:]

        for book in seriesBooks {
            let parsed = info(for: book)
            guard parsed.edition == .standard,
                  let value = parsed.issueNumber,
                  value.rounded() == value else { continue }
            byVolume[parsed.volume ?? 0, default: []].insert(Int(value))
        }

        var missing: [SeriesMissingIssue] = []
        for (volumeKey, values) in byVolume {
            guard let low = values.min(), let high = values.max(),
                  high > low, high - low <= 80 else { continue }
            for issue in low...high where !values.contains(issue) {
                missing.append(
                    SeriesMissingIssue(
                        seriesID: series.id,
                        seriesTitle: series.title,
                        volume: volumeKey == 0 ? nil : volumeKey,
                        issueNumber: issue
                    )
                )
            }
        }

        return missing.sorted {
            if ($0.volume ?? 0) != ($1.volume ?? 0) { return ($0.volume ?? 0) < ($1.volume ?? 0) }
            return $0.issueNumber < $1.issueNumber
        }
    }

    static func duplicateIssueNumbers(in series: ComicSeries, from books: [ComicBook]) -> [SeriesDuplicateIssue] {
        let seriesBooks = self.books(in: series, from: books)
        var buckets: [String: (volume: Int?, issue: Double, ids: [UUID])] = [:]

        for book in seriesBooks {
            let parsed = info(for: book)
            guard parsed.edition == .standard, let issue = parsed.issueNumber else { continue }
            let key = "\(parsed.volume ?? 0)|\(issue)"
            var bucket = buckets[key] ?? (parsed.volume, issue, [])
            bucket.ids.append(book.id)
            buckets[key] = bucket
        }

        return buckets.values.compactMap { bucket in
            guard bucket.ids.count > 1 else { return nil }
            return SeriesDuplicateIssue(
                seriesID: series.id,
                seriesTitle: series.title,
                volume: bucket.volume,
                issueNumber: bucket.issue,
                bookIDs: bucket.ids
            )
        }
        .sorted { $0.issueNumber < $1.issueNumber }
    }

    static func allMissingIssues(in books: [ComicBook]) -> [SeriesMissingIssue] {
        series(from: books).flatMap { missingIssues(in: $0, from: books) }
    }

    static func allDuplicateIssues(in books: [ComicBook]) -> [SeriesDuplicateIssue] {
        series(from: books).flatMap { duplicateIssueNumbers(in: $0, from: books) }
    }

    static func maxCompletedIssuesInOneSeries(books: [ComicBook]) -> Int {
        series(from: books).map { series in
            self.books(in: series, from: books).filter { $0.readingStatus == .completed }.count
        }.max() ?? 0
    }

    private static func readingOrder(_ lhs: ComicBook, _ rhs: ComicBook) -> Bool {
        let a = info(for: lhs)
        let b = info(for: rhs)

        let av = a.volume ?? 0
        let bv = b.volume ?? 0
        if av != bv { return av < bv }

        switch (a.issueNumber, b.issueNumber) {
        case let (x?, y?) where x != y: return x < y
        case (_?, nil): return true
        case (nil, _?): return false
        default:
            if lhs.addedAt != rhs.addedAt { return lhs.addedAt < rhs.addedAt }
            return lhs.title.localizedCaseInsensitiveCompare(rhs.title) == .orderedAscending
        }
    }

    private static func normalizedKey(_ value: String) -> String {
        BookLibraryQuery.fold(value.precomposedStringWithCanonicalMapping)
            .replacingOccurrences(of: #"[^\p{L}\p{N}]+"#, with: "-", options: .regularExpression)
            .trimmingCharacters(in: CharacterSet(charactersIn: "-"))
    }

    private static func firstIntMatch(in text: String, pattern: String) -> Int? {
        guard let result = firstStringMatch(in: text, pattern: pattern) else { return nil }
        let digits = result.filter(\.isNumber)
        return Int(digits)
    }

    private static func firstStringMatch(in text: String, pattern: String) -> String? {
        guard let regex = try? NSRegularExpression(pattern: pattern),
              let match = regex.firstMatch(in: text, range: NSRange(text.startIndex..., in: text)),
              match.numberOfRanges > 1,
              let range = Range(match.range(at: 1), in: text) else { return nil }
        return String(text[range])
    }
}

struct MangaHubSearchQuery {
    private let terms: [String]
    private let volumes: [Double]
    private let chapters: [Double]
    init(_ text: String) {
        let words = Self.words(text)
        terms = words
        volumes = words.indices.compactMap { index in
            guard words[index] == "cilt", index + 1 < words.count else { return nil }
            return Double(words[index + 1])
        }
        chapters = words.indices.compactMap { index in
            guard words[index] == "bolum", index + 1 < words.count else { return nil }
            return Double(words[index + 1])
        }
    }
    var isEmpty: Bool { terms.isEmpty }
    func matches(_ book: ComicBook) -> Bool {
        guard book.contentKind == .manga else { return false }
        if isEmpty { return true }
        let info = SeriesService.info(for: book)
        guard volumes.allSatisfy({ $0 == info.volume.map(Double.init) }),
              chapters.allSatisfy({ $0 == info.issueNumber }) else { return false }
        var fields = [book.title, book.storedFileName, info.seriesTitle]
        if let volume = info.volume { fields.append("cilt \(volume)") }
        if let chapter = info.issueNumber { fields.append("bolum \(chapter)") }
        let words = Self.words(fields.joined(separator: " "))
        return terms.allSatisfy { term in
            // Numeric tokens match exactly: cilt 2 must not match cilt 20.
            if let number = Double(term) { return words.contains { Double($0) == number } }
            return words.contains { $0.contains(term) }
        }
    }
    func matches(seriesBooks: [ComicBook], filter: MangaHubSeriesFilter) -> Bool {
        filter.includes(seriesBooks) && seriesBooks.contains { matches($0) }
    }
    private static func words(_ value: String) -> [String] {
        BookLibraryQuery.fold(value)
            .replacingOccurrences(of: ",", with: ".")
            .replacingOccurrences(of: #"(?<!\d)\.|\.(?!\d)"#, with: " ", options: .regularExpression)
            .replacingOccurrences(of: #"[^\p{L}\p{N}.]+"#, with: " ", options: .regularExpression)
            .split(whereSeparator: \.isWhitespace)
            .map { word in
                switch word {
                case "vol", "volume", "tome": return "cilt"
                case "chapter", "ch", "issue", "bolum": return "bolum"
                default: return String(word)
                }
            }
    }
}

enum MangaHubSeriesSort: String, CaseIterable, Identifiable {
    case title, recentlyRead, recentlyAdded, progress
    var id: String { rawValue }
    var label: String {
        switch self {
        case .title: return String(localized: "By name")
        case .recentlyRead: return String(localized: "Recently read")
        case .recentlyAdded: return String(localized: "Recently added")
        case .progress: return String(localized: "Reading progress")
        }
    }
    func sorted(_ series: [ComicSeries], books: [ComicBook]) -> [ComicSeries] {
        let byID = Dictionary(uniqueKeysWithValues: books.map { ($0.id, $0) })
        // Calculate keys once per series, not on each comparison.
        let keyed = series.map { item in
            let volumes = item.bookIDs.compactMap { byID[$0] }
            return (series: item,
                    read: volumes.compactMap(\.lastReadAt).max() ?? .distantPast,
                    added: volumes.map(\.addedAt).max() ?? .distantPast,
                    progress: MangaHubLibrary.readingProgress(in: volumes))
        }
        return keyed.sorted { a, b in
            switch self {
            case .recentlyRead where a.read != b.read: return a.read > b.read
            case .recentlyAdded where a.added != b.added: return a.added > b.added
            case .progress where a.progress != b.progress: return a.progress > b.progress
            default:
                let order = a.series.title.localizedStandardCompare(b.series.title)
                return order == .orderedSame ? a.series.id < b.series.id : order == .orderedAscending
            }
        }.map(\.series)
    }
}

enum MangaHubSeriesFilter: String, CaseIterable, Identifiable {
    case all = "Tümü"
    case reading = "Okunuyor"
    case completed = "Tamamlandı"
    case favorites = "Favoriler"
    case missingVolumes = "Eksik cilt"
    var id: String { rawValue }
    /// Display name; rawValues are kept stable as identifiers.
    var title: String {
        switch self {
        case .all: return String(localized: "All")
        case .reading: return String(localized: "Reading")
        case .completed: return String(localized: "Completed")
        case .favorites: return String(localized: "Favorites")
        case .missingVolumes: return String(localized: "Missing volumes")
        }
    }
    func includes(_ books: [ComicBook]) -> Bool {
        guard !books.isEmpty else { return false }
        switch self {
        case .all: return true
        case .reading: return books.contains { $0.readingStatus == .reading }
        case .completed: return books.allSatisfy { $0.readingStatus == .completed }
        case .favorites: return books.contains { $0.favorite }
        case .missingVolumes: return !MangaHubLibrary.missingVolumes(in: books).isEmpty
        }
    }
}

// Manga home and series detail share the same resume decision.
enum MangaHubLibrary {
    static func nextAvailable(after bookID: UUID, in books: [ComicBook]) -> ComicBook? {
        guard let series = SeriesService.series(containing: bookID, in: books.filter { $0.contentKind == .manga }) else { return nil }
        let ordered = SeriesService.books(in: series, from: books)
        guard let index = ordered.firstIndex(where: { $0.id == bookID }) else { return nil }
        return ordered.dropFirst(index + 1).first { $0.fileAvailable && $0.isInLibrary && !$0.isArchived }
    }

    /// Every volume has equal weight; unopened volumes do not count their initial page.
    static func readingProgress(in books: [ComicBook]) -> Double {
        guard !books.isEmpty else { return 0 }
        let sum = books.reduce(0.0) { total, book in
            switch book.readingStatus {
            case .completed: return total + 1
            case .reading: return total + min(1, max(0, book.progress))
            case .toRead: return total
            }
        }
        return sum / Double(books.count)
    }

    /// Only internal gaps are known; the total number published is not inferred.
    static func missingVolumes(in books: [ComicBook]) -> [Int] {
        let numbers = Set(books.compactMap { SeriesService.info(for: $0).volume }.filter { $0 > 0 })
        guard let first = numbers.min(), let last = numbers.max(), last <= 9999 else { return [] }
        return (first...last).filter { !numbers.contains($0) }
    }

    static func series(in books: [ComicBook]) -> [ComicSeries] {
        SeriesService.series(from: books.filter { $0.contentKind == .manga })
            .sorted { $0.title.localizedStandardCompare($1.title) == .orderedAscending }
    }
    static func resume(in ordered: [ComicBook]) -> ComicBook? {
        let available = ordered.filter { $0.fileAvailable && !$0.isArchived }
        return available.filter { $0.readingStatus == .reading }
            .max { ($0.lastReadAt ?? .distantPast) < ($1.lastReadAt ?? .distantPast) }
            ?? available.first { $0.readingStatus != .completed }
            ?? available.first
    }
    static func position(_ book: ComicBook) -> String {
        let info = SeriesService.info(for: book)
        var parts: [String] = []
        if let volume = info.volume { parts.append(String(localized: "Volume \(volume)")) }
        if let issue = info.issueNumber { parts.append(String(localized: "Chapter \(issue.formatted(.number.precision(.fractionLength(0...2))))")) }
        return parts.isEmpty ? book.title : parts.joined(separator: " · ")
    }
}


// Manga activity is derived from identified manga sessions, never shared daily totals.
struct MangaReadingSnapshot {
    var daily: [Date: DailyReadingStat] = [:]
    var sessionsByDay: [Date: Int] = [:]
    var pages = 0
    var seconds: TimeInterval = 0
    var sessions = 0
    var completedFiles = 0
    var completedShelfSeries = 0
    var longestStreak = 0
    var currentStreak = 0
    var goalDays = 0
    var activeDays: Int { daily.values.filter { $0.pages > 0 || $0.seconds > 0 }.count }

    init(books: [ComicBook], history: [ReadingHistoryEntry], goal: Int, now: Date = .now, calendar: Calendar = .current) {
        let manga = books.filter { $0.contentKind == .manga }
        let ids = Set(manga.map(\.id))
        var seen = Set<UUID>()
        for entry in history where ids.contains(entry.bookID) && entry.date <= now && seen.insert(entry.id).inserted {
            let pageCount = max(0, entry.pagesRead)
            let duration = entry.seconds.isFinite ? max(0, entry.seconds) : 0
            guard pageCount > 0 || duration > 0 else { continue }
            let day = calendar.startOfDay(for: entry.date)
            var stat = daily[day] ?? DailyReadingStat()
            stat.pages += pageCount; stat.seconds += duration
            daily[day] = stat
            sessionsByDay[day, default: 0] += 1
            pages += pageCount; seconds += duration; sessions += 1
        }
        completedFiles = manga.filter { $0.readingStatus == .completed }.count
        let shelf = manga.filter { $0.isInLibrary && !$0.isArchived }
        completedShelfSeries = MangaHubLibrary.series(in: shelf).filter { series in
            let volumes = SeriesService.books(in: series, from: shelf)
            return volumes.count >= 2 && volumes.allSatisfy { $0.readingStatus == .completed } && MangaHubLibrary.missingVolumes(in: volumes).isEmpty
        }.count
        goalDays = daily.values.filter { $0.pages >= max(1, goal) }.count
        let days = daily.keys.sorted()
        var streak = 0
        var previous: Date?
        for day in days {
            streak = previous.flatMap { calendar.dateComponents([.day], from: $0, to: day).day } == 1 ? streak + 1 : 1
            longestStreak = max(longestStreak, streak); previous = day
        }
        let today = calendar.startOfDay(for: now)
        let yesterday = calendar.date(byAdding: .day, value: -1, to: today)!
        if let last = days.last, last == today || last == yesterday { currentStreak = streak }
    }
}

struct MangaBadge: Identifiable {
    enum Metric { case pages, sessions, completed, series, streak, activeDays, goalDays }
    let id: String
    let title: String
    let detail: String
    let symbol: String
    let metric: Metric
    let target: Int
    func value(in snapshot: MangaReadingSnapshot) -> Int {
        switch metric {
        case .pages: return snapshot.pages
        case .sessions: return snapshot.sessions
        case .completed: return snapshot.completedFiles
        case .series: return snapshot.completedShelfSeries
        case .streak: return snapshot.longestStreak
        case .activeDays: return snapshot.activeDays
        case .goalDays: return snapshot.goalDays
        }
    }
    static let all: [Self] = [
        .init(id: "manga-session-1", title: String(localized: "First encounter"), detail: String(localized: "Complete a manga reading session."), symbol: "book.pages", metric: .sessions, target: 1),
        .init(id: "manga-complete-1", title: String(localized: "First volume"), detail: String(localized: "Finish a manga file."), symbol: "checkmark.seal", metric: .completed, target: 1),
        .init(id: "manga-complete-5", title: String(localized: "Volume hunter"), detail: String(localized: "Finish 5 manga files."), symbol: "books.vertical", metric: .completed, target: 5),
        .init(id: "manga-complete-20", title: String(localized: "Manga enthusiast"), detail: String(localized: "Finish 20 manga files."), symbol: "books.vertical.fill", metric: .completed, target: 20),
        .init(id: "manga-pages-100", title: String(localized: "Hundred pages"), detail: String(localized: "Read 100 pages in manga sessions."), symbol: "text.book.closed", metric: .pages, target: 100),
        .init(id: "manga-pages-500", title: String(localized: "Page explorer"), detail: String(localized: "Read 500 pages in manga sessions."), symbol: "map", metric: .pages, target: 500),
        .init(id: "manga-pages-1000", title: String(localized: "A thousand-page journey"), detail: String(localized: "Read 1000 pages in manga sessions."), symbol: "sparkles", metric: .pages, target: 1000),
        .init(id: "manga-series-1", title: String(localized: "Complete the shelf"), detail: String(localized: "Finish every volume on the shelf of a series with at least two files, with no numbering gaps."), symbol: "rectangle.stack.fill", metric: .series, target: 1),
        .init(id: "manga-streak-3", title: String(localized: "Find the rhythm"), detail: String(localized: "Read manga 3 days in a row."), symbol: "flame", metric: .streak, target: 3),
        .init(id: "manga-streak-7", title: String(localized: "A week-long adventure"), detail: String(localized: "Read manga 7 days in a row."), symbol: "flame.fill", metric: .streak, target: 7),
        .init(id: "manga-days-30", title: String(localized: "Thirty days"), detail: String(localized: "Read manga on 30 different days."), symbol: "calendar", metric: .activeDays, target: 30),
        .init(id: "manga-goal-5", title: String(localized: "Goal master"), detail: String(localized: "Meet your daily manga page goal on 5 different days."), symbol: "target", metric: .goalDays, target: 5)
    ]
}


extension MangaHubLibrary {
    static func visibleVolumes(in orderedSeries: [ComicSeries], books: [ComicBook], query: MangaHubSearchQuery, filter: MangaHubSeriesFilter) -> [ComicBook] {
        orderedSeries.flatMap { series in
            SeriesService.books(in: series, from: books).filter { book in
                guard query.matches(book) else { return false }
                switch filter {
                case .reading: return book.readingStatus == .reading
                case .completed: return book.readingStatus == .completed
                case .favorites: return book.favorite
                case .all, .missingVolumes: return true
                }
            }
        }
    }
}
