import SwiftUI
import UniformTypeIdentifiers
import UIKit

// MARK: - Dashboard Navigation

enum DashboardSection: String, CaseIterable, Identifiable, Hashable {
    case home = "Ana Sayfa"
    case bookGoals = "Okuma Hedefleri"
    case bookQuotes = "Alıntı Defteri"
    case bookShelves = "Kitap Raflarım"
    case bookMaintenance = "Kitap Bakımı"
    case library = "Kütüphanem"
    case reading = "Okunuyor"
    case toRead = "Okunacak"
    case completed = "Tamamlandı"
    case recentAdded = "Son Eklenenler"
    case recentRead = "Son Okunanlar"
    case favorites = "Favoriler"
    case characters = "Karakterler"
    case series = "Seriler"
    case achievements = "Başarımlar"
    case lists = "Listelerim"
    case notes = "Notlar"
    case myPanels = "My Panels"
    case smartSearch = "Akıllı Arama"
    case readingOrder2 = "Reading Order 2.0"
    case libraryHealth = "Library Health"
    case libraryTools = "Library Tools"
    case smartCollections = "Smart Collections"
    case sourcesSync = "Sources & Sync"
    case journal = "Reading Journal"
    case statistics = "İstatistikler"
    case wrapped = "Reader Hub Wrapped"
    case history = "Okuma Geçmişi"
    case saved = "Kaydedilenler"
    case settings = "Ayarlar"

    var id: String { rawValue }

    /// Localized display name. rawValue is persisted (AppStorage) and must stay unchanged.
    var title: String {
        switch self {
        case .home: return String(localized: "Home")
        case .bookGoals: return String(localized: "Reading Goals")
        case .bookQuotes: return String(localized: "Quote Book")
        case .bookShelves: return String(localized: "My Shelves")
        case .bookMaintenance: return String(localized: "Book Maintenance")
        case .library: return String(localized: "My Library")
        case .reading: return String(localized: "Reading")
        case .toRead: return String(localized: "To Read")
        case .completed: return String(localized: "Completed")
        case .recentAdded: return String(localized: "Recently Added")
        case .recentRead: return String(localized: "Recently Read")
        case .favorites: return String(localized: "Favorites")
        case .characters: return String(localized: "Characters")
        case .series: return String(localized: "Series")
        case .achievements: return String(localized: "Achievements")
        case .lists: return String(localized: "My Lists")
        case .notes: return String(localized: "Notes")
        case .myPanels: return String(localized: "My Panels")
        case .smartSearch: return String(localized: "Smart Search")
        case .readingOrder2: return String(localized: "Reading Order 2.0")
        case .libraryHealth: return String(localized: "Library Health")
        case .libraryTools: return String(localized: "Library Tools")
        case .smartCollections: return String(localized: "Smart Collections")
        case .sourcesSync: return String(localized: "Sources & Sync")
        case .journal: return String(localized: "Reading Journal")
        case .statistics: return String(localized: "Statistics")
        case .wrapped: return String(localized: "Reader Hub Wrapped")
        case .history: return String(localized: "Reading History")
        case .saved: return String(localized: "Saved")
        case .settings: return String(localized: "Settings")
        }
    }

    var icon: String {
        switch self {
        case .bookGoals: return "target"
        case .bookQuotes: return "quote.bubble"
        case .bookShelves: return "books.vertical"
        case .bookMaintenance: return "wrench.and.screwdriver"
        case .home: return "house.fill"
        case .library: return "books.vertical.fill"
        case .reading: return "book.pages.fill"
        case .toRead: return "bookmark.fill"
        case .completed: return "checkmark.circle.fill"
        case .recentAdded: return "plus.circle.fill"
        case .recentRead: return "clock.fill"
        case .favorites: return "heart.fill"
        case .characters: return "person.3.fill"
        case .series: return "books.vertical.circle.fill"
        case .achievements: return "trophy.fill"
        case .lists: return "list.bullet.rectangle"
        case .notes: return "pencil.and.scribble"
        case .myPanels: return "rectangle.stack.fill"
        case .smartSearch: return "text.viewfinder"
        case .readingOrder2: return "point.3.connected.trianglepath.dotted"
        case .libraryHealth: return "heart.text.clipboard.fill"
        case .libraryTools: return "wrench.and.screwdriver.fill"
        case .smartCollections: return "rectangle.3.group.fill"
        case .sourcesSync: return "externaldrive.connected.to.line.below"
        case .journal: return "book.pages.fill"
        case .statistics: return "chart.bar.fill"
        case .wrapped: return "sparkles.rectangle.stack.fill"
        case .history: return "clock.arrow.circlepath"
        case .saved: return "archivebox.fill"
        case .settings: return "gearshape.fill"
        }
    }
}

private struct DashboardQuickReaderRoute: Identifiable {
    let id: UUID
}

struct DashboardShellView: View {
    @EnvironmentObject var store: LibraryStore
    @EnvironmentObject var theme: PanelThemeStore
    @Environment(\.panelAccentColor) private var accentColor
    @Environment(\.horizontalSizeClass) private var horizontalSizeClass

    @State private var selection: DashboardSection = .home
    @State private var searchText = ""
    @State private var showImporter = false
    @State private var quickReader: DashboardQuickReaderRoute?
    @State private var showCommandPalette = false
    @State private var sessionSummary: ComicPortReadingSessionSummary?
    @AppStorage("ComicPort.MangaHub.sceneTheme") private var mangaSceneTheme = MangaHubSceneTheme.ink.rawValue
    @AppStorage("ComicPort.ComicHub.sceneTheme") private var comicSceneTheme = ComicHubSceneTheme.city.rawValue
    @AppStorage("ComicPort.lastDashboardSection") private var persistedSection = DashboardSection.home.rawValue

    var body: some View {
        GeometryReader { proxy in
            let showSidebar = proxy.size.width >= 1000 && horizontalSizeClass == .regular

            ZStack(alignment: .bottom) {
                (store.activeReaderProfile == .books
                    ? Color(red: 0.12, green: 0.075, blue: 0.045)
                    : (store.activeReaderProfile == .manga ? MangaHubStyle.ink : Color(red: 0.025, green: 0.035, blue: 0.05)))
                    .ignoresSafeArea()

                HStack(spacing: 0) {
                    if showSidebar {
                        DashboardSidebar(selection: $selection)
                            .environment(\.panelAccentColor, store.activeReaderProfile == .books ? Color(red: 0.88, green: 0.65, blue: 0.36) : (store.activeReaderProfile == .comics ? ComicHubPalette.red : (store.activeReaderProfile == .manga ? MangaHubStyle.accent : accentColor)))
                            .frame(width: ComicPortPlatform.isMac ? 246 : 220)
                    }

                    VStack(spacing: 0) {
                        DashboardTopBar(
                            searchText: $searchText,
                            showImporter: $showImporter,
                            compact: !showSidebar
                        )
                        .environment(\.panelAccentColor, store.activeReaderProfile == .books ? Color(red: 0.88, green: 0.65, blue: 0.36) : (store.activeReaderProfile == .comics ? ComicHubPalette.red : (store.activeReaderProfile == .manga ? MangaHubStyle.accent : accentColor)))

                        Divider().opacity(0.18)

                        DashboardContent(
                            selection: $selection,
                            searchText: $searchText
                        )
                        .environment(\.panelAccentColor, store.activeReaderProfile == .books ? Color(red: 0.88, green: 0.65, blue: 0.36) : (store.activeReaderProfile == .comics ? ComicHubPalette.red : (store.activeReaderProfile == .manga ? MangaHubStyle.accent : accentColor)))
                        .id(store.activeReaderProfile.rawValue)
                        .frame(
                            maxWidth: .infinity,
                            maxHeight: .infinity
                        )
                    }
                }

                if !ComicPortPlatform.isMac || !showSidebar {
                    DashboardBottomBar(selection: $selection)
                        .padding(.horizontal, showSidebar ? 250 : 18)
                        .padding(.bottom, 8)
                }
            }
            .fileImporter(
                isPresented: $showImporter,
                allowedContentTypes: ComicArchiveFormat.allowedImportTypes,
                allowsMultipleSelection: true
            ) { result in
                switch result {
                case .success(let urls): urls.forEach(store.importFile)
                case .failure(let error): store.importError = error.localizedDescription
                }
            }
            .alert("Reader Hub", isPresented: Binding(
                get: { store.importError != nil },
                set: { if !$0 { store.importError = nil } }
            )) {
                Button("OK", role: .cancel) { store.importError = nil }
            } message: {
                Text(store.importError ?? "")
            }
        }
        .id(comicSceneTheme + "|" + mangaSceneTheme)
        .preferredColorScheme(.dark)
        .environment(\.comicHubEnabled, store.activeReaderProfile == .comics)
        .environment(\.mangaHubEnabled, store.activeReaderProfile == .manga)
        .tint(store.activeReaderProfile == .books ? Color(red: 0.88, green: 0.65, blue: 0.36) : (store.activeReaderProfile == .comics ? ComicHubPalette.red : (store.activeReaderProfile == .manga ? MangaHubStyle.accent : accentColor)))
        .onChange(of: store.activeReaderProfile) { _, _ in
            searchText = ""
            selection = .home
        }
        .task(id: store.pendingQuickAction?.rawValue) {
            processQuickActionIfNeeded()
        }
        .fullScreenCover(item: $quickReader) { route in
            ReadingSessionHostView(initialBookID: route.id)
                .environmentObject(store)
                .preferredColorScheme(.dark)
        }
        .sheet(isPresented: $showCommandPalette) {
            ComicPortCommandPalette(
                selection: $selection,
                quickReader: $quickReader,
                showImporter: $showImporter
            )
            .environmentObject(store)
        }
        .alert(item: $sessionSummary) { summary in
            let book = store.books.first { $0.id == summary.bookID }
            let isBook = book?.contentKind == .book
            let duration = summary.seconds < 60 ? String(localized: "\(Int(summary.seconds)) sec") : String(localized: "\(Int(summary.seconds / 60)) min")
            let detail = book?.type == .epub ? duration : (isBook ? String(localized: "\(summary.pagesRead) pages · \(duration)") : String(localized: "\(summary.pagesRead) pages · \(Int(summary.seconds / 60)) min"))
            return Alert(
                title: Text(isBook ? String(localized: "Reading session") : String(localized: "Reading Session")),
                message: Text(verbatim: "\(summary.title)\n\(detail)"),
                dismissButton: .default(Text(isBook ? String(localized: "OK") : String(localized: "Done"))) {
                    store.clearSessionSummary()
                }
            )
        }
        .overlay(alignment: .top) {
            if let notice = store.sourceNotice {
                HStack(spacing: 10) {
                    Image(systemName: "folder.badge.plus")
                    Text(notice).font(.callout.weight(.semibold))
                    Button { store.clearSourceNotice() } label: { Image(systemName: "xmark") }
                        .buttonStyle(.plain)
                }
                .padding(.horizontal, 14)
                .padding(.vertical, 10)
                .comicHubMaterial(.ultraThinMaterial, in: Capsule())
                .padding(.top, 10)
            }
        }
        .onAppear {
            if let restored = DashboardSection.allCases.first(where: { $0.rawValue == persistedSection }) {
                let bookSections: Set<DashboardSection> = [.bookGoals, .bookQuotes, .bookShelves, .bookMaintenance]
                selection = store.activeReaderProfile != .books && bookSections.contains(restored) ? .home : restored
            }
        }
        .onChange(of: selection) { _, newValue in
            persistedSection = newValue.rawValue
        }
        .onChange(of: store.lastSessionSummary) { _, summary in
            sessionSummary = summary
        }
    }

    private func processQuickActionIfNeeded() {
        guard let action = store.pendingQuickAction else { return }

        switch action {
        case .continueReading:
            let availableReading = store.books(with: .reading).first(where: \.fileAvailable)
            let recent = store.recentlyRead.first(where: \.fileAvailable)
            if let book = availableReading ?? recent {
                quickReader = DashboardQuickReaderRoute(id: book.id)
            } else {
                selection = .library
            }

        case .randomComic:
            let available = store.libraryBooks.filter(\.fileAvailable)
            if let book = available.randomElement() {
                quickReader = DashboardQuickReaderRoute(id: book.id)
            } else {
                selection = .library
            }

        case .smartSearch:
            selection = .smartSearch

        case .journal:
            selection = .journal

        case .readingGoal:
            selection = .home

        case .importComics:
            showImporter = true

        case .library:
            selection = .library

        case .home:
            selection = .home

        case .smartCollections:
            selection = .smartCollections

        case .sourcesSync:
            selection = .sourcesSync

        case .settings:
            selection = .settings

        case .commandPalette:
            showCommandPalette = true
        }

        store.clearPendingQuickAction()
    }
}

// MARK: - Sidebar

private struct DashboardSidebar: View {
    @EnvironmentObject var store: LibraryStore
    @Environment(\.panelAccentColor) private var accentColor
    @Binding var selection: DashboardSection
    @AppStorage("ComicPort.sidebarAppearance") private var appearance = "modern"
    @AppStorage("ComicPort.sidebarToolsExpanded") private var toolsExpanded = false
    #if targetEnvironment(macCatalyst)
    @State private var hoveredItem: DashboardSection?
    #endif

    private var premium: Bool { appearance == "premium" }
    private let primary: [DashboardSection] = [.home, .library, .reading, .toRead, .completed]
    private var collection: [DashboardSection] {
        store.activeReaderProfile == .books ? [.bookShelves, .bookQuotes, .notes, .favorites] : [.favorites, .series, .lists, .notes]
    }
    private var tools: [DashboardSection] {
        let extra: [DashboardSection] = store.activeReaderProfile == .books
            ? [.bookGoals, .bookMaintenance, .achievements, .smartSearch]
            : [.recentAdded, .recentRead, .characters, .readingOrder2, .achievements, .myPanels, .smartSearch, .libraryHealth, .libraryTools, .smartCollections]
        return extra + [.sourcesSync, .journal, .statistics, .wrapped, .history, .saved]
    }
    private var canvas: Color {
        switch store.activeReaderProfile {
        case .books: return Color(red: 0.12, green: 0.085, blue: 0.065)
        case .comics: return ComicHubPalette.canvas
        case .manga: return MangaHubStyle.ink
        default: return Color(red: 0.055, green: 0.065, blue: 0.09)
        }
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 14) {
            brand
            appearancePicker.padding(.horizontal, 14)
            ScrollView(showsIndicators: false) {
                VStack(spacing: 12) {
                    navigationGroup(String(localized: "My Library"), items: primary)
                    navigationGroup(String(localized: "Collection"), items: collection)
                    VStack(spacing: 4) {
                        Button { toolsExpanded.toggle() } label: {
                            HStack {
                                Label("More tools", systemImage: "slider.horizontal.3")
                                    .font(.subheadline.weight(.semibold))
                                Spacer(minLength: 4)
                                Image(systemName: toolsExpanded ? "chevron.up" : "chevron.down").font(.caption)
                            }.foregroundStyle(.white.opacity(0.72)).padding(12).contentShape(Rectangle())
                        }
                        .buttonStyle(.plain)
                        .accessibilityLabel(toolsExpanded ? String(localized: "Collapse more tools") : String(localized: "Expand more tools"))
                        if toolsExpanded { navigationRows(tools).padding(.horizontal, 6).padding(.bottom, 6) }
                    }
                    .background { groupBackground }
                }.padding(.horizontal, 12).padding(.bottom, 8)
            }
            Spacer(minLength: 0)
            navigationRows([.settings])
                .padding(6)
                .background { groupBackground }
                .padding(.horizontal, 12)
            Button { selection = .settings } label: { StorageSidebarCard() }
                .buttonStyle(.plain).help("Storage and settings")
                .padding(.horizontal, 12)
                .padding(.bottom, ComicPortPlatform.isMac ? 14 : 92)
        }
        .background { sidebarBackground }
        .overlay(alignment: .trailing) { Rectangle().fill(.white.opacity(0.08)).frame(width: 1) }
        .onAppear { revealSelectedTool() }
        .onChange(of: selection) { _, _ in revealSelectedTool() }
        .onChange(of: store.activeReaderProfile) { _, _ in revealSelectedTool() }
    }

    private var brand: some View {
        HStack(spacing: 10) {
            Button {
                let profiles = ComicPortReaderProfile.availableProfiles
                let current = profiles.firstIndex(of: store.activeReaderProfile) ?? 0
                store.setReaderProfile(profiles[(current + 1) % profiles.count])
            } label: {
                Image(systemName: store.activeReaderProfile.systemImage).font(.title2.bold())
                    .foregroundStyle(accentColor).frame(width: 40, height: 40)
                    .background(accentColor.opacity(0.16), in: RoundedRectangle(cornerRadius: 12))
            }.buttonStyle(.plain).accessibilityLabel("Switch to next reader profile")
            VStack(alignment: .leading, spacing: -2) {
                Text(store.activeReaderProfile == .books ? "BOOK" : (store.activeReaderProfile == .manga ? "MANGA" : (store.activeReaderProfile == .mix ? "READER" : "COMIC")))
                Text("HUB")
            }.font(.headline.bold()).italic()
            Spacer(minLength: 0)
            if store.activeReaderProfile == .books { BookHubHelpButton() }
            else if store.activeReaderProfile == .manga { MangaHubHelpButton() }
        }.padding(.horizontal, 18).padding(.top, 18)
    }

    private var appearancePicker: some View {
        Menu {
            Picker("Menu style", selection: $appearance) {
                Text("5 · Modern Panels").tag("modern")
                Text("6 · Visual (Premium)").tag("premium")
            }
        } label: {
            HStack(spacing: 8) {
                Image(systemName: premium ? "photo.on.rectangle.angled" : "rectangle.split.3x1")
                Text(premium ? String(localized: "Visual Premium") : String(localized: "Modern Panels")).font(.caption.weight(.semibold))
                Spacer(minLength: 0)
                Image(systemName: "chevron.down").font(.caption2)
            }.foregroundStyle(.white.opacity(0.78)).padding(10)
                .background(.white.opacity(0.055), in: RoundedRectangle(cornerRadius: 10))
        }.menuStyle(.borderlessButton)
            .accessibilityLabel(premium ? String(localized: "Menu style: 6 Visual Premium") : String(localized: "Menu style: 5 Modern Panels"))
            .help("Change menu design")
    }

    private func navigationGroup(_ title: String, items: [DashboardSection]) -> some View {
        VStack(alignment: .leading, spacing: 6) {
            Text(title.uppercased()).font(.system(size: 10, weight: .bold)).tracking(1.6)
                .foregroundStyle(accentColor.opacity(0.85)).padding(.horizontal, 12).padding(.top, 12)
            navigationRows(items).padding(.horizontal, 6).padding(.bottom, 6)
        }.background { groupBackground }
    }

    @ViewBuilder private var groupBackground: some View {
        if premium {
            RoundedRectangle(cornerRadius: 16).fill(.ultraThinMaterial)
                .environment(\.colorScheme, .dark)
                .overlay { RoundedRectangle(cornerRadius: 16).strokeBorder(.white.opacity(0.11), lineWidth: 1) }
        } else {
            RoundedRectangle(cornerRadius: 14).fill(.white.opacity(0.035))
                .overlay { RoundedRectangle(cornerRadius: 14).strokeBorder(.white.opacity(0.055), lineWidth: 1) }
        }
    }

    private var sidebarBackground: some View {
        GeometryReader { geometry in
            ZStack(alignment: .top) {
                canvas
                if premium {
                    if store.activeReaderProfile == .manga {
                        Image(MangaHubSceneTheme.selected.asset).resizable().scaledToFill()
                            .frame(width: geometry.size.width, height: geometry.size.height)
                            .clipped().blur(radius: 8).opacity(0.32).accessibilityHidden(true)
                    } else if let book = store.profileLibraryBooks.first(where: { store.coverURL(for: $0) != nil }) {
                        CachedCoverImage(url: store.coverURL(for: book), comicType: book.type, revision: book.coverRevision, maxPixelSize: 600)
                            .frame(width: geometry.size.width, height: geometry.size.height)
                            .clipped().blur(radius: 22).opacity(0.28)
                    }
                    LinearGradient(colors: [accentColor.opacity(0.22), .clear, canvas.opacity(0.9)], startPoint: .topLeading, endPoint: .bottomTrailing)
                    Image(systemName: store.activeReaderProfile.systemImage)
                        .font(.system(size: 180, weight: .ultraLight)).rotationEffect(.degrees(-16))
                        .foregroundStyle(accentColor.opacity(0.10)).padding(.top, 100)
                }
            }.frame(width: geometry.size.width, height: geometry.size.height).clipped()
        }.allowsHitTesting(false)
    }

    private func revealSelectedTool() {
        if tools.contains(selection) { toolsExpanded = true }
    }

    @ViewBuilder private func navigationRows(_ items: [DashboardSection]) -> some View {
        VStack(spacing: 3) {
            ForEach(items) { item in
                #if targetEnvironment(macCatalyst)
                navigationLabel(item)
                    .contentShape(Rectangle())
                    .onHover { hovering in hoveredItem = hovering ? item : (hoveredItem == item ? nil : hoveredItem) }
                    .onTapGesture { selection = item }
                    .accessibilityAddTraits(.isButton)
                    .accessibilityAction { selection = item }
                #else
                Button { selection = item } label: { navigationLabel(item) }.buttonStyle(.plain)
                #endif
            }
        }
    }

    private func navigationLabel(_ item: DashboardSection) -> some View {
        HStack(spacing: 10) {
            Image(systemName: item.icon).frame(width: 20)
            Text(item.title).font(.subheadline.weight(selection == item ? .semibold : .regular)).lineLimit(1)
            Spacer(minLength: 0)
        }
        .foregroundStyle(selection == item ? (store.activeReaderProfile == .comics ? ComicHubPalette.onAccent : (store.activeReaderProfile == .manga ? MangaHubStyle.onAccent : Color.white)) : Color.white.opacity(0.68))
        .padding(.horizontal, 10).frame(height: 36)
        .background {
            RoundedRectangle(cornerRadius: 9).fill(rowColor(item))
        }
        .accessibilityElement(children: .combine)
        .accessibilityAddTraits(selection == item ? .isSelected : [])
    }

    private func rowColor(_ item: DashboardSection) -> Color {
        if selection == item { return accentColor.opacity(premium ? 0.72 : 0.88) }
        #if targetEnvironment(macCatalyst)
        if hoveredItem == item { return .white.opacity(0.07) }
        #endif
        return .clear
    }
}

private struct BookHubHelpButton: View {
    @State private var showGuide = false
    private let amber = Color(red: 0.88, green: 0.65, blue: 0.36)

    var body: some View {
        Button { showGuide = true } label: {
            Image(systemName: "lightbulb.fill")
                .font(.system(size: 17, weight: .semibold))
                .foregroundStyle(amber)
                .frame(width: 34, height: 34)
                .background(amber.opacity(0.12), in: RoundedRectangle(cornerRadius: 10))
        }
        .buttonStyle(.plain)
        .accessibilityLabel("Book Hub features and tips")
        .help("Book Hub features")
        .sheet(isPresented: $showGuide) {
            VStack(spacing: 0) {
                HStack(spacing: 12) {
                    Image(systemName: "lightbulb.fill").foregroundStyle(amber).font(.title2)
                    VStack(alignment: .leading, spacing: 4) {
                        Text("Discover Book Hub").font(.system(.title2, design: .serif, weight: .semibold))
                        Text("Your books and reading tools, all in one place.").font(.callout).foregroundStyle(.secondary)
                    }
                    Spacer()
                    Button("Close", systemImage: "xmark") { showGuide = false }
                        .labelStyle(.iconOnly).help("Close")
                }.padding(24)
                Divider().opacity(0.2)
                ScrollView {
                    VStack(alignment: .leading, spacing: 12) {
                        feature(String(localized: "Import your books"), icon: "square.and.arrow.down", detail: String(localized: "Use Import to add EPUB and PDF books to your library."))
                        feature(String(localized: "Organize on wooden shelves"), icon: "books.vertical", detail: String(localized: "Browse the Reading, To Read, Completed and Favorites shelves. Filter and sort books in My Library."))
                        feature(String(localized: "Pick up where you left off"), icon: "book.pages", detail: String(localized: "Tap the Last read card on Home to open your book directly."))
                        feature(String(localized: "Paged reading"), icon: "book", detail: String(localized: "Turn pages in EPUB books with the arrows or by swiping horizontally. Switch between Single page and Two pages from the top bar."))
                        feature(String(localized: "A look that suits you"), icon: "paintpalette", detail: String(localized: "Adjust text size, font and spacing. Try Light, Night, Sepia and three special reading themes in the Theme menu."))
                        feature(String(localized: "Bookmarks and notes"), icon: "bookmark", detail: String(localized: "Bookmark chapters from the reader, highlight selected text and save chapter notes."))
                        feature(String(localized: "Goals and achievements"), icon: "target", detail: String(localized: "Set a daily minutes goal and a yearly book goal in Reading Goals. Track your progress in Achievements."))
                        feature(String(localized: "Authors and quotes"), icon: "quote.bubble", detail: String(localized: "Explore your books by author on Home, and find your entries in Quote Book and Notes."))
                    }.padding(24)
                }
            }
            .bookHubSurface()
            .preferredColorScheme(.dark)
            #if targetEnvironment(macCatalyst)
            .frame(minWidth: 580, idealWidth: 640, minHeight: 600, idealHeight: 720)
            #endif
        }
    }

    private func feature(_ title: String, icon: String, detail: String) -> some View {
        HStack(alignment: .top, spacing: 14) {
            Image(systemName: icon).font(.title3).foregroundStyle(amber).frame(width: 28)
            VStack(alignment: .leading, spacing: 6) {
                Text(title).font(.headline)
                Text(detail).font(.callout).foregroundStyle(.secondary).fixedSize(horizontal: false, vertical: true)
            }
            Spacer(minLength: 0)
        }
        .padding(16).frame(maxWidth: .infinity, alignment: .leading)
        .background(amber.opacity(0.07), in: RoundedRectangle(cornerRadius: 12))
    }
}

// MARK: - Top Bar

private struct DashboardTopBar: View {
    @EnvironmentObject var store: LibraryStore
    @Environment(\.panelAccentColor) private var accentColor
    @Binding var searchText: String
    @Binding var showImporter: Bool
    let compact: Bool

