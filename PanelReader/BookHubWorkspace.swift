import SwiftUI
import UniformTypeIdentifiers

struct BookHubGoalsView: View {
    @EnvironmentObject var store: LibraryStore
    @State private var daily = 20
    @State private var annual = 12
    @State private var enabled = false
    @State private var saved = false
    var body: some View {
        NavigationStack {
            Form {
                Section("Your reading goals") {
                    Toggle("Enable book goals", isOn: $enabled)
                    Stepper("Daily goal: \(daily) min", value: $daily, in: 1...240)
                    Stepper("Yearly goal: \(annual) books", value: $annual, in: 1...1000)
                    Button("Save goals") { store.setBookHubGoals(dailyMinutes: daily, annualBooks: annual, enabled: enabled); saved = true }
                    if saved { Text("Your goals have been saved.").foregroundStyle(.secondary) }
                }.listRowBackground(BookHubPalette.surface)
                Section("Your progress") {
                    BookHubGoalCard()
                    Text("Time updates when you close the book reader. The yearly goal counts each book once per year. Older books without a known completion date don't count toward the yearly goal; dated entries in your reading log are included.")
                        .font(.caption).foregroundStyle(.secondary)
                    Text("Daily goals reached: \(store.bookHub.reachedDailyGoals.count)")
                }.listRowBackground(BookHubPalette.surface)
            }
            .bookHubSurface()
            .navigationTitle("Reading Goals")
            .onAppear { daily = store.bookHub.goals.dailyMinutes; annual = store.bookHub.goals.annualBooks; enabled = store.bookHub.goals.enabled }
            .onChange(of: daily) { _, _ in saved = false }
            .onChange(of: annual) { _, _ in saved = false }
            .onChange(of: enabled) { _, _ in saved = false }
        }
    }
}

struct BookHubGoalCard: View {
    @EnvironmentObject var store: LibraryStore
    var body: some View {
        let goals = store.bookHub.goals
        let progress = store.bookHubGoalProgress
        VStack(alignment: .leading, spacing: 12) {
            Text("Your reading goals").font(.headline)
            if goals.enabled {
                Text("Today \(Int(progress.todaySeconds / 60)) / \(goals.dailyMinutes) min")
                ProgressView(value: min(1, progress.todaySeconds / Double(max(1, goals.dailyMinutes) * 60)))
                Text("\(String(progress.year)): \(progress.completedThisYear) / \(goals.annualBooks) books")
                ProgressView(value: min(1, Double(progress.completedThisYear) / Double(max(1, goals.annualBooks))))
            } else { Text("Set yourself a daily minutes goal and a yearly books goal.").foregroundStyle(.secondary) }
        }.padding().frame(maxWidth: .infinity, alignment: .leading)
            .background(Color.brown.opacity(0.16), in: RoundedRectangle(cornerRadius: 14))
    }
}

private struct BookHubTextDocument: FileDocument {
    static var readableContentTypes: [UTType] { [.plainText] }
    var text: String
    init(text: String) { self.text = text }
    init(configuration: ReadConfiguration) throws { text = String(decoding: configuration.file.regularFileContents ?? Data(), as: UTF8.self) }
    func fileWrapper(configuration: WriteConfiguration) throws -> FileWrapper { FileWrapper(regularFileWithContents: Data(text.utf8)) }
}

struct BookHubQuotesView: View {
    @EnvironmentObject var store: LibraryStore
    @State private var query = ""
    @State private var author = ""
    @State private var selectedBook: UUID?
    @State private var kind = 0
    @State private var export = false
    @State private var exportDocument = BookHubTextDocument(text: "")
    @State private var message: String?
    @State private var editing: BookHubExcerpt?
    @State private var activeBook: BookHubBookRoute?

