import SwiftUI
import Foundation

struct ComicFact: Identifiable, Hashable {
    let id: String
    let category: String
    let text: String
}

enum ComicFactCatalog {
    static let all: [ComicFact] = [
        ComicFact(id: "fact-001", category: "DC", text: String(localized: "Superman first appeared in Action Comics #1 in 1938.")),
        ComicFact(id: "fact-002", category: "DC", text: String(localized: "Superman was created by Jerry Siegel and Joe Shuster.")),
        ComicFact(id: "fact-003", category: "DC", text: String(localized: "Superman's identity as a journalist is Clark Kent.")),
        ComicFact(id: "fact-004", category: "DC", text: String(localized: "Action Comics #1 is considered one of the most important starting points of the superhero comics era.")),
        ComicFact(id: "fact-005", category: "DC", text: String(localized: "Batman first appeared in Detective Comics #27 in 1939.")),
        ComicFact(id: "fact-006", category: "DC", text: String(localized: "Batman's first published story was only six pages long.")),
        ComicFact(id: "fact-007", category: "DC", text: String(localized: "The origin story about the murder of Bruce Wayne's parents was told months after Batman's debut.")),
        ComicFact(id: "fact-008", category: "DC", text: String(localized: "The Joker and Catwoman appeared as early Batman foes in Batman #1.")),
        ComicFact(id: "fact-009", category: "DC", text: String(localized: "Wonder Woman first appeared in All Star Comics #8 in 1941.")),
        ComicFact(id: "fact-010", category: "DC", text: String(localized: "Wonder Woman's creators include William Moulton Marston and artist H. G. Peter.")),
        ComicFact(id: "fact-011", category: "DC", text: String(localized: "Wonder Woman's own solo series began in 1942.")),
        ComicFact(id: "fact-012", category: "DC", text: String(localized: "Wonder Woman Day is celebrated on October 21, the anniversary of the character's first appearance.")),
        ComicFact(id: "fact-013", category: "DC", text: String(localized: "The Dick Grayson version of Robin was introduced in Detective Comics #38 in 1940.")),
        ComicFact(id: "fact-014", category: "DC", text: String(localized: "Robin is one of the names that popularized the teen sidekick model in superhero comics.")),
        ComicFact(id: "fact-015", category: "DC", text: String(localized: "Dick Grayson is Batman's first long-running Robin.")),
        ComicFact(id: "fact-016", category: "DC", text: String(localized: "Over the years, the Robin name was also used by other characters such as Jason Todd, Tim Drake and Damian Wayne.")),
        ComicFact(id: "fact-017", category: "DC", text: String(localized: "Dick Grayson adopted the Nightwing identity in Tales of the Teen Titans #44 in 1984.")),
        ComicFact(id: "fact-018", category: "DC", text: String(localized: "The Nightwing name became a symbol of Dick Grayson stepping out of Batman's shadow.")),
        ComicFact(id: "fact-019", category: "DC", text: String(localized: "Blüdhaven is the city most strongly associated with Nightwing's solo stories.")),
        ComicFact(id: "fact-020", category: "DC", text: String(localized: "Nightwing's acrobatic background is a core part of the character's fighting and movement style.")),
        ComicFact(id: "fact-021", category: "DC", text: String(localized: "Barry Allen's version of the Flash was introduced in Showcase #4 in 1956.")),
        ComicFact(id: "fact-022", category: "DC", text: String(localized: "Showcase #4 is often cited as one of the markers of the start of DC's Silver Age.")),
        ComicFact(id: "fact-023", category: "DC", text: String(localized: "Jay Garrick is the Golden Age Flash who came before Barry Allen.")),
        ComicFact(id: "fact-024", category: "DC", text: String(localized: "The Speed Force is one of the core ideas of the modern era of Flash mythology.")),
        ComicFact(id: "fact-025", category: "DC", text: String(localized: "Hal Jordan first appeared as Green Lantern in Showcase #22 in 1959.")),
        ComicFact(id: "fact-026", category: "DC", text: String(localized: "Green Lantern rings are closely tied to the idea of willpower.")),
        ComicFact(id: "fact-027", category: "DC", text: String(localized: "The Green Lantern Corps is an organization operating on a universal scale rather than a single hero.")),
        ComicFact(id: "fact-028", category: "DC", text: String(localized: "Alan Scott was the hero who used the Green Lantern name in 1940, years before Hal Jordan.")),
        ComicFact(id: "fact-029", category: "DC", text: String(localized: "Aquaman first appeared in More Fun Comics #73 in 1941.")),
        ComicFact(id: "fact-030", category: "DC", text: String(localized: "For many years, Aquaman was portrayed as the king of Atlantis and a bridge between the surface world and the seas.")),
        ComicFact(id: "fact-031", category: "DC", text: String(localized: "Arthur Curry is Aquaman's best-known civilian name.")),
        ComicFact(id: "fact-032", category: "DC", text: String(localized: "More Fun Comics #73 also contains Green Arrow's first appearance.")),
        ComicFact(id: "fact-033", category: "DC", text: String(localized: "Green Arrow first appeared in More Fun Comics #73 in 1941.")),
        ComicFact(id: "fact-034", category: "DC", text: String(localized: "Oliver Queen is Green Arrow's best-known identity.")),
        ComicFact(id: "fact-035", category: "DC", text: String(localized: "Green Arrow stories have at times tackled social and political issues more directly than other superhero series.")),
        ComicFact(id: "fact-036", category: "DC", text: String(localized: "Denny O'Neil and Neal Adams's Green Lantern/Green Arrow run is a famous example of this social approach.")),
        ComicFact(id: "fact-037", category: "DC", text: String(localized: "With All Star Comics #3 in 1940, the Justice Society of America became one of the earliest superhero teams in comics history.")),
        ComicFact(id: "fact-038", category: "DC", text: String(localized: "The Justice Society brought Golden Age DC heroes together under one roof.")),
        ComicFact(id: "fact-039", category: "DC", text: String(localized: "The JSA concept later became a core part of DC's generational legacy of heroes.")),
        ComicFact(id: "fact-040", category: "DC", text: String(localized: "The idea of Earth-Two helped Golden Age heroes live on in the modern DC universe.")),
        ComicFact(id: "fact-041", category: "DC", text: String(localized: "The Justice League first came together in The Brave and the Bold #28 in 1960.")),
        ComicFact(id: "fact-042", category: "DC", text: String(localized: "The Justice League's early lineup included Superman, Batman, Wonder Woman, the Flash, Green Lantern, Aquaman and Martian Manhunter.")),
        ComicFact(id: "fact-043", category: "DC", text: String(localized: "Justice League of America got its own series in 1960.")),
        ComicFact(id: "fact-044", category: "DC", text: String(localized: "Justice League stories are one of the main hubs that bring DC's various solo series together in shared events.")),
        ComicFact(id: "fact-045", category: "DC", text: String(localized: "The roots of the Teen Titans go back to the joint adventures of Robin, Kid Flash and Aqualad.")),
        ComicFact(id: "fact-046", category: "DC", text: String(localized: "The Teen Titans name became the team's permanent identity in the mid-1960s.")),
        ComicFact(id: "fact-047", category: "DC", text: String(localized: "Marv Wolfman and George Pérez's The New Teen Titans greatly boosted the team's popularity in the 1980s.")),
        ComicFact(id: "fact-048", category: "DC", text: String(localized: "Characters such as Raven, Starfire and Cyborg became icons of the New Teen Titans era.")),
        ComicFact(id: "fact-049", category: "DC", text: String(localized: "The first version of Swamp Thing appeared in House of Secrets #92 in 1971.")),
        ComicFact(id: "fact-050", category: "DC", text: String(localized: "Len Wein and Bernie Wrightson are among Swamp Thing's creators.")),
        ComicFact(id: "fact-051", category: "DC", text: String(localized: "Alan Moore's 1980s Swamp Thing run greatly expanded the character's horror and philosophical side.")),
        ComicFact(id: "fact-052", category: "DC", text: String(localized: "Swamp Thing stories were influential in the development of DC's supernatural side.")),
        ComicFact(id: "fact-053", category: "DC", text: String(localized: "Harley Quinn was originally created in 1992 for Batman: The Animated Series.")),
        ComicFact(id: "fact-054", category: "DC", text: String(localized: "Harley Quinn's creators are Paul Dini and Bruce Timm.")),
        ComicFact(id: "fact-055", category: "DC", text: String(localized: "Harley's important early appearance in the DC comics universe is The Batman Adventures #12.")),
        ComicFact(id: "fact-056", category: "DC", text: String(localized: "Harley Quinn is one of the most successful DC characters to be born in another medium and later move into the main comics universe.")),
        ComicFact(id: "fact-057", category: "DC", text: String(localized: "John Constantine was fully introduced in Swamp Thing #37 in 1985.")),
        ComicFact(id: "fact-058", category: "DC", text: String(localized: "Constantine is one of the characters who treats magic more as a dangerous tool than a superpower.")),
        ComicFact(id: "fact-059", category: "DC", text: String(localized: "Hellblazer is one of the longest-running series associated with Constantine.")),
        ComicFact(id: "fact-060", category: "DC", text: String(localized: "The creative team has said for years that Constantine's look was inspired by Sting.")),
        ComicFact(id: "fact-061", category: "DC", text: String(localized: "Neil Gaiman's The Sandman began in 1989.")),
        ComicFact(id: "fact-062", category: "DC", text: String(localized: "Dream, at the center of The Sandman, is a member of the Endless, a group of cosmic siblings.")),
        ComicFact(id: "fact-063", category: "DC", text: String(localized: "The Sandman is known for blending superhero comics, mythology, horror and literature in a single structure.")),
        ComicFact(id: "fact-064", category: "DC", text: String(localized: "The Sandman became one of the most influential long-running series of the Vertigo era.")),
        ComicFact(id: "fact-065", category: "DC", text: String(localized: "Watchmen was published as 12 issues between 1986 and 1987.")),
        ComicFact(id: "fact-066", category: "DC", text: String(localized: "Watchmen was written by Alan Moore and drawn by Dave Gibbons.")),
        ComicFact(id: "fact-067", category: "DC", text: String(localized: "Watchmen was colored by John Higgins.")),
        ComicFact(id: "fact-068", category: "DC", text: String(localized: "Watchmen is famous for its frequent use of the nine-panel grid to create recurring visual rhythms.")),
        ComicFact(id: "fact-069", category: "DC", text: String(localized: "The Dark Knight Returns was published in 1986 as a four-part series.")),
        ComicFact(id: "fact-070", category: "DC", text: String(localized: "Frank Miller is the writer and main artist of The Dark Knight Returns.")),
        ComicFact(id: "fact-071", category: "DC", text: String(localized: "Klaus Janson's inks and Lynn Varley's colors are key parts of the work's visual identity.")),
        ComicFact(id: "fact-072", category: "DC", text: String(localized: "The Dark Knight Returns reinterpreted the Batman myth through an aging Bruce Wayne.")),
        ComicFact(id: "fact-073", category: "DC", text: String(localized: "Batman: Year One was published in 1987 in Batman #404-407.")),
        ComicFact(id: "fact-074", category: "DC", text: String(localized: "Batman: Year One was written by Frank Miller and drawn by David Mazzucchelli.")),
        ComicFact(id: "fact-075", category: "DC", text: String(localized: "Year One focuses as much on Jim Gordon's arrival in Gotham as on Bruce Wayne.")),
        ComicFact(id: "fact-076", category: "DC", text: String(localized: "Batman: Year One is considered one of the most influential modern Batman origin stories.")),
        ComicFact(id: "fact-077", category: "DC", text: String(localized: "Kingdom Come was published in 1996 as a four-issue miniseries.")),
        ComicFact(id: "fact-078", category: "DC", text: String(localized: "Kingdom Come was written by Mark Waid and illustrated by Alex Ross.")),
        ComicFact(id: "fact-079", category: "DC", text: String(localized: "Kingdom Come explores the conflict between classic heroes and a new, harsher generation.")),
        ComicFact(id: "fact-080", category: "DC", text: String(localized: "Alex Ross's painted pages are one of Kingdom Come's distinctive visual features.")),
        ComicFact(id: "fact-081", category: "DC", text: String(localized: "Crisis on Infinite Earths was published as 12 issues between 1985 and 1986.")),
        ComicFact(id: "fact-082", category: "DC", text: String(localized: "Crisis on Infinite Earths was written by Marv Wolfman and drawn by George Pérez.")),
        ComicFact(id: "fact-083", category: "DC", text: String(localized: "The series was designed to reorganize DC's multiverse continuity on a large scale.")),
        ComicFact(id: "fact-084", category: "DC", text: String(localized: "Crisis on Infinite Earths is one of the most influential examples of the company-wide crossover event.")),
        ComicFact(id: "fact-085", category: "DC", text: String(localized: "Flashpoint was published in 2011 as a five-issue core series.")),
        ComicFact(id: "fact-086", category: "DC", text: String(localized: "Flashpoint was written by Geoff Johns, with Andy Kubert as the core series artist.")),
        ComicFact(id: "fact-087", category: "DC", text: String(localized: "Flashpoint is a story in which Barry Allen wakes up in an altered timeline.")),
        ComicFact(id: "fact-088", category: "DC", text: String(localized: "DC's New 52 publishing era began after Flashpoint.")),
        ComicFact(id: "fact-089", category: "DC", text: String(localized: "DC's New 52 initiative relaunched many series with new #1 issues in 2011.")),
        ComicFact(id: "fact-090", category: "DC", text: String(localized: "During the New 52 era, DC's main superhero line was introduced around the idea of 52 titles.")),
        ComicFact(id: "fact-091", category: "DC", text: String(localized: "The New 52 simplified some characters' histories while heavily redesigning others.")),
        ComicFact(id: "fact-092", category: "DC", text: String(localized: "The New 52 era remained at the center of DC's publishing identity until the Rebirth initiative in 2016.")),
        ComicFact(id: "fact-093", category: "DC", text: String(localized: "DC Rebirth began in 2016 with DC Universe: Rebirth #1.")),
        ComicFact(id: "fact-094", category: "DC", text: String(localized: "The Rebirth initiative aimed to reunite new continuity ideas with classic DC legacy.")),
        ComicFact(id: "fact-095", category: "DC", text: String(localized: "DC Universe: Rebirth #1 was written by Geoff Johns.")),
        ComicFact(id: "fact-096", category: "DC", text: String(localized: "After Rebirth, many series such as Batman, Superman, Wonder Woman, the Flash and Nightwing entered new creative eras.")),
        ComicFact(id: "fact-097", category: "DC", text: String(localized: "DC launched the Vertigo imprint in 1993 for content aimed at mature readers.")),
        ComicFact(id: "fact-098", category: "DC", text: String(localized: "Karen Berger is one of the most important editorial figures in the creation of Vertigo.")),
        ComicFact(id: "fact-099", category: "DC", text: String(localized: "Works such as The Sandman, Hellblazer and Swamp Thing are strongly associated with the Vertigo identity.")),
        ComicFact(id: "fact-100", category: "DC", text: String(localized: "Vertigo played an important role in popularizing creator-driven, genre-diverse American comics.")),
        ComicFact(id: "fact-101", category: "Marvel", text: String(localized: "Marvel's roots go back to Marvel Comics #1, published in 1939, and the Timely Comics era.")),
        ComicFact(id: "fact-102", category: "Marvel", text: String(localized: "Marvel Comics #1 featured early characters such as the Human Torch and Namor.")),
        ComicFact(id: "fact-103", category: "Marvel", text: String(localized: "In the 1940s, Timely Comics was one of Marvel's predecessor company identities.")),
        ComicFact(id: "fact-104", category: "Marvel", text: String(localized: "In the 1960s, the Marvel name became permanently tied to the company's superhero publishing identity.")),
        ComicFact(id: "fact-105", category: "Marvel", text: String(localized: "Captain America first appeared in Captain America Comics #1, cover-dated 1941.")),
        ComicFact(id: "fact-106", category: "Marvel", text: String(localized: "Captain America was created by Joe Simon and Jack Kirby.")),
        ComicFact(id: "fact-107", category: "Marvel", text: String(localized: "The cover of Captain America Comics #1 depicted the hero punching Adolf Hitler.")),
        ComicFact(id: "fact-108", category: "Marvel", text: String(localized: "Steve Rogers is Captain America's best-known civilian identity.")),
        ComicFact(id: "fact-109", category: "Marvel", text: String(localized: "Fantastic Four #1 was published in 1961 and became a cornerstone of Marvel's Silver Age superhero era.")),
        ComicFact(id: "fact-110", category: "Marvel", text: String(localized: "The Fantastic Four were created by Stan Lee and Jack Kirby.")),
        ComicFact(id: "fact-111", category: "Marvel", text: String(localized: "The Fantastic Four were designed as heroes who kept their family squabbles and personal problems even after gaining powers.")),
        ComicFact(id: "fact-112", category: "Marvel", text: String(localized: "For many years, the Baxter Building was one of the headquarters most associated with the Fantastic Four.")),
        ComicFact(id: "fact-113", category: "Marvel", text: String(localized: "Spider-Man first appeared in Amazing Fantasy #15 in 1962.")),
        ComicFact(id: "fact-114", category: "Marvel", text: String(localized: "Spider-Man's creators are Stan Lee and Steve Ditko.")),
        ComicFact(id: "fact-115", category: "Marvel", text: String(localized: "Peter Parker's struggles with money, school, work and family at a young age were among the character's early defining traits.")),
        ComicFact(id: "fact-116", category: "Marvel", text: String(localized: "The Amazing Spider-Man solo series began in 1963.")),
        ComicFact(id: "fact-117", category: "Marvel", text: String(localized: "The Hulk first appeared in The Incredible Hulk #1 in 1962.")),
        ComicFact(id: "fact-118", category: "Marvel", text: String(localized: "Bruce Banner's transformation into the Hulk merged Marvel's sci-fi and monster comics legacy with the superhero genre.")),
        ComicFact(id: "fact-119", category: "Marvel", text: String(localized: "The Hulk was gray in his first issue; green soon became permanent due to printing issues.")),
        ComicFact(id: "fact-120", category: "Marvel", text: String(localized: "Over the years, the Hulk has been linked with different teams such as the Avengers and the Defenders.")),
        ComicFact(id: "fact-121", category: "Marvel", text: String(localized: "Marvel's version of Thor was introduced in Journey into Mystery #83 in 1962.")),
        ComicFact(id: "fact-122", category: "Marvel", text: String(localized: "Stan Lee, Larry Lieber and Jack Kirby played key creative roles in Thor's early Marvel adventures.")),
        ComicFact(id: "fact-123", category: "Marvel", text: String(localized: "Mjolnir is one of the most recognizable symbols of Thor comics.")),
        ComicFact(id: "fact-124", category: "Marvel", text: String(localized: "Walt Simonson's 1980s Thor run added lasting characters such as Beta Ray Bill.")),
        ComicFact(id: "fact-125", category: "Marvel", text: String(localized: "Iron Man first appeared in Tales of Suspense #39 in 1963.")),
        ComicFact(id: "fact-126", category: "Marvel", text: String(localized: "Tony Stark's first armor had a bulky, gray design.")),
        ComicFact(id: "fact-127", category: "Marvel", text: String(localized: "As technology advanced, Iron Man's armors became an ever-changing visual design space in comics.")),
        ComicFact(id: "fact-128", category: "Marvel", text: String(localized: "Iron Man is one of the key founding members of the Avengers.")),
        ComicFact(id: "fact-129", category: "Marvel", text: String(localized: "X-Men #1 was published in 1963.")),
        ComicFact(id: "fact-130", category: "Marvel", text: String(localized: "The X-Men were created by Stan Lee and Jack Kirby.")),
        ComicFact(id: "fact-131", category: "Marvel", text: String(localized: "The mutant concept gave Marvel a flexible framework for creating many characters with different powers in the same universe.")),
        ComicFact(id: "fact-132", category: "Marvel", text: String(localized: "In 1975, Giant-Size X-Men #1 brought major names such as Wolverine, Storm, Nightcrawler and Colossus to the team.")),
        ComicFact(id: "fact-133", category: "Marvel", text: String(localized: "Avengers #1 was published in 1963.")),
        ComicFact(id: "fact-134", category: "Marvel", text: String(localized: "The original Avengers lineup included Iron Man, Thor, the Hulk, Ant-Man and the Wasp.")),
        ComicFact(id: "fact-135", category: "Marvel", text: String(localized: "Captain America returned to the modern Marvel universe in Avengers #4.")),
        ComicFact(id: "fact-136", category: "Marvel", text: String(localized: "'Avengers Assemble!' became one of the team's best-known catchphrases.")),
        ComicFact(id: "fact-137", category: "Marvel", text: String(localized: "Daredevil #1 was published in 1964.")),
        ComicFact(id: "fact-138", category: "Marvel", text: String(localized: "Matt Murdock is a hero whose other senses became extraordinarily sharp after he lost his sight.")),
        ComicFact(id: "fact-139", category: "Marvel", text: String(localized: "Through his dual identity as a lawyer and a nighttime hero, Daredevil explores themes of crime and justice.")),
        ComicFact(id: "fact-140", category: "Marvel", text: String(localized: "Frank Miller's Daredevil run brought elements such as Elektra and the Hand to the center of the series.")),
        ComicFact(id: "fact-141", category: "Marvel", text: String(localized: "Black Panther first appeared in Fantastic Four #52 in 1966.")),
        ComicFact(id: "fact-142", category: "Marvel", text: String(localized: "T'Challa is the king and protector of the fictional African nation of Wakanda.")),
        ComicFact(id: "fact-143", category: "Marvel", text: String(localized: "Black Panther became one of the most important Black heroes in mainstream American superhero comics.")),
        ComicFact(id: "fact-144", category: "Marvel", text: String(localized: "Vibranium is one of the core fictional resources of Wakanda's mythology.")),
        ComicFact(id: "fact-145", category: "Marvel", text: String(localized: "The Silver Surfer first appeared in Fantastic Four #48 in 1966.")),
        ComicFact(id: "fact-146", category: "Marvel", text: String(localized: "The Silver Surfer was designed by Jack Kirby.")),
        ComicFact(id: "fact-147", category: "Marvel", text: String(localized: "The Silver Surfer was introduced as the herald of Galactus.")),
        ComicFact(id: "fact-148", category: "Marvel", text: String(localized: "Norrin Radd is the Silver Surfer's best-known real name.")),
        ComicFact(id: "fact-149", category: "Marvel", text: String(localized: "Wolverine made a brief cameo in The Incredible Hulk #180 and his first full appearance in #181.")),
        ComicFact(id: "fact-150", category: "Marvel", text: String(localized: "Wolverine joined the new X-Men lineup in Giant-Size X-Men #1 in 1975.")),
        ComicFact(id: "fact-151", category: "Marvel", text: String(localized: "Logan is one of the names most associated with Wolverine.")),
        ComicFact(id: "fact-152", category: "Marvel", text: String(localized: "An adamantium-laced skeleton and a healing factor are Wolverine's best-known traits.")),
        ComicFact(id: "fact-153", category: "Marvel", text: String(localized: "The Punisher first appeared in The Amazing Spider-Man #129 in 1974.")),
        ComicFact(id: "fact-154", category: "Marvel", text: String(localized: "The Punisher was originally an antihero figure set against Spider-Man.")),
        ComicFact(id: "fact-155", category: "Marvel", text: String(localized: "Frank Castle is the Punisher's civilian identity.")),
        ComicFact(id: "fact-156", category: "Marvel", text: String(localized: "The skull logo on the Punisher's chest became one of the most recognizable symbols in comics.")),
        ComicFact(id: "fact-157", category: "Marvel", text: String(localized: "Moon Knight first appeared in Werewolf by Night #32 in 1975.")),
        ComicFact(id: "fact-158", category: "Marvel", text: String(localized: "Moon Knight was originally designed as a mercenary sent against Werewolf by Night.")),
        ComicFact(id: "fact-159", category: "Marvel", text: String(localized: "Marc Spector is one of the core identities associated with Moon Knight.")),
        ComicFact(id: "fact-160", category: "Marvel", text: String(localized: "Moon Knight series blend crime, mysticism and psychological storytelling in varying proportions.")),
        ComicFact(id: "fact-161", category: "Marvel", text: String(localized: "Deadpool first appeared in The New Mutants #98 in 1991.")),
        ComicFact(id: "fact-162", category: "Marvel", text: String(localized: "Deadpool was created by Rob Liefeld and Fabian Nicieza.")),
        ComicFact(id: "fact-163", category: "Marvel", text: String(localized: "Wade Wilson is Deadpool's best-known real name.")),
        ComicFact(id: "fact-164", category: "Marvel", text: String(localized: "Deadpool's fourth-wall-breaking humor became one of the character's defining traits in later years.")),
        ComicFact(id: "fact-165", category: "Marvel", text: String(localized: "The Eddie Brock version of Venom made his full debut in The Amazing Spider-Man #300 in 1988.")),
        ComicFact(id: "fact-166", category: "Marvel", text: String(localized: "Before Eddie Brock, the alien symbiote was linked to Spider-Man's black costume.")),
        ComicFact(id: "fact-167", category: "Marvel", text: String(localized: "Over the years, Venom's role shifted from Spider-Man foe to antihero.")),
        ComicFact(id: "fact-168", category: "Marvel", text: String(localized: "Symbiote mythology later expanded greatly with characters such as Carnage and Knull.")),
        ComicFact(id: "fact-169", category: "Marvel", text: String(localized: "Miles Morales first appeared in Ultimate Fallout #4 in 2011.")),
        ComicFact(id: "fact-170", category: "Marvel", text: String(localized: "Miles Morales was created by Brian Michael Bendis and Sara Pichelli.")),
        ComicFact(id: "fact-171", category: "Marvel", text: String(localized: "Miles first took on the Spider-Man identity within the Ultimate Universe.")),
        ComicFact(id: "fact-172", category: "Marvel", text: String(localized: "Miles was later brought into main Marvel continuity, living as Spider-Man in the same universe as Peter Parker.")),
        ComicFact(id: "fact-173", category: "Marvel", text: String(localized: "Kamala Khan's Ms. Marvel series began in 2014.")),
        ComicFact(id: "fact-174", category: "Marvel", text: String(localized: "Kamala Khan is a young Pakistani American hero living in Jersey City.")),
        ComicFact(id: "fact-175", category: "Marvel", text: String(localized: "Kamala's hero name is inherited from the Ms. Marvel identity previously used by Carol Danvers.")),
        ComicFact(id: "fact-176", category: "Marvel", text: String(localized: "Kamala Khan quickly became one of the most important young Marvel heroes.")),
        ComicFact(id: "fact-177", category: "Marvel", text: String(localized: "Marvel Super Heroes Secret Wars was published in 1984 as a 12-issue event.")),
        ComicFact(id: "fact-178", category: "Marvel", text: String(localized: "Secret Wars was written by Jim Shooter.")),
        ComicFact(id: "fact-179", category: "Marvel", text: String(localized: "Secret Wars brought many of Marvel's heroes and villains together on an artificial world called Battleworld.")),
        ComicFact(id: "fact-180", category: "Marvel", text: String(localized: "The Secret Wars era is one of the most important early uses of Spider-Man's black costume in comics.")),
        ComicFact(id: "fact-181", category: "Marvel", text: String(localized: "The Infinity Gauntlet was published in 1991 as a six-issue miniseries.")),
        ComicFact(id: "fact-182", category: "Marvel", text: String(localized: "The Infinity Gauntlet was written by Jim Starlin.")),
        ComicFact(id: "fact-183", category: "Marvel", text: String(localized: "George Pérez was the main artist on the series' early issues, with Ron Lim taking over for the rest.")),
        ComicFact(id: "fact-184", category: "Marvel", text: String(localized: "Uniting the Infinity Gems in a single gauntlet made Thanos one of the central threats of the Marvel universe.")),
        ComicFact(id: "fact-185", category: "Marvel", text: String(localized: "Civil War was published as a seven-issue core series between 2006 and 2007.")),
        ComicFact(id: "fact-186", category: "Marvel", text: String(localized: "Civil War was written by Mark Millar and drawn by Steve McNiven.")),
        ComicFact(id: "fact-187", category: "Marvel", text: String(localized: "At the heart of Civil War is the debate over government registration of superheroes.")),
        ComicFact(id: "fact-188", category: "Marvel", text: String(localized: "Captain America and Iron Man became the most visible leaders of Civil War's opposing sides.")),
        ComicFact(id: "fact-189", category: "Marvel", text: String(localized: "House of M was published in 2005 as an eight-issue event.")),
        ComicFact(id: "fact-190", category: "Marvel", text: String(localized: "House of M was written by Brian Michael Bendis and drawn by Olivier Coipel.")),
        ComicFact(id: "fact-191", category: "Marvel", text: String(localized: "House of M is built around an alternate reality altered by the Scarlet Witch.")),
        ComicFact(id: "fact-192", category: "Marvel", text: String(localized: "The massive change in the mutant population after House of M affected the X-Men line for years.")),
        ComicFact(id: "fact-193", category: "Marvel", text: String(localized: "Kraven's Last Hunt was published in 1987 as a six-part Spider-Man story.")),
        ComicFact(id: "fact-194", category: "Marvel", text: String(localized: "Kraven's Last Hunt was written by J. M. DeMatteis and drawn by Mike Zeck.")),
        ComicFact(id: "fact-195", category: "Marvel", text: String(localized: "The story ran in sequence across three different Spider-Man titles.")),
        ComicFact(id: "fact-196", category: "Marvel", text: String(localized: "Kraven's Last Hunt is a famous Spider-Man story that blends superhero action with a psychological horror tone.")),
        ComicFact(id: "fact-197", category: "Marvel", text: String(localized: "The Ultimate Marvel line began in 2000 as a modernized alternate Marvel universe.")),
        ComicFact(id: "fact-198", category: "Marvel", text: String(localized: "Ultimate Spider-Man became one of the longest-running and most influential titles of the Ultimate line.")),
        ComicFact(id: "fact-199", category: "Marvel", text: String(localized: "The Ultimate universe reinterpreted the origins of classic characters for a new generation of readers.")),
        ComicFact(id: "fact-200", category: "Marvel", text: String(localized: "Miles Morales became one of the most important characters born in the Ultimate universe who later moved to the main Marvel universe.")),
        ComicFact(id: "fact-201", category: String(localized: "History & Creators"), text: String(localized: "Will Eisner's The Spirit began appearing in newspaper supplements in 1940.")),
        ComicFact(id: "fact-202", category: String(localized: "History & Creators"), text: String(localized: "Will Eisner's 1978 work A Contract with God helped popularize the term 'graphic novel'.")),
        ComicFact(id: "fact-203", category: String(localized: "History & Creators"), text: String(localized: "The Eisner Awards are named after Will Eisner.")),
        ComicFact(id: "fact-204", category: String(localized: "History & Creators"), text: String(localized: "Will Eisner is one of the people who popularized the term 'sequential art' to describe comics storytelling.")),
        ComicFact(id: "fact-205", category: String(localized: "History & Creators"), text: String(localized: "Jack Kirby co-created Captain America with Joe Simon.")),
        ComicFact(id: "fact-206", category: String(localized: "History & Creators"), text: String(localized: "Jack Kirby played a major role in creating very different universes such as the Fantastic Four, the X-Men and the New Gods.")),
        ComicFact(id: "fact-207", category: String(localized: "History & Creators"), text: String(localized: "The black-dotted energy texture seen in Kirby's dynamic cosmic art is known among fans as 'Kirby Krackle'.")),
        ComicFact(id: "fact-208", category: String(localized: "History & Creators"), text: String(localized: "In the 1970s, Jack Kirby developed a group of connected series for DC known as the Fourth World.")),
        ComicFact(id: "fact-209", category: String(localized: "History & Creators"), text: String(localized: "Stan Lee worked at Marvel for many years as a writer, editor and publisher.")),
        ComicFact(id: "fact-210", category: String(localized: "History & Creators"), text: String(localized: "Stan Lee's editorial style of speaking directly to readers became an important part of Marvel's brand personality.")),
        ComicFact(id: "fact-211", category: String(localized: "History & Creators"), text: String(localized: "Stan Lee developed many Marvel characters together with his artist collaborators.")),
        ComicFact(id: "fact-212", category: String(localized: "History & Creators"), text: String(localized: "The 'Stan's Soapbox' columns were famous features in which Lee spoke directly with readers.")),
        ComicFact(id: "fact-213", category: String(localized: "History & Creators"), text: String(localized: "Steve Ditko is one of the co-creators of Spider-Man.")),
        ComicFact(id: "fact-214", category: String(localized: "History & Creators"), text: String(localized: "Steve Ditko is also one of the co-creators of Doctor Strange.")),
        ComicFact(id: "fact-215", category: String(localized: "History & Creators"), text: String(localized: "The web pattern on Ditko's Spider-Man costume became one of the character's most lasting visual features.")),
        ComicFact(id: "fact-216", category: String(localized: "History & Creators"), text: String(localized: "Steve Ditko later created influential characters such as the Question and Mr. A for other publishers.")),
        ComicFact(id: "fact-217", category: String(localized: "History & Creators"), text: String(localized: "Joe Simon created Captain America together with Jack Kirby.")),
        ComicFact(id: "fact-218", category: String(localized: "History & Creators"), text: String(localized: "In the 1940s, the Simon and Kirby duo worked together on many adventure, crime and superhero comics.")),
        ComicFact(id: "fact-219", category: String(localized: "History & Creators"), text: String(localized: "Young Romance is one of the key works by Simon and Kirby that popularized the romance comics genre.")),
        ComicFact(id: "fact-220", category: String(localized: "History & Creators"), text: String(localized: "Joe Simon also worked for a long time on the editorial and publishing side.")),
        ComicFact(id: "fact-221", category: String(localized: "History & Creators"), text: String(localized: "Jerry Siegel and Joe Shuster are the creators of Superman.")),
        ComicFact(id: "fact-222", category: String(localized: "History & Creators"), text: String(localized: "Siegel and Shuster began developing the Superman idea years before Action Comics #1.")),
        ComicFact(id: "fact-223", category: String(localized: "History & Creators"), text: String(localized: "Superman's success accelerated the superhero boom in the American comics industry.")),
        ComicFact(id: "fact-224", category: String(localized: "History & Creators"), text: String(localized: "Siegel and Shuster's rights to Superman are one of the best-known examples in the history of creator rights disputes.")),
        ComicFact(id: "fact-225", category: String(localized: "History & Creators"), text: String(localized: "Bill Finger is one of Batman's key creative collaborators.")),
        ComicFact(id: "fact-226", category: String(localized: "History & Creators"), text: String(localized: "Bill Finger wrote the script for the first Batman story.")),
        ComicFact(id: "fact-227", category: String(localized: "History & Creators"), text: String(localized: "The Bruce Wayne name and many elements of Batman's early mythology were shaped by Bill Finger's contributions.")),
        ComicFact(id: "fact-228", category: String(localized: "History & Creators"), text: String(localized: "Starting in 2015, DC began crediting Bill Finger more visibly in official creator credits on Batman productions.")),
        ComicFact(id: "fact-229", category: String(localized: "History & Creators"), text: String(localized: "George Pérez is the main artist of Crisis on Infinite Earths.")),
        ComicFact(id: "fact-230", category: String(localized: "History & Creators"), text: String(localized: "George Pérez played a central role, with Marv Wolfman, in the revival of The New Teen Titans.")),
        ComicFact(id: "fact-231", category: String(localized: "History & Creators"), text: String(localized: "As Wonder Woman's writer and artist in the 1980s, Pérez rebuilt the character's mythology.")),
        ComicFact(id: "fact-232", category: String(localized: "History & Creators"), text: String(localized: "George Pérez was famous for drawing large casts of characters in detail on the same page.")),
        ComicFact(id: "fact-233", category: String(localized: "History & Creators"), text: String(localized: "Neal Adams's realistic anatomy influenced superhero art aesthetics in the 1960s and 1970s.")),
        ComicFact(id: "fact-234", category: String(localized: "History & Creators"), text: String(localized: "Neal Adams, with Denny O'Neil, played an important role in Batman's return to his dark detective roots.")),
        ComicFact(id: "fact-235", category: String(localized: "History & Creators"), text: String(localized: "The Green Lantern/Green Arrow run is one of Neal Adams's most famous socially conscious works.")),
        ComicFact(id: "fact-236", category: String(localized: "History & Creators"), text: String(localized: "Neal Adams was one of the industry figures who supported Jerry Siegel and Joe Shuster on Superman rights and credits.")),
        ComicFact(id: "fact-237", category: String(localized: "History & Creators"), text: String(localized: "Denny O'Neil wrote Batman, Green Lantern and Green Arrow stories for a long time.")),
        ComicFact(id: "fact-238", category: String(localized: "History & Creators"), text: String(localized: "The O'Neil and Neal Adams duo is one of the key creative teams behind the Ra's al Ghul era.")),
        ComicFact(id: "fact-239", category: String(localized: "History & Creators"), text: String(localized: "Denny O'Neil later also played an important role as an editor on the Batman line.")),
        ComicFact(id: "fact-240", category: String(localized: "History & Creators"), text: String(localized: "O'Neil's work was influential in moving Batman from the campy tone of the 1960s to more serious detective storytelling.")),
        ComicFact(id: "fact-241", category: String(localized: "History & Creators"), text: String(localized: "Alan Moore is the writer of Watchmen.")),
        ComicFact(id: "fact-242", category: String(localized: "History & Creators"), text: String(localized: "Alan Moore's Swamp Thing run moved the character from a traditional monster origin to a more metaphysical concept.")),
        ComicFact(id: "fact-243", category: String(localized: "History & Creators"), text: String(localized: "V for Vendetta and From Hell are among Moore's best-known non-superhero works.")),
        ComicFact(id: "fact-244", category: String(localized: "History & Creators"), text: String(localized: "Alan Moore's works are cited as examples of symmetry, parallel storytelling and recurring visual motifs in comics.")),
        ComicFact(id: "fact-245", category: String(localized: "History & Creators"), text: String(localized: "Frank Miller's Daredevil run markedly strengthened the character's crime-noir side.")),
        ComicFact(id: "fact-246", category: String(localized: "History & Creators"), text: String(localized: "Frank Miller wrote and drew The Dark Knight Returns.")),
        ComicFact(id: "fact-247", category: String(localized: "History & Creators"), text: String(localized: "Batman: Year One was written by Frank Miller.")),
        ComicFact(id: "fact-248", category: String(localized: "History & Creators"), text: String(localized: "Frank Miller later also achieved great success with creator-owned projects such as Sin City.")),
        ComicFact(id: "fact-249", category: String(localized: "History & Creators"), text: String(localized: "Neil Gaiman is the writer of The Sandman.")),
        ComicFact(id: "fact-250", category: String(localized: "History & Creators"), text: String(localized: "Neil Gaiman's Marvel 1602 reimagined Marvel heroes in an Elizabethan-style world.")),
        ComicFact(id: "fact-251", category: String(localized: "History & Creators"), text: String(localized: "The Sandman is the series in which Gaiman combined references to mythology, history and literature into a single long narrative.")),
        ComicFact(id: "fact-252", category: String(localized: "History & Creators"), text: String(localized: "Besides comics, Neil Gaiman has also worked in novels, short stories, screenwriting and children's literature.")),
        ComicFact(id: "fact-253", category: String(localized: "History & Creators"), text: String(localized: "From 1975 to 1991, Chris Claremont was one of the most defining writers of the X-Men line.")),
        ComicFact(id: "fact-254", category: String(localized: "History & Creators"), text: String(localized: "The Dark Phoenix Saga is one of the most famous X-Men stories of the Claremont era.")),
        ComicFact(id: "fact-255", category: String(localized: "History & Creators"), text: String(localized: "Days of Future Past is one of the classic X-Men stories of the Chris Claremont and John Byrne era.")),
        ComicFact(id: "fact-256", category: String(localized: "History & Creators"), text: String(localized: "Claremont's long-running subplots and character relationships strongly influenced the X-Men's serialized storytelling model.")),
        ComicFact(id: "fact-257", category: String(localized: "History & Creators"), text: String(localized: "During the Uncanny X-Men era, John Byrne played an important role as artist and story co-plotter.")),
        ComicFact(id: "fact-258", category: String(localized: "History & Creators"), text: String(localized: "In the 1980s, John Byrne both wrote and drew Fantastic Four.")),
        ComicFact(id: "fact-259", category: String(localized: "History & Creators"), text: String(localized: "With the 1986 miniseries The Man of Steel, Byrne rebuilt Superman's modern origin.")),
        ComicFact(id: "fact-260", category: String(localized: "History & Creators"), text: String(localized: "Alpha Flight is one of the Marvel teams most strongly associated with John Byrne.")),
        ComicFact(id: "fact-261", category: String(localized: "History & Creators"), text: String(localized: "Walt Simonson's Thor run is one of the most beloved Marvel creative runs of the 1980s.")),
        ComicFact(id: "fact-262", category: String(localized: "History & Creators"), text: String(localized: "Beta Ray Bill was first introduced in Walt Simonson's Thor #337.")),
        ComicFact(id: "fact-263", category: String(localized: "History & Creators"), text: String(localized: "In Simonson's Thor stories, lettering and sound effects were used as an active part of the page design.")),
        ComicFact(id: "fact-264", category: String(localized: "History & Creators"), text: String(localized: "Walt Simonson later also worked as a writer and artist on DC projects such as Orion.")),
        ComicFact(id: "fact-265", category: String(localized: "History & Creators"), text: String(localized: "In the early 1990s, Jim Lee became one of the best-known artists of the X-Men line.")),
        ComicFact(id: "fact-266", category: String(localized: "History & Creators"), text: String(localized: "The multiple covers of 1991's X-Men #1 are one of the most famous examples of the collector market.")),
        ComicFact(id: "fact-267", category: String(localized: "History & Creators"), text: String(localized: "Jim Lee later played a role in founding WildStorm.")),
        ComicFact(id: "fact-268", category: String(localized: "History & Creators"), text: String(localized: "Jim Lee worked with Jeph Loeb on Batman: Hush.")),
        ComicFact(id: "fact-269", category: String(localized: "History & Creators"), text: String(localized: "Todd McFarlane became hugely popular in the late 1980s with his Amazing Spider-Man art.")),
        ComicFact(id: "fact-270", category: String(localized: "History & Creators"), text: String(localized: "Todd McFarlane, together with David Michelinie, played an important role in shaping Venom's visual identity.")),
        ComicFact(id: "fact-271", category: String(localized: "History & Creators"), text: String(localized: "In 1990, McFarlane wrote and drew the first issue of the solo series Spider-Man.")),
        ComicFact(id: "fact-272", category: String(localized: "History & Creators"), text: String(localized: "Spawn is the creator-owned series Todd McFarlane launched under Image Comics in 1992.")),
        ComicFact(id: "fact-273", category: String(localized: "History & Creators"), text: String(localized: "Image Comics was founded in 1992 by high-profile artists who left the major publishers.")),
        ComicFact(id: "fact-274", category: String(localized: "History & Creators"), text: String(localized: "One of Image's founding principles was allowing creators to keep the rights to their characters.")),
        ComicFact(id: "fact-275", category: String(localized: "History & Creators"), text: String(localized: "Spawn, Savage Dragon and WildC.A.T.s are among Image's iconic early series.")),
        ComicFact(id: "fact-276", category: String(localized: "History & Creators"), text: String(localized: "Over time, Image also became the publisher of many creator-owned hit series in genres beyond superheroes.")),
        ComicFact(id: "fact-277", category: String(localized: "History & Creators"), text: String(localized: "Dark Horse Comics was founded in 1986 by Mike Richardson.")),
        ComicFact(id: "fact-278", category: String(localized: "History & Creators"), text: String(localized: "The Dark Horse Presents anthology series was an important showcase in the company's early years.")),
        ComicFact(id: "fact-279", category: String(localized: "History & Creators"), text: String(localized: "Works such as Hellboy, Sin City and The Mask are strongly associated with Dark Horse's history.")),
        ComicFact(id: "fact-280", category: String(localized: "History & Creators"), text: String(localized: "For many years, Dark Horse also published comics set in licensed universes such as Star Wars and Alien.")),
        ComicFact(id: "fact-281", category: String(localized: "History & Creators"), text: String(localized: "The Comics Code Authority was established in 1954 as the American comics industry's self-regulation system.")),
        ComicFact(id: "fact-282", category: String(localized: "History & Creators"), text: String(localized: "For many years, the Comics Code seal appeared on the covers of mainstream American comics.")),
        ComicFact(id: "fact-283", category: String(localized: "History & Creators"), text: String(localized: "The Code's rules severely restricted how horror, crime and violence stories could be presented.")),
        ComicFact(id: "fact-284", category: String(localized: "History & Creators"), text: String(localized: "Major American publishers largely abandoned the Comics Code in the late 2000s and early 2010s.")),
        ComicFact(id: "fact-285", category: String(localized: "History & Creators"), text: String(localized: "The Direct Market model is based on distributing comics to specialty shops on a non-returnable basis.")),
        ComicFact(id: "fact-286", category: String(localized: "History & Creators"), text: String(localized: "From the 1970s on, the Direct Market accelerated the growth of comic book shops.")),
        ComicFact(id: "fact-287", category: String(localized: "History & Creators"), text: String(localized: "The Direct Market created a marketplace that allowed titles aimed at smaller audiences to survive.")),
        ComicFact(id: "fact-288", category: String(localized: "History & Creators"), text: String(localized: "Specialty comic shops became centers of collecting, back-issue and independent publishing culture.")),
        ComicFact(id: "fact-289", category: String(localized: "History & Creators"), text: String(localized: "Free Comic Book Day was first held in 2002.")),
        ComicFact(id: "fact-290", category: String(localized: "History & Creators"), text: String(localized: "Free Comic Book Day is traditionally held on the first Saturday of May.")),
        ComicFact(id: "fact-291", category: String(localized: "History & Creators"), text: String(localized: "During the event, participating comic shops give specially selected comics to readers for free.")),
        ComicFact(id: "fact-292", category: String(localized: "History & Creators"), text: String(localized: "One of the goals of Free Comic Book Day is to introduce new readers to their local comic shops.")),
        ComicFact(id: "fact-293", category: String(localized: "History & Creators"), text: String(localized: "The Eisner Awards are one of the best-known award programs in the comics industry.")),
        ComicFact(id: "fact-294", category: String(localized: "History & Creators"), text: String(localized: "The awards are named after Will Eisner, creator of The Spirit.")),
        ComicFact(id: "fact-295", category: String(localized: "History & Creators"), text: String(localized: "Eisner Awards results are traditionally tied to San Diego Comic-Con.")),
        ComicFact(id: "fact-296", category: String(localized: "History & Creators"), text: String(localized: "Eisner categories cover a wide range of areas such as writers, artists, series, new series, digital publishing and archival projects.")),
        ComicFact(id: "fact-297", category: String(localized: "History & Creators"), text: String(localized: "San Diego Comic-Con's roots go back to comics-focused gatherings held in 1970.")),
        ComicFact(id: "fact-298", category: String(localized: "History & Creators"), text: String(localized: "Over the years, San Diego Comic-Con grew from a comics-centered event into a broad pop culture gathering.")),
        ComicFact(id: "fact-299", category: String(localized: "History & Creators"), text: String(localized: "Comic-Con panels are one of the key platforms for announcing new comics projects and creative teams.")),
        ComicFact(id: "fact-300", category: String(localized: "History & Creators"), text: String(localized: "San Diego Comic-Con also hosts comics industry events such as the Eisner Awards.")),
        ComicFact(id: "fact-301", category: String(localized: "Comics Vocabulary"), text: String(localized: "The term Golden Age usually refers to the American superhero era from the late 1930s to the early 1950s.")),
        ComicFact(id: "fact-302", category: String(localized: "Comics Vocabulary"), text: String(localized: "Superman, Batman, Wonder Woman and Captain America are among the most enduring heroes of the Golden Age.")),
        ComicFact(id: "fact-303", category: String(localized: "Comics Vocabulary"), text: String(localized: "During the Golden Age, comics achieved huge sales across many genres such as war, crime, humor and horror.")),
        ComicFact(id: "fact-304", category: String(localized: "Comics Vocabulary"), text: String(localized: "Some Golden Age characters later returned to modern comics through the ideas of parallel universes and legacy heroes.")),
        ComicFact(id: "fact-305", category: String(localized: "Comics Vocabulary"), text: String(localized: "The term Silver Age usually refers to the American superhero revival from the mid-1950s to around 1970.")),
        ComicFact(id: "fact-306", category: String(localized: "Comics Vocabulary"), text: String(localized: "Barry Allen's debut in Showcase #4 is a commonly cited starting point for the Silver Age.")),
        ComicFact(id: "fact-307", category: String(localized: "Comics Vocabulary"), text: String(localized: "During the Silver Age, science fiction concepts became very common in superhero comics.")),
        ComicFact(id: "fact-308", category: String(localized: "Comics Vocabulary"), text: String(localized: "Marvel characters such as the Fantastic Four and Spider-Man shaped the Silver Age's character-driven superhero storytelling.")),
        ComicFact(id: "fact-309", category: String(localized: "Comics Vocabulary"), text: String(localized: "The term Bronze Age mostly refers to the American comics era of the 1970s and the first half of the 1980s.")),
        ComicFact(id: "fact-310", category: String(localized: "Comics Vocabulary"), text: String(localized: "In the Bronze Age, themes such as social issues, drugs, the environment and urban crime became more visible.")),
        ComicFact(id: "fact-311", category: String(localized: "Comics Vocabulary"), text: String(localized: "Green Lantern/Green Arrow stories are a frequently cited example of the Bronze Age's socially conscious storytelling.")),
        ComicFact(id: "fact-312", category: String(localized: "Comics Vocabulary"), text: String(localized: "The Bronze Age was a period when more realistic anatomy and more complex page design became widespread in comics art.")),
        ComicFact(id: "fact-313", category: String(localized: "Comics Vocabulary"), text: String(localized: "The term Modern Age is often used to describe the broad American comics era from the mid-1980s to today.")),
        ComicFact(id: "fact-314", category: String(localized: "Comics Vocabulary"), text: String(localized: "Watchmen and The Dark Knight Returns are often mentioned in debates about the start of the Modern Age.")),
        ComicFact(id: "fact-315", category: String(localized: "Comics Vocabulary"), text: String(localized: "Throughout the Modern Age, creator-owned publishing, the graphic novel market and digital comics grew enormously.")),
        ComicFact(id: "fact-316", category: String(localized: "Comics Vocabulary"), text: String(localized: "In modern comics, a single character can appear simultaneously in main continuity, alternate universes and standalone miniseries.")),
        ComicFact(id: "fact-317", category: String(localized: "Comics Vocabulary"), text: String(localized: "A panel is the framed area on a comics page that shows a single slice of time or action.")),
        ComicFact(id: "fact-318", category: String(localized: "Comics Vocabulary"), text: String(localized: "Panel size can change reading speed and the sense of a scene's importance.")),
        ComicFact(id: "fact-319", category: String(localized: "Comics Vocabulary"), text: String(localized: "Borderless panels can strengthen the feeling that the image spills past the edges of the page.")),
        ComicFact(id: "fact-320", category: String(localized: "Comics Vocabulary"), text: String(localized: "As the number of panels on a page increases, the storytelling rhythm usually feels more fragmented and faster.")),
        ComicFact(id: "fact-321", category: String(localized: "Comics Vocabulary"), text: String(localized: "Gutter is the common English term for the space between two panels.")),
        ComicFact(id: "fact-322", category: String(localized: "Comics Vocabulary"), text: String(localized: "Readers connect two panels by mentally completing the action not shown in the gutter.")),
        ComicFact(id: "fact-323", category: String(localized: "Comics Vocabulary"), text: String(localized: "The width of the gutter can affect the sense of a time jump or scene break.")),
        ComicFact(id: "fact-324", category: String(localized: "Comics Vocabulary"), text: String(localized: "Some experimental comics play with the concept of the gutter by removing panel borders entirely.")),
        ComicFact(id: "fact-325", category: String(localized: "Comics Vocabulary"), text: String(localized: "A splash page is a page where a single large image covers all or most of the page.")),
        ComicFact(id: "fact-326", category: String(localized: "Comics Vocabulary"), text: String(localized: "Splash pages are usually used for important introductions, big action or dramatic establishing shots.")),
        ComicFact(id: "fact-327", category: String(localized: "Comics Vocabulary"), text: String(localized: "A splash page on the first page may also carry the title and creator credits.")),
        ComicFact(id: "fact-328", category: String(localized: "Comics Vocabulary"), text: String(localized: "Some comics use a splash page at the end to create a big visual impact.")),
        ComicFact(id: "fact-329", category: String(localized: "Comics Vocabulary"), text: String(localized: "A double-page spread is a layout in which a single composition spans two facing pages.")),
        ComicFact(id: "fact-330", category: String(localized: "Comics Vocabulary"), text: String(localized: "Two-page spreads especially heighten the sense of scale in battles, cityscapes and crowd scenes.")),
        ComicFact(id: "fact-331", category: String(localized: "Comics Vocabulary"), text: String(localized: "In digital readers, splitting double-page spreads incorrectly can break the composition.")),
        ComicFact(id: "fact-332", category: String(localized: "Comics Vocabulary"), text: String(localized: "A landscape two-page mode is one way to mimic the feel of reading a physical comic on a digital screen.")),
        ComicFact(id: "fact-333", category: String(localized: "Comics Vocabulary"), text: String(localized: "The speech balloon is the basic tool for visualizing characters' speech on a comics page.")),
        ComicFact(id: "fact-334", category: String(localized: "Comics Vocabulary"), text: String(localized: "A balloon's tail usually shows which character the speech is coming from.")),
        ComicFact(id: "fact-335", category: String(localized: "Comics Vocabulary"), text: String(localized: "Different balloon shapes can indicate different voices, such as whispers, shouts, robotic voices or telepathy.")),
        ComicFact(id: "fact-336", category: String(localized: "Comics Vocabulary"), text: String(localized: "Lettering is critical to the readability of speech balloons and the visual rhythm of the page.")),
        ComicFact(id: "fact-337", category: String(localized: "Comics Vocabulary"), text: String(localized: "Caption boxes can be used for a narrator's voice, location info, time transitions or inner monologue.")),
        ComicFact(id: "fact-338", category: String(localized: "Comics Vocabulary"), text: String(localized: "Even when a caption and a speech balloon carry the same text, they give the reader a different sense of narrator.")),
        ComicFact(id: "fact-339", category: String(localized: "Comics Vocabulary"), text: String(localized: "In modern comics, a character's inner voice is often set apart with colored or specially designed caption boxes.")),
        ComicFact(id: "fact-340", category: String(localized: "Comics Vocabulary"), text: String(localized: "The placement of caption boxes can guide the path the eye follows across the page.")),
        ComicFact(id: "fact-341", category: String(localized: "Comics Vocabulary"), text: String(localized: "Thought balloons were very common in classic superhero comics for showing inner thoughts.")),
        ComicFact(id: "fact-342", category: String(localized: "Comics Vocabulary"), text: String(localized: "Thought balloons are usually drawn with cloud-shaped edges and a tail made of small bubbles.")),
        ComicFact(id: "fact-343", category: String(localized: "Comics Vocabulary"), text: String(localized: "After the 1980s, captions partly replaced thought balloons for inner thoughts in mainstream American comics.")),
        ComicFact(id: "fact-344", category: String(localized: "Comics Vocabulary"), text: String(localized: "Today, thought balloons may be used to create a retro or deliberately classic storytelling feel.")),
        ComicFact(id: "fact-345", category: String(localized: "Comics Vocabulary"), text: String(localized: "Sound effects in comics create a direct link between text and image.")),
        ComicFact(id: "fact-346", category: String(localized: "Comics Vocabulary"), text: String(localized: "Effects such as 'BAM', 'THOOM' or 'SNIKT' convey a sense of motion and force as well as sound.")),
        ComicFact(id: "fact-347", category: String(localized: "Comics Vocabulary"), text: String(localized: "The lettering style of a sound effect can change a scene's harshness, technological feel or emotion.")),
        ComicFact(id: "fact-348", category: String(localized: "Comics Vocabulary"), text: String(localized: "Some artists use sound effects as a physical part of the panel composition.")),
        ComicFact(id: "fact-349", category: String(localized: "Comics Vocabulary"), text: String(localized: "A one-shot is a standalone comic that is complete in a single issue.")),
        ComicFact(id: "fact-350", category: String(localized: "Comics Vocabulary"), text: String(localized: "One-shots can tell a side story of an ongoing series or be entirely standalone.")),
        ComicFact(id: "fact-351", category: String(localized: "Comics Vocabulary"), text: String(localized: "Holiday, crossover or character anniversary releases are often published as one-shots.")),
        ComicFact(id: "fact-352", category: String(localized: "Comics Vocabulary"), text: String(localized: "The one-shot format can make it easier for new readers to try a character without reading long continuity.")),
        ComicFact(id: "fact-353", category: String(localized: "Comics Vocabulary"), text: String(localized: "An annual is a special issue usually published once a year in addition to an ongoing series' regular issues.")),
        ComicFact(id: "fact-354", category: String(localized: "Comics Vocabulary"), text: String(localized: "Annual issues can be longer than regular issues.")),
        ComicFact(id: "fact-355", category: String(localized: "Comics Vocabulary"), text: String(localized: "Annuals sometimes continue a major storyline from the main series and sometimes tell a standalone adventure.")),
        ComicFact(id: "fact-356", category: String(localized: "Comics Vocabulary"), text: String(localized: "In some crossover reading orders, annual issues can be a required part of the main story.")),
        ComicFact(id: "fact-357", category: String(localized: "Comics Vocabulary"), text: String(localized: "A limited series is planned from the start with a set number of issues.")),
        ComicFact(id: "fact-358", category: String(localized: "Comics Vocabulary"), text: String(localized: "Four, six and twelve issues are very common limited series lengths in American comics.")),
        ComicFact(id: "fact-359", category: String(localized: "Comics Vocabulary"), text: String(localized: "The limited series format makes it easier for the creative team to build a story around a predefined ending.")),
        ComicFact(id: "fact-360", category: String(localized: "Comics Vocabulary"), text: String(localized: "Watchmen, at 12 issues, and Kingdom Come, at four, are famous examples of limited series.")),
        ComicFact(id: "fact-361", category: String(localized: "Comics Vocabulary"), text: String(localized: "An ongoing series is a comics series that continues regularly without a set final issue.")),
        ComicFact(id: "fact-362", category: String(localized: "Comics Vocabulary"), text: String(localized: "Ongoing series can run for years under the same numbering even as creative teams change.")),
        ComicFact(id: "fact-363", category: String(localized: "Comics Vocabulary"), text: String(localized: "Major publishers sometimes relaunch ongoing series with a new #1 issue.")),
        ComicFact(id: "fact-364", category: String(localized: "Comics Vocabulary"), text: String(localized: "Legacy numbering is a way of returning to a series' historical number by adding up issues across different volumes.")),
        ComicFact(id: "fact-365", category: String(localized: "Comics Vocabulary"), text: String(localized: "A trade paperback usually collects several previously published single issues in one softcover book.")),
        ComicFact(id: "fact-366", category: String(localized: "Comics Vocabulary"), text: String(localized: "TPB is a common abbreviation for trade paperback.")),
        ComicFact(id: "fact-367", category: String(localized: "Comics Vocabulary"), text: String(localized: "A trade usually brings together a single story arc or a few connected issues.")),
        ComicFact(id: "fact-368", category: String(localized: "Comics Vocabulary"), text: String(localized: "Trade collections made it easier for series to spread to general bookstores beyond comic shops.")),
        ComicFact(id: "fact-369", category: String(localized: "Comics Vocabulary"), text: String(localized: "Hardcover collections offer a sturdier cover and often higher production quality than trade paperbacks.")),
        ComicFact(id: "fact-370", category: String(localized: "Comics Vocabulary"), text: String(localized: "Deluxe hardcover editions are sometimes printed at a larger size than a standard comic page.")),
        ComicFact(id: "fact-371", category: String(localized: "Comics Vocabulary"), text: String(localized: "Hardcover collections may include extra sketches, cover galleries and creator notes.")),
        ComicFact(id: "fact-372", category: String(localized: "Comics Vocabulary"), text: String(localized: "Over the years, the same story can be reprinted in many formats such as paperback, hardcover, deluxe and omnibus.")),
        ComicFact(id: "fact-373", category: String(localized: "Comics Vocabulary"), text: String(localized: "An omnibus is a comprehensive collection format that gathers many comic issues in a single large volume.")),
        ComicFact(id: "fact-374", category: String(localized: "Comics Vocabulary"), text: String(localized: "Omnibus volumes can contain hundreds or even more than a thousand pages.")),
        ComicFact(id: "fact-375", category: String(localized: "Comics Vocabulary"), text: String(localized: "Omnibus editions make it easier to read a long creative run or a major event in a single volume.")),
        ComicFact(id: "fact-376", category: String(localized: "Comics Vocabulary"), text: String(localized: "The weight and binding of omnibuses are one reason digital readers offer practical advantages for large collections.")),
        ComicFact(id: "fact-377", category: String(localized: "Comics Vocabulary"), text: String(localized: "Absolute and similar premium editions are usually produced with a large page size and high production quality.")),
        ComicFact(id: "fact-378", category: String(localized: "Comics Vocabulary"), text: String(localized: "DC's Absolute format is designed to show the artwork larger than standard comic size.")),
        ComicFact(id: "fact-379", category: String(localized: "Comics Vocabulary"), text: String(localized: "Deluxe and premium editions often include extra covers, sketches or creator material.")),
        ComicFact(id: "fact-380", category: String(localized: "Comics Vocabulary"), text: String(localized: "Premium edition names can mean different things from publisher to publisher.")),
        ComicFact(id: "fact-381", category: String(localized: "Comics Vocabulary"), text: String(localized: "A facsimile edition aims to reproduce an old comic issue as closely as possible to the original printing.")),
        ComicFact(id: "fact-382", category: String(localized: "Comics Vocabulary"), text: String(localized: "Facsimile editions sometimes preserve the original ads and editorial pages too.")),
        ComicFact(id: "fact-383", category: String(localized: "Comics Vocabulary"), text: String(localized: "Facsimile editions make it easier for modern readers to physically experience expensive collectible back issues.")),
        ComicFact(id: "fact-384", category: String(localized: "Comics Vocabulary"), text: String(localized: "A facsimile edition is a new reprint; it does not carry the same collector value as the original first printing.")),
        ComicFact(id: "fact-385", category: String(localized: "Comics Vocabulary"), text: String(localized: "A variant cover is an edition of the same comic sold with a different cover while the contents stay the same.")),
        ComicFact(id: "fact-386", category: String(localized: "Comics Vocabulary"), text: String(localized: "Variant covers are an important part of artist-focused collecting.")),
        ComicFact(id: "fact-387", category: String(localized: "Comics Vocabulary"), text: String(localized: "Some variant covers are distributed as 'ratio variants' tied to specific order ratios.")),
        ComicFact(id: "fact-388", category: String(localized: "Comics Vocabulary"), text: String(localized: "A single popular #1 issue can be published with dozens of different variant covers.")),
        ComicFact(id: "fact-389", category: String(localized: "Comics Vocabulary"), text: String(localized: "A crossover is when two or more series or characters intersect in the same story.")),
        ComicFact(id: "fact-390", category: String(localized: "Comics Vocabulary"), text: String(localized: "A small crossover may involve only two series; a big event can span dozens of titles.")),
        ComicFact(id: "fact-391", category: String(localized: "Comics Vocabulary"), text: String(localized: "Crossover reading orders show the order in which to read the main series and tie-in issues.")),
        ComicFact(id: "fact-392", category: String(localized: "Comics Vocabulary"), text: String(localized: "Secret Wars, Crisis on Infinite Earths and Civil War are examples of large-scale crossover events.")),
        ComicFact(id: "fact-393", category: String(localized: "Comics Vocabulary"), text: String(localized: "Retcon is the common term for reinterpreting previously established continuity through a new story.")),
        ComicFact(id: "fact-394", category: String(localized: "Comics Vocabulary"), text: String(localized: "A retcon doesn't always erase the old story entirely; sometimes it only adds new context.")),
        ComicFact(id: "fact-395", category: String(localized: "Comics Vocabulary"), text: String(localized: "Secret relatives, forgotten events or changed origin stories are common retcon methods.")),
        ComicFact(id: "fact-396", category: String(localized: "Comics Vocabulary"), text: String(localized: "Long-running superhero universes often use retcons to manage decades of continuity.")),
        ComicFact(id: "fact-397", category: String(localized: "Comics Vocabulary"), text: String(localized: "A cliffhanger is a storytelling technique that ends an installment at a critical moment, leaving readers eager for the next issue.")),
        ComicFact(id: "fact-398", category: String(localized: "Comics Vocabulary"), text: String(localized: "In monthly comics, the cliffhanger turns the wait between issues into a dramatic device.")),
        ComicFact(id: "fact-399", category: String(localized: "Comics Vocabulary"), text: String(localized: "A surprise set up in the bottom-right corner of a page is a classic cliffhanger technique that uses the effect of physically turning the page.")),
        ComicFact(id: "fact-400", category: String(localized: "Comics Vocabulary"), text: String(localized: "Digital comic readers can also preserve cliffhanger rhythm through page-end and chapter-end design.")),
    ]