    var body: some View {
        HStack(spacing: 14) {
            if compact {
                HStack(spacing: 8) {
                    Image(systemName: "book.closed.fill").foregroundStyle(accentColor)
                    Text(store.activeReaderProfile == .books ? "BOOK HUB" : (store.activeReaderProfile == .manga ? "MANGA HUB" : (store.activeReaderProfile == .comics ? "COMIC HUB" : "READER HUB"))).font(.headline.bold())
                    if store.activeReaderProfile == .books { BookHubHelpButton() }
                }
            }

            HStack(spacing: 10) {
                Image(systemName: "magnifyingglass")
                    .foregroundStyle(.secondary)

                TextField(
                    store.activeReaderProfile == .mix
                        ? String(localized: "Search entire library…")
                        : String(localized: "Search in \(store.activeReaderProfile.localizedName)…"),
                    text: $searchText
                )
                    .textFieldStyle(.plain)
                    .autocorrectionDisabled()

                if !searchText.isEmpty {
                    Button {
                        searchText = ""
                    } label: {
                        Image(systemName: "xmark.circle.fill")
                            .foregroundStyle(.tertiary)
                    }
                    .buttonStyle(.plain)
                    .help("Clear search")
                } else if ComicPortPlatform.isMac {
                    Text("⌘F")
                        .font(.caption2.monospaced())
                        .foregroundStyle(.tertiary)
                }
            }
            .padding(.horizontal, 14)
            .frame(height: 42)
            .background(
                .white.opacity(0.05),
                in: RoundedRectangle(cornerRadius: 10)
            )
            .overlay(
                RoundedRectangle(cornerRadius: 10)
                    .stroke(.white.opacity(0.055))
            )

            Spacer(minLength: 2)

            if store.importInProgressCount > 0 {
                HStack(spacing: 8) {
                    ProgressView()
                        .controlSize(.small)
                    Text("\(store.importInProgressCount) importing")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                }
                .padding(.horizontal, 12)
            }

            if store.activeReaderProfile == .manga { MangaHubThemeMenu(compact: compact) }

            Menu {
                Picker(
                    "Reader Profile",
                    selection: Binding(
                        get: { store.activeReaderProfile },
                        set: { store.setReaderProfile($0) }
                    )
                ) {
                    ForEach(ComicPortReaderProfile.availableProfiles) { profile in
                        Label(
                            profile.localizedName,
                            systemImage: profile.systemImage
                        )
                        .tag(profile)
                    }
                }
            } label: {
                HStack(spacing: 8) {
                    Image(
                        systemName: store.activeReaderProfile.systemImage
                    )

                    VStack(alignment: .leading, spacing: 0) {
                        Text(
                            store.activeReaderProfile == .mix
                                ? String(localized: "Mix")
                                : store.activeReaderProfile.localizedName
                        )
                        .font(.subheadline.weight(.semibold))

                        Text(
                            store.activeReaderProfile == .mix
                                ? String(localized: "All Library")
                                : String(localized: "Reader Profile")
                        )
                        .font(.caption2)
                        .foregroundStyle(.secondary)
                    }

                    Image(systemName: "chevron.down")
                        .font(.caption2.bold())
                        .foregroundStyle(.secondary)
                }
                .padding(.horizontal, 12)
                .frame(height: 40)
                .background(
                    .white.opacity(0.07),
                    in: RoundedRectangle(cornerRadius: 9)
                )
                .overlay(
                    RoundedRectangle(cornerRadius: 9)
                        .stroke(.white.opacity(0.08))
                )
            }
            .menuStyle(.button)
            .buttonStyle(.plain)
            .help("Switch Reader Profile")

            Button {
                showImporter = true
            } label: {
                HStack(spacing: 8) {
                    Image(systemName: "plus")
                    Text("Import")
                    if ComicPortPlatform.isMac {
                        Text("⌘O")
                            .font(.caption2.monospaced())
                            .foregroundStyle((store.activeReaderProfile == .comics ? ComicHubPalette.onAccent : (store.activeReaderProfile == .manga ? MangaHubStyle.onAccent : Color.white)).opacity(0.72))
                    }
                }
                .font(.subheadline.weight(.semibold))
                .padding(.horizontal, 16)
                .frame(height: 40)
                .background(
                    accentColor,
                    in: RoundedRectangle(cornerRadius: 9)
                )
                .foregroundStyle(store.activeReaderProfile == .comics ? ComicHubPalette.onAccent : (store.activeReaderProfile == .manga ? MangaHubStyle.onAccent : Color.white))
            }
            .buttonStyle(.plain)
            .disabled(store.importInProgressCount >= 8)
            .help("Import comics")
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 12)
        .background(Color.black.opacity(0.18))
    }
}

// MARK: - Content Router

private struct DashboardContent: View {
    @EnvironmentObject var store: LibraryStore
    @Binding var selection: DashboardSection
    @Binding var searchText: String

    var body: some View {
        let query = BookLibraryQuery(searchText)
        Group {
            if store.activeReaderProfile == .manga && (selection == .home || selection == .library || !query.isEmpty) {
                MangaHubHomeView(selection: $selection, searchText: $searchText, libraryOnly: selection != .home)
            } else if !query.isEmpty {
                DashboardBookCollectionView(
                    title: String(localized: "Search Results"),
                    books: store.profileLibraryBooks.filter { query.matches($0) },
                    emptyMessage: store.activeReaderProfile == .books ? String(localized: "No books match your search.") : String(localized: "No comics match your search."),
                    showsQuickFilters: true
                )
            } else {
                switch selection {
                case .bookGoals: BookHubGoalsView()
                case .bookQuotes: BookHubQuotesView()
                case .bookShelves: BookHubShelvesView()
                case .bookMaintenance: BookHubMaintenanceView()
                case .home:
                    if store.activeReaderProfile == .books {
                        BookHubHomeView(selection: $selection)
                    } else if store.activeReaderProfile == .manga {
                        MangaHubHomeView(selection: $selection, searchText: $searchText)
                    } else if store.activeReaderProfile == .comics {
                        ComicHubHomeView(selection: $selection)
                    } else {
                        DashboardHomeView(selection: $selection)
                    }
                case .library:
                    if store.activeReaderProfile == .manga {
                        MangaHubHomeView(selection: $selection, searchText: $searchText, libraryOnly: true)
                    } else {
                    DashboardBookCollectionView(title: store.activeReaderProfile == .comics ? String(localized: "My Library") : (store.activeReaderProfile == .mix ? String(localized: "Mix Library") : store.activeReaderProfile.localizedName), books: store.profileLibraryBooks, showsQuickFilters: true)
                    }
                case .reading:
                    DashboardBookCollectionView(title: String(localized: "Reading"), books: store.profileBooks(with: .reading))
                case .toRead:
                    DashboardBookCollectionView(title: String(localized: "To Read"), books: store.profileBooks(with: .toRead))
                case .completed:
                    DashboardBookCollectionView(title: String(localized: "Completed"), books: store.profileBooks(with: .completed))
                case .recentAdded:
                    DashboardBookCollectionView(title: String(localized: "Recently Added"), books: store.profileRecentlyAdded)
                case .recentRead:
                    DashboardBookCollectionView(title: String(localized: "Recently Read"), books: store.profileRecentlyRead)
                case .favorites:
                    DashboardBookCollectionView(title: String(localized: "Favorites"), books: store.profileLibraryBooks.filter { $0.favorite })
                case .characters:
                    CharacterLibraryView()
                case .series:
                    SeriesLibraryView()
                case .achievements:
                    if store.activeReaderProfile == .manga { MangaHubStatisticsScreen(achievementsOnly: true) }
                    else { AchievementsView() }
                case .lists:
                    StoryArcLibraryView()
                case .notes:
                    NotesCenterView()
                case .myPanels:
                    MyPanelsView()
                case .smartSearch:
                    SmartSearchView()
                case .readingOrder2:
                    SmartReadingOrder2View()
                case .libraryHealth:
                    LibraryHealthView()
                case .libraryTools:
                    ComicPortLibraryToolsView()
                case .smartCollections:
                    ComicPortSmartCollectionsView()
                case .sourcesSync:
                    ComicPortSourcesSyncView()
                case .journal:
                    ReadingJournalView()
                case .statistics:
                    if store.activeReaderProfile == .manga { MangaHubStatisticsScreen() }
                    else { Stage7StatisticsView() }
                case .wrapped:
                    PanelWrappedView()
                case .history:
                    DashboardHistoryView()
                case .saved:
                    DashboardSavedView()
                case .settings:
                    DashboardSettingsView()
                }
            }
        }
        .bookHubSurface(when: store.activeReaderProfile == .books)
        .comicHubSurface(when: store.activeReaderProfile == .comics)
        .padding(.bottom, ComicPortPlatform.isMac ? 14 : 78)
    }
}

// MARK: - Home Dashboard

private struct DashboardReaderRoute: Identifiable {
    let id: UUID
}

private struct DashboardHomeView: View {
    @EnvironmentObject var store: LibraryStore
    @Binding var selection: DashboardSection
    @State private var activeReader: DashboardReaderRoute?

    private var continueBooks: [ComicBook] {
        Array(store.profileBooks(with: .reading).prefix(4))
    }

    private var recentBooks: [ComicBook] {
        Array(store.profileRecentlyAdded.prefix(6))
    }

    var body: some View {
        Group {
            if store.readerIsActive {
                Color.black
                    .ignoresSafeArea()
            } else {
                ScrollView(showsIndicators: false) {
                    LazyVStack(spacing: 16) {
                HStack(spacing: 12) {
                    Image(
                        systemName: store.activeReaderProfile.systemImage
                    )
                    .font(.title2)
                    .foregroundStyle(.primary)
                    .frame(width: 44, height: 44)
                    .background(
                        .white.opacity(0.06),
                        in: RoundedRectangle(cornerRadius: 12)
                    )

                    VStack(alignment: .leading, spacing: 2) {
                        Text(
                            store.activeReaderProfile == .mix
                                ? String(localized: "Mix Library")
                                : store.activeReaderProfile.localizedName
                        )
                        .font(.headline)

                        Text(store.activeReaderProfile.subtitle)
                            .font(.caption)
                            .foregroundStyle(.secondary)
                    }

                    Spacer()

                    Text("\(store.profileLibraryBooks.count) books")
                        .font(.caption.monospacedDigit())
                        .foregroundStyle(.secondary)
                }
                .padding(14)
                .background(
                    .white.opacity(0.035),
                    in: RoundedRectangle(cornerRadius: 14)
                )

                ReadingSummaryStrip()

                ViewThatFits(in: .horizontal) {
                    HStack(alignment: .top, spacing: 16) {
                        DashboardPanel(title: String(localized: "PICK UP WHERE YOU LEFT OFF"), trailing: String(localized: "See All")) {
                            selection = .reading
                        } content: {
                            ContinueReadingRow(books: continueBooks) { book in
                                activeReader = DashboardReaderRoute(id: book.id)
                            }
                        }
                        .frame(maxWidth: .infinity)

                        DashboardPanel(title: String(localized: "RECENTLY ADDED"), trailing: String(localized: "See All")) {
                            selection = .recentAdded
                        } content: {
                            RecentlyAddedGrid(books: recentBooks) { book in
                                activeReader = DashboardReaderRoute(id: book.id)
                            }
                        }
                        .frame(width: 380)
                    }

                    VStack(spacing: 16) {
                        DashboardPanel(title: String(localized: "PICK UP WHERE YOU LEFT OFF"), trailing: String(localized: "See All")) { selection = .reading } content: {
                            ContinueReadingRow(books: continueBooks) { book in
                                activeReader = DashboardReaderRoute(id: book.id)
                            }
                        }
                        DashboardPanel(title: String(localized: "RECENTLY ADDED"), trailing: String(localized: "See All")) { selection = .recentAdded } content: {
                            RecentlyAddedGrid(books: recentBooks) { book in
                                activeReader = DashboardReaderRoute(id: book.id)
                            }
                        }
                    }
                }

                if store.activeReaderProfile != .books {
                    CompactComicFactBar()
                    CompactComicRecommendationBar()
                }

                ViewThatFits(in: .horizontal) {
                    HStack(alignment: .top, spacing: 16) {
                        ReadingGoalDashboardCard()
                            .frame(maxWidth: .infinity)
                        ReadingCalendarCard()
                            .frame(maxWidth: .infinity)
                        PublisherCategoriesCard()
                            .frame(maxWidth: .infinity)
                    }
                    VStack(spacing: 16) {
                        ReadingGoalDashboardCard()
                        ReadingCalendarCard()
                        PublisherCategoriesCard()
                    }
                }
            }
                    .padding(16)
                }
            }
        }
        .fullScreenCover(item: $activeReader) { route in
            ReadingSessionHostView(initialBookID: route.id)
                .environmentObject(store)
                .preferredColorScheme(.dark)
        }
    }
}

enum MangaHubSceneTheme: String, CaseIterable, Identifiable {
    case ink, sakura, bamboo, lantern
    var id: String { rawValue }
    static let preferenceKey = "ComicPort.MangaHub.sceneTheme"
    static var selected: Self {
        Self(rawValue: UserDefaults.standard.string(forKey: preferenceKey) ?? "ink") ?? .ink
    }
    var title: String {
        switch self {
        case .ink: return String(localized: "Ink Valley")
        case .sakura: return String(localized: "Sakura Station")
        case .bamboo: return String(localized: "Moonlit Bamboo")
        case .lantern: return String(localized: "Lantern Street")
        }
    }
    var detail: String {
        switch self {
        case .ink: return String(localized: "Misty mountains and ink blue")
        case .sakura: return String(localized: "A quiet platform, cherry blossoms and dusty rose")
        case .bamboo: return String(localized: "Bamboo in moonlight and jade green")
        case .lantern: return String(localized: "A rainy street and amber lanterns")
        }
    }
    var asset: String {
        switch self {
        case .ink: return "MangaHubInk"
        case .sakura: return "MangaHubSakura"
        case .bamboo: return "MangaHubBamboo"
        case .lantern: return "MangaHubLantern"
        }
    }
    var symbol: String {
        switch self {
        case .ink: return "mountain.2.fill"
        case .sakura: return "leaf.circle.fill"
        case .bamboo: return "moon.stars.fill"
        case .lantern: return "lamp.desk.fill"
        }
    }
    var headline: String {
        switch self {
        case .ink: return String(localized: "Beyond the mist,\na new story.")
        case .sakura: return String(localized: "One stop,\na thousand stories.")
        case .bamboo: return String(localized: "In the quiet of night,\none more page.")
        case .lantern: return String(localized: "Follow the lights\nback to your story.")
        }
    }
    var accent: Color {
        switch self {
        case .ink: return Color(red: 0.60, green: 0.79, blue: 0.96)
        case .sakura: return Color(red: 0.96, green: 0.66, blue: 0.78)
        case .bamboo: return Color(red: 0.48, green: 0.87, blue: 0.70)
        case .lantern: return Color(red: 0.98, green: 0.76, blue: 0.42)
        }
    }
    var canvas: Color {
        switch self {
        case .ink: return Color(red: 0.035, green: 0.055, blue: 0.095)
        case .sakura: return Color(red: 0.09, green: 0.045, blue: 0.085)
        case .bamboo: return Color(red: 0.025, green: 0.075, blue: 0.065)
        case .lantern: return Color(red: 0.09, green: 0.055, blue: 0.035)
        }
    }
    var surface: Color {
        switch self {
        case .ink: return Color(red: 0.075, green: 0.105, blue: 0.16)
        case .sakura: return Color(red: 0.15, green: 0.085, blue: 0.135)
        case .bamboo: return Color(red: 0.055, green: 0.13, blue: 0.11)
        case .lantern: return Color(red: 0.16, green: 0.10, blue: 0.065)
        }
    }
}

private enum MangaHubStyle {
    static var ink: Color { MangaHubSceneTheme.selected.canvas }
    static var surface: Color { MangaHubSceneTheme.selected.surface }
    static var accent: Color { MangaHubSceneTheme.selected.accent }
    static let onAccent = Color(red: 0.035, green: 0.045, blue: 0.055)
}

private struct MangaHubThemeMenu: View {
    var compact = false
    @AppStorage(MangaHubSceneTheme.preferenceKey) private var selected = MangaHubSceneTheme.ink.rawValue
    var body: some View {
        Menu {
            Picker("Manga theme", selection: $selected) {
                ForEach(MangaHubSceneTheme.allCases) { option in
                    Label(option.title, systemImage: option.symbol).tag(option.rawValue)
                }
            }
        } label: {
            HStack(spacing: 7) {
                Image(systemName: "paintpalette.fill")
                if !compact { Text("Theme").font(.subheadline.weight(.semibold)) }
            }.foregroundStyle(MangaHubStyle.accent).padding(.horizontal, 12).frame(height: 40)
                .background(MangaHubStyle.surface, in: RoundedRectangle(cornerRadius: 9))
        }.buttonStyle(.plain)
            .accessibilityLabel(String(localized: "Manga theme: \((MangaHubSceneTheme(rawValue: selected) ?? .ink).title)"))
    }
}

private struct MangaHubHero: View {
    let libraryOnly: Bool
    let searching: Bool
    let seriesCount: Int
    let bookCount: Int
    let completedCount: Int
    private var scene: MangaHubSceneTheme { .selected }
    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("MANGA HUB").font(.caption.weight(.black)).tracking(5).foregroundStyle(scene.accent)
            Text(searching ? String(localized: "Series search results") : (libraryOnly ? String(localized: "Your series library") : scene.headline))
                .font(.system(.largeTitle, design: .rounded, weight: .heavy)).foregroundStyle(.white)
                .fixedSize(horizontal: false, vertical: true)
            Text("\(seriesCount) series · \(bookCount) files · \(completedCount) completed")
                .font(.callout).foregroundStyle(.white.opacity(0.84))
            if !searching && !libraryOnly {
                Label(scene.title, systemImage: scene.symbol).font(.caption.weight(.semibold))
                    .foregroundStyle(.white.opacity(0.80))
            }
        }
        .padding(26).frame(maxWidth: .infinity, minHeight: libraryOnly || searching ? 190 : 290, alignment: .leading)
        .background {
            GeometryReader { geometry in
                ZStack {
                    Image(scene.asset).resizable().scaledToFill()
                        .frame(width: max(0, geometry.size.width), height: max(0, geometry.size.height)).clipped()
                    LinearGradient(stops: [.init(color: .black.opacity(0.86), location: 0), .init(color: .black.opacity(0.65), location: 0.42), .init(color: .black.opacity(0.12), location: 1)], startPoint: .leading, endPoint: .trailing)
                }
            }.accessibilityHidden(true)
        }
        .clipShape(RoundedRectangle(cornerRadius: 22))
        .overlay { RoundedRectangle(cornerRadius: 22).strokeBorder(scene.accent.opacity(0.18), lineWidth: 1) }
    }
}

private struct MangaHubGuideSteps: View {
    var body: some View {
        VStack(alignment: .leading, spacing: 18) {
            step("1", String(localized: "Add your files"), String(localized: "With the Manga profile active, use Import to choose CBZ, CBR or PDF files."))
            step("2", String(localized: "Organize your volumes"), String(localized: "Files with the same series name, like Volume 1, Vol. 2 or Chapter 3, are grouped automatically. You can correct details from the series screen."))
            step("3", String(localized: "Choose a reading style"), String(localized: "On the series screen, choose Manga to read right to left or Webtoon to scroll vertically. Your per-file settings take priority."))
        }
    }

    private func step(_ number: String, _ title: String, _ detail: String) -> some View {
        HStack(alignment: .top, spacing: 14) {
            Text(number).font(.callout.bold()).foregroundStyle(MangaHubStyle.accent)
                .frame(width: 30, height: 30)
                .background(MangaHubStyle.accent.opacity(0.12), in: Circle())
            VStack(alignment: .leading, spacing: 5) {
                Text(title).font(.headline)
                Text(detail).font(.callout).foregroundStyle(.secondary).fixedSize(horizontal: false, vertical: true)
            }
        }
    }
}

private struct MangaHubHelpButton: View {
    @State private var showGuide = false
    var body: some View {
        Button { showGuide = true } label: {
            Image(systemName: "lightbulb.fill").foregroundStyle(MangaHubStyle.accent)
                .frame(width: 34, height: 34)
                .background(MangaHubStyle.accent.opacity(0.12), in: RoundedRectangle(cornerRadius: 10))
        }
        .buttonStyle(.plain)
        .accessibilityLabel("Manga Hub guide")
        .help("Manga Hub guide")
        .sheet(isPresented: $showGuide) {
            VStack(alignment: .leading, spacing: 24) {
                HStack {
                    Text("Discover Manga Hub").font(.title2.bold())
                    Spacer()
                    Button("Close", systemImage: "xmark") { showGuide = false }.labelStyle(.iconOnly)
                }
                ScrollView {
                    VStack(alignment: .leading, spacing: 24) {
                        MangaHubGuideSteps()
                        Divider()
                        Text("Pick one of four Manga Hub scenes from the Theme menu. Menu style and reading pages are separate settings.")
                        Text("Your manga shelves, newly added volumes and discovery picks are on Home. In the library, switch between Series and Volume covers.")
                        Text("Set your daily goal and review your calendar in Your manga reading rhythm. Only manga sessions count; badges are kept permanently in Achievements.")
                        Text("Search and sort your series library and see missing volumes. Use Batch edit to change series and volume details for several files at once.")
                        Text("Notes, lists and favorites are in the sidebar. Open More tools for reading history, statistics and library maintenance.")
                    }.font(.callout).padding(.vertical, 4)
                }
            }.padding(26).background(MangaHubStyle.ink)
                .preferredColorScheme(.dark)
                .presentationDetents([.large])
                #if targetEnvironment(macCatalyst)
                .frame(minWidth: 520, idealWidth: 600, minHeight: 480, idealHeight: 580)
                #endif
        }
    }
}

private struct MangaHubHomeView: View {
    @EnvironmentObject var store: LibraryStore
    @Binding var selection: DashboardSection
    @Binding var searchText: String
    var libraryOnly = false
    @State private var chosenSeries: ComicSeries?
    @State private var reader: DashboardReaderRoute?
    @State private var filter: MangaHubSeriesFilter = .all
    @State private var showBatchEditor = false
    @AppStorage("ComicPort.MangaHub.libraryLayout") private var libraryLayout = "series"
    @AppStorage("ComicPort.MangaHub.seriesSort") private var sortRaw = MangaHubSeriesSort.title.rawValue
    private var seriesSort: MangaHubSeriesSort { MangaHubSeriesSort(rawValue: sortRaw) ?? .title }
    private var books: [ComicBook] { store.profileLibraryBooks }
    private var series: [ComicSeries] { MangaHubLibrary.series(in: books) }
    private var query: MangaHubSearchQuery { MangaHubSearchQuery(searchText) }
    private var visibleSeries: [ComicSeries] {
        let groupFilter: MangaHubSeriesFilter = libraryLayout == "volumes" && filter != .missingVolumes ? .all : filter
        return seriesSort.sorted(series.filter { query.matches(seriesBooks: SeriesService.books(in: $0, from: books), filter: groupFilter) }, books: books)
    }
    private var visibleVolumes: [ComicBook] {
        MangaHubLibrary.visibleVolumes(in: visibleSeries, books: books, query: query, filter: filter)
    }
    private var seriesWithGaps: Int {
        series.filter { query.matches(seriesBooks: SeriesService.books(in: $0, from: books), filter: .missingVolumes) }.count
    }
    private var latest: ComicBook? {
        guard let last = books.filter({ $0.lastReadAt != nil && $0.fileAvailable && !$0.isArchived })
            .max(by: { ($0.lastReadAt ?? .distantPast) < ($1.lastReadAt ?? .distantPast) }) else { return nil }
        if last.readingStatus == .completed,
           let next = MangaHubLibrary.nextAvailable(after: last.id, in: books) { return next }
        return last
    }
    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 26) {
                MangaHubHero(libraryOnly: libraryOnly, searching: !query.isEmpty,
                    seriesCount: series.count, bookCount: books.count,
                    completedCount: books.filter { $0.readingStatus == .completed }.count)

                if !libraryOnly && query.isEmpty {
                    MangaHubDiscoveryCards()
                    MangaHubShelves(open: { reader = DashboardReaderRoute(id: $0.id) }, showCollection: { selection = $0 })
                    if !books.isEmpty {
                        MangaHubRecentVolumes(open: { reader = DashboardReaderRoute(id: $0.id) }, showAll: { selection = .recentAdded })
                    }
                }

                if !libraryOnly, query.isEmpty, let latest {
                    Button { reader = DashboardReaderRoute(id: latest.id) } label: {
                        HStack(spacing: 20) {
                            mangaCover(latest, width: 85)
                            VStack(alignment: .leading, spacing: 9) {
                                Text(latest.lastReadAt == nil ? String(localized: "NEXT VOLUME") : String(localized: "PICK UP WHERE YOU LEFT OFF")).font(.caption.weight(.bold)).tracking(2).foregroundStyle(MangaHubStyle.accent)
                                Text(SeriesService.info(for: latest).seriesTitle).font(.title2.bold()).lineLimit(2)
                                Text("\(MangaHubLibrary.position(latest)) · Page \(latest.displayCurrentPage)/\(max(1, latest.pageCount))")
                                    .font(.callout).foregroundStyle(.secondary)
                                Label("Continue reading", systemImage: "arrow.right").font(.headline).foregroundStyle(MangaHubStyle.accent)
                            }
                            Spacer(minLength: 0)
                        }.padding(22).frame(maxWidth: .infinity, alignment: .leading)
                            .background(MangaHubStyle.surface, in: RoundedRectangle(cornerRadius: 18))
                    }.buttonStyle(.plain)
                }
                if libraryOnly || !books.isEmpty || !query.isEmpty {
                    HStack {
                        Text("My Series").font(.title2.bold())
                        Spacer()
                        Button("Batch edit", systemImage: "square.stack.3d.up.badge.a.fill") { showBatchEditor = true }
                            .foregroundStyle(MangaHubStyle.accent)
                            .disabled(books.isEmpty)
                        if !libraryOnly { Button("All series") { selection = .library }.foregroundStyle(MangaHubStyle.accent) }
                    }
                    Picker("Manga library view", selection: $libraryLayout) {
                        Label("Series", systemImage: "rectangle.stack").tag("series")
                        Label("Volume covers", systemImage: "square.grid.2x2").tag("volumes")
                    }.pickerStyle(.segmented)
                    seriesFilters
                    HStack {
                        Label("Sort", systemImage: "arrow.up.arrow.down").font(.callout).foregroundStyle(.secondary)
                        Spacer()
                        Menu {
                            Picker("Series sort", selection: $sortRaw) {
                                ForEach(MangaHubSeriesSort.allCases) { option in
                                    Text(option.label).tag(option.rawValue)
                                }
                            }
                        } label: {
                            Label(seriesSort.label, systemImage: "chevron.down").font(.callout.weight(.semibold))
                        }.foregroundStyle(MangaHubStyle.accent)
                        .accessibilityLabel(String(localized: "Series sort: \(seriesSort.label)"))
                    }
                    if !query.isEmpty {
                        HStack {
                            Text(libraryLayout == "volumes" ? String(localized: "\(visibleVolumes.count) files found") : String(localized: "\(visibleSeries.count) series found")).font(.callout).foregroundStyle(.secondary)
                            Spacer()
                            Button("Clear search", systemImage: "xmark.circle") { searchText = "" }
                                .foregroundStyle(MangaHubStyle.accent)
                        }
                    }
                    if seriesWithGaps > 0 {
                        Button { filter = .missingVolumes } label: {
                            HStack {
                                Label("\(seriesWithGaps) series have missing volumes", systemImage: "exclamationmark.triangle")
                                Spacer()
                                Text("View series").fontWeight(.semibold)
                            }.font(.callout).foregroundStyle(.orange).padding(16)
                                .background(Color.orange.opacity(0.08), in: RoundedRectangle(cornerRadius: 12))
                        }.buttonStyle(.plain)
                    }
                    if filter == .missingVolumes && !books.isEmpty {
                        Text("Only gaps between volume numbers in your library are shown; the total number of volumes in a series isn’t estimated.")
                            .font(.caption).foregroundStyle(.secondary)
                    }
                }
                if books.isEmpty && query.isEmpty {
                    VStack(alignment: .leading, spacing: 22) {
                        Label("Add your first manga series", systemImage: "books.vertical").font(.title2.bold())
                        Text("Add your volumes, bring your series together and start reading.")
                            .foregroundStyle(.secondary)
                        MangaHubGuideSteps()
                        Button { store.setPendingQuickAction(.importComics) } label: {
                            Label("Add manga files", systemImage: "plus")
                                .font(.headline).padding(.horizontal, 20).padding(.vertical, 13)
                                .foregroundStyle(MangaHubStyle.ink)
                                .background(MangaHubStyle.accent, in: RoundedRectangle(cornerRadius: 12))
                        }.buttonStyle(.plain)
                    }
                    .padding(26).frame(maxWidth: .infinity, alignment: .leading)
                    .background(MangaHubStyle.surface, in: RoundedRectangle(cornerRadius: 22))
                } else if visibleSeries.isEmpty || (libraryLayout == "volumes" && visibleVolumes.isEmpty) {
                    ContentUnavailableView {
                        Label(!query.isEmpty ? String(localized: "No series match your search") : (filter == .missingVolumes ? String(localized: "No missing volumes found") : String(localized: "No series on this shelf yet")), systemImage: "magnifyingglass")
                    } description: {
                        Text(!query.isEmpty ? String(localized: "Check the series name, file name or volume number. The selected filter also narrows the results.") : (filter == .missingVolumes ? String(localized: "No gaps were found between saved volume numbers.") : String(localized: "Choose the All filter to see your other series.")))
                    } actions: {
                        if !query.isEmpty { Button("Clear search") { searchText = "" } }
                        if filter != .all { Button("Search all series") { filter = .all } }
                    }
                } else if libraryLayout == "volumes" {
                    LazyVGrid(columns: [GridItem(.adaptive(minimum: 145), spacing: 20)], spacing: 22) {
                        ForEach(visibleVolumes) { book in
                            MangaHubVolumeTile(book: book, width: 128) { reader = DashboardReaderRoute(id: book.id) }
                        }
                    }
                } else {
                    LazyVGrid(columns: [GridItem(.adaptive(minimum: 300), spacing: 18)], spacing: 18) {
                        ForEach(visibleSeries) { item in
                            let volumes = SeriesService.books(in: item, from: books)
                            let missing = MangaHubLibrary.missingVolumes(in: volumes)
                            let progress = MangaHubLibrary.readingProgress(in: volumes)
                            Button { chosenSeries = item } label: {
                                VStack(alignment: .leading, spacing: 16) {
                                    HStack(alignment: .bottom, spacing: 12) {
                                        ForEach(Array(volumes.prefix(3))) { volume in mangaCover(volume, width: 72) }
                                        Spacer(minLength: 0)
                                    }.frame(height: 110, alignment: .bottom)
                                    Text(item.title).font(.title3.bold()).lineLimit(2).frame(height: 48, alignment: .top)
                                    Text("\(volumes.count) files · \(volumes.filter { $0.readingStatus == .completed }.count) completed")
                                        .font(.caption).foregroundStyle(.secondary)
                                    if !missing.isEmpty {
                                        Label(String(localized: "\(missing.count) missing volumes · ") + missing.prefix(3).map(String.init).joined(separator: ", ") + (missing.count > 3 ? "…" : ""), systemImage: "exclamationmark.triangle.fill")
                                            .font(.caption.weight(.semibold)).foregroundStyle(.orange).lineLimit(2)
                                    }
                                    VStack(alignment: .leading, spacing: 6) {
                                        ProgressView(value: progress).tint(MangaHubStyle.accent)
                                        Text("\(Int((progress * 100).rounded()))% read").font(.caption).foregroundStyle(.secondary)
                                    }
                                    HStack { Text("Open series"); Spacer(); Image(systemName: "arrow.up.right") }
                                        .font(.callout.weight(.semibold)).foregroundStyle(MangaHubStyle.accent)
                                }.padding(20).frame(maxWidth: .infinity, alignment: .leading)
                                    .background(MangaHubStyle.surface, in: RoundedRectangle(cornerRadius: 18))
                            }.buttonStyle(.plain).accessibilityLabel(String(localized: "\(item.title), \(volumes.count) files. ") + (missing.isEmpty ? "" : String(localized: "\(missing.count) missing volumes. ")) + String(localized: "\(Int((progress * 100).rounded()))% read. Open series"))
                        }
                    }
                }
                if !libraryOnly && query.isEmpty {
                    MangaHubActivityView()
                    MangaHubAchievementsView(compact: true, showAll: { selection = .achievements })
                }
                if !libraryOnly {
                    Label("For manga, you can choose right-to-left reading in the reader.", systemImage: "arrow.left.and.right")
                        .font(.callout).foregroundStyle(.secondary).padding(18)
                }
            }.padding(26)
        }
        .background(MangaHubStyle.ink)
        .tint(MangaHubStyle.accent)
        .sheet(isPresented: $showBatchEditor) { MangaBatchSeriesEditorView().environmentObject(store) }
        .sheet(item: $chosenSeries) { item in NavigationStack { MangaHubSeriesView(series: item, searchText: searchText).environmentObject(store) } }
        .fullScreenCover(item: $reader) { route in ReadingSessionHostView(initialBookID: route.id).environmentObject(store).preferredColorScheme(.dark) }
    }
    private var seriesFilters: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: 8) {
                ForEach(MangaHubSeriesFilter.allCases) { option in
                    Button { filter = option } label: {
                        Text(option.title).font(.callout.weight(.semibold)).fixedSize()
                            .padding(.horizontal, 16).padding(.vertical, 10)
                            .foregroundStyle(filter == option ? MangaHubStyle.ink : Color.white.opacity(0.8))
                            .background(filter == option ? MangaHubStyle.accent : MangaHubStyle.surface, in: Capsule())
                    }.buttonStyle(.plain)
                    .accessibilityAddTraits(filter == option ? .isSelected : [])
                    .accessibilityLabel(String(localized: "Series filter: \(option.title)"))
                }
            }
        }
    }
    private func mangaCover(_ book: ComicBook, width: CGFloat) -> some View {
        CachedCoverImage(url: store.coverURL(for: book), comicType: book.type, revision: book.coverRevision, maxPixelSize: 300)
            .frame(width: width, height: width * 1.48).clipShape(RoundedRectangle(cornerRadius: 7))
    }
}

