# Book Hub shelves and authors — 2026-10-21

The home page previously used generic metadata rectangles for authors and omitted the visual shelf shortcuts from the approved library concept. It now presents four warm walnut shelf panels (reading, to-read, completed, favorites), showing a bounded selection of actual library covers and live counts. Each opens the matching collection. Author cards use circular sepia illustrations, names and real per-author book counts; selecting one opens that author's books. Other authors receive initials rather than an unrelated portrait.

The shared shelf panel is also used in Kitap Raflarım, replacing plain list rows for smart shelves and personal collections. Collection creation, editing and removal retain the existing behavior. A shelf opens a responsive cover grid that links to BookDetailView. Shelf groups continue to exclude archived/out-of-library books according to existing filters.

Visual direction follows the previously approved warm dark wood, amber accents, real bookshelf panels and circular author portraits in ComicPort Book Hub Reading Library.png and Cozy Book Hub Library Dashboard.png. This is an implemented adaptation, not a pixel-identical copy of the concept image.

Two original generated assets are bundled in Assets.xcassets: BookHubShelfBackdrop (empty walnut alcove with brass lamp and ivy; real book covers are overlaid at runtime) and BookHubAuthorPortraits (3×3 sepia author illustration atlas). Portraits are generated illustrations, not archival photographs. Atlas order is Stevenson, Conan Doyle, Stoker / Dickens, Wells, Austen / Carroll, Shelley, Wilde. The source atlas is displayed in clipped SwiftUI cells, avoiding nine additional asset copies. Each cell uses its measured portrait centre and a consistent inner crop, since the generated sheet is not a mathematically even grid. This removes neighbouring portrait fragments and baked-in double rims. The portraits and backdrop work offline. Decorative imagery is hidden from accessibility; buttons announce full names and live counts. Existing cached thumbnail loading handles book covers.

Validation: Mac Catalyst Debug build and native visual inspection; author selection opens Stevenson's two books, smart shelf selection opens the nine unstarted books, existing library remains ten books and existing progress is unchanged. No model or persistence formats changed.

## Warm secondary surfaces

Book Hub now shares a dark walnut canvas (RGB 0.145 / 0.095 / 0.060) and lighter brown list/card surface (0.225 / 0.150 / 0.095). The surface modifier hides system scroll backgrounds and colors the navigation and presentation backgrounds. It is applied inside navigation containers, including shelves and their book grids, goals, quotes, maintenance, collection and note editors, author/shelf sheets, book details and bibliography/lookup sheets. Shared achievements, Notes, Smart Search and Wrapped screens opt into it for Books. Book achievement cards also use the warm surface. The dashboard provides a matching base behind child screens.

Mac Catalyst Debug validation: shelves, goals, maintenance, achievements, quotes, Notes and Smart Search display the brown canvas; list rows remain readable on the lighter brown. The collection editor was opened and visually checked, then cancelled without creating a collection. Build succeeds. Reading/content persistence is unchanged.

## Wooden shelves in the library

Book Hub collections now use full-width wooden shelf rows instead of the cover grid, including Kütüphanem and filtered/search collections. The row capacity is calculated from the available width and existing cover-size preference; sorting/filtering occurs before grouping, preserving every displayed book and its order. Each book uses the existing detail link, quick preview and favorite/status/content-kind context actions. A shared continuous wooden lip sits directly below the covers, with titles, authors and reading progress underneath. The existing BookHubShelfBackdrop asset provides the same warm wood appearance as the home shelf panels. Other reader profiles retain their own collection layouts.

Validation: Mac Catalyst build succeeded in Xcode. Native UI showed all 10 classics on wooden rows; the Reading filter returned Frankenstein, its detail view opened, and title sorting reordered the collection. Restored All and default sorting after validation. Swift parser and git diff whitespace checks passed.

## Home shelf placement
The Book Hub home screen places Raflarım immediately after the welcome card, before reading goals. Removed the separate Kaldığın yerden and Okunacak kitapların carousels; their status shelves remain available in Raflarım.

Home shelves use two equal columns with taller shelf scenes and covers up to 128 points wide (420-pixel cached images) for more legible book titles. Other shelf browsers retain compact panels.

Shelf covers now align to the wooden surface using a bottom-anchored backdrop and an inset derived from its rendered dimensions. Cover height is bounded by the space above that surface, and contact shadows are tighter.

## Last-read welcome card
The welcome area shows the Book Hub title with the latest non-nil lastReadAt as a cover/title card on the right. Tapping it opens ReadingSessionHostView through the existing reader route. If no book has been read, the card is omitted. ViewThatFits provides a vertical fallback for narrower layouts.

## Paginated EPUB reader
Replaced chapter-length vertical scrolling with TextKit page ranges on individual paper sheets. Horizontal swipes, arrow keys and previous/next controls move through pages, including chapter boundaries. The footer shows chapter-local page counts and chapter-weighted book progress. Optional two-page spreads activate at widths of at least 900 points; smaller windows use one page. Typography and window changes reflow around a stored character anchor. Legacy states retain their saved fraction as a migration fallback; new states store the source character offset. Existing highlights, links, images, notes and chapter bookmarks remain supported. Only the current spread and its neighbours mount native text views.

Native Mac Catalyst validation: Frankenstein paginated into seven pages at 20 points; page 2 continued the final sentence of page 1. Increasing the font to 22 points recalculated to eleven pages. Double-page navigation advanced 1→3→5→7, crossed to chapter 2 page 1, and returned to chapter 1 page 7. Closing/reopening restored page 7. Restored 20-point single-page mode and chapter 1 page 1 afterward.

The reader toolbar now exposes Tek sayfa / Çift sayfa as a segmented control; spacing and margins remain in Metin düzeni. Mounted sheets use the original TextKit containers instead of laying out substrings again, retaining the exact line and paragraph geometry used to compute page boundaries. Selection offsets now refer directly to the shared text storage.

## Sentence-complete page endings
Pagination now prefers the last complete sentence that fits on each sheet. A sentence that does not fit moves in full to the next page, leaving intentional whitespace. Sentence boundaries come from Foundation sentence enumeration, accepting only terminal punctuation so a source line break cannot end a sentence. Source ranges remain contiguous for selections and saved positions. Sentences longer than a whole page fall back to complete-line pagination. Each page retains its own measured TextKit storage/container.

The EPUB reader toolbar has a right-aligned Tema menu with Aydınlık mod, Gece modu and Sepya. The reader color scheme follows the chosen theme so toolbar controls match the paper and text colors. The selection uses existing per-book persistence.

## Illustrated reading themes
Tema offers Sıcak Kütüphane, Ay Işığı and Eski Büyük Kitap beneath the three solid-color modes. Art is bundled locally; selection persists per book using an optional backwards-compatible EPUB state field. Warm library/moonlight keep a translucent paper surface over the reading area. Antique Book uses the full open folio for two-page mode and a single-page crop for narrow/single-page mode. Backgrounds remain stationary while pages turn; text contrast follows the appropriate light/night palette.

Illustrated theme layout refinement: Antique Book uses a proportional safe reading frame inset on every side, with matching pagination and mounted-sheet dimensions. Library uses the center 72% of the artwork as its reading region and transparent sheets without shadows, removing the differently colored central strip between panels. Native text views clip to their safe frames.

## Feature guide
An amber lightbulb beside the Book Hub logo opens a warm, scrollable feature guide with import, shelves, continue-reading, paginated reading, appearance, bookmarks/notes, goals/achievements and authors/quotes. It is also available beside the compact Book Hub header. Accessible label and a close control are included.