    static func random(excluding id: String? = nil) -> ComicFact {
        guard !all.isEmpty else { return ComicFact(id: "empty", category: "", text: "") }
        guard let id, all.count > 1 else { return all.randomElement() ?? all[0] }

        var candidate = all.randomElement() ?? all[0]
        if candidate.id == id {
            let currentIndex = all.firstIndex { $0.id == id } ?? 0
            candidate = all[(currentIndex + 1) % all.count]
        }
        return candidate
    }
}

enum ComicCalendarEventKind: String, CaseIterable, Sendable {
    case official = "Resmî"
    case publisher = "Yayıncı"
    case community = "Topluluk"
    case milestone = "Tarih"

    var label: String {
        switch self {
        case .official: return String(localized: "Official")
        case .publisher: return String(localized: "Publisher")
        case .community: return String(localized: "Community")
        case .milestone: return String(localized: "Milestone")
        }
    }

    var color: Color {
        switch self {
        case .official: return .yellow
        case .publisher: return .red
        case .community: return .green
        case .milestone: return .cyan
        }
    }

    var icon: String {
        switch self {
        case .official: return "star.fill"
        case .publisher: return "building.2.fill"
        case .community: return "person.3.fill"
        case .milestone: return "clock.fill"
        }
    }
}

struct ComicCalendarEvent: Identifiable, Hashable, Sendable {
    let id: String
    let title: String
    let detail: String
    let kind: ComicCalendarEventKind
    let month: Int?
    let day: Int?
    let rule: RecurringRule?

