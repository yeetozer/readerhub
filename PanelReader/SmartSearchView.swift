import SwiftUI

private struct SmartSearchReaderRoute: Identifiable {
    let id: UUID
}

struct SmartSearchView: View {
    @EnvironmentObject var store: LibraryStore
    @Environment(\.panelAccentColor) private var accentColor

    @State private var query = ""
    @State private var results: [SmartSearchHit] = []
    @State private var activeReader: SmartSearchReaderRoute?
    @State private var unavailableMessage: String?
    @State private var searchTask: Task<Void, Never>?

    private var indexedBooks: Int { store.smartSearchIndexedBookCount }
    private var indexedPages: Int { store.smartSearchIndexedPageCount }
    private var isBookProfile: Bool { store.activeReaderProfile == .books }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 18) {
                    header
                    indexStatus

                    if query.trimmingCharacters(in: .whitespacesAndNewlines).count < 2 {
                        emptySearchIntro
                    } else if results.isEmpty {
                        ContentUnavailableView(
                            "No results found",
                            systemImage: "text.magnifyingglass",
                            description: Text(
                                indexedBooks == 0
                                ? String(localized: "Index your library first; without an index only titles can be matched, not page text.")
                                : String(localized: "Try a different word, or index books that haven't been indexed yet.")
                            )
                        )
                        .padding(.top, 35)
                    } else {
                        resultList
                    }
                }
                .padding(20)
                .padding(.bottom, 80)
            }
            .bookHubSurface(when: isBookProfile)
            .comicHubSurface(when: store.activeReaderProfile == .comics)
            .navigationTitle("Smart Search")
            .searchable(text: $query, prompt: isBookProfile ? String(localized: "Search for a word or phrase in your books…") : String(localized: "Joker, Dick Grayson, a line of dialogue…"))
            .task {
                await store.loadSmartSearchCacheIfNeeded()
                await performSearch()
            }
            .onChange(of: query) { _, _ in
                scheduleSearch()
            }
            .onChange(of: store.smartSearchRevision) { _, _ in
                scheduleSearch(immediate: true)
            }
            .fullScreenCover(item: $activeReader) { route in
                ReadingSessionHostView(initialBookID: route.id)
                    .environmentObject(store)
                    .preferredColorScheme(.dark)
            }
            .alert(isBookProfile ? String(localized: "This book isn't on this device") : String(localized: "This comic isn't on this device"), isPresented: Binding(
                get: { unavailableMessage != nil },
                set: { if !$0 { unavailableMessage = nil } }
            )) {
                Button("OK", role: .cancel) { unavailableMessage = nil }
            } message: {
                Text(unavailableMessage ?? "")
            }
        }
    }

    private var header: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack {
                ZStack {
                    RoundedRectangle(cornerRadius: 15)
                        .fill(accentColor.opacity(0.14))
                    Image(systemName: "text.viewfinder")
                        .font(.system(size: 30, weight: .semibold))
                        .foregroundStyle(accentColor)
                }
                .frame(width: 64, height: 64)

                VStack(alignment: .leading, spacing: 3) {
                    Text(isBookProfile ? String(localized: "Search Inside Books") : String(localized: "Offline Smart Search"))
                        .font(.largeTitle.bold())
                    Text(isBookProfile ? String(localized: "Index book text on this device and jump straight to the page or chapter you need.") : String(localized: "Index speech balloons with on-device OCR and jump straight to the page."))
                        .foregroundStyle(.secondary)
                }
                Spacer()
            }

            Label("No internet connection or server is used.", systemImage: "internaldrive")
                .font(.caption)
                .foregroundStyle(.secondary)
        }
        .padding(19)
        .background(
            LinearGradient(
                colors: [accentColor.opacity(0.17), .white.opacity(0.03)],
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            ),
            in: RoundedRectangle(cornerRadius: 20)
        )
    }

    private var indexStatus: some View {
        VStack(alignment: .leading, spacing: 14) {
            HStack {
                VStack(alignment: .leading, spacing: 3) {
                    Text("Search Index")
                        .font(.title2.bold())
                    Text(isBookProfile ? String(localized: "\(indexedBooks) books • \(indexedPages) pages/chapters searchable") : String(localized: "\(indexedBooks) comics • \(indexedPages) pages searchable"))
                        .font(.subheadline)
                        .foregroundStyle(.secondary)
                }

                Spacer()

                if store.smartSearchProgress == nil {
                    Button {
                        store.startSmartSearchIndexing()
                    } label: {
                        Label(indexedBooks == 0 ? String(localized: "Index Library") : String(localized: "Index Missing"), systemImage: "text.badge.plus")
                    }
                    .buttonStyle(.borderedProminent)

                    Menu {
                        Button {
                            store.startSmartSearchIndexing(forceAll: true)
                        } label: {
                            Label("Reindex All", systemImage: "arrow.clockwise")
                        }

                        if indexedBooks > 0 {
                            Button(role: .destructive) {
                            store.clearProfileSmartSearchIndexes()
                            } label: {
                                Label("Delete Search Index", systemImage: "trash")
                            }
                        }
                    } label: {
                        Image(systemName: "ellipsis.circle")
                    }
                    .buttonStyle(.bordered)
                } else {
                    Button(role: .destructive) {
                        store.cancelSmartSearchIndexing()
                    } label: {
                        Label("Cancel", systemImage: "xmark.circle")
                    }
                    .buttonStyle(.bordered)
                }
            }

            if let progress = store.smartSearchProgress {
                VStack(alignment: .leading, spacing: 8) {
                    HStack {
                        Text(progress.bookTitle)
                            .font(.headline)
                            .lineLimit(1)
                        Spacer()
                        Text("\(progress.bookNumber)/\(progress.totalBooks)")
                            .font(.caption.monospacedDigit())
                            .foregroundStyle(.secondary)
                    }

                    ProgressView(value: progress.overallFraction)
                        .tint(accentColor)

                    HStack {
                        Text("\(store.books.first { $0.id == progress.bookID }?.type == .epub ? String(localized: "Chapter") : String(localized: "Page")) \(progress.page)/\(max(1, progress.totalPages))")
                        Spacer()
                        Text(verbatim: "%\(Int((progress.overallFraction * 100).rounded()))")
                    }
                    .font(.caption.monospacedDigit())
                    .foregroundStyle(.secondary)
                }
            } else if let error = store.smartSearchLastError {
                Label(error, systemImage: "exclamationmark.triangle.fill")
                    .font(.caption)
                    .foregroundStyle(.orange)
            } else {
                Text(isBookProfile ? String(localized: "The index is only built when you ask. EPUB text is read directly and PDF pages with OCR. Your files are never modified. Actions are limited to the books in the selected profile.") : String(localized: "The index is only built when you ask. OCR text is stored on this device as small JSON files; your PDF/CBZ files are never modified."))
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }
        }
        .padding(18)
        .background(.white.opacity(0.04), in: RoundedRectangle(cornerRadius: 18))
    }

    private var emptySearchIntro: some View {
        VStack(alignment: .leading, spacing: 14) {
            Text("What can you search for?")
                .font(.title2.bold())

            LazyVGrid(columns: [GridItem(.adaptive(minimum: 240), spacing: 12)], spacing: 12) {
                if isBookProfile {
                    example(String(localized: "Word"), String(localized: "journey"), "text.magnifyingglass")
                    example(String(localized: "Concept"), String(localized: "library"), "books.vertical")
                } else {
                    example(String(localized: "Character"), "Dick Grayson", "person.text.rectangle")
                    example(String(localized: "Villain"), "Joker", "theatermasks.fill")
                    example(String(localized: "Quote"), "I am vengeance", "quote.bubble.fill")
                    example(String(localized: "Place / concept"), "Gotham", "building.2.fill")
                }
            }

            if indexedBooks == 0 {
                Label("To get started, press the “Index Library” button above.", systemImage: "arrow.up")
                    .font(.subheadline)
                    .foregroundStyle(accentColor)
                    .padding(.top, 5)
            }
        }
    }

    private func example(_ title: String, _ value: String, _ icon: String) -> some View {
        Button {
            query = value
        } label: {
            HStack(spacing: 12) {
                Image(systemName: icon)
                    .foregroundStyle(accentColor)
                    .frame(width: 40, height: 40)
                    .background(accentColor.opacity(0.11), in: RoundedRectangle(cornerRadius: 10))
                VStack(alignment: .leading, spacing: 2) {
                    Text(title).font(.caption).foregroundStyle(.secondary)
                    Text(value).font(.headline).foregroundStyle(.primary)
                }
                Spacer()
            }
            .padding(12)
            .background(.white.opacity(0.035), in: RoundedRectangle(cornerRadius: 13))
        }
        .buttonStyle(.plain)
    }

    private var resultList: some View {
        LazyVStack(spacing: 10) {
            HStack {
                Text("\(results.count) results")
                    .font(.headline)
                Spacer()
                if results.count >= 120 {
                    Text("Showing the first 120 results")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                }
            }

            ForEach(results) { hit in
                Button {
                    open(hit)
                } label: {
                    HStack(alignment: .top, spacing: 13) {
                        ZStack {
                            RoundedRectangle(cornerRadius: 11)
                                .fill((hit.kind == .title ? accentColor : Color.secondary).opacity(0.11))
                            Image(systemName: hit.kind == .title ? "book.closed.fill" : "text.bubble.fill")
                                .foregroundStyle(hit.kind == .title ? accentColor : .secondary)
                        }
                        .frame(width: 46, height: 46)

                        VStack(alignment: .leading, spacing: 5) {
                            HStack {
                                Text(hit.bookTitle)
                                    .font(.headline)
                                    .foregroundStyle(.primary)
                                    .lineLimit(1)
                                if let page = hit.page {
                                    Text("• \(store.books.first { $0.id == hit.bookID }?.type == .epub ? String(localized: "Chapter") : String(localized: "Page")) \(page + 1)")
                                        .font(.caption.bold())
                                        .foregroundStyle(accentColor)
                                }
                            }

                            Text(hit.snippet)
                                .font(.subheadline)
                                .foregroundStyle(.secondary)
                                .lineLimit(3)
                                .multilineTextAlignment(.leading)
                        }

                        Spacer(minLength: 8)
                        Image(systemName: "chevron.right")
                            .foregroundStyle(.tertiary)
                            .padding(.top, 12)
                    }
                    .padding(13)
                    .background(.white.opacity(0.035), in: RoundedRectangle(cornerRadius: 15))
                }
                .buttonStyle(.plain)
            }
        }
    }

    private func scheduleSearch(immediate: Bool = false) {
        searchTask?.cancel()
        searchTask = Task { @MainActor in
            if !immediate {
                try? await Task.sleep(for: .milliseconds(170))
            }
            guard !Task.isCancelled else { return }
            await performSearch()
        }
    }

    @MainActor
    private func performSearch() async {
        let captured = query
        let found = await store.smartSearchAsync(query: captured)
        guard !Task.isCancelled, captured == query else { return }
        results = found
    }

    private func open(_ hit: SmartSearchHit) {
        guard let book = store.books.first(where: { $0.id == hit.bookID }) else { return }

        guard book.fileAvailable else {
            unavailableMessage = book.contentKind == .book ? String(localized: "This result comes from the saved search index, but the book file isn't on this device right now. Import the same book again to get back to it.") : String(localized: "This result comes from the saved OCR index, but the comic file isn't on this device right now. Import the same comic again to return to the page.")
            return
        }

        if let page = hit.page {
            store.updateProgress(id: hit.bookID, page: page)
        }
        activeReader = SmartSearchReaderRoute(id: hit.bookID)
    }
}