private struct MangaHubDiscoveryCards: View {
    @Environment(\.horizontalSizeClass) private var sizeClass
    @State private var tip = 0
    @State private var recommendation = 0
    @State private var genre = String(localized: "All")
    private let tips = [
        String(localized: "When reading right to left, follow the right page first, then the left. You can check the edition’s direction in the reader."),
        String(localized: "To see a two-page spread together, try the two-page layout; on narrow screens a single page may be more comfortable."),
        String(localized: "Volume and chapter numbers are different. You can organize a series by naming its files like Volume 1 or Chapter 1."),
        String(localized: "Webtoon style scrolls long pages vertically. You can switch between Manga and Webtoon from the series screen."),
        String(localized: "The missing volume warning only finds gaps between numbers on your shelf; it doesn’t estimate the total number of published volumes."),
        String(localized: "If series details are detected incorrectly, you can fix a single file or several selected files at once."),
        String(localized: "The reading calendar only counts saved manga sessions. Short reads of a few minutes also count toward your streak."),
        String(localized: "Use page zoom for details, then return to the full page to follow the overall panel layout.")
    ]
    private struct Suggestion {
        let title: String; let author: String; let genre: String; let detail: String
    }
    private let catalog: [Suggestion] = [
        .init(title: "Witch Hat Atelier", author: "Kamome Shirahama", genre: String(localized: "Fantasy"), detail: String(localized: "A journey of discovery with an apprentice chasing her dream of learning magic.")),
        .init(title: "Yotsuba&!", author: "Kiyohiko Azuma", genre: String(localized: "Slice of life"), detail: String(localized: "For seeing everyday life’s small discoveries through a curious child’s eyes.")),
        .init(title: "Blue Period", author: "Tsubasa Yamaguchi", genre: String(localized: "Drama"), detail: String(localized: "About turning to art, learning a new skill and finding your own path.")),
        .init(title: "Haikyu!!", author: "Haruichi Furudate", genre: String(localized: "Sports"), detail: String(localized: "For readers looking for volleyball, teamwork and competitive energy.")),
        .init(title: "Silver Spoon", author: "Hiromu Arakawa", genre: String(localized: "Slice of life"), detail: String(localized: "A story about adjusting to a new life at an agricultural school and thinking about the future."))
    ]
    private var suggestions: [Suggestion] { catalog.filter { genre == String(localized: "All") || $0.genre == genre } }
    var body: some View {
        LazyVGrid(columns: Array(repeating: GridItem(.flexible(), spacing: 16), count: sizeClass == .compact ? 1 : 2), spacing: 16) {
            VStack(alignment: .leading, spacing: 14) {
                HStack {
                    Label("MANGA NOTES", systemImage: "lightbulb.fill").font(.caption.bold()).tracking(1)
                    Spacer()
                    Button { tip = (tip + 1) % tips.count } label: { Image(systemName: "shuffle") }
                        .accessibilityLabel("Show another manga tip")
                }.foregroundStyle(MangaHubStyle.accent)
                Text(tips[tip]).font(.callout).fixedSize(horizontal: false, vertical: true)
                Spacer(minLength: 0)
            }.padding(20).frame(maxWidth: .infinity, minHeight: 195, alignment: .topLeading)
                .background(MangaHubStyle.surface, in: RoundedRectangle(cornerRadius: 18))
            VStack(alignment: .leading, spacing: 10) {
                HStack {
                    Label("DISCOVERY PICK", systemImage: "sparkles").font(.caption.bold()).tracking(1)
                    Spacer()
                    Menu(genre) {
                        ForEach([String(localized: "All"), String(localized: "Fantasy"), String(localized: "Slice of life"), String(localized: "Drama"), String(localized: "Sports")], id: \.self) { value in
                            Button(value) { genre = value; recommendation = 0 }
                        }
                    }.accessibilityLabel(String(localized: "Suggestion genre: \(genre)"))
                    Button { recommendation = (recommendation + 1) % max(1, suggestions.count) } label: { Image(systemName: "shuffle") }
                        .disabled(suggestions.count <= 1).accessibilityLabel("Show another manga suggestion")
                }.foregroundStyle(MangaHubStyle.accent)
                let item = suggestions[recommendation % max(1, suggestions.count)]
                Text(item.title).font(.title3.bold())
                Text(item.author + " · " + item.genre).font(.caption).foregroundStyle(.secondary)
                Text(item.detail).font(.callout).fixedSize(horizontal: false, vertical: true)
            }.padding(20).frame(maxWidth: .infinity, minHeight: 195, alignment: .topLeading)
                .background(MangaHubStyle.surface, in: RoundedRectangle(cornerRadius: 18))
        }
    }
}

private struct MangaHubShelves: View {
    @EnvironmentObject var store: LibraryStore
    let open: (ComicBook) -> Void
    let showCollection: (DashboardSection) -> Void
    private var books: [ComicBook] { store.profileLibraryBooks }
    private var shelves: [(String, String, DashboardSection, [ComicBook])] {
        [
            (String(localized: "My reading desk"), "book.pages", .reading, store.profileBooks(with: .reading)),
            (String(localized: "Up next"), "bookmark", .toRead, queued),
            (String(localized: "Completed"), "checkmark.seal", .completed, store.profileBooks(with: .completed)),
            (String(localized: "My favorites"), "heart", .favorites, books.filter(\.favorite))
        ]
    }
    private var queued: [ComicBook] {
        MangaHubLibrary.series(in: books).flatMap { series in
            SeriesService.books(in: series, from: books).filter { $0.readingStatus == .toRead }
        }
    }
    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            Text("Your manga shelves").font(.title2.bold())
            LazyVGrid(columns: [GridItem(.adaptive(minimum: 285), spacing: 16)], spacing: 16) {
                ForEach(shelves, id: \.0) { shelf in
                    VStack(alignment: .leading, spacing: 14) {
                        Button { showCollection(shelf.2) } label: {
                            HStack {
                                Label(shelf.0, systemImage: shelf.1).font(.headline)
                                Spacer(); Text("\(shelf.3.count)").font(.caption.bold())
                                Image(systemName: "chevron.right").font(.caption)
                            }.foregroundStyle(MangaHubStyle.accent)
                        }.buttonStyle(.plain)
                        if shelf.3.isEmpty {
                            Text("This shelf is empty.").font(.callout).foregroundStyle(.secondary).frame(height: 125)
                        } else {
                            ScrollView(.horizontal, showsIndicators: false) {
                                HStack(alignment: .top, spacing: 10) {
                                    ForEach(Array(shelf.3.prefix(8))) { book in
                                        MangaHubVolumeTile(book: book, width: 76) { open(book) }
                                    }
                                }
                            }
                        }
                    }.padding(18).frame(maxWidth: .infinity, alignment: .topLeading)
                        .background(MangaHubStyle.surface, in: RoundedRectangle(cornerRadius: 18))
                }
            }
        }
    }
}

private struct MangaHubVolumeTile: View {
    @EnvironmentObject var store: LibraryStore
    let book: ComicBook
    var width: CGFloat = 120
    let open: () -> Void
    private var progress: Double { book.readingStatus == .completed ? 1 : MangaHubLibrary.readingProgress(in: [book]) }
    var body: some View {
        Button(action: open) {
            VStack(alignment: .leading, spacing: 7) {
                ZStack(alignment: .topTrailing) {
                    CachedCoverImage(url: store.coverURL(for: book), comicType: book.type, revision: book.coverRevision, maxPixelSize: 400)
                        .frame(width: width, height: width * 1.48).clipShape(RoundedRectangle(cornerRadius: 8))
                    if book.favorite { Image(systemName: "heart.fill").font(.caption).padding(5).background(.black.opacity(0.7), in: Circle()).padding(4) }
                }
                Text(SeriesService.info(for: book).seriesTitle).font(.caption.weight(.semibold)).lineLimit(2).frame(height: 32, alignment: .top)
                Text(MangaHubLibrary.position(book)).font(.caption2).foregroundStyle(.secondary).lineLimit(1)
                ProgressView(value: progress).tint(MangaHubStyle.accent)
                Text(book.fileAvailable ? String(localized: "\(Int((progress * 100).rounded()))% read") : String(localized: "File not found")).font(.caption2).foregroundStyle(.secondary)
            }.frame(width: width, alignment: .leading).contentShape(Rectangle())
        }.buttonStyle(.plain).disabled(!book.fileAvailable)
            .accessibilityLabel(book.fileAvailable ? String(localized: "\(book.title), \(Int((progress * 100).rounded())) percent, open to read") : String(localized: "\(book.title), \(Int((progress * 100).rounded())) percent, file not found"))
            .contextMenu {
                Button(book.favorite ? String(localized: "Remove from Favorites") : String(localized: "Add to Favorites"), systemImage: "heart") { store.toggleFavorite(id: book.id) }
                ForEach(ReadingStatus.allCases) { status in
                    Button(status.label(forBooks: true)) { store.setStatus(id: book.id, status: status) }
                }
            }
    }
}

private struct MangaHubRecentVolumes: View {
    @EnvironmentObject var store: LibraryStore
    let open: (ComicBook) -> Void
    let showAll: () -> Void
    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            HStack {
                Text("New on your shelf").font(.title2.bold()); Spacer()
                Button("See all", action: showAll).foregroundStyle(MangaHubStyle.accent)
            }
            ScrollView(.horizontal, showsIndicators: false) {
                HStack(alignment: .top, spacing: 18) {
                    ForEach(Array(store.profileRecentlyAdded.prefix(12))) { book in
                        MangaHubVolumeTile(book: book) { open(book) }
                    }
                }.padding(18)
            }.background(MangaHubStyle.surface, in: RoundedRectangle(cornerRadius: 18))
        }
    }
}

private struct MangaHubActivityView: View {
    @Environment(\.horizontalSizeClass) private var sizeClass
    @EnvironmentObject var store: LibraryStore
    var standalone = false
    private var snapshot: MangaReadingSnapshot {
        MangaReadingSnapshot(books: store.books, history: store.analytics.history, goal: store.analytics.mangaHub.dailyGoalPages)
    }
    var body: some View {
        let data = snapshot
        VStack(alignment: .leading, spacing: 16) {
            Text("Your manga reading rhythm").font(.title2.bold())
            HStack(spacing: 20) {
                Label("\(data.pages) pages", systemImage: "book.pages")
                Label("\(Int(data.seconds / 60)) min", systemImage: "clock")
                Label("\(data.currentStreak)-day streak", systemImage: "flame")
            }.font(.caption.weight(.semibold)).foregroundStyle(MangaHubStyle.accent)
                .frame(maxWidth: .infinity, alignment: .leading)
            LazyVGrid(columns: Array(repeating: GridItem(.flexible(), spacing: 16), count: sizeClass == .compact ? 1 : 2), spacing: 16) {
                goal(data)
                MangaHubCalendar(snapshot: data, goal: store.analytics.mangaHub.dailyGoalPages)
            }
        }
        .task(id: store.isBootstrapped) { if store.isBootstrapped { store.evaluateMangaAchievements() } }
    }
    private func goal(_ data: MangaReadingSnapshot) -> some View {
        let pages = data.daily[Calendar.current.startOfDay(for: .now)]?.pages ?? 0
        let target = store.analytics.mangaHub.dailyGoalPages
        return VStack(alignment: .leading, spacing: 18) {
            Label("Your daily manga goal", systemImage: "target").font(.headline)
            HStack(spacing: 22) {
                ZStack {
                    Circle().stroke(MangaHubStyle.accent.opacity(0.12), lineWidth: 9)
                    Circle().trim(from: 0, to: min(1, Double(pages) / Double(max(1, target))))
                        .stroke(MangaHubStyle.accent, style: StrokeStyle(lineWidth: 9, lineCap: .round)).rotationEffect(.degrees(-90))
                    VStack { Text("\(pages)").font(.title.bold()); Text("/ \(target) pages").font(.caption).foregroundStyle(.secondary) }
                }.frame(width: 110, height: 110)
                VStack(alignment: .leading, spacing: 8) {
                    Text(pages >= target ? String(localized: "Today’s goal complete!") : String(localized: "\(max(0, target - pages)) pages left today.")).font(.headline)
                    Text("Longest streak: \(data.longestStreak) days").font(.caption).foregroundStyle(.secondary)
                    Text("\(data.activeDays) active reading days").font(.caption).foregroundStyle(.secondary)
                }
            }
            Stepper("Goal: \(target) pages", value: Binding(get: { target }, set: { store.setMangaDailyGoal($0) }), in: 1...1000, step: 5)
            Text("Only manga sessions count. The calendar updates when you close a session.")
                .font(.caption).foregroundStyle(.secondary)
            Spacer(minLength: 0)
        }.padding(22).frame(maxWidth: .infinity, minHeight: 340, alignment: .topLeading)
            .background(MangaHubStyle.surface, in: RoundedRectangle(cornerRadius: 18))
    }
}

private struct MangaHubCalendar: View {
    let snapshot: MangaReadingSnapshot
    let goal: Int
    @State private var month = Date.now
    @State private var selectedDay = Date.now
    private var calendar: Calendar {
        var value = Calendar(identifier: .gregorian); value.firstWeekday = 2; return value
    }
    private var days: [Date] {
        guard let range = calendar.range(of: .day, in: .month, for: month), let start = calendar.dateInterval(of: .month, for: month)?.start else { return [] }
        return range.compactMap { calendar.date(byAdding: .day, value: $0 - 1, to: start) }
    }
    private var offset: Int { days.first.map { (calendar.component(.weekday, from: $0) + 5) % 7 } ?? 0 }
    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                Button { changeMonth(-1) } label: { Image(systemName: "chevron.left") }.accessibilityLabel("Previous month")
                Spacer()
                Text(month.formatted(.dateTime.month(.wide).year().locale(Locale.current))).font(.headline)
                Spacer()
                Button { changeMonth(1) } label: { Image(systemName: "chevron.right") }.accessibilityLabel("Next month")
            }.foregroundStyle(MangaHubStyle.accent)
            LazyVGrid(columns: Array(repeating: GridItem(.flexible(), spacing: 5), count: 7), spacing: 5) {
                ForEach([String(localized: "Mon"), String(localized: "Tue"), String(localized: "Wed"), String(localized: "Thu"), String(localized: "Fri"), String(localized: "Sat"), String(localized: "Sun")], id: \.self) { Text($0).font(.caption2).foregroundStyle(.secondary) }
                ForEach(0..<offset, id: \.self) { _ in Color.clear.frame(height: 29) }
                ForEach(days, id: \.self) { day in
                    let stat = snapshot.daily[calendar.startOfDay(for: day)] ?? DailyReadingStat()
                    Button { selectedDay = day } label: {
                        Text("\(calendar.component(.day, from: day))").font(.caption.weight(.semibold))
                            .frame(maxWidth: .infinity).frame(height: 29)
                            .foregroundStyle(.primary)
                            .background(MangaHubStyle.accent.opacity(stat.pages > 0 || stat.seconds > 0 ? min(0.65, 0.18 + Double(stat.pages) / Double(max(1, goal)) * 0.4) : 0.04), in: RoundedRectangle(cornerRadius: 6))
                            .overlay { RoundedRectangle(cornerRadius: 6).strokeBorder(calendar.isDate(day, inSameDayAs: selectedDay) ? MangaHubStyle.accent : .clear, lineWidth: 1.5) }
                    }.buttonStyle(.plain)
                        .accessibilityLabel(day.formatted(.dateTime.day().month().year()) + String(localized: ", \(stat.pages) manga pages, \(Int(stat.seconds / 60)) minutes"))
                }
            }
            let stat = snapshot.daily[calendar.startOfDay(for: selectedDay)] ?? DailyReadingStat()
            Text(selectedDay.formatted(.dateTime.day().month(.wide).locale(Locale.current)) + String(localized: ": \(stat.pages) pages · \(Int(stat.seconds / 60)) min · \(snapshot.sessionsByDay[calendar.startOfDay(for: selectedDay)] ?? 0) sessions"))
                .font(.caption).foregroundStyle(.secondary)
            HStack {
                Text("Less").font(.caption2)
                ForEach([0.08, 0.25, 0.45, 0.65], id: \.self) { opacity in RoundedRectangle(cornerRadius: 3).fill(MangaHubStyle.accent.opacity(opacity)).frame(width: 16, height: 10) }
                Text("More").font(.caption2)
                Spacer()
                Button("Today") { month = .now; selectedDay = .now }.font(.caption.weight(.semibold))
            }.foregroundStyle(.secondary)
        }.padding(22).frame(maxWidth: .infinity, minHeight: 340, alignment: .topLeading)
            .background(MangaHubStyle.surface, in: RoundedRectangle(cornerRadius: 18))
    }
    private func changeMonth(_ amount: Int) {
        if let first = calendar.dateInterval(of: .month, for: month)?.start,
           let next = calendar.date(byAdding: .month, value: amount, to: first) { month = next; selectedDay = next }
    }
}

private struct MangaHubAchievementsView: View {
    @Environment(\.horizontalSizeClass) private var sizeClass
    @EnvironmentObject var store: LibraryStore
    var compact = false
    var showAll: (() -> Void)? = nil
    var body: some View {
        let data = MangaReadingSnapshot(books: store.books, history: store.analytics.history, goal: store.analytics.mangaHub.dailyGoalPages)
        let unlocked = store.analytics.mangaHub.unlockedAt
        VStack(alignment: .leading, spacing: 16) {
            HStack {
                Text("Your manga badges").font(.title2.bold()); Spacer()
                Text("\(MangaBadge.all.filter { unlocked[$0.id] != nil }.count)/\(MangaBadge.all.count)").foregroundStyle(MangaHubStyle.accent)
                if let showAll { Button("See all", action: showAll).foregroundStyle(MangaHubStyle.accent) }
            }
            LazyVGrid(columns: compact ? Array(repeating: GridItem(.flexible(), spacing: 14), count: sizeClass == .compact ? 2 : 4) : [GridItem(.adaptive(minimum: 240), spacing: 14)], spacing: 14) {
                ForEach(Array(MangaBadge.all.prefix(compact ? 4 : MangaBadge.all.count))) { badge in
                    let earned = unlocked[badge.id] != nil
                    let value = min(badge.target, badge.value(in: data))
                    VStack(alignment: .leading, spacing: 10) {
                        HStack {
                            Image(systemName: badge.symbol).font(.title2).foregroundStyle(earned ? MangaHubStyle.accent : .secondary)
                            Spacer()
                            Image(systemName: earned ? "checkmark.seal.fill" : "lock.fill").foregroundStyle(earned ? MangaHubStyle.accent : .secondary)
                        }
                        Text(badge.title).font(.headline)
                        Text(badge.detail).font(.caption).foregroundStyle(.secondary).fixedSize(horizontal: false, vertical: true)
                        ProgressView(value: earned ? 1 : Double(value) / Double(badge.target)).tint(MangaHubStyle.accent)
                        Text(earned ? String(localized: "Earned") : "\(value) / \(badge.target)").font(.caption2).foregroundStyle(.secondary)
                    }.padding(18).frame(maxWidth: .infinity, minHeight: 165, alignment: .topLeading)
                        .background(MangaHubStyle.surface, in: RoundedRectangle(cornerRadius: 16))
                }
            }
        }.task { store.evaluateMangaAchievements() }
    }
}

private struct MangaHubStatisticsScreen: View {
    var achievementsOnly = false
    var body: some View {
        ScrollView {
            VStack(spacing: 24) {
                if !achievementsOnly { MangaHubActivityView(standalone: true) }
                MangaHubAchievementsView()
            }.padding(26)
        }.background(MangaHubStyle.ink).navigationTitle(achievementsOnly ? String(localized: "Manga Achievements") : String(localized: "Manga Statistics"))
    }
}

