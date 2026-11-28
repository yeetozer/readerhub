import SwiftUI
import UIKit
import ImageIO

struct EPUBReaderView: View {
    @EnvironmentObject var store: LibraryStore
    @Environment(\.dismiss) private var dismiss
    let bookID: UUID
    @State private var publication: EPUBPublication?
    @State private var page = 0
    @State private var pageCount = 1
    @State private var visiblePages = 1
    @State private var pageTurn = 0
    @AppStorage("ComicPort.BookHub.twoPageReading") private var twoPages = false
    @State private var chapter = 0
    @State private var text = ""
    @State private var images: [EPUBChapterImage] = []
    @State private var links: [EPUBChapterLink] = []
    @State private var anchors: [String: Int] = [:]
    @State private var inlineImages: [Int: Data] = [:]
    @State private var pendingFragment: String?
    @State private var jump: EPUBTextJump?
    @State private var chapterLoaded = false
    @State private var showImages = false
    @State private var state = EPUBReaderState()
    @State private var selection = NSRange(location: 0, length: 0)
    @State private var error: String?
    @State private var showNotes = false
    @State private var note = ""
    @State private var showBookmarks = false
    @State private var started = false
    @State private var saveTask: Task<Void, Never>?
    @State private var chapterTask: Task<Void, Never>?

    private var book: ComicBook? { store.books.first { $0.id == bookID } }
    private var foreground: Color { state.theme == .night ? .white : .black }
    private var background: Color { state.theme == .night ? Color(white: 0.10) : (state.theme == .sepia ? Color(red: 0.97, green: 0.93, blue: 0.84) : .white) }

    private var pageLabel: String {
        let end = min(pageCount, page + visiblePages)
        return visiblePages > 1 && end > page + 1 ? "\(page + 1)–\(end)" : "\(page + 1)"
    }