struct BookSearchIndexCard: View {
    @EnvironmentObject var store: LibraryStore
    @Environment(\.panelAccentColor) private var accentColor
    let book: ComicBook

    private var isIndexed: Bool { store.smartSearchIsIndexed(book.id) }
    private var isCurrentJob: Bool { store.smartSearchProgress?.bookID == book.id }

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                Label(book.contentKind == .book ? String(localized: "Search Inside Books") : String(localized: "Offline Smart Search"), systemImage: "text.viewfinder")
                    .font(.title2.bold())

                Spacer()

                if isCurrentJob {
                    Button(role: .destructive) {
                        store.cancelSmartSearchIndexing()
                    } label: {
                        Label("Cancel", systemImage: "xmark.circle")
                    }
                    .buttonStyle(.bordered)
                } else if book.fileAvailable {
                    Button {
                        store.startSmartSearchIndexing(forceAll: true, only: book.id)
                    } label: {
                        Label(isIndexed ? String(localized: "Reindex") : String(localized: "Index for Search"), systemImage: isIndexed ? "arrow.clockwise" : "text.badge.plus")
                    }
                    .buttonStyle(.borderedProminent)
                }
            }

            if isCurrentJob, let progress = store.smartSearchProgress {
                ProgressView(value: progress.totalPages > 0 ? Double(progress.page) / Double(progress.totalPages) : 0)
                    .tint(accentColor)
                Text(book.type == .epub ? String(localized: "Indexing text of chapter \(progress.page)/\(max(1, progress.totalPages))…") : String(localized: "Reading page \(progress.page)/\(max(1, progress.totalPages)) with on-device OCR…"))
                    .font(.caption)
                    .foregroundStyle(.secondary)
            } else if isIndexed {
                Label(book.contentKind == .book ? String(localized: "This book's text is ready to search.") : String(localized: "This comic's speech balloons and text are ready to search."), systemImage: "checkmark.circle.fill")
                    .font(.subheadline)
                    .foregroundStyle(.green)
            } else if book.fileAvailable {
                Text(book.contentKind == .book ? String(localized: "After indexing, you can search names and words inside this book without internet.") : String(localized: "After indexing, you can search names, words and lines inside this comic without internet."))
                    .font(.caption)
                    .foregroundStyle(.secondary)
            } else {
                Text("The file isn't on this device, so it can't be re-indexed with OCR. Any existing index is kept.")
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }
        }
        .padding()
        .comicHubMaterial(.thinMaterial, in: RoundedRectangle(cornerRadius: 20))
        .task {
            await store.loadSmartSearchCacheIfNeeded()
        }
    }
}
