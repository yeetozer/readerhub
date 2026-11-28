import Foundation

enum AchievementDomain: String, CaseIterable, Identifiable {
    case comics = "Çizgi Roman"
    case books = "Kitap"
    var id: String { rawValue }
    /// Display name; rawValues are kept stable as identifiers.
    var title: String {
        switch self {
        case .comics: return String(localized: "Comics")
        case .books: return String(localized: "Books")
        }
    }
    func includes(_ book: ComicBook) -> Bool {
        self == .books ? book.contentKind == .book : book.contentKind != .book
    }
}

struct AchievementReadingTotals {
    let pages: Int
    let seconds: TimeInterval
    let goalDays: Int
    let maxDayPages: Int
    let streak: Int

    init(books: [ComicBook], history: [ReadingHistoryEntry], domain: AchievementDomain, dailyGoal: Int, now: Date = .now, calendar: Calendar = .current) {
        let ids = Set(books.filter { domain.includes($0) }.map(\.id))
        let entries = history.filter { ids.contains($0.bookID) }
        pages = entries.reduce(0) { $0 + max(0, $1.pagesRead) }
        seconds = entries.reduce(0) { $0 + max(0, $1.seconds) }
        var daily: [Date: Int] = [:]
        var activeDays: Set<Date> = []
        for entry in entries {
            let day = calendar.startOfDay(for: entry.date)
            daily[day, default: 0] += max(0, entry.pagesRead)
            if entry.pagesRead > 0 || entry.seconds > 0 { activeDays.insert(day) }
        }
        goalDays = dailyGoal > 0 ? daily.values.filter { $0 >= dailyGoal }.count : 0
        maxDayPages = daily.values.max() ?? 0
        var cursor = calendar.startOfDay(for: now)
        if !activeDays.contains(cursor), let yesterday = calendar.date(byAdding: .day, value: -1, to: cursor), activeDays.contains(yesterday) { cursor = yesterday }
        var count = 0
        while activeDays.contains(cursor) {
            count += 1
            guard let previous = calendar.date(byAdding: .day, value: -1, to: cursor) else { break }
            cursor = previous
        }
        streak = count
    }
}

enum AchievementTier: String, Codable, CaseIterable, Identifiable {
    case bronze = "Bronze"
    case silver = "Silver"
    case gold = "Gold"
    case platinum = "Platinum"
    case legendary = "Legendary"

    var id: String { rawValue }
    var label: String {
        switch self {
        case .bronze: return String(localized: "Bronze")
        case .silver: return String(localized: "Silver")
        case .gold: return String(localized: "Gold")
        case .platinum: return String(localized: "Platinum")
        case .legendary: return String(localized: "Legendary")
        }
    }
    var systemImage: String {
        switch self {
        case .bronze: return "medal"
        case .silver: return "medal.fill"
        case .gold: return "trophy"
        case .platinum: return "trophy.fill"
        case .legendary: return "sparkles"
        }
    }
}

enum AchievementCategory: String, Codable, CaseIterable, Identifiable {
    case reading = "Reading"
    case time = "Time"
    case streak = "Streak"
    case goals = "Goals"
    case collection = "Collection"
    case omnibus = "Omnibus"
    case character = "Characters"
    case team = "Teams"
    case special = "Special"
    case hidden = "Hidden"

    var id: String { rawValue }
    var label: String {
        switch self {
        case .reading: return String(localized: "Reading milestones")
        case .time: return String(localized: "Time")
        case .streak: return String(localized: "Reading streak")
        case .goals: return String(localized: "Goals")
        case .collection: return String(localized: "Collection")
        case .omnibus: return String(localized: "Omnibus")
        case .character: return String(localized: "Characters")
        case .team: return String(localized: "Teams")
        case .special: return String(localized: "Special")
        case .hidden: return String(localized: "Hidden")
        }
    }
}

enum AchievementMetric: Codable, Hashable {
    case totalPages
    case totalSeconds
    case completedBooks
    case libraryBooks
    case favorites
    case ratedBooks
    case currentStreak
    case goalDays
    case maxDayPages
    case omnibusCompleted
    case characterCompleted(String)
    case teamCompleted(String)
    case maxCompletedInSeries
    case completedStoryArcs
    case annotatedPages
    case savedPanels
    case classicStage(String)
    case bookDailyGoals, bookAnnualGoals, bookAuthors, bookCollections
}