    private func filtered(_ entries: [BookHubExcerpt]) -> [BookHubExcerpt] {
        let words = BookLibraryQuery.fold(query).split(whereSeparator: \.isWhitespace)
        return entries.filter { entry in
            let content = BookLibraryQuery.fold(([entry.title, entry.text] + entry.authors).joined(separator: " "))
            return (selectedBook == nil || selectedBook == entry.bookID) && (author.isEmpty || entry.authors.contains(author)) &&
                (kind == 0 || (kind == 1 ? entry.isHighlight : !entry.isHighlight)) && words.allSatisfy { content.contains($0) }
        }
    }
    var body: some View {
        let all = store.bookHubExcerpts
        let entries = filtered(all)
        NavigationStack {
            VStack(alignment: .leading) {
                HStack {
                    TextField("Search quotes, books or authors…", text: $query).textFieldStyle(.roundedBorder)
                    Button("Export") { exportDocument = BookHubTextDocument(text: BookHubExcerpt.markdown(entries)); export = true }.disabled(entries.isEmpty)
                }.padding(.horizontal)
                HStack {
                    Picker("Book", selection: $selectedBook) {
                        Text("All books").tag(Optional<UUID>.none)
                        ForEach(store.books.filter { $0.contentKind == .book }.sorted { $0.title < $1.title }) { Text($0.title).tag(Optional($0.id)) }
                    }
                    Picker("Author", selection: $author) {
                        Text("All authors").tag("")
                        ForEach(Array(Set(all.flatMap(\.authors))).sorted(), id: \.self) { Text($0).tag($0) }
                    }
                    Picker("Content", selection: $kind) { Text("All").tag(0); Text("Quotes").tag(1); Text("Notes").tag(2) }.pickerStyle(.segmented)
                }.padding(.horizontal)
                Text("\(entries.count) quotes / notes").font(.caption).foregroundStyle(.secondary).padding(.horizontal)
                if entries.isEmpty {
                    ContentUnavailableView(all.isEmpty ? String(localized: "Your notebook is empty") : String(localized: "No matching quotes or notes"), systemImage: "quote.bubble", description: Text("Highlight text in the EPUB reader or add a note to a book page. Notes from archived books are kept here too."))
                } else {
                    List(entries) { entry in
                        VStack(alignment: .leading, spacing: 10) {
                            Text(entry.text).textSelection(.enabled)
                            Text("\(entry.title) · \(entry.locationLabel)").font(.caption.bold())
                            if !entry.authors.isEmpty { Text(entry.authors.joined(separator: ", ")).font(.caption).foregroundStyle(.secondary) }
                            HStack {
                                Button("Open in book") {
                                    if let error = store.readerLaunchError(for: entry.bookID) { message = error }
                                    else { store.setBookHubExcerptPosition(bookID: entry.bookID, page: entry.page); activeBook = BookHubBookRoute(id: entry.bookID) }
                                }
                                if !entry.isHighlight { Button("Edit note") { editing = entry } }
                            }.buttonStyle(.bordered)
                        }.padding(.vertical, 8).listRowBackground(BookHubPalette.surface)
                    }
                    .scrollContentBackground(.hidden)
                }
            }
            .bookHubSurface()
            .navigationTitle("Quote Notebook")
            .fileExporter(isPresented: $export, document: exportDocument, contentType: .plainText, defaultFilename: "Book-Hub-Quotes.md") { result in
                if case .failure(let error) = result { message = error.localizedDescription }
            }
            .alert("Quote Notebook", isPresented: Binding(get: { message != nil }, set: { if !$0 { message = nil } })) { Button("OK") { message = nil } } message: { Text(message ?? "") }
            .sheet(item: $editing) { entry in BookHubNoteEditor(entry: entry) }
            .fullScreenCover(item: $activeBook) { route in ReadingSessionHostView(initialBookID: route.id).environmentObject(store) }
        }
    }
}

private struct BookHubBookRoute: Identifiable { let id: UUID }
private struct BookHubNoteEditor: View {
    @EnvironmentObject var store: LibraryStore
    @Environment(\.dismiss) private var dismiss
    let entry: BookHubExcerpt
    @State private var text = ""
    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            Text("\(entry.title) · \(entry.locationLabel)").font(.headline)
            TextEditor(text: $text).scrollContentBackground(.hidden).background(BookHubPalette.surface).frame(minHeight: 240)
            HStack { Button("Cancel") { dismiss() }; Spacer(); Button("Save") { store.saveTextNote(bookID: entry.bookID, page: entry.page, text: text); dismiss() } }
        }.padding().frame(minWidth: 450, minHeight: 340).bookHubSurface().onAppear { text = entry.text }
    }
}