    var body: some View {
        VStack(spacing: 0) {
            HStack {
                Button("Close", systemImage: "xmark") { persist(); dismiss() }.keyboardShortcut(.escape, modifiers: [])
                Text(book?.title ?? String(localized: "Book")).font(.headline).lineLimit(1)
                Spacer()
                Menu("Chapters", systemImage: "list.bullet") {
                    ForEach(publication?.chapters ?? []) { item in Button(item.title) { go(to: item.id) } }
                }
                Menu("Links", systemImage: "link") {
                    ForEach(Array(links.enumerated()), id: \.offset) { _, link in
                        Button((text as NSString).substring(with: NSRange(location: link.location, length: link.length))) { openLink(link.url) }
                    }
                }.disabled(links.isEmpty)
                Button("Images", systemImage: "photo") { showImages = true }.disabled(images.isEmpty)
                Button("Bookmarks", systemImage: "bookmark") { showBookmarks = true }
                Button(state.bookmarks.contains(chapter) ? String(localized: "Remove bookmark") : String(localized: "Add bookmark"), systemImage: state.bookmarks.contains(chapter) ? "bookmark.fill" : "bookmark") {
                    if state.bookmarks.contains(chapter) { state.bookmarks.remove(chapter) } else { state.bookmarks.insert(chapter) }
                    persist()
                }
            }.padding()
            HStack {
                Button("Decrease text size", systemImage: "textformat.size.smaller") { state.fontSize = max(14, state.fontSize - 2); persist() }
                Text("\(Int(state.fontSize)) pt").font(.caption).monospacedDigit()
                Button("Increase text size", systemImage: "textformat.size.larger") { state.fontSize = min(36, state.fontSize + 2); persist() }
                Picker("Font", selection: $state.fontFamily) {
                    ForEach(EPUBFontFamily.allCases) { Text($0.title).tag($0) }
                }.pickerStyle(.menu).onChange(of: state.fontFamily) { _, _ in persist() }
                Picker("Page layout", selection: $twoPages) {
                    Text("Single page").tag(false)
                    Text("Two pages").tag(true)
                }.pickerStyle(.segmented).frame(width: 210)
                Menu("Text layout", systemImage: "text.alignleft") {
                    Picker("Line spacing", selection: $state.lineSpacing) {
                        Text("Tight").tag(3.0); Text("Normal").tag(7.0); Text("Wide").tag(14.0)
                    }
                    Picker("Margins", selection: $state.horizontalMargin) {
                        Text("Narrow").tag(16.0); Text("Normal").tag(30.0); Text("Wide").tag(60.0)
                    }
                }
                .onChange(of: state.lineSpacing) { _, _ in persist() }
                .onChange(of: state.horizontalMargin) { _, _ in persist() }
                Spacer()
                Button("Highlight", systemImage: "highlighter") { addHighlight() }.disabled(selection.length == 0)
                Button("Notes", systemImage: "note.text") { note = store.textNote(bookID: bookID, page: chapter)?.text ?? ""; showNotes = true }
                Menu {
                    themeOption(String(localized: "Light mode"), icon: "sun.max", theme: .normal)
                    themeOption(String(localized: "Night mode"), icon: "moon.stars", theme: .night)
                    themeOption(String(localized: "Sepia"), icon: "book.closed", theme: .sepia)
                    Divider()
                    ForEach(EPUBReadingArtwork.allCases) { artwork in
                        Button {
                            state.readingArtwork = artwork
                            state.theme = artwork == .moonlight ? .night : .sepia
                            persist()
                        } label: {
                            Label(artwork.title, systemImage: state.readingArtwork == artwork ? "checkmark" : "photo")
                        }
                    }
                } label: {
                    Label("Theme", systemImage: "circle.lefthalf.filled")
                }
                .onChange(of: state.theme) { _, _ in persist() }
            }.padding(.horizontal).padding(.bottom, 8)
            Divider()
            if let error {
                ContentUnavailableView("Couldn't open book", systemImage: "exclamationmark.triangle", description: Text(error))
            } else if !chapterLoaded {
                ProgressView("Opening chapter…").frame(maxWidth: .infinity, maxHeight: .infinity)
            } else {
                EPUBTextView(text: text, chapter: chapter, fontSize: state.fontSize, fontFamily: state.fontFamily, theme: state.theme, artwork: state.readingArtwork,
                    lineSpacing: state.lineSpacing, horizontalMargin: state.readingArtwork == .antiqueBook ? max(40, state.horizontalMargin) : state.horizontalMargin, links: links, images: images, imageData: inlineImages, jump: jump, openLink: openLink, highlights: state.highlights.filter { $0.chapter == chapter }, selection: $selection, fraction: $state.scrollFraction, characterOffset: $state.characterOffset, page: $page, pageCount: $pageCount, visiblePages: $visiblePages, turn: pageTurn, twoPages: twoPages)
                    .onChange(of: state.scrollFraction) { _, _ in
                        saveTask?.cancel()
                        saveTask = Task { @MainActor in
                            try? await Task.sleep(for: .milliseconds(500))
                            if !Task.isCancelled { persist() }
                        }
                    }
            }
            Divider()
            HStack {
                Button("Previous page", systemImage: "chevron.left") {
                    if page > 0 { pageTurn -= 1 } else { go(to: chapter - 1, atEnd: true) }
                }.disabled(!chapterLoaded || (chapter == 0 && page == 0)).keyboardShortcut(.leftArrow, modifiers: [])
                Spacer()
                VStack(spacing: 4) {
                    Text("Page \(pageLabel)/\(pageCount) · Chapter \(chapter + 1)/\(publication?.chapters.count ?? 0)")
                        .font(.caption).monospacedDigit()
                    ProgressView(value: (Double(chapter) + state.scrollFraction) / Double(max(1, publication?.chapters.count ?? 1)))
                        .frame(width: 180).tint(.brown)
                }
                Spacer()
                if page + visiblePages < pageCount || chapter + 1 < (publication?.chapters.count ?? 0) {
                    Button("Next page", systemImage: "chevron.right") {
                        if page + visiblePages < pageCount { pageTurn += 1 } else { go(to: chapter + 1) }
                    }.disabled(!chapterLoaded).keyboardShortcut(.rightArrow, modifiers: [])
                } else {
                    Button("Mark book as finished", systemImage: "checkmark.circle") { persist(); store.setStatus(id: bookID, status: .completed); dismiss() }.disabled(publication == nil || !chapterLoaded)
                }
            }.padding()
        }
        .foregroundStyle(foreground).background(background)
        .preferredColorScheme(state.theme == .night ? .dark : .light)
        .task {
            guard let book else { return }
            do {
                let url = store.fileURL(for: book)
                let result = try await Task.detached(priority: .userInitiated) { try EPUBService.open(url) }.value
                guard !Task.isCancelled else { return }
                publication = result
                chapter = max(0, min(book.currentPage, result.chapters.count - 1))
                state = book.epubState ?? EPUBReaderState()
                try await loadChapter(chapter)
                guard !Task.isCancelled else { return }
                store.beginReading(id: bookID)
                started = true
                persist()
            } catch { self.error = error.localizedDescription }
        }
        .onDisappear {
            chapterTask?.cancel(); saveTask?.cancel()
            if started { persist(); store.endReading(id: bookID) }
        }
        .sheet(isPresented: $showImages) {
            VStack {
                HStack { Text("Chapter images").font(.title2.bold()); Spacer(); Button("Close") { showImages = false } }.padding()
                ScrollView {
                    LazyVStack(spacing: 24) {
                        ForEach(images) { item in EPUBChapterImageView(item: item) }
                    }.padding()
                }
            }.frame(minWidth: 450, minHeight: 450)
        }
        .sheet(isPresented: $showNotes) {
            VStack(alignment: .leading, spacing: 14) {
                Text("Chapter \(chapter + 1) notes").font(.title2.bold())
                TextEditor(text: $note).frame(minWidth: 350, minHeight: 250)
                HStack {
                    Button("Cancel") { showNotes = false }
                    Spacer()
                    Button("Save") { store.saveTextNote(bookID: bookID, page: chapter, text: note); showNotes = false }.buttonStyle(.borderedProminent)
                }
            }.padding()
        }
        .sheet(isPresented: $showBookmarks) {
            VStack(alignment: .leading) {
                HStack { Text("Bookmarks and highlights").font(.title2.bold()); Spacer(); Button("Close") { showBookmarks = false } }
                List {
                    ForEach(state.bookmarks.sorted(), id: \.self) { index in
                        HStack {
                            Button("Chapter \(index + 1)") { go(to: index); showBookmarks = false }
                            Spacer()
                            Button("Remove") { state.bookmarks.remove(index); persist() }
                        }
                    }
                    ForEach(state.highlights) { highlight in
                        HStack {
                            Button("Chapter \(highlight.chapter + 1): \(highlight.quote)") { go(to: highlight.chapter); showBookmarks = false }.lineLimit(2)
                            Spacer()
                            Button("Remove") { state.highlights.removeAll { $0.id == highlight.id }; persist() }
                        }
                    }
                    if state.bookmarks.isEmpty && state.highlights.isEmpty { Text("No bookmarks or highlights yet.") }
                }
            }.padding().frame(minWidth: 450, minHeight: 350)
        }
    }