struct AchievementDefinition: Identifiable, Hashable {
    let id: String
    let title: String
    let detail: String
    let category: AchievementCategory
    let tier: AchievementTier
    let xp: Int
    let target: Double
    let metric: AchievementMetric
    let hidden: Bool
    var domain: AchievementDomain { id.hasPrefix("book.") ? .books : .comics }
}

struct AchievementProfile: Codable, Sendable {
    var unlockedIDs: Set<String> = []
    var unlockedAt: [String: Date] = [:]
    var hasBootstrapped: Bool = false
}

struct AchievementSnapshot {
    let totalPages: Int
    let totalSeconds: TimeInterval
    let completedBooks: Int
    let libraryBooks: Int
    let favorites: Int
    let ratedBooks: Int
    let currentStreak: Int
    let goalDays: Int
    let maxDayPages: Int
    let omnibusCompleted: Int
    let characterCompleted: [String: Int]
    let teamCompleted: [String: Int]
    let maxCompletedInSeries: Int
    let completedStoryArcs: Int
    let annotatedPages: Int
    let savedPanels: Int
    var classicStages: [String: Double] = [:]
    var bookDailyGoals: Int = 0
    var bookAnnualGoals: Int = 0
    var bookAuthors: Int = 0
    var bookCollections: Int = 0

    func value(for metric: AchievementMetric) -> Double {
        switch metric {
        case .totalPages: return Double(totalPages)
        case .totalSeconds: return totalSeconds
        case .completedBooks: return Double(completedBooks)
        case .libraryBooks: return Double(libraryBooks)
        case .favorites: return Double(favorites)
        case .ratedBooks: return Double(ratedBooks)
        case .currentStreak: return Double(currentStreak)
        case .goalDays: return Double(goalDays)
        case .maxDayPages: return Double(maxDayPages)
        case .omnibusCompleted: return Double(omnibusCompleted)
        case .characterCompleted(let name): return Double(characterCompleted[name, default: 0])
        case .teamCompleted(let name): return Double(teamCompleted[name, default: 0])
        case .maxCompletedInSeries: return Double(maxCompletedInSeries)
        case .completedStoryArcs: return Double(completedStoryArcs)
        case .annotatedPages: return Double(annotatedPages)
        case .savedPanels: return Double(savedPanels)
        case .classicStage(let id): return classicStages[id, default: 0]
        case .bookDailyGoals: return Double(bookDailyGoals)
        case .bookAnnualGoals: return Double(bookAnnualGoals)
        case .bookAuthors: return Double(bookAuthors)
        case .bookCollections: return Double(bookCollections)
        }
    }
}