    enum RecurringRule: Hashable, Sendable {
        case firstSaturdayOfMay
        case thirdSaturdayOfSeptember
    }
}

enum ComicCalendarService {
    static let events: [ComicCalendarEvent] = [
        .init(id: "superman-day", title: String(localized: "Superman Day"), detail: String(localized: "DC's Superman celebration, tied to the April 18, 1938 release of Action Comics #1."), kind: .official, month: 4, day: 18, rule: nil),
        .init(id: "free-comic-book-day", title: String(localized: "Free Comic Book Day"), detail: String(localized: "An industry-wide celebration held by comic shops every year on the first Saturday of May."), kind: .official, month: nil, day: nil, rule: .firstSaturdayOfMay),
        .init(id: "x-men-day", title: String(localized: "X-Men Day"), detail: String(localized: "A publisher/promotional day on May 13 celebrating the X-Men legacy."), kind: .publisher, month: 5, day: 13, rule: nil),
        .init(id: "spider-man-day", title: String(localized: "Spider-Man Day"), detail: String(localized: "The day Marvel celebrates with Spider-Man content on August 1."), kind: .publisher, month: 8, day: 1, rule: nil),
        .init(id: "read-comics-public", title: String(localized: "Read Comics in Public Day"), detail: String(localized: "A community day on August 28 that encourages reading comics in public; the date falls on Jack Kirby's birthday."), kind: .community, month: 8, day: 28, rule: nil),
        .init(id: "batman-day", title: String(localized: "Batman Day"), detail: String(localized: "DC's global Batman celebration held every September; this calendar marks the third Saturday."), kind: .official, month: nil, day: nil, rule: .thirdSaturdayOfSeptember),
        .init(id: "comic-book-day", title: String(localized: "National Comic Book Day"), detail: String(localized: "A community day on September 25 celebrating comics art, creators and readers."), kind: .community, month: 9, day: 25, rule: nil),
        .init(id: "wonder-woman-day", title: String(localized: "Wonder Woman Day"), detail: String(localized: "October 21: the anniversary of Wonder Woman's first appearance in All Star Comics #8."), kind: .official, month: 10, day: 21, rule: nil),
        .init(id: "batman-debut", title: String(localized: "Batman Comics Anniversary"), detail: String(localized: "Detective Comics #27 hit newsstands on March 30, 1939."), kind: .milestone, month: 3, day: 30, rule: nil),
        .init(id: "jack-kirby-birthday", title: String(localized: "Jack Kirby's Birthday"), detail: String(localized: "August 28, 1917: the birthday of Jack Kirby, one of the most influential creators in comics history."), kind: .milestone, month: 8, day: 28, rule: nil),
        .init(id: "stan-lee-birthday", title: String(localized: "Stan Lee's Birthday"), detail: String(localized: "December 28, 1922: the birthday of Stan Lee, one of the best-known editors and writers in Marvel history."), kind: .milestone, month: 12, day: 28, rule: nil)
    ]

