import Foundation
import AppKit

/// Original geometric test pages, never imported into the user's library.
@main struct MangaHubFixtures {
    static func main() throws {
        let root = URL(fileURLWithPath: CommandLine.arguments[1], isDirectory: true)
        let fm = FileManager.default
        let files = root.appendingPathComponent("Books")
        let covers = root.appendingPathComponent("Covers")
        let pages = root.appendingPathComponent("fixture-pages")
        for folder in [files, covers, pages] { try fm.createDirectory(at: folder, withIntermediateDirectories: true) }
        func draw(_ index: Int, height: CGFloat) -> NSImage {
            let image = NSImage(size: NSSize(width: 600, height: height))
            image.lockFocus()
            NSColor(calibratedHue: CGFloat(index) / 8, saturation: 0.35, brightness: 0.9, alpha: 1).setFill()
            NSRect(x: 0, y: 0, width: 600, height: height).fill()
            for y in stride(from: 0, to: Int(height), by: 150) {
                NSColor.black.withAlphaComponent(0.08).setFill()
                NSRect(x: 20, y: y, width: 560, height: 3).fill()
            }
            ("QA PAGE \(index)\nOriginal test pattern\nTOP / LEFT                    RIGHT" as NSString).draw(in: NSRect(x: 36, y: height - 200, width: 530, height: 180), withAttributes: [.font: NSFont.boldSystemFont(ofSize: 32), .foregroundColor: NSColor.black])
            ("END OF PAGE \(index)" as NSString).draw(at: NSPoint(x: 36, y: 30), withAttributes: [.font: NSFont.boldSystemFont(ofSize: 30), .foregroundColor: NSColor.black])
            image.unlockFocus()
            return image
        }
        var images: [NSImage] = []
        for index in 1...6 {
            let image = draw(index, height: index == 6 ? 300 : CGFloat(850 + index * 100))
            images.append(image)
            let bitmap = NSBitmapImageRep(data: image.tiffRepresentation!)!
            try bitmap.representation(using: .png, properties: [:])!.write(to: pages.appendingPathComponent(String(format: "%03d.png", index)))
        }
        let archive = files.appendingPathComponent("qa-atlas-one.cbz")
        let zip = Process()
        zip.executableURL = URL(fileURLWithPath: "/usr/bin/zip")
        zip.currentDirectoryURL = pages
        zip.arguments = ["-q", "-j", archive.path] + (1...6).map { String(format: "%03d.png", $0) }
        try zip.run(); zip.waitUntilExit()
        guard zip.terminationStatus == 0 else { throw CocoaError(.fileWriteUnknown) }
        try fm.copyItem(at: archive, to: files.appendingPathComponent("qa-atlas-three.cbz"))
        try fm.copyItem(at: archive, to: files.appendingPathComponent("qa-webtoon.cbz"))
        let pdf = NSMutableData()
        var box = CGRect(x: 0, y: 0, width: 600, height: 950)
        let consumer = CGDataConsumer(data: pdf as CFMutableData)!
        let context = CGContext(consumer: consumer, mediaBox: &box, nil)!
        for index in 0..<4 {
            context.beginPDFPage(nil)
            var rect = CGRect(x: 0, y: 0, width: 600, height: 950)
            let cg = images[index].cgImage(forProposedRect: &rect, context: nil, hints: nil)!
            context.draw(cg, in: box)
            context.endPDFPage()
        }
        context.closePDF()
        try (pdf as Data).write(to: files.appendingPathComponent("qa-pdf.pdf"))
        var books = [ComicBook(title: "QA Atlas Cilt 1", storedFileName: archive.lastPathComponent, type: .cbz, pageCount: 6, contentKind: .manga, rightToLeft: true),
                     ComicBook(title: "QA Atlas Cilt 2", storedFileName: "qa-missing.cbz", type: .cbz, pageCount: 6, contentKind: .manga, rightToLeft: true, fileAvailable: false),
                     ComicBook(title: "QA Atlas Cilt 3", storedFileName: "qa-atlas-three.cbz", type: .cbz, pageCount: 6, contentKind: .manga, rightToLeft: true),
                     ComicBook(title: "QA Akış Cilt 1", storedFileName: "qa-webtoon.cbz", type: .cbz, pageCount: 6, contentKind: .manga),
                     ComicBook(title: "QA PDF Cilt 1", storedFileName: "qa-pdf.pdf", type: .pdf, pageCount: 4, contentKind: .manga, rightToLeft: true)]
        for index in books.indices {
            let name = "qa-cover-\(index).png"
            try fm.copyItem(at: pages.appendingPathComponent("001.png"), to: covers.appendingPathComponent(name))
            books[index].thumbnailFileName = name
        }
        books.append(ComicBook(title: "QA Atlas Cilt 5", storedFileName: "qa-atlas-three.cbz", type: .cbz, pageCount: 6, thumbnailFileName: books[2].thumbnailFileName, contentKind: .manga, rightToLeft: true))
        let encoder = JSONEncoder()
        encoder.outputFormatting = [.prettyPrinted, .sortedKeys]
        try encoder.encode(books).write(to: root.appendingPathComponent("library.json"))
        var paged = ReaderSettings(); paged.pageLayout = .single; paged.autoCropEnabled = false
        var webtoon = paged; webtoon.mangaReadingStyle = .webtoon
        var settings = Dictionary(uniqueKeysWithValues: books.map { ($0.id.uuidString, paged) })
        settings[books[3].id.uuidString] = webtoon
        try encoder.encode(settings).write(to: root.appendingPathComponent("reader_settings.json"))
        print("Created \(books.count) isolated manga records at \(root.path)")
    }
}