struct BookHubShelvesView: View {
    @EnvironmentObject var store: LibraryStore
    @State private var editing: BookHubCollection?
    @State private var removal: BookHubCollection?
    var body: some View {
        let books = store.books.filter { $0.contentKind == .book }
        let progress = store.bookHubGoalProgress
        let annotated = Set(store.bookHubExcerpts.map(\.bookID))
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 28) {
                    Text("Your books, on their own shelves.")
                        .font(.system(.title3, design: .serif)).foregroundStyle(.secondary)
                    Text("Smart shelves").font(.system(.title2, design: .serif, weight: .semibold))
                    LazyVGrid(columns: [GridItem(.adaptive(minimum: 280), spacing: 18)], spacing: 18) {
                        ForEach(BookHubSmartShelf.allCases) { shelf in
                            let matches = shelf.books(from: books, completedIDs: progress.completedBookIDs, annotatedIDs: annotated)
                            NavigationLink {
                                BookHubShelfBooksView(title: shelf.title, bookIDs: Set(matches.map(\.id)))
                            } label: { BookHubShelfPanel(title: shelf.title, icon: "books.vertical", books: matches) }
                            .buttonStyle(.plain)
                        }
                    }
                    Text("Not opened in a while: books marked as reading that haven't been opened in 30 days.")
                        .font(.caption).foregroundStyle(.secondary)
                    HStack {
                        Text("Personal collections").font(.system(.title2, design: .serif, weight: .semibold))
                        Spacer()
                        Button("New collection", systemImage: "plus") { editing = BookHubCollection(name: "") }
                    }
                    LazyVGrid(columns: [GridItem(.adaptive(minimum: 280), spacing: 18)], spacing: 18) {
                        ForEach(store.bookHub.collections) { collection in
                            let available = books.filter { collection.bookIDs.contains($0.id) && $0.isInLibrary && !$0.isArchived }
                            VStack(alignment: .leading, spacing: 10) {
                                NavigationLink {
                                    BookHubShelfBooksView(title: collection.name, bookIDs: collection.bookIDs)
                                } label: { BookHubShelfPanel(title: collection.name, icon: "books.vertical", books: available) }
                                .buttonStyle(.plain)
                                HStack {
                                    Button("Edit") { editing = collection }
                                    Spacer()
                                    Button("Remove collection") { removal = collection }
                                }.font(.caption).buttonStyle(.bordered)
                            }
                        }
                    }
                    if store.bookHub.collections.isEmpty {
                        ContentUnavailableView("Create your first personal shelf", systemImage: "books.vertical", description: Text("Group your books under Classics, Fantasy or any other heading you like."))
                    }
                }.padding(24)
            }
            .bookHubSurface()
            .navigationTitle("My Bookshelves")
            .sheet(item: $editing) { collection in BookHubCollectionEditor(collection: collection) }
            .alert("Remove collection?", isPresented: Binding(get: { removal != nil }, set: { if !$0 { removal = nil } })) {
                Button("Cancel", role: .cancel) { removal = nil }
                Button("Remove", role: .destructive) { if let collection = removal { store.removeBookHubCollection(collection.id) }; removal = nil }
            } message: { Text("Books and reading history are kept. You can recreate the collection.") }
        }
    }
}