private struct MangaHubSeriesView: View {
    @EnvironmentObject var store: LibraryStore
    @Environment(\.dismiss) private var dismiss
    let series: ComicSeries
    var searchText = ""
    @State private var reader: DashboardReaderRoute?
    @State private var editingBook: ComicBook?
    private var resolvedSeries: ComicSeries {
        guard let anchor = series.bookIDs.first else { return series }
        return SeriesService.series(containing: anchor, in: store.profileLibraryBooks) ?? series
    }
    private var volumes: [ComicBook] { SeriesService.books(in: resolvedSeries, from: store.profileLibraryBooks) }
    var body: some View {
        VStack(spacing: 0) {
            HStack {
                VStack(alignment: .leading, spacing: 5) {
                    Text(resolvedSeries.title).font(.title2.bold())
                    Text("\(volumes.count) files · By volume order").font(.caption).foregroundStyle(.secondary)
                }
                Spacer()
                Button("Close", systemImage: "xmark") { dismiss() }.labelStyle(.iconOnly)
            }.padding(24)
            if let next = MangaHubLibrary.resume(in: volumes) {
                Button { reader = DashboardReaderRoute(id: next.id) } label: {
                    HStack { Image(systemName: "book.pages"); Text(next.lastReadAt == nil ? String(localized: "Start reading") : String(localized: "Pick up where you left off")); Spacer(); Text(MangaHubLibrary.position(next)).lineLimit(1) }
                        .font(.headline).padding(18).background(MangaHubStyle.accent.opacity(0.12), in: RoundedRectangle(cornerRadius: 12))
                }.buttonStyle(.plain).foregroundStyle(MangaHubStyle.accent).padding(.horizontal, 24).padding(.bottom, 14)
            }
            HStack {
                Menu("Series reading style", systemImage: "book.pages") {
                    ForEach(MangaReadingStyle.allCases) { style in
                        Button(style == .paged ? String(localized: "Manga · Right to left") : String(localized: "Webtoon · Vertical scrolling")) {
                            if let first = volumes.first { store.applyMangaReadingStyle(style, toSeriesContaining: first.id) }
                        }
                    }
                }
                Spacer()
                if let first = volumes.first { Text(store.readerSettings(for: first.id).mangaReadingStyle.localizedName).font(.caption).foregroundStyle(.secondary) }
            }.padding(.horizontal, 24).padding(.bottom, 10)
            let missing = MangaHubLibrary.missingVolumes(in: volumes)
            if !missing.isEmpty {
                Label(String(localized: "Missing volumes in your library: ") + missing.prefix(20).map(String.init).joined(separator: ", ") + (missing.count > 20 ? "…" : ""), systemImage: "exclamationmark.triangle")
                    .font(.caption).foregroundStyle(.orange).padding(.horizontal, 24).padding(.bottom, 10)
            }
            ScrollView {
                LazyVStack(spacing: 10) {
                    ForEach(volumes) { book in
                        HStack(spacing: 14) {
                            Button { reader = DashboardReaderRoute(id: book.id) } label: {
                                HStack(spacing: 14) {
                                    CachedCoverImage(url: store.coverURL(for: book), comicType: book.type, revision: book.coverRevision, maxPixelSize: 240)
                                        .frame(width: 50, height: 74).clipShape(RoundedRectangle(cornerRadius: 5))
                                    VStack(alignment: .leading, spacing: 6) {
                                        Text(MangaHubLibrary.position(book)).font(.headline)
                                        Text(book.title).font(.caption).foregroundStyle(.secondary).lineLimit(2)
                                        if !MangaHubSearchQuery(searchText).isEmpty && MangaHubSearchQuery(searchText).matches(book) {
                                            Label("Matches search", systemImage: "magnifyingglass").font(.caption2).foregroundStyle(MangaHubStyle.accent)
                                        }
                                        Text(book.fileAvailable ? book.readingStatus.label(forBooks: true) : String(localized: "File not found")).font(.caption).foregroundStyle(.secondary)
                                    }
                                    Spacer()
                                    Image(systemName: "chevron.right").foregroundStyle(MangaHubStyle.accent)
                                }.contentShape(Rectangle())
                            }.buttonStyle(.plain).disabled(!book.fileAvailable)
                            Button { editingBook = book } label: { Image(systemName: "pencil").padding(8) }.help("Edit series and volume details")
                            NavigationLink { BookDetailView(bookID: book.id) } label: { Image(systemName: "info.circle").padding(8) }.help("File info")
                        }.padding(14).background(MangaHubStyle.surface, in: RoundedRectangle(cornerRadius: 12))
                    }
                }.padding(24)
            }
        }
        .sheet(item: $editingBook) { book in MangaSeriesEditorView(bookID: book.id).environmentObject(store) }
        .background(MangaHubStyle.ink).tint(MangaHubStyle.accent).preferredColorScheme(.dark)
        .fullScreenCover(item: $reader) { route in ReadingSessionHostView(initialBookID: route.id).environmentObject(store).preferredColorScheme(.dark) }
        #if targetEnvironment(macCatalyst)
        .frame(minWidth: 620, idealWidth: 720, minHeight: 620)
        #endif
    }
}

private struct BookHubHomeView: View {
    @State private var selectedShelf: BookShelfGroup?
    @State private var selectedReview: BookMetadataReviewField?
    @EnvironmentObject var store: LibraryStore
    @Binding var selection: DashboardSection
    @State private var activeReader: DashboardReaderRoute?
    private let amber = Color(red: 0.88, green: 0.65, blue: 0.36)

    var body: some View {
        let books = store.profileLibraryBooks
        let recent = Array(books.sorted { $0.addedAt > $1.addedAt }.prefix(12))
        ScrollView {
            LazyVStack(alignment: .leading, spacing: 24) {
                ViewThatFits(in: .horizontal) {
                    HStack(spacing: 28) {
                        welcomeMessage(books: books).frame(maxWidth: .infinity, alignment: .leading)
                        if let book = lastReadBook(in: books) { lastReadCard(book).frame(width: 340) }
                    }
                    VStack(alignment: .leading, spacing: 20) {
                        welcomeMessage(books: books)
                        if let book = lastReadBook(in: books) { lastReadCard(book) }
                    }
                }
                .padding(28).frame(maxWidth: .infinity, alignment: .leading)
                .background(LinearGradient(colors: [Color(red: 0.29, green: 0.18, blue: 0.10), Color(red: 0.17, green: 0.105, blue: 0.06)], startPoint: .topLeading, endPoint: .bottomTrailing), in: RoundedRectangle(cornerRadius: 18))
                homeBookshelves(books: books)
                BookHubGoalCard()
                Button("Edit my goals") { selection = .bookGoals }
                if books.isEmpty {
                    ContentUnavailableView("Create your first shelf", systemImage: "books.vertical", description: Text("Use Import to add your first book to your shelf."))
                }
                authorShelves(books: books)
                shelf(String(localized: "Recently added to your shelf"), books: recent, section: .recentAdded)
                metadataShelves(String(localized: "By publisher"), groups: BookShelfGroup.groups(in: books, byAuthors: false), icon: "building.2.fill")
                if !books.isEmpty { metadataReview(books: books) }
                HStack {
                    Label("Your library is with you, even offline", systemImage: "internaldrive")
                    Spacer()
                    Button("All books") { selection = .library }
                }
                .font(.callout).foregroundStyle(amber).padding(18)
            }
            .padding(24)
        }
        .sheet(item: $selectedShelf) { group in
            VStack(spacing: 0) {
                HStack {
                    Spacer()
                    Button("Close") { selectedShelf = nil }
                }.padding()
                DashboardBookCollectionView(title: group.title, books: store.profileLibraryBooks.filter { group.bookIDs.contains($0.id) })
            }.bookHubSurface()
            #if targetEnvironment(macCatalyst)
            .frame(minWidth: 600, minHeight: 620)
            #endif
        }
        .sheet(item: $selectedReview) { field in
            VStack(spacing: 0) {
                HStack {
                    Spacer()
                    Button("Close") { selectedReview = nil }
                }.padding()
                DashboardBookCollectionView(title: field.title, books: store.profileLibraryBooks.filter { field.needsReview($0) }, emptyMessage: String(localized: "No books to review for this field."))
            }.bookHubSurface()
            #if targetEnvironment(macCatalyst)
            .frame(minWidth: 600, minHeight: 620)
            #endif
        }
        .fullScreenCover(item: $activeReader) { route in
            ReadingSessionHostView(initialBookID: route.id)
                .environmentObject(store).preferredColorScheme(.dark)
        }
    }

    private func lastReadBook(in books: [ComicBook]) -> ComicBook? {
        books.filter { $0.lastReadAt != nil }
            .max { ($0.lastReadAt ?? .distantPast) < ($1.lastReadAt ?? .distantPast) }
    }

    private func welcomeMessage(books: [ComicBook]) -> some View {
        VStack(alignment: .leading, spacing: 10) {
            Label("BOOK HUB", systemImage: "books.vertical.fill")
                .font(.caption.weight(.semibold)).tracking(3).foregroundStyle(amber)
            Text("Welcome to your library")
                .font(.system(.largeTitle, design: .serif, weight: .semibold))
            Text("Choose a book and pick up where you left off.")
                .foregroundStyle(.secondary)
            HStack(spacing: 24) {
                Label("\(books.count) books", systemImage: "books.vertical")
                Label("\(books.filter { $0.readingStatus == .reading }.count) reading", systemImage: "book.pages")
                Label("\(books.filter { $0.readingStatus == .completed }.count) completed", systemImage: "checkmark.circle")
            }
            .font(.callout).foregroundStyle(amber).padding(.top, 8)
        }
    }

    private func lastReadCard(_ book: ComicBook) -> some View {
        Button { activeReader = DashboardReaderRoute(id: book.id) } label: {
            HStack(spacing: 16) {
                CachedCoverImage(url: store.coverURL(for: book), comicType: book.type,
                                 revision: book.coverRevision, maxPixelSize: 300)
                    .frame(width: 82, height: 124)
                    .clipShape(RoundedRectangle(cornerRadius: 5))
                    .shadow(color: .black.opacity(0.35), radius: 5, y: 3)
                VStack(alignment: .leading, spacing: 8) {
                    Text("LAST READ").font(.caption2.weight(.semibold)).tracking(2).foregroundStyle(amber)
                    Text(book.title).font(.system(.headline, design: .serif)).lineLimit(2)
                    Text("Pick up where you left off").font(.caption).foregroundStyle(.secondary)
                    Label("Open book", systemImage: "book.pages").font(.callout.weight(.semibold)).foregroundStyle(amber)
                }
                Spacer(minLength: 0)
                Image(systemName: "chevron.right").foregroundStyle(amber)
            }
            .padding(16).frame(maxWidth: .infinity, alignment: .leading)
            .background(.black.opacity(0.18), in: RoundedRectangle(cornerRadius: 14))
            .overlay(RoundedRectangle(cornerRadius: 14).stroke(amber.opacity(0.22)))
            .contentShape(RoundedRectangle(cornerRadius: 14))
        }
        .buttonStyle(.plain)
        .accessibilityLabel("Last read: \(book.title). Open where you left off")
    }

    private func metadataReview(books: [ComicBook]) -> some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Review book details").font(.system(.title2, design: .serif, weight: .semibold))
            Text("These fields are optional. Open a list to edit book details.")
                .font(.caption).foregroundStyle(.secondary)
            ForEach(BookMetadataReviewField.allCases) { field in
                let count = books.filter { field.needsReview($0) }.count
                Button { selectedReview = field } label: {
                    HStack {
                        Text(field.title)
                        Spacer()
                        Text("\(count) books").monospacedDigit()
                        Image(systemName: "chevron.right")
                    }.padding(12).background(amber.opacity(0.08), in: RoundedRectangle(cornerRadius: 10))
                }.buttonStyle(.plain).disabled(count == 0)
            }
        }.padding(20).background(.white.opacity(0.025), in: RoundedRectangle(cornerRadius: 16))
    }

    private func homeBookshelves(books: [ComicBook]) -> some View {
        let shelves: [(String, String, [ComicBook])] = [
            (String(localized: "Reading"), "book.pages", books.filter { $0.readingStatus == .reading }),
            (String(localized: "To Read"), "bookmark", books.filter { $0.readingStatus == .toRead }),
            (String(localized: "Completed"), "checkmark.circle", books.filter { $0.readingStatus == .completed }),
            (String(localized: "Favorites"), "star", books.filter { $0.favorite })
        ]
        return VStack(alignment: .leading, spacing: 16) {
            HStack {
                Text("My Shelves").font(.system(.title2, design: .serif, weight: .semibold))
                Spacer()
                Button("All shelves") { selection = .bookShelves }.foregroundStyle(amber)
            }
            LazyVGrid(columns: [GridItem(.flexible(), spacing: 18), GridItem(.flexible(), spacing: 18)], spacing: 18) {
                ForEach(shelves, id: \.0) { item in
                    Button {
                        selectedShelf = BookShelfGroup(id: "status-" + item.0, title: item.0, bookIDs: Set(item.2.map(\.id)))
                    } label: {
                        BookHubShelfPanel(title: item.0, icon: item.1, books: item.2, spacious: true)
                    }.buttonStyle(.plain)
                }
            }
        }
    }

    private func authorShelves(books: [ComicBook]) -> some View {
        let groups = BookShelfGroup.groups(in: books, byAuthors: true)
        return VStack(alignment: .leading, spacing: 16) {
            Text("Authors").font(.system(.title2, design: .serif, weight: .semibold))
            if groups.isEmpty {
                Text("Authors appear here when you add them to your books.").foregroundStyle(.secondary)
            } else {
                ScrollView(.horizontal, showsIndicators: false) {
                    LazyHStack(alignment: .top, spacing: 26) {
                        ForEach(groups) { group in
                            Button { selectedShelf = group } label: {
                                VStack(spacing: 12) {
                                    BookHubAuthorAvatar(name: group.title, size: 88)
                                    Text(group.title).font(.system(.callout, design: .serif, weight: .semibold))
                                        .multilineTextAlignment(.center).lineLimit(2).minimumScaleFactor(0.85)
                                        .frame(width: 134, height: 44, alignment: .top).fixedSize(horizontal: false, vertical: true)
                                    Text("\(group.bookIDs.count) books").font(.caption).foregroundStyle(.secondary)
                                }.frame(width: 134).padding(.vertical, 8)
                            }.buttonStyle(.plain)
                            .accessibilityLabel("\(group.title), \(group.bookIDs.count) books")
                        }
                    }.padding(.horizontal, 4)
                }
            }
        }.padding(22)
        .background(Color(red: 0.13, green: 0.10, blue: 0.075), in: RoundedRectangle(cornerRadius: 18))
        .overlay(RoundedRectangle(cornerRadius: 18).stroke(amber.opacity(0.13)))
    }

    private func metadataShelves(_ title: String, groups: [BookShelfGroup], icon: String) -> some View {
        VStack(alignment: .leading, spacing: 12) {
            Text(title).font(.system(.title2, design: .serif, weight: .semibold))
            if groups.isEmpty {
                Text("Shelves appear here when you add this field to your book details.").foregroundStyle(.secondary)
            } else {
                ScrollView(.horizontal) {
                    LazyHStack(spacing: 12) {
                        ForEach(groups) { group in
                            Button { selectedShelf = group } label: {
                                VStack(alignment: .leading, spacing: 8) {
                                    Label(group.title, systemImage: icon).lineLimit(2)
                                    Text("\(group.bookIDs.count) books").font(.caption).foregroundStyle(.secondary)
                                }
                                .frame(width: 190, alignment: .leading).padding(16)
                                .background(amber.opacity(0.10), in: RoundedRectangle(cornerRadius: 12))
                            }.buttonStyle(.plain)
                        }
                    }
                }
            }
        }
    }

    private func shelf(_ title: String, books: [ComicBook], section: DashboardSection) -> some View {
        VStack(alignment: .leading, spacing: 14) {
            HStack {
                Text(title).font(.system(.title2, design: .serif, weight: .semibold))
                Spacer()
                Button("See all") { selection = section }.foregroundStyle(amber)
            }
            if books.isEmpty {
                Text("This shelf is empty.").foregroundStyle(.secondary).padding(.vertical, 20)
            } else {
                ScrollView(.horizontal) {
                    LazyHStack(alignment: .top, spacing: 20) {
                        ForEach(books) { book in
                            DashboardComicCard(book: book, width: 150, showProgress: true) { book in
                                activeReader = DashboardReaderRoute(id: book.id)
                            }
                        }
                    }
                    .padding(.vertical, 8)
                }
            }
            RoundedRectangle(cornerRadius: 3)
                .fill(LinearGradient(colors: [Color(red: 0.43, green: 0.27, blue: 0.14), Color(red: 0.23, green: 0.13, blue: 0.065)], startPoint: .top, endPoint: .bottom))
                .frame(height: 10).shadow(color: .black.opacity(0.3), radius: 4, y: 4)
        }
        .padding(20).background(.white.opacity(0.025), in: RoundedRectangle(cornerRadius: 16))
    }
}

// MARK: - Summary Strip

private struct ReadingSummaryStrip: View {
    @EnvironmentObject var store: LibraryStore
    @Environment(\.panelAccentColor) private var accentColor

    @State private var totalPagesRead = 0
    @State private var totalSeconds: TimeInterval = 0
    @State private var weekSeconds: TimeInterval = 0
    @State private var overallProgress: Double = 0

    private var refreshKey: String {
        let pageSignature = store.libraryBooks.reduce(0) { partial, book in
            partial &+ (book.currentPage &* 31) &+ book.pageCount
        }
        return "\(store.analytics.history.count)|\(store.libraryBooks.count)|\(pageSignature)"
    }

    var body: some View {
        DashboardPanel(title: String(localized: "READING STATISTICS")) {
            ViewThatFits(in: .horizontal) {
                HStack(spacing: 10) {
                    StatTile(icon: "books.vertical.fill", value: "\(store.libraryBooks.count)", label: String(localized: "Total Comics"), footnote: String(localized: "in your collection"), tint: accentColor)
                    StatTile(icon: "book.pages.fill", value: formatNumber(totalPagesRead), label: String(localized: "Pages Read"), footnote: String(localized: "total"), tint: .green)
                    StatTile(icon: "clock.fill", value: shortDuration(totalSeconds), label: String(localized: "Reading Time"), footnote: String(localized: "total"), tint: .purple)
                    StatTile(icon: "calendar", value: shortDuration(weekSeconds), label: String(localized: "This Week"), footnote: String(localized: "reading time"), tint: .orange)
                    OverallProgressTile(progress: overallProgress)
                }
                LazyVGrid(columns: [GridItem(.adaptive(minimum: 170), spacing: 10)], spacing: 10) {
                    StatTile(icon: "books.vertical.fill", value: "\(store.libraryBooks.count)", label: String(localized: "Total Comics"), footnote: String(localized: "in your collection"), tint: accentColor)
                    StatTile(icon: "book.pages.fill", value: formatNumber(totalPagesRead), label: String(localized: "Pages Read"), footnote: String(localized: "total"), tint: .green)
                    StatTile(icon: "clock.fill", value: shortDuration(totalSeconds), label: String(localized: "Reading Time"), footnote: String(localized: "total"), tint: .purple)
                    StatTile(icon: "calendar", value: shortDuration(weekSeconds), label: String(localized: "This Week"), footnote: String(localized: "reading time"), tint: .orange)
                    OverallProgressTile(progress: overallProgress)
                }
            }
        }
        .task(id: refreshKey) {
            await refresh()
        }
    }

    @MainActor
    private func refresh() async {
        let history = store.analytics.history
        let books = store.libraryBooks

        let summary = await Task.detached(priority: .utility) {
            let pages = history.reduce(0) { $0 + $1.pagesRead }
            let seconds = history.reduce(0.0) { $0 + $1.seconds }

            let calendar = Calendar.current
            let start = calendar.dateInterval(of: .weekOfYear, for: .now)?.start ?? .now
            let week = history.reduce(0.0) { partial, entry in
                partial + (entry.date >= start ? entry.seconds : 0)
            }

            let total = books.reduce(0) { $0 + max(0, $1.pageCount) }
            let current = books.reduce(0) { partial, book in
                partial + Int((book.displayProgress * Double(max(0, book.pageCount))).rounded())
            }
            let progress = total == 0 ? 0 : min(1, Double(current) / Double(total))
            return (pages, seconds, week, progress)
        }.value

        guard !Task.isCancelled else { return }
        totalPagesRead = summary.0
        totalSeconds = summary.1
        weekSeconds = summary.2
        overallProgress = summary.3
    }
}
private struct StatTile: View {
    let icon: String
    let value: String
    let label: String
    let footnote: String
    let tint: Color

    var body: some View {
        HStack(spacing: 11) {
            ZStack {
                RoundedRectangle(cornerRadius: 11).fill(tint.opacity(0.15))
                Image(systemName: icon).foregroundStyle(tint).font(.title3)
            }
            .frame(width: 43, height: 43)

            VStack(alignment: .leading, spacing: 1) {
                Text(label).font(.caption).foregroundStyle(.secondary).lineLimit(1)
                Text(value).font(.title3.bold()).lineLimit(1).minimumScaleFactor(0.75)
                Text(footnote).font(.caption2).foregroundStyle(.tertiary)
            }
        }
        .padding(12)
        .frame(maxWidth: .infinity, minHeight: 82, alignment: .leading)
        .background(.white.opacity(0.04), in: RoundedRectangle(cornerRadius: 12))
    }
}

private struct OverallProgressTile: View {
    @Environment(\.panelAccentColor) private var accentColor
    let progress: Double

    var body: some View {
        HStack(spacing: 12) {
            ZStack {
                Circle().stroke(.white.opacity(0.08), lineWidth: 8)
                Circle().trim(from: 0, to: progress)
                    .stroke(accentColor, style: StrokeStyle(lineWidth: 8, lineCap: .round))
                    .rotationEffect(.degrees(-90))
            }
            .frame(width: 56, height: 56)

            VStack(alignment: .leading, spacing: 1) {
                Text("Overall Progress").font(.caption).foregroundStyle(.secondary)
                Text("\(Int((progress * 100).rounded()))%").font(.title2.bold())
                Text("of your collection").font(.caption2).foregroundStyle(.tertiary)
            }
        }
        .padding(12)
        .frame(maxWidth: .infinity, minHeight: 82, alignment: .leading)
        .background(.white.opacity(0.04), in: RoundedRectangle(cornerRadius: 12))
    }
}

// MARK: - Comic panels

private struct ContinueReadingRow: View {
    let books: [ComicBook]
    let onOpen: (ComicBook) -> Void

    var body: some View {
        if books.isEmpty {
            EmptyDashboardMessage(icon: "book.pages", text: String(localized: "You’re not reading any comics yet."))
                .frame(height: 300)
        } else {
            ScrollView(.horizontal, showsIndicators: false) {
                HStack(alignment: .top, spacing: 14) {
                    ForEach(books) { book in
                        DashboardComicCard(book: book, width: 150, showProgress: true, onOpen: onOpen)
                    }
                }
            }
            .frame(minHeight: 300)
        }
    }
}

private struct RecentlyAddedGrid: View {
    let books: [ComicBook]
    let onOpen: (ComicBook) -> Void
    private let columns = [GridItem(.adaptive(minimum: 92), spacing: 12)]

    var body: some View {
        if books.isEmpty {
            EmptyDashboardMessage(icon: "plus.circle", text: String(localized: "No newly added comics."))
                .frame(height: 300)
        } else {
            LazyVGrid(columns: columns, alignment: .leading, spacing: 16) {
                ForEach(books) { book in
                    DashboardMiniComicCard(book: book, onOpen: onOpen)
                }
            }
            .frame(minHeight: 300, alignment: .top)
        }
    }
}

private struct DashboardComicCard: View {
    @EnvironmentObject var store: LibraryStore
    @Environment(\.panelAccentColor) private var accentColor
    @State private var hovered = false
    @State private var showQuickPreview = false

    let book: ComicBook
    let width: CGFloat
    let showProgress: Bool
    var onOpen: ((ComicBook) -> Void)? = nil
    var standsOnShelf = false

    var body: some View {
        Group {
            if let onOpen {
                Button {
                    onOpen(book)
                } label: {
                    cardContent
                }
            } else {
                NavigationLink {
                    BookDetailView(bookID: book.id)
                } label: {
                    cardContent
                }
            }
        }
        .buttonStyle(.plain)
        .contextMenu {
            Button {
                store.toggleFavorite(id: book.id)
            } label: {
                Label(
                    book.favorite ? String(localized: "Remove Favorite") : String(localized: "Add Favorite"),
                    systemImage: book.favorite ? "heart.slash" : "heart"
                )
            }

            Button {
                showQuickPreview = true
            } label: {
                Label("Quick Preview", systemImage: "eye")
            }

            Menu("Content Type") {
                ForEach(ComicPortContentKind.allCases) { kind in
                    Button {
                        store.setContentKind(
                            id: book.id,
                            kind: kind
                        )
                    } label: {
                        HStack {
                            Label(
                                kind.localizedName,
                                systemImage: kind.systemImage
                            )

                            if book.contentKind == kind {
                                Image(systemName: "checkmark")
                            }
                        }
                    }
                }
            }

            Menu("Reading Status") {
                ForEach(ReadingStatus.allCases) { status in
                    Button {
                        store.setStatus(id: book.id, status: status)
                    } label: {
                        Label(status.localizedName, systemImage: status.systemImage)
                    }
                }
            }
        }
        #if targetEnvironment(macCatalyst)
        .onHover { value in
            withAnimation(.easeOut(duration: 0.12)) {
                hovered = value
            }
        }
        #endif
        .sheet(isPresented: $showQuickPreview) {
            ComicQuickPreviewView(bookID: book.id)
                .environmentObject(store)
        }
    }

    private var cardContent: some View {
        VStack(alignment: .leading, spacing: 7) {
            DashboardCover(book: book)
                .frame(width: width, height: width * 1.48)
                .clipShape(RoundedRectangle(cornerRadius: 10))

            if standsOnShelf { Color.clear.frame(height: 16) }

            Text(book.title)
                .font(.subheadline.bold())
                .foregroundStyle(.white)
                .lineLimit(2)
                .frame(width: width, alignment: .leading)

            if book.contentKind == .book, let authors = book.bookMetadata?.authors, !authors.isEmpty {
                Text(authors.joined(separator: ", "))
                    .font(.caption).foregroundStyle(.secondary).lineLimit(1)
                    .frame(width: width, alignment: .leading)
            }

            if showProgress {
                Text("\(book.displayProgressPercent)% read")
                    .font(.caption2)
                    .foregroundStyle(.secondary)
                ProgressView(value: book.displayProgress)
                    .tint(accentColor)
                    .frame(width: width)
            }
        }
        #if targetEnvironment(macCatalyst)
        .scaleEffect(hovered ? 1.018 : 1)
        .shadow(
            color: .black.opacity(hovered ? 0.32 : 0.12),
            radius: hovered ? 12 : 4,
            y: hovered ? 6 : 2
        )
        #endif
    }
}

private struct DashboardMiniComicCard: View {
    @State private var hovered = false

    let book: ComicBook
    let onOpen: (ComicBook) -> Void

    var body: some View {
        Button {
            onOpen(book)
        } label: {
            VStack(alignment: .leading, spacing: 5) {
                DashboardCover(book: book)
                    .aspectRatio(0.67, contentMode: .fit)
                    .clipShape(RoundedRectangle(cornerRadius: 8))
                Text(book.displayTitle)
                    .font(.caption.bold())
                    .foregroundStyle(.white)
                    .lineLimit(2)
                Text("\(book.displayProgressPercent)%")
                    .font(.caption2)
                    .foregroundStyle(.secondary)
            }
        }
        .buttonStyle(.plain)
        #if targetEnvironment(macCatalyst)
        .scaleEffect(hovered ? 1.025 : 1)
        .onHover { value in
            withAnimation(.easeOut(duration: 0.12)) {
                hovered = value
            }
        }
        #endif
    }
}

private struct DashboardCover: View {
    @EnvironmentObject var store: LibraryStore
    let book: ComicBook

    var body: some View {
        ZStack {
            RoundedRectangle(cornerRadius: 8).fill(.white.opacity(0.055))
            CachedCoverImage(
                url: store.coverURL(for: book),
                comicType: book.type, revision: book.coverRevision,
                maxPixelSize: CGFloat(BookHubPerformancePolicy.shelfCoverPixels)
            )
        }
        .overlay(RoundedRectangle(cornerRadius: 8).stroke(.white.opacity(0.07)))
    }
}

// MARK: - Goal Card

private struct ReadingGoalDashboardCard: View {
    @EnvironmentObject var store: LibraryStore

    var body: some View {
        DashboardPanel(title: String(localized: "READING GOAL")) {
            HStack(spacing: 20) {
                ZStack {
                    Circle().stroke(.white.opacity(0.08), lineWidth: 11)
                    Circle().trim(from: 0, to: store.todayGoalProgress)
                        .stroke(Color.green, style: StrokeStyle(lineWidth: 11, lineCap: .round))
                        .rotationEffect(.degrees(-90))
                    VStack(spacing: 0) {
                        Text("\(store.todayStat.pages)").font(.title.bold())
                        Text("/\(store.analytics.dailyGoalPages)").font(.caption).foregroundStyle(.secondary)
                    }
                }
                .frame(width: 100, height: 100)

                VStack(alignment: .leading, spacing: 8) {
                    Text("Today")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                    Text("\(store.todayStat.pages) pages")
                        .font(.title3.bold())
                        .foregroundStyle(.green)
                    Text("Goal: \(store.analytics.dailyGoalPages) pages")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                    ProgressView(value: store.todayGoalProgress)
                        .tint(.green)
                }
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding(.vertical, 8)
        }
    }
}

// MARK: - Reading Calendar

private struct ReadingCalendarCard: View {
    @EnvironmentObject var store: LibraryStore
    @State private var showFullCalendar = false
    @State private var calendarOpenDate = Date.now
    @State private var currentMonthEventMap: [String: [ComicCalendarEvent]] = [:]