    private func themeOption(_ title: String, icon: String, theme: ReaderTheme) -> some View {
        Button { state.readingArtwork = nil; state.theme = theme; persist() } label: {
            Label(title, systemImage: state.readingArtwork == nil && state.theme == theme ? "checkmark" : icon)
        }
    }

    private func loadChapter(_ index: Int) async throws {
        guard let publication, publication.chapters.indices.contains(index), let book else { return }
        let source = store.fileURL(for: book)
        let value = try await Task.detached(priority: .userInitiated) {
            let current = try EPUBService.open(source)
            guard current.chapters.indices.contains(index) else { throw EPUBError.invalidPackage }
            return try EPUBPackage.content(at: current.chapters[index].fileURL, root: current.root)
        }.value
        guard !Task.isCancelled, chapter == index else { return }
        text = value.text; images = value.images; links = value.links; anchors = value.anchors
        // Prepare bounded thumbnails off the main thread. The gallery remains available
        // for unsupported images and chapters exceeding the inline memory budget.
        let prepared = await Task.detached(priority: .utility) {
            var result: [Int: Data] = [:]
            var cost = 0
            for image in value.images {
                guard !Task.isCancelled else { break }
                guard let data = BookCoverPreparation.jpeg(at: image.fileURL),
                      let source = CGImageSourceCreateWithData(data as CFData, nil),
                      let properties = CGImageSourceCopyPropertiesAtIndex(source, 0, nil) as? [CFString: Any],
                      let width = properties[kCGImagePropertyPixelWidth] as? Int,
                      let height = properties[kCGImagePropertyPixelHeight] as? Int else { continue }
                let bytes = width * height * 4
                guard cost + bytes <= 32 * 1024 * 1024 else { continue }
                cost += bytes; result[image.id] = data
            }
            return result
        }.value
        guard !Task.isCancelled, chapter == index else { return }
        inlineImages = prepared
        if let fragment = pendingFragment, let location = anchors[fragment] { jump = EPUBTextJump(location: location) }
        pendingFragment = nil; chapterLoaded = true
    }
    private func go(to index: Int, fragment: String? = nil, atEnd: Bool = false) {
        guard let publication, publication.chapters.indices.contains(index) else { return }
        if index == chapter {
            if chapterLoaded {
                if let fragment, let location = anchors[fragment] { jump = EPUBTextJump(location: location) }
            } else { pendingFragment = fragment }
            return
        }
        pendingFragment = fragment; jump = nil; inlineImages = [:]; anchors = [:]
        chapterTask?.cancel(); saveTask?.cancel()
        chapter = index; page = 0; pageCount = 1; state.characterOffset = nil; state.scrollFraction = atEnd ? 1 : 0; selection = NSRange(location: 0, length: 0); text = ""; images = []; links = []; chapterLoaded = false; error = nil
        persist()
        chapterTask = Task { @MainActor in
            do { try await loadChapter(index) }
            catch { if !Task.isCancelled { self.error = error.localizedDescription } }
        }
    }
    private func openLink(_ url: URL) {
        if url.isFileURL {
            if let index = publication?.chapters.firstIndex(where: { $0.fileURL.standardizedFileURL.path == url.standardizedFileURL.path }) {
                go(to: index, fragment: URLComponents(url: url, resolvingAgainstBaseURL: false)?.fragment)
            }
        } else if ["http", "https"].contains(url.scheme?.lowercased() ?? "") {
            UIApplication.shared.open(url)
        }
    }
    private func persist() {
        guard started else { return }
        store.updateEPUBState(id: bookID, chapter: chapter, state: state)
    }
    private func addHighlight() {
        let source = text as NSString
        guard selection.length > 0, selection.location >= 0, NSMaxRange(selection) <= source.length else { return }
        let quote = source.substring(with: selection)
        guard !state.highlights.contains(where: { $0.chapter == chapter && $0.location == selection.location && $0.length == selection.length }) else { return }
        state.highlights.append(EPUBHighlight(chapter: chapter, location: selection.location, length: selection.length, quote: quote))
        persist()
    }
}