private struct BookHubShelfBooksView: View {
    @EnvironmentObject var store: LibraryStore
    let title: String
    let bookIDs: Set<UUID>
    var body: some View {
        let books = store.books.filter { bookIDs.contains($0.id) && $0.contentKind == .book && $0.isInLibrary && !$0.isArchived }.sorted { $0.title.localizedStandardCompare($1.title) == .orderedAscending }
        ScrollView {
            LazyVGrid(columns: [GridItem(.adaptive(minimum: 145), spacing: 24)], alignment: .leading, spacing: 28) {
                ForEach(books) { book in
                    NavigationLink { BookDetailView(bookID: book.id) } label: {
                        VStack(alignment: .leading, spacing: 9) {
                            CachedCoverImage(url: store.coverURL(for: book), comicType: book.type, revision: book.coverRevision, maxPixelSize: 360)
                                .frame(height: 210).frame(maxWidth: .infinity)
                                .shadow(color: .black.opacity(0.4), radius: 8, y: 6)
                            Rectangle().fill(Color(red: 0.42, green: 0.27, blue: 0.14)).frame(height: 7)
                            Text(book.title).font(.system(.callout, design: .serif, weight: .semibold)).lineLimit(2)
                            Text((book.bookMetadata?.authors ?? []).joined(separator: ", ")).font(.caption).foregroundStyle(.secondary).lineLimit(1)
                            Text(book.readingStatus.label(forBooks: true)).font(.caption2).foregroundStyle(.secondary)
                        }
                    }.buttonStyle(.plain)
                }
            }.padding(24)
            if books.isEmpty { ContentUnavailableView("This shelf is empty", systemImage: "books.vertical", description: Text("This shelf updates as you add books.")) }
        }.bookHubSurface().navigationTitle(title)
    }
}

private struct BookHubBookRow: View {
    let book: ComicBook
    var body: some View {
        NavigationLink { BookDetailView(bookID: book.id) } label: {
            VStack(alignment: .leading, spacing: 4) {
                Text(book.title)
                Text((book.bookMetadata?.authors ?? []).joined(separator: ", ")).font(.caption).foregroundStyle(.secondary)
                Text(book.readingStatus.label(forBooks: true)).font(.caption)
            }
        }
    }
}

private struct BookHubCollectionEditor: View {
    @EnvironmentObject var store: LibraryStore
    @Environment(\.dismiss) private var dismiss
    let collection: BookHubCollection
    @State private var name = ""
    @State private var query = ""
    @State private var selected: Set<UUID> = []
    var body: some View {
        NavigationStack {
            VStack {
                TextField("Collection name", text: $name).textFieldStyle(.roundedBorder).padding(.horizontal)
                TextField("Search books…", text: $query).textFieldStyle(.roundedBorder).padding(.horizontal)
                Text("\(selected.count) books selected").font(.caption)
                let filter = BookLibraryQuery(query)
                List(store.books.filter { $0.contentKind == .book && $0.isInLibrary && !$0.isArchived && filter.matches($0) }.sorted { $0.title < $1.title }) { book in
                    Toggle(book.title, isOn: Binding(get: { selected.contains(book.id) }, set: { if $0 { selected.insert(book.id) } else { selected.remove(book.id) } })).listRowBackground(BookHubPalette.surface)
                }
            }
            .bookHubSurface()
            .navigationTitle("Edit Collection")
            .toolbar {
                ToolbarItem(placement: .cancellationAction) { Button("Cancel") { dismiss() } }
                ToolbarItem(placement: .confirmationAction) { Button("Save") { store.saveBookHubCollection(id: collection.id, name: name, bookIDs: selected); dismiss() }.disabled(name.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty) }
            }
            .onAppear { name = collection.name; selected = collection.bookIDs }
        }.frame(minWidth: 500, minHeight: 500)
    }
}