    private var calendar: Calendar {
        var c = Calendar.current
        c.firstWeekday = 2
        return c
    }

    private var monthTitle: String {
        Date.now.formatted(.dateTime.month(.wide).year())
    }

    private var days: [Date?] {
        guard let interval = calendar.dateInterval(of: .month, for: .now),
              let range = calendar.range(of: .day, in: .month, for: .now) else { return [] }
        let first = interval.start
        let weekday = calendar.component(.weekday, from: first)
        let leading = (weekday + 5) % 7
        var result = Array<Date?>(repeating: nil, count: leading)
        for day in range {
            result.append(calendar.date(bySetting: .day, value: day, of: first))
        }
        while result.count % 7 != 0 { result.append(nil) }
        return result
    }

    var body: some View {
        DashboardPanel(
            title: String(localized: "READING & COMICS CALENDAR"),
            trailing: String(localized: "Full Calendar"),
            action: {
                calendarOpenDate = .now
                showFullCalendar = true
            }
        ) {
            VStack(spacing: 10) {
                Text(monthTitle.capitalized)
                    .font(.headline)
                HStack {
                    ForEach([String(localized: "Mon"), String(localized: "Tue"), String(localized: "Wed"), String(localized: "Thu"), String(localized: "Fri"), String(localized: "Sat"), String(localized: "Sun")], id: \.self) { day in
                        Text(day).font(.caption2).foregroundStyle(.secondary).frame(maxWidth: .infinity)
                    }
                }
                LazyVGrid(columns: Array(repeating: GridItem(.flexible(), spacing: 4), count: 7), spacing: 6) {
                    ForEach(Array(days.enumerated()), id: \.offset) { _, date in
                        if let date {
                            Button {
                                calendarOpenDate = date
                                showFullCalendar = true
                            } label: {
                                let key = PanelDayKey.string(date, calendar: calendar)
                                CalendarDayCell(
                                    date: date,
                                    pages: store.analytics.daily[key]?.pages ?? 0,
                                    isToday: calendar.isDateInToday(date),
                                    events: currentMonthEventMap[key] ?? []
                                )
                            }
                            .buttonStyle(.plain)
                        } else {
                            Color.clear.frame(height: 28)
                        }
                    }
                }


                Divider().opacity(0.12)

                if let next = ComicCalendarService.upcoming().first {
                    HStack(spacing: 8) {
                        Circle()
                            .fill(next.1.kind.color)
                            .frame(width: 8, height: 8)
                        Text("Upcoming: \(next.1.title)")
                            .font(.caption.bold())
                            .lineLimit(1)
                        Spacer()
                        Text(next.0.formatted(.dateTime.day().month(.abbreviated)))
                            .font(.caption)
                            .foregroundStyle(.secondary)
                    }
                }

                HStack(spacing: 10) {
                    calendarLegend(String(localized: "Reading"), color: .green)
                    calendarLegend(String(localized: "Special Day"), color: .yellow)
                    Spacer()
                    Text("Tap the calendar to open all months and years")
                        .font(.caption2)
                        .foregroundStyle(.secondary)
                        .lineLimit(1)
                }
            }
        }
        .task {
            currentMonthEventMap = ComicCalendarService.eventMap(inMonthContaining: .now, calendar: calendar)
        }
        .fullScreenCover(isPresented: $showFullCalendar) {
            NavigationStack {
                ScrollView {
                    FullComicCalendarView(initialDate: calendarOpenDate)
                        .environmentObject(store)
                        .padding(18)
                }
                .comicHubSurface().navigationTitle("Reading & Comics Calendar")
                .navigationBarTitleDisplayMode(.inline)
                .toolbar {
                    ToolbarItem(placement: .topBarTrailing) {
                        Button("Close") {
                            showFullCalendar = false
                        }
                    }
                }
            }
            .preferredColorScheme(.dark)
        }
    }

    private func calendarLegend(_ title: String, color: Color) -> some View {
        HStack(spacing: 4) {
            Circle().fill(color).frame(width: 6, height: 6)
            Text(title).font(.caption2).foregroundStyle(.secondary)
        }
    }

}

private struct CalendarDayCell: View {
    let date: Date
    let pages: Int
    let isToday: Bool
    let events: [ComicCalendarEvent]

    var body: some View {
        CalendarDateBadge(
            date: date,
            pages: pages,
            isToday: isToday,
            events: events,
            size: 24
        )
        .frame(maxWidth: .infinity, minHeight: 32, alignment: .center)
        .contentShape(Rectangle())
    }
}

// MARK: - Publishers

private struct PublisherCategoriesCard: View {
    @EnvironmentObject var store: LibraryStore
    @Environment(\.panelAccentColor) private var accentColor
    @State private var publishers: [(name: String, count: Int, icon: String)] = []

    private var refreshKey: String {
        store.libraryBooks
            .map { "\($0.id.uuidString)|\($0.title)" }
            .joined(separator: ";")
    }

    var body: some View {
        DashboardPanel(title: String(localized: "CATEGORIES"), trailing: String(localized: "See All")) {} content: {
            LazyVGrid(columns: [GridItem(.adaptive(minimum: 120), spacing: 10)], spacing: 10) {
                ForEach(Array(publishers.indices), id: \.self) { index in
                    let item = publishers[index]
                    HStack(spacing: 9) {
                        ZStack {
                            RoundedRectangle(cornerRadius: 9).fill(.white.opacity(0.06))
                            Image(systemName: item.icon).foregroundStyle(accentColor)
                        }
                        .frame(width: 36, height: 36)
                        VStack(alignment: .leading, spacing: 1) {
                            Text(item.name).font(.caption.bold()).lineLimit(1)
                            Text("\(item.count)").font(.caption2).foregroundStyle(.secondary)
                        }
                        Spacer(minLength: 0)
                    }
                    .padding(9)
                    .background(.white.opacity(0.035), in: RoundedRectangle(cornerRadius: 11))
                }
            }
        }
        .task(id: refreshKey) {
            await rebuild()
        }
    }

    @MainActor
    private func rebuild() async {
        let titles = store.libraryBooks.map(\.title)
        let counts = await Task.detached(priority: .utility) {
            var result: [String: Int] = [:]
            for title in titles {
                let raw = LocalComicDatabase.bestMatch(title: title)?.record.publisher
                let low = raw?.lowercased() ?? ""
                let publisher: String
                if low.contains("dc") { publisher = "DC Comics" }
                else if low.contains("marvel") { publisher = "Marvel" }
                else if low.contains("image") { publisher = "Image Comics" }
                else if low.contains("dark horse") { publisher = "Dark Horse" }
                else if low.contains("boom") { publisher = "BOOM! Studios" }
                else { publisher = String(localized: "Other") }
                result[publisher, default: 0] += 1
            }
            return result
        }.value
        guard !Task.isCancelled else { return }

        let order = ["DC Comics", "Marvel", "Image Comics", "Dark Horse", "BOOM! Studios", String(localized: "Other")]
        publishers = order.map { name in
            (name: name, count: counts[name, default: 0], icon: publisherIcon(name))
        }
    }

    private func normalizedPublisher(_ raw: String?) -> String {
        guard let raw else { return String(localized: "Other") }
        let low = raw.lowercased()
        if low.contains("dc") { return "DC Comics" }
        if low.contains("marvel") { return "Marvel" }
        if low.contains("image") { return "Image Comics" }
        if low.contains("dark horse") { return "Dark Horse" }
        if low.contains("boom") { return "BOOM! Studios" }
        return String(localized: "Other")
    }

    private func publisherIcon(_ name: String) -> String {
        switch name {
        case "DC Comics": return "d.circle.fill"
        case "Marvel": return "m.square.fill"
        case "Image Comics": return "photo.stack.fill"
        case "Dark Horse": return "moon.stars.fill"
        case "BOOM! Studios": return "burst.fill"
        default: return "circle.grid.2x2.fill"
        }
    }
}
// MARK: - Reusable Panel

private struct DashboardPanel<Content: View>: View {
    let title: String
    var trailing: String? = nil
    var action: (() -> Void)? = nil
    @ViewBuilder let content: Content

    init(title: String, trailing: String? = nil, action: (() -> Void)? = nil, @ViewBuilder content: () -> Content) {
        self.title = title
        self.trailing = trailing
        self.action = action
        self.content = content()
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 14) {
            HStack {
                Text(title)
                    .font(.subheadline.bold())
                    .foregroundStyle(.white)
                Spacer()
                if let trailing {
                    Button(trailing) { action?() }
                        .font(.caption)
                        .foregroundStyle(.secondary)
                        .buttonStyle(.plain)
                }
            }
            content
        }
        .padding(15)
        .background(
            LinearGradient(
                colors: [Color.white.opacity(0.045), Color.white.opacity(0.025)],
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            ),
            in: RoundedRectangle(cornerRadius: 14)
        )
        .overlay(RoundedRectangle(cornerRadius: 14).stroke(.white.opacity(0.06)))
    }
}

// MARK: - Collections

private struct DashboardBookCollectionView: View {
    @EnvironmentObject var store: LibraryStore
    let title: String
    let books: [ComicBook]
    var emptyMessage: String? = nil
    var showsQuickFilters = false

    @AppStorage("ComicPort.BookHub.librarySort") private var bookSortRaw = BookLibrarySort.original.rawValue
    @State private var quickFilter: LibraryQuickFilter = .all
    @AppStorage("ComicPort.Mac.LibraryCoverWidth")
    private var macCoverWidth: Double = 160

    private var cardWidth: CGFloat {
        ComicPortPlatform.isMac
            ? CGFloat(min(max(macCoverWidth, 132), 220))
            : 155
    }

    private var columns: [GridItem] {
        [
            GridItem(
                .adaptive(
                    minimum: cardWidth,
                    maximum: cardWidth + 18
                ),
                spacing: ComicPortPlatform.isMac ? 16 : 18
            )
        ]
    }

    private var filteredBooks: [ComicBook] {
        let filtered = showsQuickFilters ? books.filter { quickFilter.matches($0) } : books
        guard store.activeReaderProfile == .books else { return filtered }
        return (BookLibrarySort(rawValue: bookSortRaw) ?? .original).sorted(filtered)
    }

    var body: some View {
        let displayedBooks = filteredBooks
        if store.activeReaderProfile == .comics {
            ComicHubCollectionView(title: title, books: books, showsQuickFilters: showsQuickFilters, emptyMessage: emptyMessage)
        } else {
            NavigationStack {
                GeometryReader { geometry in
                ScrollView(showsIndicators: false) {
                    VStack(alignment: .leading, spacing: 16) {
                        if showsQuickFilters {
                            Picker(store.activeReaderProfile == .books ? String(localized: "Reading filter") : String(localized: "Library Filter"), selection: $quickFilter) {
                                ForEach(LibraryQuickFilter.allCases) { filter in
                                    Text(filter.label(forBooks: store.activeReaderProfile == .books)).tag(filter)
                                }
                            }
                            .pickerStyle(.segmented)
                            .padding(.horizontal, 20)
                            .padding(.top, 14)
                        }

                        if ComicPortPlatform.isMac {
                            HStack(spacing: 14) {
                                VStack(alignment: .leading, spacing: 2) {
                                    Text(title)
                                        .font(.largeTitle.bold())
                                    Text(store.activeReaderProfile == .books ? String(localized: "\(displayedBooks.count) books") : (store.activeReaderProfile == .manga ? String(localized: "\(displayedBooks.count) manga files") : String(localized: "\(displayedBooks.count) comics")))
                                        .font(.caption)
                                        .foregroundStyle(.secondary)
                                }

                                Spacer()

                                Image(systemName: store.activeReaderProfile == .books ? "books.vertical" : "rectangle.grid.3x2")
                                    .foregroundStyle(.secondary)

                                Slider(
                                    value: $macCoverWidth,
                                    in: 132...220,
                                    step: 4
                                )
                                .frame(width: 150)
                                .help("Adjust cover size")
                            }
                            .padding(.horizontal, 20)
                            .padding(.top, 18)
                        }

                        if store.activeReaderProfile == .books {
                            HStack {
                                Text("Sort").foregroundStyle(.secondary)
                                Picker("Sort", selection: $bookSortRaw) {
                                    ForEach(BookLibrarySort.allCases) { sort in Text(sort.title).tag(sort.rawValue) }
                                }.pickerStyle(.menu)
                                Spacer()
                            }.padding(.horizontal, 20)
                        }

                        if displayedBooks.isEmpty {
                            EmptyDashboardMessage(
                                icon: "books.vertical",
                                text: showsQuickFilters && quickFilter != .all ? (store.activeReaderProfile == .books ? String(localized: "No books match the selected filter.") : String(localized: "No files match the selected filter.")) : (emptyMessage ?? (store.activeReaderProfile == .books ? String(localized: "No books in this section yet.") : (store.activeReaderProfile == .manga ? String(localized: "No manga on this shelf yet.") : String(localized: "No comics in this section yet."))))
                            )
                            .padding(.top, ComicPortPlatform.isMac ? 60 : 100)
                        } else if store.activeReaderProfile == .books {
                            BookHubLibraryShelfRows(books: displayedBooks, cardWidth: cardWidth,
                                                    availableWidth: geometry.size.width - 40)
                                .padding(.horizontal, 20).padding(.bottom, 20)
                        } else {
                            LazyVGrid(
                                columns: columns,
                                alignment: .leading,
                                spacing: ComicPortPlatform.isMac ? 20 : 22
                            ) {
                                ForEach(displayedBooks) { book in
                                    DashboardComicCard(
                                        book: book,
                                        width: cardWidth,
                                        showProgress: true
                                    )
                                }
                            }
                            .padding(.horizontal, 20)
                            .padding(.bottom, 20)
                        }
                    }
                }
                .bookHubSurface().comicHubSurface().navigationTitle(ComicPortPlatform.isMac ? "" : title)
                }
            }
        }
    }
}

// The row width determines shelf capacity; existing cards retain detail links,
// quick preview and status/favorite actions inside the wooden display.
private struct BookHubLibraryShelfRows: View {
    let books: [ComicBook]
    let cardWidth: CGFloat
    let availableWidth: CGFloat
    private let spacing: CGFloat = 20
    private var capacity: Int {
        max(1, Int((availableWidth - 44 + spacing) / (cardWidth + spacing)))
    }
    private var rows: [[ComicBook]] {
        stride(from: 0, to: books.count, by: capacity).map {
            Array(books[$0..<min($0 + capacity, books.count)])
        }
    }
    var body: some View {
        LazyVStack(alignment: .leading, spacing: 22) {
            ForEach(Array(rows.enumerated()), id: \.offset) { _, row in
                HStack(alignment: .top, spacing: spacing) {
                    ForEach(row) { book in
                        DashboardComicCard(book: book, width: cardWidth,
                                           showProgress: true, standsOnShelf: true)
                    }
                    Spacer(minLength: 0)
                }
                .padding(.horizontal, 22).padding(.top, 22).padding(.bottom, 18)
                .frame(maxWidth: .infinity, alignment: .leading)
                .background(alignment: .top) {
                    VStack(spacing: 0) {
                        GeometryReader { geometry in
                            Image("BookHubShelfBackdrop").resizable().scaledToFill()
                                .frame(width: geometry.size.width, height: geometry.size.height).clipped()
                        }.frame(height: cardWidth * 1.48 + 22)
                        Rectangle()
                            .fill(LinearGradient(colors: [Color(red: 0.51, green: 0.33, blue: 0.18),
                                                         Color(red: 0.23, green: 0.13, blue: 0.065)],
                                                 startPoint: .top, endPoint: .bottom))
                            .frame(height: 12)
                            .shadow(color: .black.opacity(0.4), radius: 4, y: 4)
                        Spacer(minLength: 0)
                    }.accessibilityHidden(true)
                }
                .background(Color(red: 0.16, green: 0.10, blue: 0.06))
                .clipShape(RoundedRectangle(cornerRadius: 14))
                .overlay(RoundedRectangle(cornerRadius: 14).stroke(Color(red: 0.83, green: 0.65, blue: 0.40).opacity(0.22)))
            }
        }
    }
}

// MARK: - Detailed Statistics

private struct DashboardStatisticsView: View {
    @EnvironmentObject var store: LibraryStore

    private var totalPages: Int { store.analytics.history.reduce(0) { $0 + $1.pagesRead } }
    private var totalSeconds: TimeInterval { store.analytics.history.reduce(0) { $0 + $1.seconds } }
    private var sessions: Int { store.analytics.history.count }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 18) {
                Text("Statistics").font(.largeTitle.bold())
                LazyVGrid(columns: [GridItem(.adaptive(minimum: 210), spacing: 14)], spacing: 14) {
                    DetailStatCard(icon: "book.pages.fill", title: String(localized: "Pages Read"), value: formatNumber(totalPages), tint: .green)
                    DetailStatCard(icon: "clock.fill", title: String(localized: "Total Time"), value: shortDuration(totalSeconds), tint: .purple)
                    DetailStatCard(icon: "rectangle.stack.fill", title: String(localized: "Reading Sessions"), value: "\(sessions)", tint: .blue)
                    DetailStatCard(icon: "checkmark.circle.fill", title: String(localized: "Completed"), value: "\(store.books(with: .completed).count)", tint: .orange)
                    DetailStatCard(icon: "heart.fill", title: String(localized: "Favorites"), value: "\(store.libraryBooks.filter { $0.favorite }.count)", tint: .pink)
                    DetailStatCard(icon: "trophy.fill", title: String(localized: "Achievements"), value: "\(store.achievementProfile.unlockedIDs.count) / \(AchievementCatalog.all.count)", tint: .yellow)
                }
                ReadingCalendarCard()
            }
            .padding(20)
            .padding(.bottom, 70)
        }
    }
}

private struct DetailStatCard: View {
    let icon: String
    let title: String
    let value: String
    let tint: Color

    var body: some View {
        HStack(spacing: 14) {
            Image(systemName: icon)
                .font(.title2)
                .foregroundStyle(tint)
                .frame(width: 50, height: 50)
                .background(tint.opacity(0.14), in: RoundedRectangle(cornerRadius: 12))
            VStack(alignment: .leading) {
                Text(title).foregroundStyle(.secondary)
                Text(value).font(.title2.bold())
            }
            Spacer()
        }
        .padding(16)
        .background(.white.opacity(0.04), in: RoundedRectangle(cornerRadius: 14))
    }
}

// MARK: - History / Saved / Settings

private struct DashboardHistoryView: View {
    @EnvironmentObject var store: LibraryStore

    var body: some View {
        NavigationStack {
            List {
                if store.analytics.history.isEmpty {
                    ContentUnavailableView("No reading history yet", systemImage: "clock.arrow.circlepath")
                        .listRowBackground(Color.clear)
                } else {
                    ForEach(store.analytics.history) { entry in
                        VStack(alignment: .leading, spacing: 5) {
                            Text(store.bookTitle(for: entry.bookID)).font(.headline)
                            Text("Page \(entry.startPage + 1) → \(entry.endPage + 1) • \(entry.pagesRead) pages")
                                .font(.subheadline).foregroundStyle(.secondary)
                            Text(verbatim: "\(entry.date.formatted(date: .abbreviated, time: .shortened)) • \(shortDuration(entry.seconds))")
                                .font(.caption).foregroundStyle(.tertiary)
                        }
                        .padding(.vertical, 5)
                        .listRowBackground(Color.white.opacity(0.025))
                    }
                }
            }
            .scrollContentBackground(.hidden)
            .comicHubSurface().navigationTitle("Reading History")
        }
    }
}

private struct DashboardSavedView: View {
    @EnvironmentObject var store: LibraryStore

    var body: some View {
        let savedBooks = store.profileFilter(store.savedDataBooks)
        NavigationStack {
            ScrollView {
                if savedBooks.isEmpty {
                    EmptyDashboardMessage(icon: "archivebox", text: store.activeReaderProfile == .books ? String(localized: "No archived or removed books.") : String(localized: "No archived or removed comics."))
                        .padding(.top, 100)
                } else {
                    LazyVStack(spacing: 12) {
                        ForEach(savedBooks) { book in
                            NavigationLink {
                                BookDetailView(bookID: book.id)
                            } label: {
                            HStack(spacing: 14) {
                                DashboardCover(book: book)
                                    .frame(width: 58, height: 86)
                                    .clipShape(RoundedRectangle(cornerRadius: 8))
                                    .opacity(book.fileAvailable ? 1 : 0.48)
                                VStack(alignment: .leading, spacing: 5) {
                                    Text(book.displayTitle).font(.headline)
                                    Text(book.fileAvailable ? (book.isArchived ? String(localized: "Archived") : String(localized: "Not in library")) : String(localized: "Not on device"))
                                        .font(.caption).foregroundStyle(.secondary)
                                    Text("\(book.displayProgressPercent)% • \(book.readingStatus.localizedName)")
                                        .font(.caption2).foregroundStyle(.tertiary)
                                }
                                Spacer()
                            }
                            .padding(12)
                            .background(.white.opacity(0.035), in: RoundedRectangle(cornerRadius: 14))
                            }
                            .buttonStyle(.plain)
                        }
                    }
                    .padding()
                }
            }
            .comicHubSurface().navigationTitle("Saved")
        }
    }
}

private struct DashboardSettingsView: View {
    @EnvironmentObject var store: LibraryStore
    @EnvironmentObject var theme: PanelThemeStore
    @Environment(\.panelAccentColor) private var accentColor
    @AppStorage("ComicPort.MangaHub.sceneTheme") private var mangaSceneTheme = MangaHubSceneTheme.ink.rawValue
    @AppStorage("ComicPort.ComicHub.sceneTheme") private var comicSceneTheme = ComicHubSceneTheme.city.rawValue

    var body: some View {
        NavigationStack {
            Form {
                Section("Reading") {
                    if store.activeReaderProfile == .manga {
                        Stepper("Daily manga goal: \(store.analytics.mangaHub.dailyGoalPages) pages", value: Binding(
                            get: { store.analytics.mangaHub.dailyGoalPages },
                            set: { store.setMangaDailyGoal($0) }
                        ), in: 1...1000, step: 5)
                    } else {
                    Stepper("Daily goal: \(store.analytics.dailyGoalPages) pages", value: Binding(
                        get: { store.analytics.dailyGoalPages },
                        set: { store.setDailyGoal($0) }
                    ), in: 1...1000, step: 5)
                    }

                    Toggle("Open next issue automatically", isOn: Binding(
                        get: { store.autoOpenNextIssue },
                        set: { store.setAutoOpenNextIssue($0) }
                    ))
                    .tint(accentColor)

                    Toggle("Use Guided Panel View by default", isOn: Binding(
                        get: { store.guidedPanelModeEnabled },
                        set: { store.setGuidedPanelModeEnabled($0) }
                    ))
                    .tint(accentColor)

                    Text("When a series is detected, the next issue can open automatically after you reach the last page.")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                }.comicHubRowSurface()

                if store.activeReaderProfile == .comics {
                    Section("Special themes") {
                        ForEach(ComicHubSceneTheme.allCases) { option in
                            Button {
                                comicSceneTheme = option.rawValue
                            } label: {
                                HStack(spacing: 14) {
                                    Image(systemName: option.symbol)
                                        .font(.title2).foregroundStyle(accentColor).frame(width: 36)
                                    VStack(alignment: .leading, spacing: 4) {
                                        Text(option.title).font(.headline).foregroundStyle(.primary)
                                        Text(option.detail).font(.caption).foregroundStyle(.secondary)
                                    }
                                    Spacer()
                                    if comicSceneTheme == option.rawValue {
                                        Image(systemName: "checkmark.circle.fill").foregroundStyle(accentColor)
                                    }
                                }.padding(.vertical, 8).contentShape(Rectangle())
                            }
                            .buttonStyle(.plain)
                            .accessibilityLabel(comicSceneTheme == option.rawValue ? String(localized: "\(option.title), selected") : String(localized: "\(option.title), apply theme"))
                        }
                        Text("Applies to the Comic Hub look. Theme scenes were created originally for the app.")
                            .font(.caption).foregroundStyle(.secondary)
                    }.comicHubRowSurface()
                }

                if store.activeReaderProfile == .manga {
                    Section("Manga Hub themes") {
                        ForEach(MangaHubSceneTheme.allCases) { option in
                            Button { mangaSceneTheme = option.rawValue } label: {
                                HStack(spacing: 14) {
                                    Image(option.asset).resizable().scaledToFill()
                                        .frame(width: 78, height: 52).clipShape(RoundedRectangle(cornerRadius: 8))
                                        .accessibilityHidden(true)
                                    VStack(alignment: .leading, spacing: 4) {
                                        Text(option.title).font(.headline).foregroundStyle(.primary)
                                        Text(option.detail).font(.caption).foregroundStyle(.secondary)
                                    }
                                    Spacer()
                                    if mangaSceneTheme == option.rawValue {
                                        Image(systemName: "checkmark.circle.fill").foregroundStyle(option.accent)
                                    }
                                }.padding(.vertical, 6).contentShape(Rectangle())
                            }.buttonStyle(.plain)
                                .accessibilityLabel(mangaSceneTheme == option.rawValue ? String(localized: "\(option.title), selected") : String(localized: "\(option.title), apply theme"))
                        }
                        Text("Original scenes for Manga Hub. They change menus and the library but keep the look of the pages you read.")
                            .font(.caption).foregroundStyle(.secondary)
                    }.comicHubRowSurface()
                }

                Section("Data & Security") {
                    NavigationLink {
                        BackupRestoreView()
                            .environmentObject(store)
                            .environmentObject(theme)
                    } label: {
                        Label("Backup & Restore", systemImage: "externaldrive.badge.icloud")
                    }

                    LabeledContent("Reading sessions", value: "\(store.analytics.history.count)")
                    LabeledContent("Annotated pages", value: "\(store.annotationPageCount)")
                    LabeledContent("My Panels", value: "\(store.savedPanels.count)")
                    LabeledContent("Reading Journal", value: "\(store.readingJournalEntries.count)")
                    if let occasion = ComicRecommendationOccasion.upcoming() {
                        LabeledContent(
                            "Suggestion mode",
                            value: occasion.daysAway == 0
                                ? occasion.title
                                : String(localized: "\(occasion.title) • \(occasion.daysAway) days")
                        )
                    } else {
                        LabeledContent("Suggestion mode", value: "Personal")
                    }
                }.comicHubRowSurface()

                Section("Storage") {
                    Label("Storage Optimizer", systemImage: "internaldrive")
                    Text("From a comic’s details, you can optimize on-device storage for PDFs and archives. The original file isn’t replaced until the new copy is verified.")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                }.comicHubRowSurface()

                Section("Mac Health & Diagnostics") {
                    NavigationLink {
                        ComicPortDiagnosticsView()
                            .environmentObject(store)
                    } label: {
                        Label(
                            "Diagnostics & Release Health",
                            systemImage: "stethoscope"
                        )
                    }

                    Text("Runs local-only storage and library checks. No diagnostic data is uploaded.")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                }.comicHubRowSurface()

                AppLanguageSettingsSection().comicHubRowSurface()

                Section("About") {
                    LabeledContent("Platform", value: ComicPortPlatform.displayName)
                    LabeledContent("Codebase", value: ComicPortPlatform.sharedCodebaseMessage)
                    LabeledContent("Version", value: Self.appVersionString)
                    LabeledContent("Achievements", value: "\(AchievementCatalog.all.count)")
                    LabeledContent("Local catalog", value: "\(LocalComicDatabase.records.count) records")
                    NavigationLink {
                        AcknowledgementsView()
                    } label: {
                        Label("Acknowledgements", systemImage: "doc.text")
                    }
                    Text("Reader Hub is not affiliated with or endorsed by any publisher. Trademarks belong to their owners.")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                }.comicHubRowSurface()
            }
            .scrollContentBackground(.hidden)
            .comicHubSurface().navigationTitle("Settings")
        }
    }