enum AchievementCatalog {
    static let all: [AchievementDefinition] = {
        var items: [AchievementDefinition] = []

        func addSeries(prefix: String, titles: [String], details: [String], category: AchievementCategory, metric: AchievementMetric, targets: [Double], xps: [Int]) {
            let tiers: [AchievementTier] = [.bronze, .silver, .gold, .platinum, .legendary]
            for i in targets.indices {
                items.append(AchievementDefinition(
                    id: "\(prefix).\(i+1)",
                    title: titles[min(i, titles.count - 1)],
                    detail: details[min(i, details.count - 1)],
                    category: category,
                    tier: tiers[min(i, tiers.count - 1)],
                    xp: xps[min(i, xps.count - 1)],
                    target: targets[i],
                    metric: metric,
                    hidden: false
                ))
            }
        }

        addSeries(prefix: "pages", titles: [String(localized: "First Pages"), String(localized: "Page Hunter"), String(localized: "Page Master"), String(localized: "Page Legend"), String(localized: "Ink Never Ends")], details: [String(localized: "Read 100 pages."), String(localized: "Read 1,000 pages."), String(localized: "Read 5,000 pages."), String(localized: "Read 10,000 pages."), String(localized: "Read 50,000 pages.")], category: .reading, metric: .totalPages, targets: [100,1000,5000,10000,50000], xps: [50,150,300,500,1500])
        addSeries(prefix: "time", titles: [String(localized: "First Hour"), String(localized: "Bookworm"), String(localized: "Long Reader"), String(localized: "Veteran Reader"), String(localized: "Time Traveler")], details: [String(localized: "Read for 1 hour."), String(localized: "Read for 10 hours."), String(localized: "Read for 50 hours."), String(localized: "Read for 100 hours."), String(localized: "Read for 500 hours.")], category: .time, metric: .totalSeconds, targets: [3600,36000,180000,360000,1800000], xps: [50,150,350,700,1800])
        addSeries(prefix: "completed", titles: [String(localized: "The Beginning"), String(localized: "Shelf Finisher"), String(localized: "Collection Reader"), String(localized: "Century Club"), String(localized: "Library Legend")], details: [String(localized: "Finish your first comic."), String(localized: "Finish 10 comics."), String(localized: "Finish 25 comics."), String(localized: "Finish 100 comics."), String(localized: "Finish 500 comics.")], category: .reading, metric: .completedBooks, targets: [1,10,25,100,500], xps: [100,200,350,900,2500])
        addSeries(prefix: "library", titles: [String(localized: "Small Library"), String(localized: "Shelves Filling Up"), String(localized: "Collector"), String(localized: "Archivist"), String(localized: "Librarian")], details: [String(localized: "Keep 10 comics in your library."), String(localized: "Keep 25 comics in your library."), String(localized: "Keep 50 comics in your library."), String(localized: "Keep 250 comics in your library."), String(localized: "Keep 1,000 comics in your library.")], category: .collection, metric: .libraryBooks, targets: [10,25,50,250,1000], xps: [75,125,250,700,2000])
        addSeries(prefix: "favorite", titles: [String(localized: "First Favorite"), String(localized: "Taste Maker"), String(localized: "Curator"), String(localized: "Golden Shelf"), String(localized: "Heart of the Library")], details: [String(localized: "Favorite 1 comic."), String(localized: "Favorite 10 comics."), String(localized: "Favorite 25 comics."), String(localized: "Favorite 50 comics."), String(localized: "Favorite 100 comics.")], category: .collection, metric: .favorites, targets: [1,10,25,50,100], xps: [50,100,200,400,800])
        addSeries(prefix: "ratings", titles: [String(localized: "First Review"), String(localized: "Critic"), String(localized: "Seasoned Critic"), String(localized: "Panel Judge"), String(localized: "Master Critic")], details: [String(localized: "Rate 1 comic."), String(localized: "Rate 10 comics."), String(localized: "Rate 25 comics."), String(localized: "Rate 100 comics."), String(localized: "Rate 250 comics.")], category: .collection, metric: .ratedBooks, targets: [1,10,25,100,250], xps: [50,100,200,500,1000])
        addSeries(prefix: "streak", titles: [String(localized: "Three Days"), String(localized: "Serial Reader"), String(localized: "Two Weeks"), String(localized: "One Month"), String(localized: "Unstoppable")], details: [String(localized: "Read 3 days in a row."), String(localized: "Read 7 days in a row."), String(localized: "Read 14 days in a row."), String(localized: "Read 30 days in a row."), String(localized: "Read 100 days in a row.")], category: .streak, metric: .currentStreak, targets: [3,7,14,30,100], xps: [75,150,300,600,1800])
        addSeries(prefix: "goals", titles: [String(localized: "On Target"), String(localized: "Hat Trick"), String(localized: "Perfect Week"), String(localized: "Goal Machine"), String(localized: "Perfect Month")], details: [String(localized: "Complete your reading goal once."), String(localized: "Complete it 3 days."), String(localized: "Complete it 7 days."), String(localized: "Complete it 20 days."), String(localized: "Complete it 30 days.")], category: .goals, metric: .goalDays, targets: [1,3,7,20,30], xps: [50,100,200,450,800])
        addSeries(prefix: "daypages", titles: [String(localized: "Hundred Page Day"), String(localized: "Marathon"), String(localized: "Heavy Reading"), String(localized: "Ultra Marathon"), String(localized: "Impossible Day")], details: [String(localized: "Read 100 pages in one day."), String(localized: "Read 250 pages in one day."), String(localized: "Read 500 pages in one day."), String(localized: "Read 750 pages in one day."), String(localized: "Read 1,000 pages in one day.")], category: .special, metric: .maxDayPages, targets: [100,250,500,750,1000], xps: [100,250,600,1000,1800])
        addSeries(prefix: "omnibus", titles: [String(localized: "Omnibus Finisher"), String(localized: "Brick Slayer"), String(localized: "Omnibus Hunter"), String(localized: "Shelf Breaker"), String(localized: "Omnibus Legend")], details: [String(localized: "Finish 1 500+ page comic."), String(localized: "Finish 5 500+ page comics."), String(localized: "Finish 10 500+ page comics."), String(localized: "Finish 25 500+ page comics."), String(localized: "Finish 50 500+ page comics.")], category: .omnibus, metric: .omnibusCompleted, targets: [1,5,10,25,50], xps: [150,350,650,1200,2400])
        addSeries(prefix: "series", titles: [String(localized: "Series Starter"), String(localized: "Series Regular"), String(localized: "Series Expert"), String(localized: "Series Master"), String(localized: "Series Legend")], details: [String(localized: "Finish 3 comics from one series."), String(localized: "Finish 10 comics from one series."), String(localized: "Finish 25 comics from one series."), String(localized: "Finish 50 comics from one series."), String(localized: "Finish 100 comics from one series.")], category: .collection, metric: .maxCompletedInSeries, targets: [3,10,25,50,100], xps: [100,250,500,900,1800])
        addSeries(prefix: "notes", titles: [String(localized: "First Note"), String(localized: "Margin Thinker"), String(localized: "Annotation Habit"), String(localized: "Research Desk"), String(localized: "Master Annotator")], details: [String(localized: "Annotate 1 page."), String(localized: "Annotate 10 pages."), String(localized: "Annotate 25 pages."), String(localized: "Annotate 100 pages."), String(localized: "Annotate 250 pages.")], category: .collection, metric: .annotatedPages, targets: [1,10,25,100,250], xps: [50,125,250,600,1200])
        addSeries(prefix: "panels", titles: [String(localized: "First Panel"), String(localized: "Panel Collector"), String(localized: "Gallery Builder"), String(localized: "Panel Curator"), String(localized: "Panel Archivist")], details: [String(localized: "Save 1 favorite panel."), String(localized: "Save 10 favorite panels."), String(localized: "Save 25 favorite panels."), String(localized: "Save 50 favorite panels."), String(localized: "Save 100 favorite panels.")], category: .collection, metric: .savedPanels, targets: [1,10,25,50,100], xps: [50,150,300,600,1200])

        let characters: [(String, String)] = [
            ("Batman", String(localized: "Gotham Reader")), ("Nightwing", String(localized: "Flying Grayson")), ("Superman", String(localized: "Man of Tomorrow")),
            ("Wonder Woman", String(localized: "Amazon Reader")), ("Flash", String(localized: "Speed Force")), ("Green Lantern", String(localized: "No Fear")),
            ("Aquaman", String(localized: "King of Atlantis")), ("Harley Quinn", String(localized: "Chaos Reader")), ("Joker", String(localized: "Agent of Chaos")),
            ("Robin", String(localized: "Boy Wonder")), ("Spider-Man", String(localized: "Friendly Neighborhood Reader")), ("Daredevil", String(localized: "Man Without Fear")),
            ("Wolverine", String(localized: "The Best There Is")), ("Thor", String(localized: "Worthy")), ("Hulk", String(localized: "Smash Reader")),
            ("Iron Man", String(localized: "Armored Reader")), ("Captain America", String(localized: "First Avenger")), ("Black Panther", String(localized: "Wakanda Reader")),
            ("Deadpool", String(localized: "Merc with a Bookmark")), ("Doctor Strange", String(localized: "Sorcerer Reader"))
        ]
        let charTargets: [Double] = [1, 5, 10, 25, 50, 100]
        let charTiers: [AchievementTier] = [.bronze, .bronze, .silver, .gold, .platinum, .legendary]
        let charXP = [75, 200, 400, 750, 1500, 3000]
        for (character, flavor) in characters {
            let safe = slug(character)
            for i in charTargets.indices {
                let target = Int(charTargets[i])
                let title: String
                switch i {
                case 0: title = flavor
                case 1: title = String(localized: "\(character) Fan")
                case 2: title = String(localized: "\(character) Expert")
                case 3: title = String(localized: "\(character) Superfan")
                case 4: title = String(localized: "\(character) Master")
                default: title = String(localized: "\(character) Legend")
                }
                items.append(AchievementDefinition(id: "character.\(safe).\(i+1)", title: title, detail: String(localized: "Finish \(target) comics featuring \(character)."), category: .character, tier: charTiers[i], xp: charXP[i], target: charTargets[i], metric: .characterCompleted(character), hidden: false))
            }
        }

        let teams = ["Justice League", "Avengers", "X-Men", "Fantastic Four", "Teen Titans", "Bat-Family", "Guardians of the Galaxy", "Suicide Squad", "Justice Society", "Defenders"]
        let teamTargets: [Double] = [1,5,10,25,50]
        let teamXP = [100,250,500,900,1800]
        let teamTiers: [AchievementTier] = [.bronze,.silver,.gold,.platinum,.legendary]
        for team in teams {
            let safe = slug(team)
            for i in teamTargets.indices {
                let target = Int(teamTargets[i])
                items.append(AchievementDefinition(id: "team.\(safe).\(i+1)", title: i == 0 ? String(localized: "Meet the \(team)") : [String(localized: "\(team) Reader"), String(localized: "\(team) Regular"), String(localized: "\(team) Veteran"), String(localized: "\(team) Elite"), String(localized: "\(team) Legend")][i], detail: String(localized: "Finish \(target) comics associated with \(team)."), category: .team, tier: teamTiers[i], xp: teamXP[i], target: teamTargets[i], metric: .teamCompleted(team), hidden: false))
            }
        }

        // A small hidden set. The requirements are deliberately not shown in the UI.
        let hidden: [(String,String,AchievementMetric,Double,Int)] = [
            ("hidden.midnight", String(localized: "One More Page…"), .maxDayPages, 300, 400),
            ("hidden.massive", String(localized: "Shelf Crusher"), .omnibusCompleted, 20, 1000),
            ("hidden.legend", String(localized: "Living Library"), .totalPages, 25000, 1200),
            ("hidden.century", String(localized: "Century of Stories"), .completedBooks, 100, 1200),
            ("hidden.streak", String(localized: "Unbroken"), .currentStreak, 60, 1200),
            ("hidden.favorites", String(localized: "Heart Collector"), .favorites, 75, 800)
        ]
        for (id,title,metric,target,xp) in hidden {
            items.append(AchievementDefinition(id: id, title: title, detail: String(localized: "Secret requirement discovered."), category: .hidden, tier: .legendary, xp: xp, target: target, metric: metric, hidden: true))
        }

        let bookSeries: [(String, [String], AchievementMetric, [Double], (Int) -> String)] = [
            ("completed", [String(localized: "My First Book"), String(localized: "Shelf Finisher"), String(localized: "Bookworm"), String(localized: "Hundred Books"), String(localized: "Library Master")], .completedBooks, [1, 5, 25, 100, 500], { (n: Int) -> String in String(localized: "Finish \(n) books.") }),
            ("pages", [String(localized: "First Pages"), String(localized: "Page Traveler"), String(localized: "Page Master"), String(localized: "Long Journey"), String(localized: "Never-Ending Stories")], .totalPages, [100, 1000, 5000, 10000, 50000], { (n: Int) -> String in String(localized: "Read \(n) book pages.") }),
            ("time", [String(localized: "First Reading Hour"), String(localized: "Reading Habit"), String(localized: "Quiet Hours"), String(localized: "Library Shift"), String(localized: "A Lifetime of Reading")], .totalSeconds, [3600, 36000, 180000, 360000, 1800000], { (n: Int) -> String in String(localized: "Read books for \(n) hours.") }),
            ("library", [String(localized: "My First Shelf"), String(localized: "Full Shelves"), String(localized: "Book Collection"), String(localized: "Home Library"), String(localized: "Grand Library")], .libraryBooks, [1, 10, 25, 100, 500], { (n: Int) -> String in String(localized: "Keep \(n) books in your library.") }),
            ("favorites", [String(localized: "A Book I Love"), String(localized: "Select Books"), String(localized: "Special Shelf"), String(localized: "Golden Shelf"), String(localized: "Heart of the Library")], .favorites, [1, 5, 25, 50, 100], { (n: Int) -> String in String(localized: "Add \(n) books to your favorites.") }),
            ("ratings", [String(localized: "My First Book Rating"), String(localized: "Book Critic"), String(localized: "Experienced Reader"), String(localized: "Literary Jury"), String(localized: "Master Critic")], .ratedBooks, [1, 5, 25, 100, 250], { (n: Int) -> String in String(localized: "Rate \(n) books.") }),
            ("streak", [String(localized: "Three-Day Journey"), String(localized: "One-Week Reader"), String(localized: "Two-Week Habit"), String(localized: "A Month of Books"), String(localized: "Unstoppable Reader")], .currentStreak, [3, 7, 14, 30, 100], { (n: Int) -> String in String(localized: "Read books \(n) days in a row.") }),
            ("notes", [String(localized: "My First Book Note"), String(localized: "Margin Notes"), String(localized: "Thought Journal"), String(localized: "Research Shelf"), String(localized: "Master Annotator")], .annotatedPages, [1, 10, 25, 100, 250], { (n: Int) -> String in String(localized: "Add notes to \(n) book pages.") })
        ]
        for (prefix, titles, metric, targets, requirement) in bookSeries {
            let details = targets.map { target in
                requirement(Int(metric == .totalSeconds ? target / 3600 : target))
            }
            addSeries(prefix: "book.\(prefix)", titles: titles, details: details, category: prefix == "time" ? .time : (prefix == "streak" ? .streak : (["completed", "pages"].contains(prefix) ? .reading : .collection)), metric: metric, targets: targets, xps: [50, 150, 300, 700, 1800])
        }
        let milestones: [(String, [String], AchievementMetric, [Double], AchievementCategory, (Int) -> String)] = [
            ("dailyGoals", [String(localized: "First Step to the Goal"), String(localized: "Goal Week"), String(localized: "Goal Habit"), String(localized: "Hundred Goal Days"), String(localized: "A Year of Goals")], .bookDailyGoals, [1, 7, 30, 100, 365], .goals, { (n: Int) -> String in String(localized: "Complete your daily book minutes goal on \(n) days.") }),
            ("annualGoals", [String(localized: "Yearly Goal"), String(localized: "Two-Year Path"), String(localized: "Three-Year Reader"), String(localized: "Five-Year Habit"), String(localized: "Ten-Year Reader")], .bookAnnualGoals, [1, 2, 3, 5, 10], .goals, { (n: Int) -> String in String(localized: "Complete your yearly book goal in \(n) years.") }),
            ("authors", [String(localized: "New Voices"), String(localized: "Five Authors"), String(localized: "Author Journey"), String(localized: "Literary Map"), String(localized: "Fifty Different Voices")], .bookAuthors, [2, 5, 10, 25, 50], .reading, { (n: Int) -> String in String(localized: "Finish books by \(n) different authors.") }),
            ("collections", [String(localized: "First Collection Done"), String(localized: "Three Shelves Done"), String(localized: "Collection Reader"), String(localized: "Ten Shelves Done"), String(localized: "Shelf Master")], .bookCollections, [1, 3, 5, 10, 25], .collection, { (n: Int) -> String in String(localized: "Finish every book in \(n) personal collections.") })
        ]
        for (prefix, titles, metric, targets, category, detail) in milestones {
            addSeries(prefix: "book.\(prefix)", titles: titles, details: targets.map { detail(Int($0)) }, category: category, metric: metric, targets: targets, xps: [50, 150, 300, 700, 1800])
        }
        for classic in ClassicReadingAchievements.books {
            let tiers: [AchievementTier] = [.bronze, .silver, .gold]
            for stage in 1...3 {
                items.append(AchievementDefinition(id: "book.classic.\(classic.id).\(stage)", title: classic.titles[stage - 1], detail: [String(localized: "\(classic.title): start reading."), String(localized: "\(classic.title): reach the halfway point."), String(localized: "\(classic.title): finish the book.")][stage - 1], category: .special, tier: tiers[stage - 1], xp: [50, 100, 200][stage - 1], target: Double(stage), metric: .classicStage(classic.id), hidden: false))
            }
        }
        return items
    }()