private struct EPUBTextJump: Equatable {
    let id = UUID()
    let location: Int
}

private struct EPUBTextView: UIViewRepresentable {
    let text: String
    let chapter: Int
    let fontSize: Double
    let fontFamily: EPUBFontFamily
    let theme: ReaderTheme
    let artwork: EPUBReadingArtwork?
    let lineSpacing: Double
    let horizontalMargin: Double
    let links: [EPUBChapterLink]
    let images: [EPUBChapterImage]
    let imageData: [Int: Data]
    let jump: EPUBTextJump?
    let openLink: (URL) -> Void
    let highlights: [EPUBHighlight]
    @Binding var selection: NSRange
    @Binding var fraction: Double

    private var readerFont: UIFont {
        switch fontFamily {
        case .serif: return UIFont(name: "Georgia", size: fontSize) ?? .systemFont(ofSize: fontSize)
        case .sans: return .systemFont(ofSize: fontSize)
        case .mono: return .monospacedSystemFont(ofSize: fontSize, weight: .regular)
        }
    }
    @Binding var characterOffset: Int?
    @Binding var page: Int
    @Binding var pageCount: Int
    @Binding var visiblePages: Int
    let turn: Int
    let twoPages: Bool

    func makeUIView(context: Context) -> EPUBPagedView { EPUBPagedView() }
    func updateUIView(_ view: EPUBPagedView, context: Context) {
        let width = max(100, view.bounds.width / (twoPages && view.bounds.width >= 900 ? 2 : 1) - horizontalMargin * 2 - 48)
        let paragraph = NSMutableParagraphStyle()
        paragraph.lineSpacing = lineSpacing
        paragraph.paragraphSpacing = 12
        let attributed = NSMutableAttributedString(string: text, attributes: [
            .font: readerFont,
            .foregroundColor: theme == .night ? UIColor.white : UIColor.black,
            .paragraphStyle: paragraph
        ])
        for link in links {
            attributed.addAttribute(.link, value: link.url, range: NSRange(location: link.location, length: link.length))
        }
        for highlight in highlights where highlight.location >= 0 && highlight.length > 0 && highlight.location <= attributed.length && highlight.length <= attributed.length - highlight.location {
            let range = NSRange(location: highlight.location, length: highlight.length)
            if (text as NSString).substring(with: range) == highlight.quote {
                attributed.addAttribute(.backgroundColor, value: UIColor.systemYellow.withAlphaComponent(0.45), range: range)
            }
        }
        let map = EPUBDisplayMap(imageLocations: images.map(\.location))
        for item in images.reversed() {
            let attachment = NSTextAttachment()
            let image = imageData[item.id].flatMap { UIImage(data: $0) }
            attachment.image = image ?? UIImage(systemName: "photo")
            let size = image?.size ?? CGSize(width: 80, height: 80)
            let scale = min(1, width / max(1, size.width), max(80, view.bounds.height - 110) / max(1, size.height))
            attachment.bounds = CGRect(x: 0, y: 0, width: size.width * scale, height: size.height * scale)
            let insertion = NSMutableAttributedString(string: "\n")
            insertion.append(NSAttributedString(attachment: attachment))
            insertion.append(NSAttributedString(string: "\n"))
            attributed.insert(insertion, at: min(attributed.length, item.location))
        }
        view.onPosition = { offset, fraction, page, count, visible in
            self.characterOffset = map.sourceOffset(offset)
            self.fraction = fraction
            self.page = page; self.pageCount = count; self.visiblePages = visible
        }
        view.onSelection = { range in
            let start = map.sourceOffset(range.location)
            let end = map.sourceOffset(NSMaxRange(range))
            self.selection = NSRange(location: start, length: max(0, end - start))
        }
        view.openLink = openLink
        view.configure(text: attributed, chapter: chapter, margin: horizontalMargin, artwork: artwork,
                       paper: theme == .night ? UIColor(white: 0.10, alpha: 1) : (theme == .sepia ? UIColor(red: 0.97, green: 0.93, blue: 0.84, alpha: 1) : .white),
                       offset: characterOffset.map { map.displayOffset($0) }, fraction: fraction,
                       jump: jump.map { map.displayOffset($0.location) }, jumpID: jump?.id,
                       turn: turn, spread: twoPages)
    }
}