    private static var appVersionString: String {
        let info = Bundle.main.infoDictionary
        let version = info?["CFBundleShortVersionString"] as? String ?? "?"
        let build = info?["CFBundleVersion"] as? String ?? "?"
        return "\(version) (\(build))"
    }
}


private struct ComicPortDiagnosticsView: View {
    @EnvironmentObject var store: LibraryStore

    @State private var snapshot: ComicPortDiagnosticSnapshot?
    @State private var isRunning = false
    @State private var actionMessage: String?

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 18) {
                HStack {
                    VStack(alignment: .leading, spacing: 4) {
                        Text("Diagnostics & Release Health")
                            .font(.largeTitle.bold())

                        Text(
                            "Local checks for storage, library integrity and the Mac release environment."
                        )
                        .foregroundStyle(.secondary)
                    }

                    Spacer()

                    Button {
                        Task { await refresh() }
                    } label: {
                        Label(
                            "Run Checks",
                            systemImage: "arrow.clockwise"
                        )
                    }
                    .buttonStyle(.borderedProminent)
                    .disabled(isRunning)
                }

                if isRunning {
                    HStack(spacing: 10) {
                        ProgressView()
                        Text("Checking Reader Hub locally…")
                            .foregroundStyle(.secondary)
                    }
                    .padding(.vertical, 8)
                }

                if let snapshot {
                    healthSummary(snapshot)
                    libraryCard(snapshot)
                    storageCard(snapshot)
                    integrationCard(snapshot)
                    actionsCard(snapshot)
                } else if !isRunning {
                    ContentUnavailableView(
                        "Diagnostics not run yet",
                        systemImage: "stethoscope",
                        description: Text(
                            "Run the checks to create a local Reader Hub health report."
                        )
                    )
                    .frame(minHeight: 280)
                }
            }
            .padding(20)
        }
        .comicHubSurface().navigationTitle("Diagnostics")
        .task {
            if snapshot == nil {
                await refresh()
            }
        }
    }

    private func healthSummary(
        _ value: ComicPortDiagnosticSnapshot
    ) -> some View {
        HStack(spacing: 14) {
            Image(
                systemName: value.missingFiles == 0
                    ? "checkmark.seal.fill"
                    : "exclamationmark.triangle.fill"
            )
            .font(.system(size: 34))
            .foregroundStyle(
                value.missingFiles == 0 ? .green : .orange
            )

            VStack(alignment: .leading, spacing: 4) {
                Text(
                    value.missingFiles == 0
                        ? String(localized: "Core library looks healthy")
                        : String(localized: "\(value.missingFiles) missing-file record(s)")
                )
                .font(.title3.bold())

                Text(
                    "Checked \(value.checkedAt.formatted(date: .abbreviated, time: .shortened))"
                )
                .font(.caption)
                .foregroundStyle(.secondary)
            }

            Spacer()

            Text("LOCAL ONLY")
                .font(.caption2.bold())
                .foregroundStyle(.green)
                .padding(.horizontal, 9)
                .padding(.vertical, 5)
                .background(
                    .green.opacity(0.10),
                    in: Capsule()
                )
        }
        .padding(18)
        .background(
            .white.opacity(0.035),
            in: RoundedRectangle(cornerRadius: 16)
        )
    }

    private func libraryCard(
        _ value: ComicPortDiagnosticSnapshot
    ) -> some View {
        VStack(alignment: .leading, spacing: 12) {
            Label("Library", systemImage: "books.vertical.fill")
                .font(.title3.bold())

            diagnosticRows([
                (String(localized: "Library comics"), "\(value.libraryBooks)"),
                (String(localized: "Available files"), "\(value.availableFiles)"),
                (String(localized: "Missing files"), "\(value.missingFiles)"),
                (String(localized: "Smart Collections"), "\(value.smartCollections)"),
                (String(localized: "Source folders"), "\(value.sourceFolders)"),
                (String(localized: "Reading sessions"), "\(value.historyEntries)")
            ])
        }
        .comicPortDiagnosticCard()
    }

    private func storageCard(
        _ value: ComicPortDiagnosticSnapshot
    ) -> some View {
        VStack(alignment: .leading, spacing: 12) {
            Label(
                "Local Storage",
                systemImage: "internaldrive.fill"
            )
            .font(.title3.bold())

            diagnosticRows([
                (String(localized: "Comic files"), formatBytes(value.bookBytes)),
                (String(localized: "Covers"), formatBytes(value.coverBytes)),
                (String(localized: "Search index"), formatBytes(value.searchBytes)),
                (String(localized: "Book info"), formatBytes(value.infoBytes)),
                (String(localized: "Notes"), formatBytes(value.noteBytes)),
                (String(localized: "My Panels"), formatBytes(value.panelBytes)),
                (String(localized: "Reader Hub documents total"), formatBytes(value.documentBytes))
            ])
        }
        .comicPortDiagnosticCard()
    }

    private func integrationCard(
        _ value: ComicPortDiagnosticSnapshot
    ) -> some View {
        VStack(alignment: .leading, spacing: 12) {
            Label(
                "Desktop Integration",
                systemImage: "macwindow"
            )
            .font(.title3.bold())

            diagnosticRows([
                (String(localized: "Platform"), ComicPortPlatform.displayName),
                (String(localized: "Finder / Open With"), String(localized: "PDF + comic archives")),
                (
                    String(localized: "Local Sources"),
                    value.sourceFolders > 0
                        ? String(localized: "Configured")
                        : String(localized: "Optional")
                ),
                (
                    String(localized: "Sync Folder"),
                    value.syncConfigured
                        ? String(localized: "Configured")
                        : String(localized: "Optional")
                ),
                ("WidgetKit", String(localized: "Paused")),
                (String(localized: "Reader Hub server"), String(localized: "Not used"))
            ])
        }
        .comicPortDiagnosticCard()
    }

    private func actionsCard(
        _ value: ComicPortDiagnosticSnapshot
    ) -> some View {
        VStack(alignment: .leading, spacing: 12) {
            Label(
                "Maintenance",
                systemImage: "wrench.and.screwdriver"
            )
            .font(.title3.bold())

            HStack {
                Button {
                    Task {
                        let freed = await store.performSafeCacheCleanup()
                        actionMessage =
                            String(localized: "Freed \(formatBytes(freed)) from safe caches.")
                        await refresh()
                    }
                } label: {
                    Label(
                        "Clean Safe Caches",
                        systemImage: "sparkles"
                    )
                }

                Button {
                    UIPasteboard.general.string =
                        supportReport(value)
                    actionMessage =
                        String(localized: "Support report copied to clipboard.")
                } label: {
                    Label(
                        "Copy Support Report",
                        systemImage: "doc.on.doc"
                    )
                }

                #if targetEnvironment(macCatalyst)
                Button {
                    UIApplication.shared.open(store.booksURL)
                } label: {
                    Label(
                        "Show Library Folder in Finder",
                        systemImage: "folder"
                    )
                }
                #endif
            }

            if let actionMessage {
                Text(actionMessage)
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }

            Text(
                "Safe cache cleanup removes only reproducible cache data. Comic files, history, notes, ratings, favorites, Smart Collections and backups are preserved."
            )
            .font(.caption)
            .foregroundStyle(.secondary)
        }
        .comicPortDiagnosticCard()
    }

    @ViewBuilder
    private func diagnosticRows(
        _ rows: [(String, String)]
    ) -> some View {
        VStack(spacing: 0) {
            ForEach(
                Array(rows.enumerated()),
                id: \.offset
            ) { index, row in
                HStack {
                    Text(row.0)
                        .foregroundStyle(.secondary)

                    Spacer()

                    Text(row.1)
                        .font(.callout.monospacedDigit())
                }
                .padding(.vertical, 7)

                if index < rows.count - 1 {
                    Divider().opacity(0.16)
                }
            }
        }
    }

    @MainActor
    private func refresh() async {
        guard !isRunning else { return }
        isRunning = true
        defer { isRunning = false }

        let documents = store.documentsURL
        let booksURL = store.booksURL
        let coversURL = store.coversURL
        let searchURL = store.smartSearchURL
        let infoURL = store.infoCacheURL
        let notesURL = store.notesURL
        let panelsURL = store.panelsURL

        let libraryBooks = store.libraryBooks.count
        let availableFiles = store.books.filter(\.fileAvailable).count
        let missingFiles = store.books.filter { !$0.fileAvailable }.count
        let smartCollections = store.smartCollections.count
        let sourceFolders = store.sourceFolders.count
        let historyEntries = store.analytics.history.count
        let syncConfigured = store.syncLocation != nil

        let sizes = await Task.detached(priority: .utility) {
            (
                ComicPortDiagnosticsView.folderBytes(booksURL),
                ComicPortDiagnosticsView.folderBytes(coversURL),
                ComicPortDiagnosticsView.folderBytes(searchURL),
                ComicPortDiagnosticsView.folderBytes(infoURL),
                ComicPortDiagnosticsView.folderBytes(notesURL),
                ComicPortDiagnosticsView.folderBytes(panelsURL),
                ComicPortDiagnosticsView.folderBytes(documents)
            )
        }.value

        guard !Task.isCancelled else { return }

        snapshot = ComicPortDiagnosticSnapshot(
            checkedAt: .now,
            libraryBooks: libraryBooks,
            availableFiles: availableFiles,
            missingFiles: missingFiles,
            smartCollections: smartCollections,
            sourceFolders: sourceFolders,
            historyEntries: historyEntries,
            syncConfigured: syncConfigured,
            bookBytes: sizes.0,
            coverBytes: sizes.1,
            searchBytes: sizes.2,
            infoBytes: sizes.3,
            noteBytes: sizes.4,
            panelBytes: sizes.5,
            documentBytes: sizes.6
        )
    }

    nonisolated private static func folderBytes(
        _ url: URL
    ) -> Int64 {
        let fm = FileManager.default

        if let direct = try? url.resourceValues(
            forKeys: [.fileSizeKey]
        ).fileSize,
           !url.hasDirectoryPath {
            return Int64(direct)
        }

        guard let enumerator = fm.enumerator(
            at: url,
            includingPropertiesForKeys: [
                .isRegularFileKey,
                .fileSizeKey
            ],
            options: [.skipsHiddenFiles]
        ) else {
            return 0
        }

        var result: Int64 = 0

        for case let child as URL in enumerator {
            guard !Task.isCancelled else { break }

            let values = try? child.resourceValues(
                forKeys: [
                    .isRegularFileKey,
                    .fileSizeKey
                ]
            )

            if values?.isRegularFile == true {
                result += Int64(values?.fileSize ?? 0)
            }
        }

        return result
    }

    private func formatBytes(
        _ bytes: Int64
    ) -> String {
        ByteCountFormatter.string(
            fromByteCount: bytes,
            countStyle: .file
        )
    }

    private func supportReport(
        _ value: ComicPortDiagnosticSnapshot
    ) -> String {
        """
        Reader Hub Support Report
        ========================
        Version: 2.1 · Stage 19 · Mac v0.6 RC1
        Platform: \(ComicPortPlatform.displayName)
        Checked: \(value.checkedAt.formatted())

        Library comics: \(value.libraryBooks)
        Available files: \(value.availableFiles)
        Missing files: \(value.missingFiles)
        Smart Collections: \(value.smartCollections)
        Source folders: \(value.sourceFolders)
        Reading sessions: \(value.historyEntries)
        Sync folder: \(value.syncConfigured ? "Configured" : "Not configured")

        Comic files: \(formatBytes(value.bookBytes))
        Covers: \(formatBytes(value.coverBytes))
        Search index: \(formatBytes(value.searchBytes))
        Book info: \(formatBytes(value.infoBytes))
        Notes: \(formatBytes(value.noteBytes))
        My Panels: \(formatBytes(value.panelBytes))
        Documents total: \(formatBytes(value.documentBytes))

        WidgetKit: Paused
        Reader Hub server: Not used
        """
    }
}

private struct ComicPortDiagnosticSnapshot: Sendable {
    let checkedAt: Date
    let libraryBooks: Int
    let availableFiles: Int
    let missingFiles: Int
    let smartCollections: Int
    let sourceFolders: Int
    let historyEntries: Int
    let syncConfigured: Bool
    let bookBytes: Int64
    let coverBytes: Int64
    let searchBytes: Int64
    let infoBytes: Int64
    let noteBytes: Int64
    let panelBytes: Int64
    let documentBytes: Int64
}

private extension View {
    func comicPortDiagnosticCard() -> some View {
        self
            .padding(18)
            .background(
                .white.opacity(0.035),
                in: RoundedRectangle(cornerRadius: 16)
            )
            .overlay(
                RoundedRectangle(cornerRadius: 16)
                    .stroke(.white.opacity(0.055))
            )
    }
}

private struct DashboardPlaceholderView: View {
    let title: String
    let icon: String
    let detail: String

    var body: some View {
        ContentUnavailableView(title, systemImage: icon, description: Text(detail))
    }
}

private struct EmptyDashboardMessage: View {
    let icon: String
    let text: String

    var body: some View {
        VStack(spacing: 12) {
            Image(systemName: icon)
                .font(.system(size: 30, weight: .semibold))
                .foregroundStyle(.secondary)
                .frame(width: 58, height: 58)
                .background(
                    .white.opacity(0.045),
                    in: RoundedRectangle(cornerRadius: 15)
                )

            Text(text)
                .font(.subheadline)
                .foregroundStyle(.secondary)
                .multilineTextAlignment(.center)
        }
        .padding(22)
        .frame(maxWidth: .infinity)
    }
}

// MARK: - Storage

private struct StorageSidebarCard: View {
    @EnvironmentObject var store: LibraryStore
    @Environment(\.panelAccentColor) private var accentColor

    @State private var libraryBytes: Int64 = 0
    @State private var totalCapacity: Int64 = 0
    @State private var availableCapacity: Int64 = 0

    private var refreshKey: String {
        let availableCount = store.books.filter(\.fileAvailable).count
        return "\(store.books.count)|\(availableCount)"
    }

    private var usedRatio: Double {
        guard totalCapacity > 0 else { return 0 }
        return min(1, Double(totalCapacity - availableCapacity) / Double(totalCapacity))
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            HStack {
                Text("Storage").font(.subheadline.bold())
                Spacer()
                Image(systemName: "gearshape")
                    .font(.caption)
                    .foregroundStyle(.tertiary)
            }
            HStack(spacing: 10) {
                ZStack {
                    Circle().stroke(.white.opacity(0.08), lineWidth: 6)
                    Circle().trim(from: 0, to: usedRatio)
                        .stroke(accentColor, style: StrokeStyle(lineWidth: 6, lineCap: .round))
                        .rotationEffect(.degrees(-90))
                    Text("\(Int((usedRatio * 100).rounded()))%").font(.caption2.bold())
                }
                .frame(width: 52, height: 52)
                VStack(alignment: .leading, spacing: 2) {
                    Text(byteString(libraryBytes)).font(.caption.bold())
                    Text("library").font(.caption2).foregroundStyle(.secondary)
                    Text("\(byteString(availableCapacity)) free").font(.caption2).foregroundStyle(.tertiary)
                }
            }
        }
        .padding(12)
        .background(.white.opacity(0.04), in: RoundedRectangle(cornerRadius: 14))
        .overlay(RoundedRectangle(cornerRadius: 14).stroke(.white.opacity(0.06)))
        .task(id: refreshKey) {
            await refreshStorage()
        }
    }

    @MainActor
    private func refreshStorage() async {
        let urls = store.books.compactMap { book in
            book.fileAvailable ? store.fileURL(for: book) : nil
        }
        let documentURL = store.documentsURL

        let snapshot = await Task.detached(priority: .utility) {
            var bytes: Int64 = 0
            for url in urls {
                let size = (try? url.resourceValues(forKeys: [.fileSizeKey]).fileSize) ?? 0
                bytes += Int64(size)
            }
            let values = try? documentURL.resourceValues(forKeys: [.volumeTotalCapacityKey, .volumeAvailableCapacityKey])
            return (
                bytes,
                Int64(values?.volumeTotalCapacity ?? 0),
                Int64(values?.volumeAvailableCapacity ?? 0)
            )
        }.value

        guard !Task.isCancelled else { return }
        libraryBytes = snapshot.0
        totalCapacity = snapshot.1
        availableCapacity = snapshot.2
    }
}


// MARK: - Stage 18 Smart Collections

private struct ComicPortSmartCollectionsView: View {
    @EnvironmentObject var store: LibraryStore
    @Environment(\.panelAccentColor) private var accentColor

    @State private var showCreate = false

    private let columns = [
        GridItem(
            .adaptive(minimum: 210, maximum: 310),
            spacing: 14
        )
    ]

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 22) {
                    HStack {
                        VStack(alignment: .leading, spacing: 5) {
                            Text("Smart Collections")
                                .font(.largeTitle.bold())
                            Text(
                                "Dynamic shelves that update automatically as your library changes."
                            )
                            .foregroundStyle(.secondary)
                        }

                        Spacer()

                        Button {
                            showCreate = true
                        } label: {
                            Label(
                                "New Smart Collection",
                                systemImage: "plus"
                            )
                        }
                        .buttonStyle(.borderedProminent)
                    }

                    Text("BUILT-IN")
                        .font(.caption.bold())
                        .foregroundStyle(.secondary)

                    LazyVGrid(
                        columns: columns,
                        alignment: .leading,
                        spacing: 14
                    ) {
                        ForEach(ComicPortBuiltInCollection.allCases) {
                            collection in

                            let books = store.books(for: collection)

                            NavigationLink {
                                DashboardBookCollectionView(
                                    title: collection.localizedName,
                                    books: books
                                )
                            } label: {
                                smartCollectionCard(
                                    title: collection.localizedName,
                                    subtitle: String(localized: "\(books.count) comics"),
                                    icon: collection.systemImage,
                                    emphasized: false
                                )
                            }
                            .buttonStyle(.plain)
                        }
                    }

                    HStack {
                        Text("MY SMART COLLECTIONS")
                            .font(.caption.bold())
                            .foregroundStyle(.secondary)

                        Spacer()

                        Text("\(store.smartCollections.count)")
                            .font(.caption.monospacedDigit())
                            .foregroundStyle(.tertiary)
                    }

                    if store.smartCollections.isEmpty {
                        VStack(alignment: .leading, spacing: 8) {
                            Label(
                                "Create your first rule-based shelf",
                                systemImage: "wand.and.stars"
                            )
                            .font(.headline)

                            Text(
                                "Combine title, rating, reading status, favorite, PDF/archive and manga rules."
                            )
                            .font(.caption)
                            .foregroundStyle(.secondary)
                        }
                        .padding(18)
                        .frame(
                            maxWidth: .infinity,
                            alignment: .leading
                        )
                        .background(
                            .white.opacity(0.035),
                            in: RoundedRectangle(cornerRadius: 14)
                        )
                    } else {
                        LazyVGrid(
                            columns: columns,
                            alignment: .leading,
                            spacing: 14
                        ) {
                            ForEach(store.smartCollections) { collection in
                                let books = store.books(for: collection)

                                NavigationLink {
                                    DashboardBookCollectionView(
                                        title: collection.name,
                                        books: books
                                    )
                                } label: {
                                    smartCollectionCard(
                                        title: collection.name,
                                        subtitle: String(localized: "\(books.count) comics"),
                                        icon: "slider.horizontal.3",
                                        emphasized: true
                                    )
                                }
                                .buttonStyle(.plain)
                                .contextMenu {
                                    Button(
                                        "Delete Smart Collection",
                                        role: .destructive
                                    ) {
                                        store.deleteSmartCollection(
                                            collection.id
                                        )
                                    }
                                }
                            }
                        }
                    }
                }
                .padding(20)
            }
            .comicHubSurface().navigationTitle("Smart Collections")
            .sheet(isPresented: $showCreate) {
                ComicPortCreateSmartCollectionView()
                    .environmentObject(store)
            }
        }
    }

    private func smartCollectionCard(
        title: String,
        subtitle: String,
        icon: String,
        emphasized: Bool
    ) -> some View {
        HStack(spacing: 14) {
            Image(systemName: icon)
                .font(.title2)
                .foregroundStyle(
                    emphasized ? accentColor : .secondary
                )
                .frame(width: 48, height: 48)
                .background(
                    (emphasized
                        ? accentColor.opacity(0.16)
                        : Color.white.opacity(0.05)),
                    in: RoundedRectangle(cornerRadius: 12)
                )

            VStack(alignment: .leading, spacing: 4) {
                Text(title)
                    .font(.headline)
                    .foregroundStyle(.primary)
                    .lineLimit(2)

                Text(subtitle)
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }

            Spacer()

            Image(systemName: "chevron.right")
                .font(.caption.bold())
                .foregroundStyle(.tertiary)
        }
        .padding(16)
        .frame(
            maxWidth: .infinity,
            minHeight: 82,
            alignment: .leading
        )
        .background(
            .white.opacity(0.035),
            in: RoundedRectangle(cornerRadius: 14)
        )
        .overlay(
            RoundedRectangle(cornerRadius: 14)
                .stroke(.white.opacity(0.055))
        )
    }
}

private struct ComicPortCreateSmartCollectionView: View {
    @EnvironmentObject var store: LibraryStore
    @Environment(\.dismiss) private var dismiss

    @State private var name = ""
    @State private var titleContains = ""
    @State private var minimumRating = 0
    @State private var status = "Any"
    @State private var favoritesOnly = false
    @State private var format: ComicPortSmartFormat = .any
    @State private var mangaOnly = false

    var body: some View {
        NavigationStack {
            Form {
                Section("Collection") {
                    TextField("Name", text: $name)
                    TextField(
                        "Title contains (optional)",
                        text: $titleContains
                    )
                }.comicHubRowSurface()

                Section("Rules") {
                    Picker(
                        "Reading Status",
                        selection: $status
                    ) {
                        Text("Any").tag("Any")
                        ForEach(ReadingStatus.allCases) { option in
                            Text(option.localizedName)
                                .tag(option.rawValue)
                        }
                    }

                    Picker(
                        "Minimum Rating",
                        selection: $minimumRating
                    ) {
                        ForEach(0...5, id: \.self) { rating in
                            Text(
                                rating == 0
                                    ? String(localized: "Any")
                                    : String(localized: "\(rating)+ stars")
                            )
                            .tag(rating)
                        }
                    }

                    Picker("Format", selection: $format) {
                        ForEach(ComicPortSmartFormat.allCases) {
                            option in
                            Text(option.localizedName).tag(option)
                        }
                    }

                    Toggle(
                        "Favorites only",
                        isOn: $favoritesOnly
                    )

                    Toggle(
                        "Manga / right-to-left only",
                        isOn: $mangaOnly
                    )
                }.comicHubRowSurface()

                Section {
                    Text(
                        "Smart Collections are filters, not duplicate files. A comic can appear in any number of collections without using extra storage."
                    )
                    .font(.caption)
                    .foregroundStyle(.secondary)
                }.comicHubRowSurface()
            }
            .comicHubSurface().navigationTitle("New Smart Collection")
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") {
                        dismiss()
                    }
                }

                ToolbarItem(placement: .confirmationAction) {
                    Button("Create") {
                        store.createSmartCollection(
                            name: name,
                            titleContains: titleContains,
                            minimumRating: minimumRating,
                            statusRawValue: status,
                            favoritesOnly: favoritesOnly,
                            format: format,
                            mangaOnly: mangaOnly
                        )
                        dismiss()
                    }
                    .disabled(
                        name.trimmingCharacters(
                            in: .whitespacesAndNewlines
                        ).isEmpty
                    )
                }
            }
        }
        #if targetEnvironment(macCatalyst)
        .frame(
            minWidth: 560,
            idealWidth: 620,
            minHeight: 520,
            idealHeight: 600
        )
        #endif
    }
}

// MARK: - Stage 18 Sources & Sync

private struct ComicPortSourcesSyncView: View {
    @EnvironmentObject var store: LibraryStore
    @Environment(\.panelAccentColor) private var accentColor

