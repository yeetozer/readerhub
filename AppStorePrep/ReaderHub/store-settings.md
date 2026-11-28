# Store settings — Reader Hub: Comics & Books

Platforms: iPad + Mac (Mac Catalyst). Copyright: **2026 Yiğit Özer**

## Categories
- Primary: **Books**
- Secondary: **Reference** (the alternative would be Entertainment). Reference fits the notebook, quotes and library-organization tools.

## Age rating: 4+
I answered **None** to every content descriptor: violence, sexual content, nudity, profanity, horror, drugs, gambling, contests and mature themes. My reasons:
- The app ships no comics or manga. Users import their own files, and Apple does not rate user-supplied files.
- The 10 bundled classics are standard literature taught in schools, with no explicit content. Dracula, Frankenstein and Jekyll & Hyde contain mild literary horror, but it is text-only and does not reach the "Frequent/Intense" level.
- **Unrestricted Web Access: No.** The code has no WKWebView, SFSafariViewController or WebKit import. The only links are a few SwiftUI `Link`s (Open Library record, classic source edition, publisher info), and they open in the system browser.
- User-generated content shared with others / chat / social: No. Notes stay local.
- Gambling, contests, medical info: No. In-app purchases: none.

## App Privacy
Answer: **Data Not Collected.** Every data type (contact info, health, financial, location, sensitive info, contacts, user content, browsing/search history, identifiers, purchases, usage data, diagnostics, other) is not collected.
- No accounts, no analytics or crash SDKs, no ads, no tracking (no ATT prompt needed).
- The ISBN lookup is user-initiated and goes to openlibrary.org / covers.openlibrary.org. It sends only the ISBN, over an ephemeral URLSession, and nothing is linked to the user. This does not count as "collection" by the developer.
- On-device OCR. The optional Mac sync folder is chosen by the user, and the developer never sees its contents.
- No camera, photos or location access.

## Export compliance
`ITSAppUsesNonExemptEncryption = false`. The app uses only standard HTTPS through the OS, which is exempt. Answer: No proprietary or non-exempt encryption.

## Content rights
Answer **Yes**: the app contains third-party content, and I have the rights to it. The 10 bundled texts are public-domain works (Austen, Shelley, Stoker, Conan Doyle, Carroll, Wilde, Stevenson, Dickens, Wells). The bundled files must not carry any third-party trademark or license boilerplate in the app UI or metadata. See CONTENT_RIGHTS_CHECK.md.

### Public-domain status outside US/TR
| Author | Died | PD in life+70 since |
|---|---|---|
| Austen | 1817 | yes |
| M. Shelley | 1851 | yes |
| Dickens | 1870 | yes |
| Stevenson | 1894 | yes |
| Carroll | 1898 | yes |
| Wilde | 1900 | yes |
| Stoker | 1912 | 1983 |
| Conan Doyle | 1930 | 2001 |
| H. G. Wells | 13 Aug 1946 | 1 Jan 2017 |

The latest-dying author is Wells. His works entered the public domain in life+70 countries on 1 Jan 2017 (confirmed). In longer-term countries the dates differ: life+80 frees Wells on 1 Jan 2027. Mexico (life+100) would protect Wells until 2047 and Conan Doyle until 2031. *The Time Machine* (1895) is a pre-1929 publication, so it is PD in the US. Concerns:
- **Mexico (life+100)**: Wells and Conan Doyle may still be protected there. Consider excluding Mexico or verifying first.
- **Life+80 jurisdictions** (e.g. Colombia, Equatorial Guinea; Spain for authors who died before 1987 under its transitional rules): Wells is protected until 1 Jan 2027, which is about one month after launch.
- Turkey is life+70, so all ten works are PD there.

Recommendation: all territories, unless legal review advises excluding Mexico (and Spain/Colombia until 2027).

## Pricing & availability
- Price: **Free** (Tier 0), no in-app purchases.
- Availability: all territories (see the concern above).

## App Review notes (paste into App Review Information)
```
Reader Hub needs no login, no account and no network access to test.

Quick test without your own files:
1. Launch the app and pick "Books" in the top-right mode switcher.
2. 10 bundled public-domain classics are already in the library (e.g. Pride and Prejudice, Dracula). Open one to try fonts, size, spacing, margins, light/sepia/dark themes, chapters, bookmarks, in-book search and highlights.

Testing comics/manga (the app ships no comics; users bring their own files):
1. Put any .cbz (a ZIP of JPG/PNG images renamed to .cbz) into the Files app (On My iPad or iCloud Drive).
2. In Reader Hub, switch to "Comics" (or "Manga" for right-to-left reading), tap Import and choose the file. Files can also be opened from the Files app via "Open in Reader Hub".
3. Open the comic and try guided panel reading.

Optional network feature: the ISBN lookup in a book's details sends only the ISBN to openlibrary.org, and only when the user starts it.
No ads, no tracking, no in-app purchases.
```
