import Foundation
@main struct MangaHubChecks {
    static func main() {
        func manga(_ title: String, status: ReadingStatus = .toRead, last: Date? = nil, available: Bool = true) -> ComicBook {
            ComicBook(title: title, storedFileName: title + ".cbz", type: .cbz, pageCount: 20,
                      contentKind: .manga, readingStatus: status, lastReadAt: last, fileAvailable: available)
        }
        let ten = manga("Test Series Cilt 10")
        let two = manga("Test Series Vol. 2", status: .reading, last: Date(timeIntervalSince1970: 10))
        let one = manga("Test Series Tome 1", status: .completed)
        let other = manga("Another Story Cilt 1")
        let comic = ComicBook(title: "Test Series Vol. 3", storedFileName: "comic.cbz", type: .cbz, pageCount: 10)
        let input = [ten, two, other, comic, one]
        let groups = MangaHubLibrary.series(in: input)
        precondition(groups.count == 2, "Different series and content kinds stay separate")
        let series = groups.first { $0.title == "Test Series" }!
        let ordered = SeriesService.books(in: series, from: input)
        precondition(ordered.map(\.id) == [one.id, two.id, ten.id], "Volumes sort numerically across Turkish/English labels")
        precondition(MangaHubLibrary.resume(in: ordered)?.id == two.id, "Resume in-progress volume")
        precondition(SeriesService.nextIssue(after: two.id, in: ordered)?.id == ten.id, "Next volume follows numeric order")
        precondition(MangaHubLibrary.resume(in: [one, ten])?.id == ten.id, "Skip completed volumes when starting")
        let missing = manga("Test Series Vol. 4", status: .reading, available: false)
        precondition(MangaHubLibrary.resume(in: [missing, ten])?.id == ten.id, "Unavailable files are not resume targets")
        precondition(MangaHubLibrary.resume(in: []) == nil)
        precondition(SeriesService.parse("Test Series Cilt 2 Bölüm 4").volume == 2)
        precondition(SeriesService.parse("Test Series Cilt 2 Bölüm 4").issueNumber == 4)
        precondition(SeriesService.parse("Batman Vol. 2 #10").seriesTitle == "Batman", "Existing comic names still parse")
        precondition(MangaHubLibrary.missingVolumes(in: [one, two, ten]) == Array(3...9))
        precondition(MangaHubLibrary.missingVolumes(in: [two]).isEmpty, "Do not infer missing first or unpublished volumes")
        precondition(MangaHubLibrary.missingVolumes(in: [one, one, two]).isEmpty)
        let legacy = try! JSONDecoder().decode(ReaderSettings.self, from: Data("{}".utf8))
        precondition(legacy.mangaReadingStyle == .paged, "Old preferences stay compatible")
        var webtoon = legacy
        webtoon.mangaReadingStyle = .webtoon
        let restored = try! JSONDecoder().decode(ReaderSettings.self, from: JSONEncoder().encode(webtoon))
        precondition(restored == webtoon, "Webtoon preferences survive reload")
        let frames = WebtoonPageLayout.frames(ratios: [2, 3, 0.5], width: 200)
        precondition(frames.map(\.height) == [400, 600, 100])
        precondition(frames.map(\.minY) == [0, 400, 1000], "Strips join without gaps")
        precondition(WebtoonPageLayout.page(at: 450, viewportHeight: 300, frames: frames) == 1)
        precondition(WebtoonPageLayout.page(at: 800, viewportHeight: 300, frames: frames) == 2, "Short final pages still complete")
        precondition(WebtoonPageLayout.page(at: 0, viewportHeight: 300, frames: []) == nil)
        precondition(WebtoonPageLayout.frames(ratios: [2], width: 400).first?.height == 800)
        var renamed = manga("Unrelated filename Cilt 9")
        renamed.mangaSeriesOverride = try! MangaSeriesOverride.validated(seriesTitle: " Test Series ", volume: "3", chapter: "12,5")
        let merged = MangaHubLibrary.series(in: [one, two, renamed])
        precondition(merged.count == 1, "Manual series name joins differently named files")
        let order = SeriesService.books(in: merged[0], from: [renamed, two, one])
        precondition(order.map(\.id) == [one.id, two.id, renamed.id], "Manual volume controls numeric order")
        precondition(SeriesService.nextIssue(after: two.id, in: order)?.id == renamed.id)
        precondition(SeriesService.previousIssue(before: renamed.id, in: order)?.id == two.id)
        precondition(MangaHubLibrary.missingVolumes(in: order).isEmpty)
        precondition(SeriesService.info(for: renamed).issueNumber == 12.5)
        precondition(MangaHubLibrary.position(renamed).contains("Cilt 3"))
        precondition(renamed.title == "Unrelated filename Cilt 9", "Original title is preserved")
        let encoded = try! JSONEncoder().encode(renamed)
        let decoded = try! JSONDecoder().decode(ComicBook.self, from: encoded)
        precondition(decoded.mangaSeriesOverride == renamed.mangaSeriesOverride)
        precondition(SeriesService.info(for: decoded).volume == 3)
        var legacyJSON = try! JSONSerialization.jsonObject(with: encoded) as! [String: Any]
        legacyJSON.removeValue(forKey: "mangaSeriesOverride")
        let legacyBook = try! JSONDecoder().decode(ComicBook.self, from: JSONSerialization.data(withJSONObject: legacyJSON))
        precondition(legacyBook.mangaSeriesOverride == nil)
        precondition(SeriesService.info(for: legacyBook).volume == 9)
        renamed.mangaSeriesOverride = try! MangaSeriesOverride.validated(seriesTitle: "", volume: "", chapter: "")
        precondition(MangaHubLibrary.series(in: [one, renamed]).count == 2, "Reset restores automatic grouping")
        for invalid in ["0", "-2", "1.5", "10000", "abc"] {
            do { _ = try MangaSeriesOverride.validated(seriesTitle: "", volume: invalid, chapter: ""); preconditionFailure("Invalid volume accepted") } catch { }
        }
        for invalid in ["-1", "nan", "inf", "1000000", "abc"] {
            do { _ = try MangaSeriesOverride.validated(seriesTitle: "", volume: "", chapter: invalid); preconditionFailure("Invalid chapter accepted") } catch { }
        }
        var unchangedComic = comic
        unchangedComic.mangaSeriesOverride = decoded.mangaSeriesOverride
        precondition(SeriesService.info(for: unchangedComic) == SeriesService.parse(comic.title), "Comic profile does not use manga overrides")
        let batch = try! MangaBatchSeriesPlan.make(bookIDs: [ten.id, two.id], books: input, seriesTitle: " Joined Series ", startVolume: 4)
        precondition(batch.map(\.bookID) == [ten.id, two.id], "Batch respects user-defined order")
        precondition(batch.map { $0.value.volume } == [4, 5])
        precondition(batch.allSatisfy { $0.value.seriesTitle == "Joined Series" })
        precondition(!batch.contains { $0.bookID == one.id }, "Unselected files are excluded")
        let updated = input.map { original -> ComicBook in
            var book = original
            if let change = batch.first(where: { $0.bookID == book.id }) { book.mangaSeriesOverride = change.value }
            return book
        }
        let joined = MangaHubLibrary.series(in: updated).first { $0.title == "Joined Series" }!
        precondition(SeriesService.books(in: joined, from: updated).map(\.id) == [ten.id, two.id])
        precondition(SeriesService.nextIssue(after: ten.id, in: updated)?.id == two.id)
        precondition(updated.first { $0.id == one.id } == one)
        precondition(ten.mangaSeriesOverride == nil, "Preview does not mutate stored books")
        let preserving = try! MangaBatchSeriesPlan.make(bookIDs: [decoded.id], books: [decoded], seriesTitle: "Another Name", startVolume: nil)
        precondition(preserving[0].value.volume == 3 && preserving[0].value.chapter == 12.5)
        let automaticBatch = try! MangaBatchSeriesPlan.make(bookIDs: [ten.id], books: [ten], seriesTitle: "A", startVolume: nil)
        precondition(automaticBatch[0].value.volume == nil, "Filename-derived numbering stays automatic")
        let lastVolume = try! MangaBatchSeriesPlan.make(bookIDs: [ten.id], books: [ten], seriesTitle: "A", startVolume: 9999)
        precondition(lastVolume[0].value.volume == 9999)
        func rejectBatch(_ ids: [UUID], _ candidates: [ComicBook], _ title: String, _ start: Int?) {
            do { _ = try MangaBatchSeriesPlan.make(bookIDs: ids, books: candidates, seriesTitle: title, startVolume: start); preconditionFailure("Invalid batch accepted") } catch { }
        }
        rejectBatch([], input, "A", 1)
        rejectBatch([ten.id, ten.id], input, "A", 1)
        rejectBatch([ten.id], input, " ", 1)
        rejectBatch([ten.id, two.id], input, "A", 9999)
        rejectBatch([ten.id], input, "A", Int.max)
        rejectBatch([ten.id], input, "A", 0)
        rejectBatch([UUID()], input, "A", 1)
        rejectBatch([ten.id, comic.id], input, "A", 1)
        var removed = ten
        removed.isInLibrary = false
        rejectBatch([removed.id], [removed], "A", 1)
        precondition(MangaHubSeriesFilter.all.includes([one]))
        precondition(!MangaHubSeriesFilter.all.includes([]))
        precondition(MangaHubSeriesFilter.reading.includes([one, two]))
        precondition(!MangaHubSeriesFilter.reading.includes([one, ten]))
        precondition(MangaHubSeriesFilter.completed.includes([one]))
        precondition(!MangaHubSeriesFilter.completed.includes([one, two]))
        precondition(!MangaHubSeriesFilter.completed.includes([]))
        var favoriteVolume = two
        favoriteVolume.favorite = true
        precondition(MangaHubSeriesFilter.favorites.includes([one, favoriteVolume]))
        precondition(!MangaHubSeriesFilter.favorites.includes([one, two]))
        precondition(MangaHubSeriesFilter.missingVolumes.includes([one, ten]))
        precondition(!MangaHubSeriesFilter.missingVolumes.includes([one, two]))
        precondition(!MangaHubSeriesFilter.missingVolumes.includes([ten]), "Do not invent earlier or unpublished volumes")
        precondition(!MangaHubSeriesFilter.missingVolumes.includes([]))
        precondition(!MangaHubSeriesFilter.missingVolumes.includes([manga("Unknown naming"), one]))
        var correctedGap = ten
        correctedGap.mangaSeriesOverride = MangaSeriesOverride(seriesTitle: nil, volume: 2, chapter: nil)
        precondition(!MangaHubSeriesFilter.missingVolumes.includes([one, correctedGap]), "Manual numbering updates gap filter")
        var farVolume = ten
        farVolume.mangaSeriesOverride = MangaSeriesOverride(seriesTitle: nil, volume: 9999, chapter: nil)
        precondition(MangaHubLibrary.missingVolumes(in: [one, farVolume]).count == 9997, "Large supported volume ranges still report gaps")
        precondition(MangaHubSeriesFilter.missingVolumes.includes([one, farVolume]))
        precondition(MangaHubSearchQuery("  ").isEmpty)
        precondition(MangaHubSearchQuery("").matches(two))
        precondition(!MangaHubSearchQuery("").matches(comic), "Search stays inside Manga")
        precondition(MangaHubSearchQuery("test series cilt 2").matches(two))
        precondition(MangaHubSearchQuery("test vol. 2").matches(two))
        precondition(MangaHubSearchQuery("tome 2").matches(two))
        precondition(!MangaHubSearchQuery("cilt 2").matches(manga("Test Series Cilt 20")))
        var misleadingFilename = manga("Test Series Cilt 20")
        misleadingFilename.storedFileName = "2.cbz"
        precondition(!MangaHubSearchQuery("cilt 2").matches(misleadingFilename), "A filename number cannot override volume qualifiers")
        precondition(MangaHubSearchQuery("test series cilt 3 bölüm 12,5").matches(decoded), "Manual series, volume and fractional chapter are searchable")
        precondition(MangaHubSearchQuery("chapter 12.5").matches(decoded))
        precondition(!MangaHubSearchQuery("cilt 9").matches(decoded), "Qualified volume search uses corrected metadata")
        precondition(MangaHubSearchQuery("GOLGE ISIK").matches(manga("Gölge Işık Cilt 1")))
        precondition(MangaHubSearchQuery("test series vol 2").matches(seriesBooks: [one, two, ten], filter: .missingVolumes))
        precondition(!MangaHubSearchQuery("vol 2").matches(seriesBooks: [one, two, ten], filter: .completed))
        precondition(!MangaHubSearchQuery("vol 2 chapter 7").matches(seriesBooks: [two, manga("Test Series Cilt 3 Chapter 7")], filter: .all), "All search terms must match one volume")
        precondition(MangaHubSearchQuery("unknown archive").matches(ComicBook(title: "Test", storedFileName: "unknown_archive.cbz", type: .cbz, pageCount: 1, contentKind: .manga)))
        var alpha = manga("Alpha Cilt 1", status: .completed, last: Date(timeIntervalSince1970: 30))
        alpha.addedAt = Date(timeIntervalSince1970: 10)
        var beta = manga("Beta Cilt 1", status: .reading, last: Date(timeIntervalSince1970: 40))
        beta.currentPage = 9
        beta.addedAt = Date(timeIntervalSince1970: 20)
        var gamma = manga("Gamma Cilt 1")
        gamma.addedAt = Date(timeIntervalSince1970: 50)
        let sortBooks = [gamma, beta, alpha]
        let sortSeries = MangaHubLibrary.series(in: sortBooks)
        precondition(MangaHubSeriesSort.title.sorted(sortSeries, books: sortBooks).map(\.title) == ["Alpha", "Beta", "Gamma"])
        precondition(MangaHubSeriesSort.recentlyRead.sorted(sortSeries, books: sortBooks).map(\.title) == ["Beta", "Alpha", "Gamma"])
        precondition(MangaHubSeriesSort.recentlyAdded.sorted(sortSeries, books: sortBooks).map(\.title) == ["Gamma", "Beta", "Alpha"])
        precondition(MangaHubSeriesSort.progress.sorted(sortSeries, books: sortBooks).map(\.title) == ["Alpha", "Beta", "Gamma"])
        precondition(MangaHubLibrary.readingProgress(in: [beta]) == 0.5)
        precondition(MangaHubLibrary.readingProgress(in: [alpha, beta]) == 0.75)
        precondition(MangaHubLibrary.readingProgress(in: [gamma]) == 0, "Unopened initial page does not count as read")
        precondition(MangaHubLibrary.readingProgress(in: []) == 0)
        let ties = MangaHubSeriesSort.progress.sorted(sortSeries.reversed(), books: [])
        precondition(ties.map(\.title) == ["Alpha", "Beta", "Gamma"], "Ties have stable title order")
        var betaNewVolume = manga("Beta Cilt 2")
        betaNewVolume.addedAt = Date(timeIntervalSince1970: 60)
        let expanded = sortBooks + [betaNewVolume]
        precondition(MangaHubSeriesSort.recentlyAdded.sorted(MangaHubLibrary.series(in: expanded), books: expanded).first?.title == "Beta", "A newly added volume updates its series date")
        precondition(MangaHubSeriesSort(rawValue: "unknown") == nil)
        precondition(MangaHubSeriesSort.allCases.allSatisfy { MangaHubSeriesSort(rawValue: $0.rawValue) == $0 })
        precondition(SeriesService.parse("Test Series Chapter 12.5").issueNumber == 12.5)
        precondition(SeriesService.parse("Test.Series.Vol.2.Chapter.12.5").issueNumber == 12.5)
        let japanese = [manga("星の旅 Cilt 1"), manga("星の旅 Cilt 2"), manga("森の道 Cilt 1")]
        precondition(MangaHubLibrary.series(in: japanese).count == 2, "Non-Latin series remain visible and separate")
        precondition(SeriesService.series(containing: japanese[0].id, in: japanese)?.bookIDs.count == 2)
        let turkish = [manga("Işık Cilt 1"), manga("ışık Cilt 2")]
        precondition(MangaHubLibrary.series(in: turkish).count == 1)
        precondition(MangaHubLibrary.nextAvailable(after: one.id, in: [one, missing, ten])?.id == ten.id)
        precondition(MangaHubLibrary.nextAvailable(after: ten.id, in: [one, missing, ten]) == nil)
        precondition(MangaHubLibrary.nextAvailable(after: one.id, in: [one, missing]) == nil)
        precondition(MangaHubLibrary.nextAvailable(after: one.id, in: [one, comic]) == nil)
        precondition(ComicSourceIdentity.key(title: "星の旅 Cilt 1", type: .cbz, pageCount: 20) != ComicSourceIdentity.key(title: "森の道 Cilt 1", type: .cbz, pageCount: 20), "Different Japanese imports do not collapse to one source identity")
        precondition(ComicSourceIdentity.key(title: "Batman Vol. 2", type: .cbz, pageCount: 20) == "batman-vol-2|cbz|20", "Existing Latin source keys stay compatible")
        precondition(ComicSourceIdentity.key(title: "Işık", type: .cbz, pageCount: 20) == ComicSourceIdentity.key(title: "ışık", type: .cbz, pageCount: 20))
        print("Manga Hub grouping, ordering and resume checks passed")
    }
}