struct BookHubMaintenanceView: View {
    @EnvironmentObject var store: LibraryStore
    @State private var missingCovers: Set<UUID> = []
    @State private var missingFiles: Set<UUID> = []
    @State private var duplicates: [[ComicBook]] = []
    @State private var scanning = true
    @State private var scanCount = 0
    private var books: [ComicBook] { store.books.filter { $0.contentKind == .book && !$0.isArchived && ($0.isInLibrary || !$0.fileAvailable) } }
    private var revision: Int {
        var hash = Hasher()
        for book in books { hash.combine(book.id); hash.combine(book.coverRevision); hash.combine(book.title); hash.combine(book.bookMetadata); hash.combine(book.fileAvailable) }
        hash.combine(scanCount)
        return hash.finalize()
    }
    var body: some View {
        NavigationStack {
            List {
                Section {
                    Text("Review the candidates and edit covers and details from the book detail screen. The same ISBN can exist in different file formats; duplicate candidates are never deleted automatically.").font(.callout).foregroundStyle(.secondary)
                    Button("Scan again", systemImage: "arrow.clockwise") { scanCount += 1 }.disabled(scanning)
                    if scanning { ProgressView("Checking covers and files…") }
                }.listRowBackground(BookHubPalette.surface)
                Section("Missing cover · \(missingCovers.count)") {
                    ForEach(books.filter { missingCovers.contains($0.id) }) { book in BookHubBookRow(book: book) }
                    if missingCovers.isEmpty && !scanning { Text("No missing covers.") }
                }.listRowBackground(BookHubPalette.surface)
                Section("File not found · \(missingFiles.count)") {
                    ForEach(books.filter { missingFiles.contains($0.id) }) { book in BookHubBookRow(book: book) }
                    if missingFiles.isEmpty && !scanning { Text("All book files are accessible.") }
                }.listRowBackground(BookHubPalette.surface)
                ForEach(BookMetadataReviewField.allCases) { field in
                    let matches = books.filter { field.needsReview($0) }
                    Section("\(field.title) · \(matches.count)") {
                        NavigationLink("Review books") { BookHubShelfBooksView(title: field.title, bookIDs: Set(matches.map(\.id))) }
                    }.listRowBackground(BookHubPalette.surface)
                }.listRowBackground(BookHubPalette.surface)
                Section("Duplicate candidates · \(duplicates.count) groups") {
                    ForEach(Array(duplicates.enumerated()), id: \.offset) { index, group in
                        NavigationLink("\(group[0].title) · \(group.count) records") { BookHubShelfBooksView(title: String(localized: "Duplicate candidates"), bookIDs: Set(group.map(\.id))) }
                    }.listRowBackground(BookHubPalette.surface)
                    if duplicates.isEmpty && !scanning { Text("No duplicate candidates found.") }
                }.listRowBackground(BookHubPalette.surface)
            }.bookHubSurface()
            .navigationTitle("Book Maintenance")
            .task(id: revision) {
                scanning = true
                let snapshot = books
                let covers = store.coversURL
                let files = store.booksURL
                let result = await Task.detached(priority: .utility) {
                    var missingCovers: Set<UUID> = []
                    var missingFiles: Set<UUID> = []
                    let fm = FileManager.default
                    for book in snapshot {
                        if let name = book.thumbnailFileName, fm.fileExists(atPath: covers.appendingPathComponent(name).path) {} else { missingCovers.insert(book.id) }
                        if !fm.fileExists(atPath: files.appendingPathComponent(book.storedFileName).path) { missingFiles.insert(book.id) }
                    }
                    return (missingCovers, missingFiles, BookHubMaintenance.duplicateGroups(in: snapshot))
                }.value
                guard !Task.isCancelled else { return }
                missingCovers = result.0; missingFiles = result.1; duplicates = result.2; scanning = false
            }
        }
    }
}

/// A shared surface for Book Hub navigation, forms and sheets.
/// Apply to the content inside NavigationStack so system scroll backgrounds cannot cover it.
enum BookHubPalette {
    static let canvas = Color(red: 0.145, green: 0.095, blue: 0.060)
    static let surface = Color(red: 0.225, green: 0.150, blue: 0.095)
}

private struct BookHubSurfaceModifier: ViewModifier {
    let enabled: Bool
    @ViewBuilder func body(content: Content) -> some View {
        if enabled {
            content
                .scrollContentBackground(.hidden)
                .background(BookHubPalette.canvas.ignoresSafeArea())
                .toolbarBackground(BookHubPalette.canvas, for: .navigationBar)
                .toolbarBackground(.visible, for: .navigationBar)
                .presentationBackground(BookHubPalette.canvas)
        } else {
            content
        }
    }
}

extension View {
    func bookHubSurface(when enabled: Bool = true) -> some View {
        modifier(BookHubSurfaceModifier(enabled: enabled))
    }
}
