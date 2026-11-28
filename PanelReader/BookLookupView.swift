import SwiftUI
import UIKit

struct BookLookupView: View {
    @EnvironmentObject var store: LibraryStore
    @Environment(\.dismiss) private var dismiss
    let bookID: UUID
    @State private var isbn = ""
    @State private var suggestion: BookLookupSuggestion?
    @State private var coverData: Data?
    @State private var busy = false
    @State private var message: String?
    @State private var operation: Task<Void, Never>?
    private var book: ComicBook? { store.books.first { $0.id == bookID } }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 18) {
                HStack { Text("Book info by ISBN").font(.title2.bold()); Spacer(); Button("Close") { dismiss() } }
                Text("Search sends only the ISBN to Open Library. You can review the suggestions, fill in missing details or choose a cover.")
                    .font(.callout).foregroundStyle(.secondary)
                HStack {
                    TextField("ISBN-10 or ISBN-13", text: $isbn).textFieldStyle(.roundedBorder).onSubmit { lookup() }
                    Button("Search", systemImage: "magnifyingglass") { lookup() }.disabled(busy || BookISBN.normalized(isbn) == nil)
                }
                if busy { ProgressView("Fetching from Open Library…") }
                if let message { Text(message).foregroundStyle(.secondary).textSelection(.enabled) }
                if let suggestion {
                    let metadata = suggestion.metadata
                    LabeledContent("Book", value: metadata.title ?? "—")
                    LabeledContent("Author", value: metadata.authors.joined(separator: ", "))
                    LabeledContent("Publisher", value: metadata.publisher ?? "—")
                    LabeledContent("Publication year", value: metadata.publicationYear ?? "—")
                    LabeledContent("Language", value: metadata.language ?? "—")
                    LabeledContent("ISBN", value: metadata.isbn ?? "—")
                    if let summary = metadata.summary { Text(summary).textSelection(.enabled) }
                    Text("Existing details and fields you left empty on purpose are kept. The book title in your library won’t change.").font(.caption).foregroundStyle(.secondary)
                    Button("Fill in missing details") {
                        message = store.applyBookSuggestion(bookID: bookID, metadata: metadata)
                    }.buttonStyle(.borderedProminent).disabled(busy)
                    if let coverID = suggestion.coverID {
                        Divider()
                        if let coverData, let image = UIImage(data: coverData) {
                            Image(uiImage: image).resizable().scaledToFit().frame(maxHeight: 300)
                            Button("Use this cover") { saveCover(coverData, isbn: metadata.isbn ?? "") }.disabled(busy)
                        } else {
                            Button("Load suggested cover", systemImage: "photo") { loadCover(coverID) }.disabled(busy)
                        }
                    }
                    Link("Open Open Library record", destination: URL(string: "https://openlibrary.org/isbn/\(metadata.isbn ?? "")")!)
                }
            }.padding(24)
        }
        .bookHubSurface()
        .frame(minWidth: 480, minHeight: 500)
        .onAppear { isbn = book?.bookMetadata?.isbn ?? "" }
        .onDisappear { operation?.cancel() }
    }

    private func lookup() {
        guard !busy else { return }
        busy = true; message = nil; suggestion = nil; coverData = nil
        let value = isbn
        operation = Task { @MainActor in
            defer { busy = false }
            do {
                let result = try await BookLookupService.shared.lookup(isbn: value)
                guard !Task.isCancelled else { return }
                suggestion = result
            } catch { if !Task.isCancelled { message = error.localizedDescription } }
        }
    }
    private func loadCover(_ id: Int) {
        busy = true; message = nil
        operation = Task { @MainActor in
            defer { busy = false }
            do {
                let data = try await BookLookupService.shared.cover(id: id)
                let prepared = await Task.detached(priority: .utility) { BookCoverPreparation.jpeg(data) }.value
                guard !Task.isCancelled else { return }
                guard let prepared else { throw BookLookupError.invalidResponse }
                coverData = prepared
            } catch { if !Task.isCancelled { message = error.localizedDescription } }
        }
    }
    private func saveCover(_ data: Data, isbn: String) {
        busy = true; message = nil
        operation = Task { @MainActor in
            defer { busy = false }
            message = await store.applyBookCoverSuggestion(bookID: bookID, data: data, isbn: isbn)
        }
    }
}