/// TextKit computes complete line ranges for each sheet; the reader only scrolls horizontally.
private final class EPUBPagedView: UIView, UIScrollViewDelegate, UITextViewDelegate {
    private let scroller = UIScrollView()
    private let artworkView = UIImageView()
    private var artwork: EPUBReadingArtwork?
    private var content = NSAttributedString(string: "")
    private var ranges: [NSRange] = []
    private var sheets: [UITextView] = []
    private var pageStorages: [NSTextStorage] = []
    private var pageLayouts: [NSLayoutManager] = []
    private var currentChapter = -1
    private var margin: CGFloat = 30
    private var paper = UIColor.white
    private var spread = false
    private var columns = 1
    private var lastSize = CGSize.zero
    private var lastTurn = 0
    private var lastJump: UUID?
    private var anchor = 0
    private var needsPagination = true
    private var restoringFraction: Double?
    private var applying = false
    var onPosition: ((Int, Double, Int, Int, Int) -> Void)?
    var onSelection: ((NSRange) -> Void)?
    var openLink: ((URL) -> Void)?

    override init(frame: CGRect) {
        super.init(frame: frame)
        scroller.delegate = self
        scroller.isPagingEnabled = true
        scroller.showsHorizontalScrollIndicator = false
        scroller.showsVerticalScrollIndicator = false
        scroller.alwaysBounceVertical = false
        artworkView.contentMode = .scaleToFill
        artworkView.clipsToBounds = true
        artworkView.isAccessibilityElement = false
        addSubview(artworkView)
        addSubview(scroller)
    }
    required init?(coder: NSCoder) { fatalError("init(coder:) has not been implemented") }