    @State private var showSourceFolderPicker = false
    @State private var showSyncFolderPicker = false

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 18) {
                    HStack {
                        VStack(alignment: .leading, spacing: 5) {
                            Text("Sources & Sync")
                                .font(.largeTitle.bold())

                            Text(
                                "Watch local comic folders and keep reading state in a portable sync folder."
                            )
                            .foregroundStyle(.secondary)
                        }

                        Spacer()
                    }

                    sourcePanel
                    syncPanel
                    privacyPanel
                }
                .padding(20)
            }
            .comicHubSurface().navigationTitle("Sources & Sync")
        }
        .fileImporter(
            isPresented: $showSourceFolderPicker,
            allowedContentTypes: [.folder],
            allowsMultipleSelection: false
        ) { result in
            if case .success(let urls) = result,
               let folder = urls.first {
                store.addSourceFolder(folder)
            }
        }
        .fileImporter(
            isPresented: $showSyncFolderPicker,
            allowedContentTypes: [.folder],
            allowsMultipleSelection: false
        ) { result in
            if case .success(let urls) = result,
               let folder = urls.first {
                store.setComicPortSyncFolder(folder)
            }
        }
    }

    private var sourcePanel: some View {
        VStack(alignment: .leading, spacing: 14) {
            HStack {
                Label(
                    "Local Sources",
                    systemImage: "folder.badge.gearshape"
                )
                .font(.title3.bold())

                Spacer()

                if store.sourceScanInProgress {
                    ProgressView()
                        .controlSize(.small)
                }

                Button {
                    Task {
                        await store.scanAllSourceFolders()
                    }
                } label: {
                    Label(
                        "Scan",
                        systemImage: "arrow.clockwise"
                    )
                }
                .disabled(
                    store.sourceFolders.isEmpty ||
                    store.sourceScanInProgress
                )

                Button {
                    showSourceFolderPicker = true
                } label: {
                    Label(
                        "Add Folder",
                        systemImage: "plus"
                    )
                }
                .buttonStyle(.borderedProminent)
            }

            Text(
                "Reader Hub recursively checks these folders for new PDF/CBZ/CBR/RAR/7z/CB7/CBT/ZIP/TAR comics. Only newly detected files are queued for import."
            )
            .font(.caption)
            .foregroundStyle(.secondary)

            if store.sourceFolders.isEmpty {
                sourceEmptyState
            } else {
                ForEach(store.sourceFolders) { source in
                    sourceRow(source)
                }
            }
        }
        .padding(18)
        .background(
            .white.opacity(0.035),
            in: RoundedRectangle(cornerRadius: 16)
        )
    }

    private var sourceEmptyState: some View {
        HStack(spacing: 12) {
            Image(systemName: "folder.badge.plus")
                .font(.title2)
                .foregroundStyle(accentColor)

            VStack(alignment: .leading, spacing: 3) {
                Text("No source folders yet")
                    .font(.headline)
                Text(
                    "Add your Comics folder once; later scans only inspect new/changed file fingerprints."
                )
                .font(.caption)
                .foregroundStyle(.secondary)
            }
        }
        .padding(.vertical, 8)
    }

    private func sourceRow(
        _ source: ComicPortSourceFolder
    ) -> some View {
        HStack(spacing: 14) {
            Image(systemName: "folder.fill")
                .font(.title2)
                .foregroundStyle(accentColor)
                .frame(width: 42)

            VStack(alignment: .leading, spacing: 4) {
                Text(source.displayName)
                    .font(.headline)

                Text(source.originalPath)
                    .font(.caption2.monospaced())
                    .foregroundStyle(.tertiary)
                    .lineLimit(1)

                HStack(spacing: 10) {
                    Text(
                        "\(source.lastFoundCount) supported"
                    )
                    Text(
                        "• \(source.lastImportedCount) new last scan"
                    )

                    if let last = source.lastScannedAt {
                        Text(
                            "• \(last.formatted(date: .abbreviated, time: .shortened))"
                        )
                    }
                }
                .font(.caption)
                .foregroundStyle(.secondary)

                if let error = source.lastError {
                    Text(error)
                        .font(.caption)
                        .foregroundStyle(.orange)
                }
            }

            Spacer()

            Menu {
                Button("Scan This Folder") {
                    Task {
                        await store.scanSourceFolder(source.id)
                    }
                }

                Button("Forget Scan History") {
                    store.clearSourceSeenHistory(source.id)
                }

                Divider()

                Button(
                    "Remove Source",
                    role: .destructive
                ) {
                    store.removeSourceFolder(source.id)
                }
            } label: {
                Image(systemName: "ellipsis.circle")
                    .font(.title3)
            }
            .menuStyle(.borderlessButton)
        }
        .padding(12)
        .background(
            .white.opacity(0.025),
            in: RoundedRectangle(cornerRadius: 12)
        )
    }

    private var syncPanel: some View {
        VStack(alignment: .leading, spacing: 14) {
            HStack {
                Label(
                    "Reader Hub Sync Folder",
                    systemImage: "arrow.triangle.2.circlepath"
                )
                .font(.title3.bold())

                Spacer()

                Button {
                    store.syncComicPortNow()
                } label: {
                    Label(
                        "Sync Now",
                        systemImage: "arrow.clockwise"
                    )
                }
                .disabled(store.syncLocation == nil)

                Button {
                    showSyncFolderPicker = true
                } label: {
                    Label(
                        store.syncLocation == nil
                            ? String(localized: "Choose Folder")
                            : String(localized: "Change Folder"),
                        systemImage: "folder"
                    )
                }
                .buttonStyle(.borderedProminent)
            }

            if let location = store.syncLocation {
                HStack(spacing: 12) {
                    Image(systemName: "externaldrive.fill.badge.checkmark")
                        .font(.title2)
                        .foregroundStyle(.green)

                    VStack(alignment: .leading, spacing: 4) {
                        Text(location.displayName)
                            .font(.headline)

                        Text(store.syncStatusMessage)
                            .font(.caption)
                            .foregroundStyle(.secondary)

                        if let last = store.syncLastRun {
                            Text(
                                "Last sync: \(last.formatted(date: .abbreviated, time: .shortened))"
                            )
                            .font(.caption2)
                            .foregroundStyle(.tertiary)
                        }
                    }

                    Spacer()

                    Button(
                        "Disconnect",
                        role: .destructive
                    ) {
                        store.clearComicPortSyncFolder()
                    }
                }
                .padding(12)
                .background(
                    .white.opacity(0.025),
                    in: RoundedRectangle(cornerRadius: 12)
                )
            } else {
                HStack(spacing: 12) {
                    Image(systemName: "externaldrive")
                        .font(.title2)
                        .foregroundStyle(.secondary)

                    VStack(alignment: .leading, spacing: 4) {
                        Text("No sync folder selected")
                            .font(.headline)

                        Text(
                            "Choose a normal folder, iCloud Drive folder or another macOS-synced folder."
                        )
                        .font(.caption)
                        .foregroundStyle(.secondary)
                    }
                }
            }

            Text(
                "Reader Hub writes a small ComicPort-Sync-v1.json file. It syncs reading progress, status, favorites, ratings, daily goal and mapped reading history — not the comic files themselves."
            )
            .font(.caption)
            .foregroundStyle(.secondary)
        }
        .padding(18)
        .background(
            .white.opacity(0.035),
            in: RoundedRectangle(cornerRadius: 16)
        )
    }

    private var privacyPanel: some View {
        VStack(alignment: .leading, spacing: 9) {
            Label(
                "Local-first by design",
                systemImage: "lock.shield.fill"
            )
            .font(.headline)
            .foregroundStyle(.green)

            Text(
                "Reader Hub does not connect to a Reader Hub server. Source scanning happens on this Mac. Sync Folder uses a folder you explicitly choose; if that folder is backed by iCloud Drive or another provider, macOS/provider software handles the network transfer."
            )
            .font(.caption)
            .foregroundStyle(.secondary)

            Text(
                "Performance 10: recursive folder enumeration runs off the main thread, known file fingerprints prevent repeated imports, sync is metadata-only, and automatic sync writes are debounced."
            )
            .font(.caption)
            .foregroundStyle(.secondary)
        }
        .padding(18)
        .background(
            .green.opacity(0.06),
            in: RoundedRectangle(cornerRadius: 16)
        )
    }
}




private struct ComicQuickPreviewView: View {
    @EnvironmentObject var store: LibraryStore
    @Environment(\.dismiss) private var dismiss
    let bookID: UUID

    private var book: ComicBook? { store.books.first { $0.id == bookID } }

    var body: some View {
        NavigationStack {
            Group {
                if let book {
                    HStack(alignment: .top, spacing: 22) {
                        CachedCoverImage(
                            url: store.coverURL(for: book),
                            comicType: book.type, revision: book.coverRevision,
                            maxPixelSize: 900
                        )
                        .frame(width: 230, height: 350)

                        VStack(alignment: .leading, spacing: 12) {
                            Text(book.displayTitle)
                                .font(.largeTitle.bold())

                            Label(
                                "\(book.pageCount) pages",
                                systemImage: "book.pages"
                            )

                            Label(
                                "\(book.displayProgressPercent)% read",
                                systemImage: "chart.line.uptrend.xyaxis"
                            )

                            ProgressView(value: book.displayProgress)

                            if let info = store.loadOfflineInfo(
                                bookID: book.id
                            ) {
                                if let series = info.series {
                                    LabeledContent(
                                        "Series",
                                        value: series
                                    )
                                }

                                if let issue = info.issue {
                                    LabeledContent(
                                        "Issue",
                                        value: issue
                                    )
                                }

                                if let publisher = info.publisher {
                                    LabeledContent(
                                        "Publisher",
                                        value: publisher
                                    )
                                }

                                if !info.summary.isEmpty {
                                    Text(info.summary)
                                        .foregroundStyle(.secondary)
                                        .lineLimit(8)
                                }
                            }

                            Spacer()

                            NavigationLink {
                                BookDetailView(bookID: book.id)
                            } label: {
                                Label(
                                    "Open Details",
                                    systemImage: "info.circle"
                                )
                            }
                            .buttonStyle(.borderedProminent)
                        }
                        .frame(
                            maxWidth: 460,
                            alignment: .leading
                        )
                    }
                    .padding(24)
                } else {
                    ContentUnavailableView(
                        "Comic unavailable",
                        systemImage: "book.closed",
                        description: Text(
                            "This comic is no longer in the library."
                        )
                    )
                }
            }
        }
        .comicHubSurface().navigationTitle("Quick Preview")
        .toolbar {
            ToolbarItem(placement: .confirmationAction) {
                Button("Done") {
                    dismiss()
                }
            }
        }
        #if targetEnvironment(macCatalyst)
        .frame(minWidth: 760, minHeight: 480)
        #endif
    }
}

private struct ComicPortLibraryToolsView: View {
    @EnvironmentObject var store: LibraryStore
    @State private var duplicates: [ComicPortDuplicateGroup] = []
    @State private var storage: [ComicPortSeriesStorage] = []
    @State private var scanning = false

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 18) {
                    HStack {
                        VStack(alignment: .leading, spacing: 4) {
                            Text("Library Tools").font(.largeTitle.bold())
                            Text("Exact duplicate detection and storage-by-series analysis run locally.")
                                .foregroundStyle(.secondary)
                        }
                        Spacer()
                        Button {
                            Task { await refresh() }
                        } label: {
                            Label(scanning ? String(localized: "Scanning…") : String(localized: "Refresh"), systemImage: "arrow.clockwise")
                        }
                        .buttonStyle(.borderedProminent)
                        .disabled(scanning)
                    }

                    VStack(alignment: .leading, spacing: 12) {
                        Label("Exact Duplicates", systemImage: "doc.on.doc.fill")
                            .font(.title2.bold())
                        if scanning && duplicates.isEmpty { ProgressView() }
                        else if duplicates.isEmpty {
                            Label("No byte-for-byte duplicates found", systemImage: "checkmark.circle.fill")
                                .foregroundStyle(.green)
                        } else {
                            ForEach(duplicates) { group in
                                VStack(alignment: .leading, spacing: 6) {
                                    Text("\(group.bookIDs.count) identical files").font(.headline)
                                    ForEach(Array(group.titles.enumerated()), id: \.offset) { _, title in
                                        Text(title).font(.caption).foregroundStyle(.secondary)
                                    }
                                }
                                .padding(12)
                                .background(.white.opacity(0.035), in: RoundedRectangle(cornerRadius: 12))
                            }
                        }
                    }
                    .padding(18)
                    .background(.white.opacity(0.035), in: RoundedRectangle(cornerRadius: 16))

                    VStack(alignment: .leading, spacing: 12) {
                        Label("Storage by Series", systemImage: "internaldrive.fill")
                            .font(.title2.bold())
                        ForEach(storage.prefix(40)) { row in
                            HStack {
                                VStack(alignment: .leading, spacing: 2) {
                                    Text(row.series).font(.headline)
                                    Text("\(row.comicCount) comic(s)").font(.caption).foregroundStyle(.secondary)
                                }
                                Spacer()
                                Text(ByteCountFormatter.string(fromByteCount: row.bytes, countStyle: .file))
                                    .monospacedDigit()
                            }
                            Divider().opacity(0.12)
                        }
                    }
                    .padding(18)
                    .background(.white.opacity(0.035), in: RoundedRectangle(cornerRadius: 16))
                }
                .padding(20)
            }
            .task { await refresh() }
        }
    }

    @MainActor private func refresh() async {
        guard !scanning else { return }
        scanning = true
        async let d = store.exactDuplicateGroups()
        async let s = store.storageBySeries()
        duplicates = await d
        storage = await s
        scanning = false
    }
}

private struct ComicPortCommandPalette: View {
    @EnvironmentObject var store: LibraryStore
    @Environment(\.dismiss) private var dismiss
    @Binding var selection: DashboardSection
    @Binding var quickReader: DashboardQuickReaderRoute?
    @Binding var showImporter: Bool
    @State private var query = ""

    private var matchingBooks: [ComicBook] {
        guard !query.isEmpty else { return Array(store.recentlyRead.prefix(6)) }
        return Array(store.libraryBooks.filter {
            $0.title.localizedCaseInsensitiveContains(query)
        }.prefix(12))
    }

    var body: some View {
        VStack(spacing: 0) {
            HStack {
                Image(systemName: "command")
                TextField("Type a command or comic title…", text: $query)
                    .textFieldStyle(.plain)
            }
            .font(.title3)
            .padding(16)

            Divider().opacity(0.16)

            ScrollView {
                VStack(alignment: .leading, spacing: 8) {
                    paletteButton(String(localized: "Import Comics"), "square.and.arrow.down") { showImporter = true; dismiss() }
                    paletteButton(String(localized: "Library"), "books.vertical.fill") { selection = .library; dismiss() }
                    paletteButton(String(localized: "Smart Collections"), "rectangle.3.group.fill") { selection = .smartCollections; dismiss() }
                    paletteButton(String(localized: "Library Tools"), "wrench.and.screwdriver.fill") { selection = .libraryTools; dismiss() }
                    paletteButton(String(localized: "Sources & Sync"), "externaldrive") { selection = .sourcesSync; dismiss() }
                    paletteButton(String(localized: "Settings"), "gearshape") { selection = .settings; dismiss() }

                    Divider().opacity(0.16).padding(.vertical, 6)
                    Text(query.isEmpty ? String(localized: "RECENT") : String(localized: "COMICS"))
                        .font(.caption.bold()).foregroundStyle(.secondary)
                    ForEach(matchingBooks) { book in
                        paletteButton(book.title, "book.closed") {
                            quickReader = DashboardQuickReaderRoute(id: book.id)
                            dismiss()
                        }
                    }
                }
                .padding(12)
            }
        }
        #if targetEnvironment(macCatalyst)
        .frame(width: 620, height: 560)
        #endif
    }

    private func paletteButton(_ title: String, _ icon: String, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            HStack(spacing: 12) {
                Image(systemName: icon).frame(width: 24)
                Text(title).lineLimit(1)
                Spacer()
            }
            .padding(.horizontal, 12)
            .frame(height: 42)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
    }
}

// MARK: - Bottom Bar

private struct DashboardBottomBar: View {
    @Environment(\.panelAccentColor) private var accentColor
    @Binding var selection: DashboardSection

    private let tabs: [(DashboardSection, String, String)] = [
        (.home, String(localized: "Home"), "house.fill"),
        (.library, String(localized: "Library"), "books.vertical.fill"),
        (.characters, String(localized: "Characters"), "person.3.fill"),
        (.achievements, String(localized: "Achievements"), "trophy.fill"),
        (.settings, String(localized: "Settings"), "gearshape.fill")
    ]

    var body: some View {
        HStack(spacing: 4) {
            ForEach(Array(tabs.indices), id: \.self) { index in
                let tab = tabs[index]
                Button {
                    withAnimation(.easeInOut(duration: 0.18)) { selection = tab.0 }
                } label: {
                    VStack(spacing: 3) {
                        Image(systemName: tab.2).font(.system(size: 18, weight: .semibold))
                        Text(tab.1).font(.caption2)
                    }
                    .foregroundStyle(selection == tab.0 ? accentColor : Color.secondary)
                    .frame(maxWidth: .infinity)
                    .frame(height: 56)
                    .background(selection == tab.0 ? accentColor.opacity(0.11) : Color.clear, in: RoundedRectangle(cornerRadius: 12))
                }
                .buttonStyle(.plain)
            }
        }
        .padding(6)
        .comicHubMaterial(.ultraThinMaterial, in: RoundedRectangle(cornerRadius: 18))
        .overlay(RoundedRectangle(cornerRadius: 18).stroke(.white.opacity(0.07)))
        .shadow(color: .black.opacity(0.35), radius: 18, y: 8)
    }
}

// MARK: - Formatting

private func formatNumber(_ value: Int) -> String {
    value.formatted(.number.grouping(.automatic))
}

func shortDuration(_ seconds: TimeInterval) -> String {
    let totalMinutes = Int(seconds) / 60
    let hours = totalMinutes / 60
    let minutes = totalMinutes % 60
    if hours > 0 { return String(localized: "\(hours)h \(minutes)m") }
    return String(localized: "\(minutes)m")
}

private func byteString(_ bytes: Int64) -> String {
    ByteCountFormatter.string(fromByteCount: bytes, countStyle: .file)
}

// Shared by the home page and the collection browser; cover loading stays cached/bounded.
struct BookHubShelfPanel: View {
    @EnvironmentObject var store: LibraryStore
    let title: String
    let icon: String
    let books: [ComicBook]
    var spacious = false
    private let gold = Color(red: 0.83, green: 0.65, blue: 0.40)

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            HStack(alignment: .top) {
                VStack(alignment: .leading, spacing: 5) {
                    Label(title, systemImage: icon)
                        .font(.system(.title3, design: .serif, weight: .semibold)).lineLimit(2)
                    Text("\(books.count) books").font(.caption).foregroundStyle(gold)
                }
                Spacer(minLength: 4)
                Image(systemName: "chevron.right").font(.caption.weight(.semibold)).foregroundStyle(gold)
            }.padding(20)
            GeometryReader { geometry in
                // The shelf surface is 18% above the artwork’s bottom edge.
                // Bottom anchoring keeps that surface aligned even when the image crops.
                let artworkHeight = max(geometry.size.height, geometry.size.width / 3)
                let shelfInset = artworkHeight * 0.18
                let coverWidth: CGFloat = spacious
                    ? min(128, max(36, (geometry.size.width - 74) / 4), max(36, (geometry.size.height - shelfInset - 14) / 1.54))
                    : 44
                ZStack(alignment: .bottom) {
                    Image("BookHubShelfBackdrop").resizable().scaledToFill()
                        .frame(width: geometry.size.width, height: geometry.size.height, alignment: .bottom).clipped()
                        .accessibilityHidden(true)
                    HStack(alignment: .bottom, spacing: 7) {
                        ForEach(Array(books.prefix(4))) { book in
                            CachedCoverImage(url: store.coverURL(for: book), comicType: book.type, revision: book.coverRevision, maxPixelSize: spacious ? 420 : 180)
                                .frame(width: coverWidth, height: coverWidth * 1.54)
                                .background(.black.opacity(0.25))
                                .clipShape(RoundedRectangle(cornerRadius: 2))
                                .overlay(alignment: .leading) { Rectangle().fill(.white.opacity(0.15)).frame(width: 2) }
                                .shadow(color: .black.opacity(0.7), radius: 2, x: 2, y: 1)
                        }
                        if books.isEmpty {
                            Image(systemName: icon).font(.system(size: 30, weight: .ultraLight))
                                .foregroundStyle(gold.opacity(0.35)).frame(height: 68)
                        }
                        Spacer(minLength: 5)
                    }.padding(.horizontal, 22).padding(.bottom, shelfInset)

                }
            }.frame(height: spacious ? 246 : 112).clipped()
        }
        .foregroundStyle(Color(red: 0.96, green: 0.91, blue: 0.82))
        .background(LinearGradient(colors: [Color(red: 0.24, green: 0.16, blue: 0.10), Color(red: 0.13, green: 0.085, blue: 0.05)], startPoint: .topLeading, endPoint: .bottomTrailing))
        .clipShape(RoundedRectangle(cornerRadius: 14))
        .overlay(RoundedRectangle(cornerRadius: 14).stroke(gold.opacity(0.23)))
        .accessibilityElement(children: .ignore)
        .accessibilityLabel("\(title), \(books.count) books")
    }
}

struct BookHubAuthorAvatar: View {
    let name: String
    var size: CGFloat = 88
    private let authors = ["Robert Louis Stevenson", "Arthur Conan Doyle", "Bram Stoker", "Charles Dickens", "H. G. Wells", "Jane Austen", "Lewis Carroll", "Mary Shelley", "Oscar Wilde"]
    private var portraitIndex: Int? { authors.firstIndex { BookLibraryQuery.fold($0) == BookLibraryQuery.fold(name) } }
    // The illustrated sheet is not an exact grid. Crop each portrait around its
    // own centre, inside its baked-in rim, so neighbouring portraits never leak in.
    private let portraitCenters: [CGPoint] = [
        CGPoint(x: 229, y: 206), CGPoint(x: 628, y: 204), CGPoint(x: 1020, y: 205),
        CGPoint(x: 227, y: 598), CGPoint(x: 625, y: 599), CGPoint(x: 1023, y: 600),
        CGPoint(x: 232, y: 986), CGPoint(x: 629, y: 986), CGPoint(x: 1027, y: 986)
    ]
    var body: some View {
        Group {
            if let index = portraitIndex, UIImage(named: "BookHubAuthorPortraits") != nil {
                let scale = size / 334
                let center = portraitCenters[index]
                Image("BookHubAuthorPortraits").resizable()
                    .frame(width: 1254 * scale, height: 1254 * scale)
                    .offset(x: (627 - center.x) * scale, y: (627 - center.y) * scale)
                    .frame(width: size, height: size).clipped()
            } else {
                ZStack {
                    LinearGradient(colors: [Color(red: 0.44, green: 0.32, blue: 0.21), Color(red: 0.16, green: 0.12, blue: 0.09)], startPoint: .topLeading, endPoint: .bottomTrailing)
                    Text(name.split(separator: " ").prefix(2).compactMap(\.first).map(String.init).joined())
                        .font(.system(size: size * 0.28, weight: .medium, design: .serif)).foregroundStyle(.white.opacity(0.8))
                }.frame(width: size, height: size)
            }
        }
        .clipShape(Circle())
        .overlay(Circle().stroke(Color(red: 0.76, green: 0.59, blue: 0.37).opacity(0.65), lineWidth: 1))
        .shadow(color: .black.opacity(0.35), radius: 6, y: 3)
        .accessibilityHidden(true)
    }
}

// MARK: - Comic Hub

enum ComicHubSceneTheme: String, CaseIterable, Identifiable {
    case city, cavern, workshop, forest, manor
    var id: String { rawValue }
    var title: String {
        switch self {
        case .city: return String(localized: "Crimson City")
        case .cavern: return String(localized: "Night Cavern")
        case .workshop: return String(localized: "Shore Workshop")
        case .forest: return String(localized: "Lost Forest")
        case .manor: return String(localized: "Golden Hall")
        }
    }
    var detail: String {
        switch self {
        case .city: return String(localized: "Night skyline · navy and crimson")
        case .cavern: return String(localized: "Underground command center · charcoal and ice blue")
        case .workshop: return String(localized: "Comic workshop and empty display cases · red and gold")
        case .forest: return String(localized: "A forgotten plane among the vines · moss and emerald")
        case .manor: return String(localized: "Fireplace, night city and Comic Hub in the sky · yellow and gold")
        }
    }
    var symbol: String {
        switch self {
        case .city: return "building.2.fill"
        case .cavern: return "mountain.2.fill"
        case .workshop: return "wrench.and.screwdriver.fill"
        case .forest: return "leaf.fill"
        case .manor: return "flame.fill"
        }
    }
    var headline: String {
        switch self {
        case .city: return String(localized: "A NEW UNIVERSE\nON EVERY PAGE.")
        case .cavern: return String(localized: "THE SECRET BASE\nOF YOUR STORIES.")
        case .workshop: return String(localized: "NEW IDEAS.\nNEW UNIVERSES.")
        case .forest: return String(localized: "EVERY STORY\nA DISCOVERY.")
        case .manor: return String(localized: "CITY LIGHTS.\nYOUR STORIES.")
        }
    }
    var subtitle: String {
        switch self {
        case .city: return String(localized: "Your heroes, your stories, your own collection.")
        case .cavern: return String(localized: "Night outside. Universes to explore inside.")
        case .workshop: return String(localized: "The ocean on the horizon. The next story on your desk.")
        case .forest: return String(localized: "Deep in the green, universes waiting to be discovered.")
        case .manor: return String(localized: "By the warmth of the fireplace, on to the next page.")
        }
    }
    var heroHeight: CGFloat {
        switch self {
        case .manor: return 500
        case .cavern: return 380
        case .forest: return 340
        case .city, .workshop: return 300
        }
    }
    // The shell observes this same key and rebuilds themed surfaces when it changes.
    static var selected: Self {
        Self(rawValue: UserDefaults.standard.string(forKey: "ComicPort.ComicHub.sceneTheme") ?? "city") ?? .city
    }
}

enum ComicHubPalette {
    private static var scene: ComicHubSceneTheme { .selected }
    static var canvas: Color {
        switch scene {
        case .city: return Color(red: 0.035, green: 0.050, blue: 0.095)
        case .cavern: return Color(red: 0.025, green: 0.040, blue: 0.050)
        case .workshop: return Color(red: 0.060, green: 0.025, blue: 0.030)
        case .forest: return Color(red: 0.025, green: 0.060, blue: 0.040)
        case .manor: return Color(red: 0.085, green: 0.060, blue: 0.025)
        }
    }
    static var surface: Color {
        switch scene {
        case .city: return Color(red: 0.075, green: 0.100, blue: 0.165)
        case .cavern: return Color(red: 0.065, green: 0.095, blue: 0.115)
        case .workshop: return Color(red: 0.135, green: 0.055, blue: 0.060)
        case .forest: return Color(red: 0.060, green: 0.125, blue: 0.080)
        case .manor: return Color(red: 0.175, green: 0.125, blue: 0.050)
        }
    }
    static var red: Color {
        switch scene {
        case .city: return Color(red: 0.96, green: 0.25, blue: 0.30)
        case .cavern: return Color(red: 0.30, green: 0.78, blue: 0.90)
        case .workshop: return Color(red: 0.82, green: 0.18, blue: 0.20)
        case .forest: return Color(red: 0.48, green: 0.82, blue: 0.37)
        case .manor: return Color(red: 1.0, green: 0.78, blue: 0.22)
        }
    }
    static var blue: Color {
        switch scene {
        case .city: return Color(red: 0.25, green: 0.57, blue: 1.0)
        case .cavern: return Color(red: 0.42, green: 0.70, blue: 0.82)
        case .workshop: return Color(red: 0.94, green: 0.73, blue: 0.32)
        case .forest: return Color(red: 0.34, green: 0.72, blue: 0.52)
        case .manor: return Color(red: 0.94, green: 0.70, blue: 0.28)
        }
    }
    static var onAccent: Color { (scene == .city || scene == .workshop) ? .white : Color(red: 0.035, green: 0.045, blue: 0.05) }
    static var cream: Color {
        switch scene {
        case .city: return Color(red: 0.97, green: 0.95, blue: 0.88)
        case .cavern: return Color(red: 0.89, green: 0.95, blue: 0.96)
        case .workshop: return Color(red: 0.98, green: 0.94, blue: 0.85)
        case .forest: return Color(red: 0.92, green: 0.97, blue: 0.85)
        case .manor: return Color(red: 1.0, green: 0.96, blue: 0.83)
        }
    }
}

private struct MangaHubThemeKey: EnvironmentKey { static let defaultValue = false }

private struct ComicHubThemeKey: EnvironmentKey { static let defaultValue = false }
extension EnvironmentValues {
    var mangaHubEnabled: Bool {
        get { self[MangaHubThemeKey.self] }
        set { self[MangaHubThemeKey.self] = newValue }
    }
    var comicHubEnabled: Bool {
        get { self[ComicHubThemeKey.self] }
        set { self[ComicHubThemeKey.self] = newValue }
    }
}

private struct ComicHubSurfaceModifier: ViewModifier {
    @Environment(\.comicHubEnabled) private var inheritedTheme
    @Environment(\.mangaHubEnabled) private var mangaTheme
    let enabled: Bool?
    @ViewBuilder func body(content: Content) -> some View {
        if enabled ?? inheritedTheme {
            content.scrollContentBackground(.hidden)
                .background(ComicHubPalette.canvas.ignoresSafeArea())
                .toolbarBackground(ComicHubPalette.canvas, for: .navigationBar)
                .toolbarBackground(.visible, for: .navigationBar)
                .presentationBackground(ComicHubPalette.canvas)
        } else if mangaTheme {
            content.scrollContentBackground(.hidden)
                .background(MangaHubStyle.ink.ignoresSafeArea())
                .toolbarBackground(MangaHubStyle.ink, for: .navigationBar)
                .toolbarBackground(.visible, for: .navigationBar)
                .presentationBackground(MangaHubStyle.ink)
        } else { content }
    }
}