    static func slug(_ value: String) -> String {
        value.folding(options: [.diacriticInsensitive, .caseInsensitive], locale: .current)
            .lowercased()
            .replacingOccurrences(of: "[^a-z0-9]+", with: "-", options: .regularExpression)
            .trimmingCharacters(in: CharacterSet(charactersIn: "-"))
    }
}

extension AchievementProfile {
    var totalXP: Int {
        AchievementCatalog.all.filter { unlockedIDs.contains($0.id) }.reduce(0) { $0 + $1.xp }
    }

    var level: Int {
        max(1, Int(sqrt(Double(totalXP) / 175.0)) + 1)
    }

    var xpIntoLevel: Int {
        let previous = Int(pow(Double(max(0, level - 1)), 2) * 175.0)
        return max(0, totalXP - previous)
    }

    var xpForNextLevel: Int {
        let previous = Int(pow(Double(max(0, level - 1)), 2) * 175.0)
        let next = Int(pow(Double(level), 2) * 175.0)
        return max(1, next - previous)
    }
}

/// Stable bundled IDs prevent unrelated books with similar titles unlocking these awards.
enum ClassicReadingAchievements {
    struct Classic { let id: String; let title: String; let titles: [String] }
    static let books: [Classic] = [
        Classic(id: "D6A31567-E495-5EF5-9E07-CB298C135ABE", title: "Pride and Prejudice", titles: [String(localized: "An Invitation to Longbourn"), String(localized: "A Step Toward Darcy"), String(localized: "Beyond Pride and Prejudice")]),
        Classic(id: "EBC47439-3CDE-5174-8562-CBB9AD9D706B", title: "Frankenstein", titles: [String(localized: "The Spark of Creation"), String(localized: "On the Creature's Trail"), String(localized: "Victor's Last Letter")]),
        Classic(id: "A4C8C595-5A5C-51A2-A421-AE5155289B62", title: "Dracula", titles: [String(localized: "Journey to Transylvania"), String(localized: "In the Heart of the Night"), String(localized: "At Dawn")]),
        Classic(id: "C2478F54-E47D-5092-A9C0-8E76163E764D", title: "The Adventures of Sherlock Holmes", titles: [String(localized: "Welcome to Baker Street"), String(localized: "The Clues Come Together"), String(localized: "Watson's Notebook")]),
        Classic(id: "BE91E184-0E36-54AF-8F9E-331BA68BF321", title: "Alice’s Adventures in Wonderland", titles: [String(localized: "Down the Rabbit Hole"), String(localized: "A Mad Tea Party"), String(localized: "Back from Wonderland")]),
        Classic(id: "06D0E920-140A-502B-9D0C-CFA659A4360E", title: "The Picture of Dorian Gray", titles: [String(localized: "First Look at the Portrait"), String(localized: "The Face in the Shadow"), String(localized: "The Portrait's Secret")]),
        Classic(id: "F51B3163-796F-57AB-8F62-270AED127A1A", title: "Dr. Jekyll and Mr. Hyde", titles: [String(localized: "A Door in Soho"), String(localized: "Between Two Faces"), String(localized: "Jekyll's Confession")]),
        Classic(id: "174E75B3-9DAE-52F6-AD6B-3A5C14A35F69", title: "A Christmas Carol", titles: [String(localized: "Marley's Visit"), String(localized: "Guided by the Spirits"), String(localized: "Scrooge's New Morning")]),
        Classic(id: "8D9CC4D3-033F-581A-A459-90D3E8294E68", title: "Treasure Island", titles: [String(localized: "The Map Is Found"), String(localized: "Voyage on the Hispaniola"), String(localized: "Flint's Treasure")]),
        Classic(id: "96AE77D7-84D9-5735-B2E7-87DC82AD5702", title: "The Time Machine", titles: [String(localized: "The Door of Time"), String(localized: "The Year 802,701"), String(localized: "The Time Traveller's Return")])
    ]
    static func stages(books: [ComicBook], history: [ReadingHistoryEntry]) -> [String: Double] {
        let known = Set(Self.books.map(\.id))
        let readIDs = Set(history.filter { $0.pagesRead > 0 || $0.seconds > 0 }.map(\.bookID))
        var values: [String: Double] = [:]
        for book in books where book.contentKind == .book {
            let id = book.id.uuidString
            guard known.contains(id) else { continue }
            let started = book.readingStatus == .reading || book.readingStatus == .completed || readIDs.contains(book.id)
            guard started else { continue }
            values[id] = book.readingStatus == .completed ? 3 : (book.progress >= 0.5 ? 2 : 1)
        }
        return values
    }
}