    static func date(for event: ComicCalendarEvent, year: Int, calendar: Calendar = .current) -> Date? {
        if let month = event.month, let day = event.day {
            return calendar.date(from: DateComponents(year: year, month: month, day: day))
        }
        switch event.rule {
        case .firstSaturdayOfMay:
            return nthWeekday(7, ordinal: 1, month: 5, year: year, calendar: calendar)
        case .thirdSaturdayOfSeptember:
            return nthWeekday(7, ordinal: 3, month: 9, year: year, calendar: calendar)
        case .none:
            return nil
        }
    }

    static func events(on date: Date, calendar: Calendar = .current) -> [ComicCalendarEvent] {
        let year = calendar.component(.year, from: date)
        return events.filter { event in
            guard let eventDate = self.date(for: event, year: year, calendar: calendar) else { return false }
            return calendar.isDate(eventDate, inSameDayAs: date)
        }
    }

    static func events(inMonthContaining date: Date, calendar: Calendar = .current) -> [(Date, ComicCalendarEvent)] {
        let year = calendar.component(.year, from: date)
        let month = calendar.component(.month, from: date)
        return events.compactMap { event in
            guard let eventDate = self.date(for: event, year: year, calendar: calendar),
                  calendar.component(.month, from: eventDate) == month else { return nil }
            return (eventDate, event)
        }.sorted { $0.0 < $1.0 }
    }