    func configure(text: NSAttributedString, chapter: Int, margin: CGFloat, artwork: EPUBReadingArtwork?, paper: UIColor,
                   offset: Int?, fraction: Double, jump: Int?, jumpID: UUID?, turn: Int, spread: Bool) {
        let newChapter = chapter != currentChapter
        if newChapter {
            anchor = offset ?? 0
            restoringFraction = offset == nil ? fraction : nil
            currentChapter = chapter
            lastTurn = turn
        }
        if !content.isEqual(to: text) || self.margin != margin || self.spread != spread || self.paper != paper || self.artwork != artwork || newChapter {
            content = text; self.margin = margin; self.paper = paper; self.spread = spread; self.artwork = artwork
            needsPagination = true
        }
        if let jumpID, jumpID != lastJump, let jump { anchor = jump; restoringFraction = nil; needsPagination = true }
        lastJump = jumpID
        setNeedsLayout(); layoutIfNeeded()
        if turn != lastTurn {
            let direction = turn > lastTurn ? 1 : -1
            let target = max(0, min(max(0, Int(ceil(Double(ranges.count) / Double(columns))) - 1), currentSpread + direction))
            scroller.setContentOffset(CGPoint(x: CGFloat(target) * bounds.width, y: 0), animated: false)
            refreshSpread()
        }
        lastTurn = turn
    }
    private var currentSpread: Int { Int((scroller.contentOffset.x / max(1, bounds.width)).rounded()) }

    private var readingFrame: CGRect {
        switch artwork {
        case .library: return bounds.insetBy(dx: bounds.width * 0.14, dy: bounds.height * 0.035)
        case .antiqueBook: return bounds.insetBy(dx: bounds.width * 0.065, dy: bounds.height * 0.065)
        default: return bounds
        }
    }
    private var sheetWidth: CGFloat { min(760, readingFrame.width / CGFloat(columns) - 36) }
    private var sheetHeight: CGFloat { readingFrame.height - 32 }

