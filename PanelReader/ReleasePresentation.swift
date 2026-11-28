import Foundation

/// Presentation only: never changes a source filename or persisted metadata.
enum ComicDisplayTitle {
    static func clean(_ source: String) -> String {
        let title = source.replacingOccurrences(of: "_", with: " ")
            .replacingOccurrences(of: #"\s+"#, with: " ", options: .regularExpression)
            .trimmingCharacters(in: .whitespacesAndNewlines)
        guard let range = title.range(of: #"\s+#?0*([0-9]+)$"#, options: .regularExpression),
              let issue = Int(title[range].filter(\.isNumber)) else { return title }
        return String(title[..<range.lowerBound]) + " #\(issue)"
    }

    static func series(_ source: String) -> String {
        clean(source).replacingOccurrences(of: #"\s+#[0-9]+$"#, with: "", options: .regularExpression)
    }

    static func issues(_ count: Int) -> String {
        count == 1 ? String(localized: "1 issue") : String(localized: "\(count) issues")
    }
}

extension ComicBook {
    /// Prose books keep their real title ("Fahrenheit 451" must not become "#451").
    var displayTitle: String { contentKind == .book ? title : ComicDisplayTitle.clean(title) }

    /// True once the item has been opened/read at least once (or marked completed).
    var hasBeenOpened: Bool {
        readingStatus == .completed || currentPage > 0 || lastReadAt != nil
    }

    /// Do not present an unopened comic as one page read.
    /// EPUB progress is already 0 when unopened (currentPage + scroll fraction), so it is used as-is.
    var displayProgress: Double {
        if readingStatus == .completed { return 1 }
        if type == .epub { return progress }
        guard hasBeenOpened else { return 0 }
        return progress
    }

    var displayProgressPercent: Int { Int((displayProgress * 100).rounded()) }

    /// 1-based page shown in "page N of M" labels; 0 for a never-opened item.
    var displayCurrentPage: Int {
        if readingStatus == .completed { return max(0, pageCount) }
        guard hasBeenOpened else { return 0 }
        return min(currentPage + 1, max(1, pageCount))
    }
}