    static func eventMap(inMonthContaining date: Date, calendar: Calendar = .current) -> [String: [ComicCalendarEvent]] {
        var map: [String: [ComicCalendarEvent]] = [:]
        for (eventDate, event) in events(inMonthContaining: date, calendar: calendar) {
            map[PanelDayKey.string(eventDate, calendar: calendar), default: []].append(event)
        }
        return map
    }

    static func upcoming(from date: Date = .now, count: Int = 4, calendar: Calendar = .current) -> [(Date, ComicCalendarEvent)] {
        let startYear = calendar.component(.year, from: date)
        var candidates: [(Date, ComicCalendarEvent)] = []
        for year in startYear...(startYear + 1) {
            for event in events {
                if let eventDate = self.date(for: event, year: year, calendar: calendar),
                   eventDate >= calendar.startOfDay(for: date) {
                    candidates.append((eventDate, event))
                }
            }
        }
        return Array(candidates.sorted { $0.0 < $1.0 }.prefix(count))
    }

    private static func nthWeekday(_ weekday: Int, ordinal: Int, month: Int, year: Int, calendar: Calendar) -> Date? {
        guard let first = calendar.date(from: DateComponents(year: year, month: month, day: 1)) else { return nil }
        let firstWeekday = calendar.component(.weekday, from: first)
        let delta = (weekday - firstWeekday + 7) % 7
        return calendar.date(byAdding: .day, value: delta + (ordinal - 1) * 7, to: first)
    }
}