    override func layoutSubviews() {
        super.layoutSubviews()
        guard bounds.width > 100, bounds.height > 100 else { return }
        scroller.frame = bounds
        guard needsPagination || lastSize != bounds.size else { return }
        applying = true; needsPagination = false; lastSize = bounds.size
        columns = spread && bounds.width >= 900 ? 2 : 1
        artworkView.frame = bounds
        let artworkName = artwork.map { $0.rawValue + ($0 == .antiqueBook && columns == 1 ? "Single" : "") }
        artworkView.image = artworkName.flatMap { UIImage(named: $0) }
        artworkView.isHidden = artwork == nil
        sheets.forEach { $0.removeFromSuperview() }; sheets = []; ranges = []
        backgroundColor = paper.withAlphaComponent(0.85)
        let inset = UIEdgeInsets(top: 24, left: margin, bottom: 24, right: margin)
        let textSize = CGSize(width: max(40, sheetWidth - inset.left - inset.right), height: max(40, sheetHeight - inset.top - inset.bottom))
        pageStorages = []; pageLayouts = []
        // Prefer sentence endings, not merely the last line that fits on the sheet.
        var sentenceEnds: [Int] = []
        let sourceText = content.string
        sourceText.enumerateSubstrings(in: sourceText.startIndex..<sourceText.endIndex,
                                          options: [.bySentences, .substringNotRequired]) { _, range, _, _ in
            let value = String(sourceText[range]).trimmingCharacters(in: .whitespacesAndNewlines)
                .trimmingCharacters(in: CharacterSet(charactersIn: "\"'’”)]}"))
            if let last = value.last, ".!?…".contains(last) {
                sentenceEnds.append(NSMaxRange(NSRange(range, in: sourceText)))
            }
        }
        var start = 0
        while start < content.length {
            let storage = NSTextStorage(attributedString: content.attributedSubstring(from: NSRange(location: start, length: content.length - start)))
            let manager = NSLayoutManager(); storage.addLayoutManager(manager)
            // Reserve one line against UIKit's final text-view rounding/paragraph metrics.
            let container = NSTextContainer(size: CGSize(width: textSize.width, height: max(40, textSize.height - 36)))
            container.lineFragmentPadding = 0
            manager.addTextContainer(container); manager.ensureLayout(for: container)
            let fitted = manager.characterRange(forGlyphRange: manager.glyphRange(for: container), actualGlyphRange: nil)
            guard fitted.length > 0 else { break }
            let limit = start + fitted.length
            let end: Int
            if limit >= content.length { end = content.length }
            else { end = sentenceEnds.last(where: { $0 > start && $0 <= limit }) ?? limit }
            // A sentence longer than an entire sheet still advances by complete lines.
            let range = NSRange(location: start, length: end - start)
            storage.deleteCharacters(in: NSRange(location: range.length, length: storage.length - range.length))
            ranges.append(range); pageStorages.append(storage); pageLayouts.append(manager)
            start = end
        }
        if ranges.isEmpty { ranges = [NSRange(location: 0, length: 0)] }
        let spreadCount = Int(ceil(Double(ranges.count) / Double(columns)))
        scroller.contentSize = CGSize(width: bounds.width * CGFloat(spreadCount), height: bounds.height)
        // Only mount the current spread and neighbours, bounding native view memory.
        if let fraction = restoringFraction {
            anchor = Int(Double(content.length) * min(1, max(0, fraction)))
            restoringFraction = nil
        }
        let targetPage = ranges.lastIndex(where: { $0.location <= anchor }) ?? 0
        let targetSpread = targetPage / columns
        scroller.setContentOffset(CGPoint(x: CGFloat(targetSpread) * bounds.width, y: 0), animated: false)
        mountSheets(sheetWidth: sheetWidth, sheetHeight: sheetHeight, inset: inset)
        applying = false; reportPosition()
    }
    private func mountSheets(sheetWidth: CGFloat, sheetHeight: CGFloat, inset: UIEdgeInsets) {
        sheets.forEach { $0.removeFromSuperview() }; sheets = []
        let first = max(0, (currentSpread - 1) * columns)
        let end = min(ranges.count, (currentSpread + 2) * columns)
        guard first < end else { return }
        for index in first..<end {
            guard pageLayouts.indices.contains(index), let container = pageLayouts[index].textContainers.first else { continue }
            let view = UITextView(frame: .zero, textContainer: container)
            view.isEditable = false; view.isSelectable = true; view.isScrollEnabled = false
            view.textContainer.widthTracksTextView = false
            view.textContainer.heightTracksTextView = false
            view.textContainer.lineFragmentPadding = 0
            view.textContainerInset = inset
            // Each sheet owns a measured, sentence-complete slice of the source.
            view.backgroundColor = artwork == .antiqueBook || artwork == .library ? .clear : (artwork == nil ? paper : paper.withAlphaComponent(0.91))
            view.delegate = self; view.tag = index
            view.layer.cornerRadius = 4
            view.layer.shadowColor = UIColor.black.cgColor; view.layer.shadowOpacity = artwork == .library || artwork == .antiqueBook ? 0 : 0.16
            view.layer.shadowRadius = 5; view.layer.shadowOffset = CGSize(width: 0, height: 2)
            let slot = readingFrame.width / CGFloat(columns)
            view.frame = CGRect(x: CGFloat(index / columns) * bounds.width + readingFrame.minX + CGFloat(index % columns) * slot + (slot - sheetWidth) / 2,
                                y: readingFrame.minY + 16, width: sheetWidth, height: sheetHeight)
            view.clipsToBounds = true
            view.textContainer.size = CGSize(width: max(40, sheetWidth - inset.left - inset.right),
                                             height: max(40, sheetHeight - inset.top - inset.bottom))
            pageLayouts[index].ensureLayout(for: view.textContainer)
            scroller.addSubview(view); sheets.append(view)
        }
    }
    private func reportPosition() {
        guard !applying, !ranges.isEmpty else { return }
        let index = min(ranges.count - 1, max(0, currentSpread * columns))
        anchor = ranges[index].location
        let fraction = index + columns >= ranges.count ? 1 : Double(anchor) / Double(max(1, content.length))
        let offset = anchor, count = ranges.count, visible = columns
        DispatchQueue.main.async { [weak self] in self?.onPosition?(offset, fraction, index, count, visible) }
    }
    func scrollViewDidEndDecelerating(_ scrollView: UIScrollView) { refreshSpread() }
    func scrollViewDidEndDragging(_ scrollView: UIScrollView, willDecelerate decelerate: Bool) {
        if !decelerate { refreshSpread() }
    }
    private func refreshSpread() {
        mountSheets(sheetWidth: sheetWidth, sheetHeight: sheetHeight,
                    inset: UIEdgeInsets(top: 24, left: margin, bottom: 24, right: margin))
        reportPosition()
    }
    func textViewDidChangeSelection(_ textView: UITextView) {
        guard ranges.indices.contains(textView.tag) else { return }
        let selected = textView.selectedRange
        let range = NSRange(location: ranges[textView.tag].location + selected.location, length: selected.length)
        DispatchQueue.main.async { [weak self] in self?.onSelection?(range) }
    }
    func textView(_ textView: UITextView, primaryActionFor textItem: UITextItem, defaultAction: UIAction) -> UIAction? {
        guard case .link(let url) = textItem.content else { return defaultAction }
        return UIAction { [weak self] _ in self?.openLink?(url) }
    }
}

private struct EPUBChapterImageView: View {
    let item: EPUBChapterImage
    @State private var image: UIImage?
    @State private var loaded = false
    var body: some View {
        VStack(spacing: 8) {
            if let image { Image(uiImage: image).resizable().scaledToFit().frame(maxHeight: 800).accessibilityLabel(item.caption.isEmpty ? String(localized: "Book image") : item.caption) }
            else if loaded { Label("This image can't be displayed.", systemImage: "photo") }
            else { ProgressView() }
            if !item.caption.isEmpty { Text(item.caption).font(.caption) }
        }
        .task(id: item.fileURL) {
            let url = item.fileURL
            let data = await Task.detached(priority: .utility) { BookCoverPreparation.jpeg(at: url) }.value
            guard !Task.isCancelled else { return }
            image = data.flatMap { UIImage(data: $0) }; loaded = true
        }
    }
}