extension View {
    func comicHubSurface(when enabled: Bool? = nil) -> some View {
        modifier(ComicHubSurfaceModifier(enabled: enabled))
    }
}

private struct ComicHubHomeView: View {
    @EnvironmentObject var store: LibraryStore
    @Binding var selection: DashboardSection
    @State private var activeReader: DashboardReaderRoute?
    @AppStorage("ComicPort.ComicHub.collectionLayout") private var collectionLayout = "covers"
    @State private var seriesCount = 0
    @State private var characterCount = 0
    private var books: [ComicBook] { store.profileLibraryBooks }
    private var reading: [ComicBook] { Array(store.profileBooks(with: .reading).prefix(8)) }
    private var recent: [ComicBook] { Array(store.profileRecentlyAdded.prefix(10)) }
    private var featured: ComicBook? { reading.first ?? recent.first }
    private var revision: String { books.map { "\($0.id)|\($0.title)" }.joined(separator: ";") }

    var body: some View {
        ScrollView {
            LazyVStack(alignment: .leading, spacing: 28) {
                hero
                VStack(spacing: 10) {
                    CompactComicFactBar()
                    CompactComicRecommendationBar()
                }
                shelves
                comicRow(title: String(localized: "CONTINUE THE ADVENTURE"), subtitle: String(localized: "From the last panel to the next page."), books: reading, destination: .reading)
                discoveries
                comicRow(title: String(localized: "NEW ON YOUR SHELF"), subtitle: String(localized: "The newest issues in your collection."), books: recent, destination: .recentAdded)
                VStack(alignment: .leading, spacing: 16) {
                    sectionHeader(String(localized: "YOUR READING RHYTHM"), subtitle: String(localized: "Your goals and comics calendar."))
                    ViewThatFits(in: .horizontal) {
                        HStack(alignment: .top, spacing: 18) {
                            ReadingGoalDashboardCard().frame(minWidth: 280, maxWidth: .infinity)
                            ReadingCalendarCard().frame(minWidth: 300, maxWidth: .infinity)
                        }
                        VStack(spacing: 18) { ReadingGoalDashboardCard(); ReadingCalendarCard() }
                    }
                }
                HStack {
                    Label("Your collection is with you, even offline", systemImage: "internaldrive")
                    Spacer()
                    Button("All comics", systemImage: "arrow.up.right") { selection = .library }
                }.font(.callout).foregroundStyle(.secondary).padding(.horizontal, 4)
            }.padding(24)
        }
        .background(ComicHubPalette.canvas)
        .task(id: revision) {
            let snapshot = books
            let counts = await Task.detached(priority: .utility) {
                (SeriesService.series(from: snapshot).count, CharacterLibraryService.profiles(from: snapshot).count)
            }.value
            guard !Task.isCancelled else { return }
            seriesCount = counts.0; characterCount = counts.1
        }
        .fullScreenCover(item: $activeReader) { route in
            ReadingSessionHostView(initialBookID: route.id).environmentObject(store).preferredColorScheme(.dark)
        }
    }

    private var hero: some View {
        heroText.padding(32)
            .frame(maxWidth: .infinity, minHeight: ComicHubSceneTheme.selected.heroHeight, alignment: .leading)
            .background {
                GeometryReader { geometry in
                    if ComicHubSceneTheme.selected == .manor {
                        Image("ComicHubManor").resizable().scaledToFill().accessibilityHidden(true)
                            .frame(width: geometry.size.width, height: geometry.size.height).clipped()
                    } else if ComicHubSceneTheme.selected == .forest {
                        Image("ComicHubForest").resizable().scaledToFill().accessibilityHidden(true)
                            .frame(width: geometry.size.width, height: geometry.size.height).clipped()
                    } else if ComicHubSceneTheme.selected == .workshop {
                        Image("ComicHubWorkshop").resizable().scaledToFill().accessibilityHidden(true)
                            .frame(width: geometry.size.width, height: geometry.size.height).clipped()
                    } else if ComicHubSceneTheme.selected == .cavern {
                        Image("ComicHubCavern").resizable().scaledToFill().accessibilityHidden(true)
                            .frame(width: geometry.size.width, height: geometry.size.height).clipped()
                    } else {
                        Image("ComicHubCity").resizable().scaledToFill().accessibilityHidden(true)
                            .frame(width: geometry.size.width, height: geometry.size.height).clipped()
                    }
                    LinearGradient(colors: [ComicHubPalette.canvas.opacity(0.96), ComicHubPalette.canvas.opacity(0.70), .clear], startPoint: .leading, endPoint: .trailing)
                }
            }
            .clipShape(RoundedRectangle(cornerRadius: 20))
            .overlay(RoundedRectangle(cornerRadius: 20).stroke(ComicHubPalette.blue.opacity(0.30)))
    }

    private var heroText: some View {
        VStack(alignment: .leading, spacing: 18) {
            HStack(spacing: 8) {
                Rectangle().fill(ComicHubPalette.red).frame(width: 24, height: 3)
                Text("COMIC HUB").font(.caption.weight(.black)).tracking(4)
            }.foregroundStyle(ComicHubPalette.cream)
            Text(ComicHubSceneTheme.selected.headline)
                .font(.system(size: 38, weight: .black, design: .rounded)).italic()
                .foregroundStyle(ComicHubPalette.cream).fixedSize(horizontal: false, vertical: true)
            Text(ComicHubSceneTheme.selected.subtitle)
                .font(.callout).foregroundStyle(.white.opacity(0.70))
            HStack(spacing: 20) {
                Label("\(books.count) comics", systemImage: "square.stack")
                Label("\(seriesCount) series", systemImage: "rectangle.stack")
            }.font(.caption.weight(.semibold)).foregroundStyle(.white.opacity(0.75))
            heroActions
        }
    }

    private var heroActions: some View {
        HStack(spacing: 12) {
            if let featured {
                Button { activeReader = DashboardReaderRoute(id: featured.id) } label: {
                    Label(featured.readingStatus == .reading ? String(localized: "Continue reading") : String(localized: "Start the adventure"), systemImage: "play.fill")
                        .font(.callout.bold()).padding(.horizontal, 18).padding(.vertical, 12)
                        .background(ComicHubPalette.red, in: RoundedRectangle(cornerRadius: 8)).foregroundStyle(ComicHubPalette.onAccent)
                }.buttonStyle(.plain)
            }
            Button("My Collection", systemImage: "arrow.right") { selection = .library }
                .font(.callout.bold()).foregroundStyle(ComicHubPalette.cream)
        }
    }

    private var shelves: some View {
        let items: [(String, String, DashboardSection, [ComicBook], Color)] = [
            (String(localized: "My reading desk"), "book.pages", .reading, books.filter { $0.readingStatus == .reading }, ComicHubPalette.red),
            (String(localized: "Up next"), "bookmark", .toRead, books.filter { $0.readingStatus == .toRead }, ComicHubPalette.blue),
            (String(localized: "Archive box"), "checkmark.seal", .completed, books.filter { $0.readingStatus == .completed }, .mint),
            (String(localized: "My showcase"), "star", .favorites, books.filter { $0.favorite }, .orange)
        ]
        return VStack(alignment: .leading, spacing: 16) {
            HStack {
                sectionHeader(String(localized: "YOUR ISSUE BOXES"), subtitle: String(localized: "Your reading desk, upcoming issues and collection archive."))
                Spacer()
                Button("All boxes", systemImage: "shippingbox") { collectionLayout = "boxes"; selection = .library }
                    .font(.caption.bold()).foregroundStyle(ComicHubPalette.blue)
            }
            LazyVGrid(columns: [GridItem(.adaptive(minimum: 280), spacing: 16)], spacing: 16) {
            ForEach(items, id: \.0) { item in
                Button { collectionLayout = "boxes"; selection = item.2 } label: {
                    ComicHubShelfCard(title: item.0, icon: item.1, books: item.3, tint: item.4)
                }.buttonStyle(.plain)
            }
            }
        }
    }

    private var discoveries: some View {
        VStack(alignment: .leading, spacing: 16) {
            sectionHeader(String(localized: "EXPAND YOUR UNIVERSE"), subtitle: String(localized: "Explore your collection from a different angle."))
            ViewThatFits(in: .horizontal) {
                HStack(spacing: 16) {
                    discovery(title: String(localized: "Series collections"), count: String(localized: "\(seriesCount) series"), icon: "rectangle.stack.fill", tint: ComicHubPalette.blue, destination: .series).frame(minWidth: 280, maxWidth: .infinity)
                    discovery(title: String(localized: "Character atlas"), count: String(localized: "\(characterCount) characters"), icon: "person.crop.square.fill", tint: ComicHubPalette.red, destination: .characters).frame(minWidth: 280, maxWidth: .infinity)
                }
                VStack(spacing: 16) {
                    discovery(title: String(localized: "Series collections"), count: String(localized: "\(seriesCount) series"), icon: "rectangle.stack.fill", tint: ComicHubPalette.blue, destination: .series)
                    discovery(title: String(localized: "Character atlas"), count: String(localized: "\(characterCount) characters"), icon: "person.crop.square.fill", tint: ComicHubPalette.red, destination: .characters)
                }
            }
        }
    }

    private func discovery(title: String, count: String, icon: String, tint: Color, destination: DashboardSection) -> some View {
        Button { selection = destination } label: {
            HStack(spacing: 18) {
                Image(systemName: icon).font(.system(size: 30, weight: .bold)).foregroundStyle(tint)
                    .frame(width: 68, height: 68).background(tint.opacity(0.12), in: RoundedRectangle(cornerRadius: 12))
                VStack(alignment: .leading, spacing: 6) {
                    Text(title).font(.title3.bold()).foregroundStyle(ComicHubPalette.cream)
                    Text(count).font(.caption).foregroundStyle(.secondary)
                }
                Spacer()
                Image(systemName: "arrow.up.right").foregroundStyle(tint)
            }.padding(22).background(ComicHubPalette.surface, in: RoundedRectangle(cornerRadius: 14))
                .overlay(RoundedRectangle(cornerRadius: 14).stroke(tint.opacity(0.22)))
        }.buttonStyle(.plain)
    }

    private func sectionHeader(_ title: String, subtitle: String) -> some View {
        VStack(alignment: .leading, spacing: 5) {
            Text(title).font(.system(.title2, design: .rounded, weight: .heavy)).tracking(0.5).foregroundStyle(ComicHubPalette.cream)
            Text(subtitle).font(.caption).foregroundStyle(.secondary)
        }
    }

    private func comicRow(title: String, subtitle: String, books: [ComicBook], destination: DashboardSection) -> some View {
        VStack(alignment: .leading, spacing: 18) {
            HStack {
                sectionHeader(title, subtitle: subtitle)
                Spacer()
                Button("See all", systemImage: "arrow.right") { selection = destination }
                    .font(.caption.bold()).foregroundStyle(ComicHubPalette.blue)
            }
            if books.isEmpty {
                HStack(spacing: 14) {
                    Image(systemName: "book.closed").font(.title2).foregroundStyle(ComicHubPalette.blue)
                    VStack(alignment: .leading, spacing: 4) {
                        Text(destination == .reading ? String(localized: "A new adventure awaits") : String(localized: "Add your first comic")).font(.headline)
                        Text(destination == .reading ? String(localized: "Pick an issue from your collection and start reading.") : String(localized: "Use Import to start building your collection."))
                            .font(.caption).foregroundStyle(.secondary)
                    }
                    Spacer()
                    Button("Go to collection") { selection = .library }.font(.caption.bold())
                }.padding(22).background(ComicHubPalette.surface, in: RoundedRectangle(cornerRadius: 12))
            } else {
                ScrollView(.horizontal, showsIndicators: false) {
                    LazyHStack(alignment: .top, spacing: 22) {
                        ForEach(books) { book in
                            ComicHubIssueCard(book: book) { activeReader = DashboardReaderRoute(id: $0.id) }.frame(width: 165)
                        }
                    }.padding(18)
                }.background(ComicHubPalette.surface.opacity(0.65), in: RoundedRectangle(cornerRadius: 16))
            }
        }
    }
}

private struct ComicHubShelfCard: View {
    @EnvironmentObject var store: LibraryStore
    let title: String
    let icon: String
    let books: [ComicBook]
    let tint: Color
    var body: some View {
        VStack(alignment: .leading, spacing: 14) {
            HStack {
                Image(systemName: icon).foregroundStyle(tint)
                Text(title).font(.headline).foregroundStyle(ComicHubPalette.cream).lineLimit(1)
                Spacer(minLength: 2)
                Image(systemName: "arrow.up.right").font(.caption.bold()).foregroundStyle(tint)
            }
            ZStack(alignment: .bottom) {
                RoundedRectangle(cornerRadius: 7).fill(ComicHubPalette.canvas)
                    .overlay(RoundedRectangle(cornerRadius: 7).stroke(tint.opacity(0.25)))
                    .padding(.horizontal, 8).padding(.bottom, 12)
                HStack(alignment: .bottom, spacing: 7) {
                    ForEach(Array(books.prefix(3))) { book in
                        CachedCoverImage(url: store.coverURL(for: book), comicType: book.type, revision: book.coverRevision, maxPixelSize: 180)
                            .frame(width: 49, height: 76).background(.black.opacity(0.3))
                            .clipShape(RoundedRectangle(cornerRadius: 2))
                            .overlay(RoundedRectangle(cornerRadius: 2).stroke(.white.opacity(0.15)))
                    }
                    if books.isEmpty {
                        Text("No issues yet").font(.caption).foregroundStyle(.white.opacity(0.3)).frame(height: 76)
                    }
                    Spacer(minLength: 0)
                }.padding(.horizontal, 22).padding(.bottom, 43)
                VStack(alignment: .leading, spacing: 7) {
                    Rectangle().fill(tint.opacity(0.65)).frame(height: 2)
                    HStack {
                        VStack(alignment: .leading, spacing: 3) {
                            Text("READER HUB / BOX").font(.system(size: 8, weight: .heavy, design: .monospaced)).tracking(1)
                            Text("\(books.count) ISSUES").font(.system(.caption, design: .monospaced, weight: .black))
                        }.foregroundStyle(ComicHubPalette.cream)
                        Spacer()
                        Capsule().fill(ComicHubPalette.canvas).frame(width: 35, height: 8)
                    }.padding(.horizontal, 14).padding(.bottom, 12)
                }
                .background(LinearGradient(colors: [ComicHubPalette.surface, ComicHubPalette.canvas], startPoint: .top, endPoint: .bottom))
                .clipShape(UnevenRoundedRectangle(bottomLeadingRadius: 8, bottomTrailingRadius: 8))
            }.frame(height: 130)
        }.padding(18)
        .background(ComicHubPalette.surface.opacity(0.55), in: RoundedRectangle(cornerRadius: 14))
        .overlay(RoundedRectangle(cornerRadius: 14).stroke(tint.opacity(0.25)))
        .accessibilityElement(children: .ignore).accessibilityLabel("\(title), \(books.count) comics")
    }
}

private struct ComicHubRowSurfaceModifier: ViewModifier {
    @Environment(\.comicHubEnabled) private var enabled
    @Environment(\.mangaHubEnabled) private var mangaTheme
    @ViewBuilder func body(content: Content) -> some View {
        if enabled { content.listRowBackground(ComicHubPalette.surface) }
        else if mangaTheme { content.listRowBackground(MangaHubStyle.surface) }
        else { content }
    }
}
extension View {
    func comicHubRowSurface() -> some View { modifier(ComicHubRowSurfaceModifier()) }
}

private struct ComicHubCollectionView: View {
    @EnvironmentObject var store: LibraryStore
    let title: String
    let books: [ComicBook]
    let showsQuickFilters: Bool
    var emptyMessage: String?
    @State private var filter: LibraryQuickFilter = .all
    @AppStorage("ComicPort.ComicHub.collectionLayout") private var layout = "covers"
    @AppStorage("ComicPort.ComicHub.collectionSort") private var sort = "recent"
    @AppStorage("ComicPort.ComicHub.coverSize") private var coverSize = 175.0
    private var filtered: [ComicBook] {
        let matches = showsQuickFilters ? books.filter { filter.matches($0) } : books
        switch sort {
        case "title": return BookLibrarySort.title.sorted(matches)
        case "series":
            let byID = Dictionary(uniqueKeysWithValues: matches.map { ($0.id, $0) })
            return SeriesService.series(from: matches).flatMap { $0.bookIDs.compactMap { byID[$0] } }
        default: return BookLibrarySort.newest.sorted(matches)
        }
    }
    private var columns: [GridItem] {
        [GridItem(.adaptive(minimum: CGFloat(coverSize), maximum: CGFloat(coverSize) + 35), spacing: 24)]
    }
    var body: some View {
        let displayed = filtered
        NavigationStack {
            ScrollView {
                LazyVStack(alignment: .leading, spacing: 24) {
                    header(count: displayed.count)
                    if showsQuickFilters { filters }
                    if displayed.isEmpty {
                        ContentUnavailableView("This box is empty", systemImage: "shippingbox", description: Text(emptyMessage ?? String(localized: "Change your filter or add new issues to your collection.")))
                            .frame(maxWidth: .infinity).padding(.vertical, 48)
                    } else if layout == "boxes" {
                        LazyVGrid(columns: [GridItem(.adaptive(minimum: 480), spacing: 20)], alignment: .leading, spacing: 20) {
                            ForEach(SeriesService.series(from: displayed)) { series in
                                issueBox(series: series, books: SeriesService.books(in: series, from: displayed))
                            }
                        }
                    } else {
                        LazyVGrid(columns: columns, alignment: .leading, spacing: 26) {
                            ForEach(displayed) { book in ComicHubIssueCard(book: book) }
                        }
                    }
                }.padding(24)
            }.comicHubSurface()
            .navigationBarTitleDisplayMode(.inline)
            .navigationTitle(ComicPortPlatform.isMac ? "" : title)
        }
    }
    private func header(count: Int) -> some View {
        VStack(alignment: .leading, spacing: 20) {
            HStack(alignment: .top) {
                VStack(alignment: .leading, spacing: 7) {
                    Text("COMIC HUB / COLLECTION").font(.caption2.weight(.heavy)).tracking(2.5).foregroundStyle(ComicHubPalette.blue)
                    Text(title).font(.system(.largeTitle, design: .rounded, weight: .black)).foregroundStyle(ComicHubPalette.cream)
                    Text("\(count) issues · \(SeriesService.series(from: filtered).count) series").font(.callout).foregroundStyle(.secondary)
                }
                Spacer()
                Image(systemName: layout == "boxes" ? "shippingbox.fill" : "rectangle.stack.fill")
                    .font(.system(size: 38, weight: .light)).foregroundStyle(ComicHubPalette.blue.opacity(0.65))
            }
            ViewThatFits(in: .horizontal) {
                HStack(spacing: 20) { layoutControl; Spacer(); sortControl; sizeControl }
                VStack(alignment: .leading, spacing: 14) { layoutControl; HStack { sortControl; Spacer(); sizeControl } }
            }
        }.padding(22).background(ComicHubPalette.surface.opacity(0.55), in: RoundedRectangle(cornerRadius: 16))
    }
    private var layoutControl: some View {
        HStack(spacing: 5) {
            layoutButton(String(localized: "Cover showcase"), icon: "rectangle.grid.2x2", value: "covers")
            layoutButton(String(localized: "Series boxes"), icon: "shippingbox", value: "boxes")
        }.padding(4).background(ComicHubPalette.canvas, in: RoundedRectangle(cornerRadius: 10))
    }
    private func layoutButton(_ title: String, icon: String, value: String) -> some View {
        Button { layout = value } label: {
            Label(title, systemImage: icon).font(.caption.bold()).padding(.horizontal, 12).padding(.vertical, 10)
                .background(layout == value ? ComicHubPalette.blue.opacity(0.22) : .clear, in: RoundedRectangle(cornerRadius: 7))
                .foregroundStyle(layout == value ? ComicHubPalette.cream : .secondary)
        }.buttonStyle(.plain).accessibilityAddTraits(layout == value ? .isSelected : [])
    }
    private var sortControl: some View {
        Menu {
            Picker("Sort", selection: $sort) {
                Text("Recently added").tag("recent")
                Text("By title").tag("title")
                Text("Series / issue order").tag("series")
            }
        } label: {
            Label("Sort", systemImage: "arrow.up.arrow.down").font(.caption.bold())
        }.foregroundStyle(ComicHubPalette.cream)
    }
    private var sizeControl: some View {
        HStack(spacing: 8) {
            Image(systemName: "rectangle.expand.vertical")
            Slider(value: $coverSize, in: 145...225, step: 10).frame(width: 100).accessibilityLabel("Cover size")
        }.foregroundStyle(.secondary)
    }
    private var filters: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: 9) {
                ForEach(LibraryQuickFilter.allCases) { item in
                    Button { filter = item } label: {
                        Text(item.label(forBooks: true)).font(.caption.bold()).padding(.horizontal, 16).padding(.vertical, 10)
                            .background(filter == item ? ComicHubPalette.red : ComicHubPalette.surface, in: Capsule())
                            .foregroundStyle(filter == item ? .white : .secondary)
                    }.buttonStyle(.plain).accessibilityAddTraits(filter == item ? .isSelected : [])
                }
            }
        }
    }
    private func issueBox(series: ComicSeries, books: [ComicBook]) -> some View {
        VStack(alignment: .leading, spacing: 18) {
            HStack(spacing: 12) {
                Image(systemName: "shippingbox.fill").foregroundStyle(ComicHubPalette.blue)
                VStack(alignment: .leading, spacing: 4) {
                    Text(series.title).font(.title3.bold()).foregroundStyle(ComicHubPalette.cream)
                    Text("\(books.count) issues · \(books.filter { $0.readingStatus == .completed }.count) completed").font(.caption).foregroundStyle(.secondary)
                }
                Spacer()
                Text("SERIES BOX").font(.caption2.monospaced().bold()).foregroundStyle(ComicHubPalette.blue).padding(8)
                    .overlay(RoundedRectangle(cornerRadius: 5).stroke(ComicHubPalette.blue.opacity(0.3)))
            }
            ScrollView(.horizontal, showsIndicators: false) {
                LazyHStack(alignment: .top, spacing: 20) {
                    ForEach(books) { book in ComicHubIssueCard(book: book).frame(width: CGFloat(coverSize)) }
                }.padding(.vertical, 8).padding(.horizontal, 4)
            }
            Rectangle().fill(LinearGradient(colors: [ComicHubPalette.blue.opacity(0.5), ComicHubPalette.surface], startPoint: .top, endPoint: .bottom)).frame(height: 6)
        }.padding(20).background(ComicHubPalette.surface.opacity(0.4), in: RoundedRectangle(cornerRadius: 15))
            .overlay(RoundedRectangle(cornerRadius: 15).stroke(ComicHubPalette.blue.opacity(0.15)))
    }
}

private struct ComicHubIssueCard: View {
    @EnvironmentObject var store: LibraryStore
    let book: ComicBook
    @State private var showQuickPreview = false
    var onOpen: ((ComicBook) -> Void)? = nil
    private var progress: Double { book.readingStatus == .completed ? 1 : max(0, min(1, book.displayProgress)) }
    private var statusColor: Color { book.readingStatus == .completed ? .mint : (book.readingStatus == .reading ? ComicHubPalette.red : ComicHubPalette.blue) }
    private var issueLabel: String {
        let parsed = SeriesService.info(for: book)
        guard let number = parsed.issueNumber else { return book.type.rawValue.uppercased() }
        return "#" + (number.rounded() == number ? String(Int(number)) : String(number))
    }
    var body: some View {
        Group {
            if let onOpen { Button { onOpen(book) } label: { content } }
            else { NavigationLink { BookDetailView(bookID: book.id) } label: { content } }
        }
        .buttonStyle(.plain)
        .contentShape(Rectangle())
        .contextMenu {
            Button("Quick preview", systemImage: "eye") { showQuickPreview = true }
            Button(book.favorite ? String(localized: "Remove from Favorites") : String(localized: "Add to Favorites"), systemImage: book.favorite ? "star.slash" : "star") { store.toggleFavorite(id: book.id) }
            Menu("Reading status") {
                ForEach(ReadingStatus.allCases) { status in
                    Button(status.label(forBooks: true), systemImage: status.systemImage) { store.setStatus(id: book.id, status: status) }
                }
            }
            Menu("Content type") {
                ForEach(ComicPortContentKind.allCases) { kind in
                    Button(kind.localizedName, systemImage: kind.systemImage) { store.setContentKind(id: book.id, kind: kind) }
                }
            }
            NavigationLink("Edit cover and details") { BookDetailView(bookID: book.id) }
        }
        .sheet(isPresented: $showQuickPreview) {
            ComicQuickPreviewView(bookID: book.id).environmentObject(store).comicHubSurface()
        }
        .accessibilityElement(children: .ignore)
        .accessibilityAddTraits(.isButton)
        .accessibilityLabel("\(book.title), \(book.readingStatus.label(forBooks: true)), \(Int(progress * 100)) percent")
    }
    private var content: some View {
        VStack(alignment: .leading, spacing: 10) {
            ZStack(alignment: .topLeading) {
                Rectangle().fill(Color.black.opacity(0.35))
                CachedCoverImage(url: store.coverURL(for: book), comicType: book.type, revision: book.coverRevision, maxPixelSize: 540)
                    .padding(5)
                Text(issueLabel).font(.caption2.monospaced().bold()).padding(.horizontal, 9).padding(.vertical, 6)
                    .background(ComicHubPalette.canvas.opacity(0.95), in: UnevenRoundedRectangle(bottomTrailingRadius: 8)).foregroundStyle(ComicHubPalette.cream)
                if book.favorite {
                    Image(systemName: "star.fill").font(.caption).foregroundStyle(.yellow).padding(9).frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topTrailing)
                }
            }
            .aspectRatio(2.0 / 3.0, contentMode: .fit)
            .clipShape(RoundedRectangle(cornerRadius: 9))
            .overlay(RoundedRectangle(cornerRadius: 9).stroke(.white.opacity(0.10)))
            .shadow(color: .black.opacity(0.30), radius: 7, y: 5)
            Text(book.title).font(.callout.weight(.semibold)).foregroundStyle(ComicHubPalette.cream)
                .lineLimit(2).frame(maxWidth: .infinity, minHeight: 40, alignment: .topLeading)
            HStack {
                Circle().fill(statusColor).frame(width: 5, height: 5)
                Text(book.readingStatus.label(forBooks: true)).font(.caption2)
                Spacer(minLength: 2)
                if book.readingStatus != .toRead { Text("\(Int(progress * 100))%").font(.caption2.monospacedDigit()) }
            }.foregroundStyle(.secondary)
            GeometryReader { geometry in
                ZStack(alignment: .leading) {
                    Capsule().fill(.white.opacity(0.08))
                    Capsule().fill(statusColor).frame(width: geometry.size.width * progress)
                }
            }.frame(height: 3)
        }
    }
}

private struct ComicHubMaterialModifier<S: Shape>: ViewModifier {
    @Environment(\.comicHubEnabled) private var enabled
    let material: Material
    let shape: S
    func body(content: Content) -> some View {
        content.background {
            if enabled { shape.fill(ComicHubPalette.surface) }
            else { shape.fill(material) }
        }
    }
}
extension View {
    func comicHubMaterial<S: Shape>(_ material: Material, in shape: S) -> some View {
        modifier(ComicHubMaterialModifier(material: material, shape: shape))
    }
}
