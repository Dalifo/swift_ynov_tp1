import Foundation

typealias Movie = (title: String, year: Int, rating: Double, genre: String)

// 1.1
@MainActor
var movies: [Movie] = [
    (title: "Astérix & Obélix : Mission Cléopâtre", year: 2002, rating: 8.9, genre: "Comedy"),
    (title: "OSS 117 : Le Caire, nid d'espions", year: 2006, rating: 10.0, genre: "Comedy"),
    (title: "OSS 117 : Rio ne répond plus", year: 2009, rating: 9.8, genre: "Comedy"),
    (title: "OSS 117 : Alerte rouge en Afrique noire", year: 2021, rating: 7.0, genre: "Comedy"),
    (title: "RRRrrrr!!!", year: 2004, rating: 7.8, genre: "Comedy"),
    (title: "Inception", year: 2010, rating: 8.8, genre: "Sci-Fi"),
    (title: "Interstellar", year: 2014, rating: 3, genre: "Sci-Fi"),
    (title: "Gladiator", year: 2000, rating: 8.5, genre: "Action"),
    (title: "The Dark Knight", year: 2008, rating: 9.0, genre: "Action"),
    (title: "Parasite", year: 2019, rating: 8.6, genre: "Drama")
]

// 1.2
func displayMovie(_ movie: Movie) {
    print("📽️  \(movie.title) (\(movie.year)) - \(movie.genre)")
    print("⭐ Rating: \(movie.rating)/10")
}

// 1.3
func addMovie(
    title: String,
    year: Int,
    rating: Double,
    genre: String,
    to movies: inout [Movie]
) {
    let newMovie: Movie = (title: title, year: year, rating: rating, genre: genre)
    movies.append(newMovie)
}

// 2.1
func findMovie(byTitle title: String, in movies: [Movie]) -> Movie? {
    movies.first { $0.title.lowercased() == title.lowercased() }
}

// 2.2
func filterMovies(
    _ movies: [Movie],
    matching criteria: (Movie) -> Bool
) -> [Movie] {
    movies.filter(criteria)
}

// 2.3
func getUniqueGenres(from movies: [Movie]) -> Set<String> {
    Set(movies.map { $0.genre })
}

// 3.1
func averageRating(of movies: [Movie]) -> Double {
    guard !movies.isEmpty else { return 0.0 }
    let total = movies.map { $0.rating }.reduce(0.0, +)
    return total / Double(movies.count)
}

// 3.2
func bestMovie(in movies: [Movie]) -> Movie? {
    movies.max { $0.rating < $1.rating }
}

// 3.3
func moviesByDecade(_ movies: [Movie]) -> [String: [Movie]] {
    var result: [String: [Movie]] = [:]
    for movie in movies {
        let decade = "\(movie.year / 10 * 10)s"
        result[decade, default: []].append(movie)
    }
    return result
}

// Bonus
func exportToCSV(_ movies: [Movie]) -> String {
    var csv = "Title,Year,Rating,Genre\n"

    for movie in movies {
        let safeTitle = movie.title.replacingOccurrences(of: ",", with: ";")
        csv += "\(safeTitle),\(movie.year),\(movie.rating),\(movie.genre)\n"
    }

    return csv
}

func saveCSV(_ movies: [Movie], to filename: String) {
    let csvContent = exportToCSV(movies)

    let fileURL = URL(fileURLWithPath: FileManager.default.currentDirectoryPath)
        .appendingPathComponent(filename)

    do {
        try csvContent.write(to: fileURL, atomically: true, encoding: .utf8)
        print("✅ Fichier CSV sauvegardé : \(fileURL.path)")
    } catch {
        print("❌ Erreur lors de la sauvegarde du CSV")
    }
}

// 4.1
@MainActor
func displayMenu() {
    print("\n=== 🎬 Movie Manager ===")
    print("1. Afficher tous les films")
    print("2. Rechercher un film")
    print("3. Filtrer par genre")
    print("4. Afficher les statistiques")
    print("5. Ajouter un film")
    print("6. Quitter")
    print("7. Exporter les films en CSV")
    print("\nChoisissez une option: ", terminator: "")
}

@MainActor
func displayAllMovies() {
    print("\n📚 TOUS LES FILMS (\(movies.count))")
    for movie in movies {
        displayMovie(movie)
        print()
    }
}

@MainActor
func searchMovie() {
    print("\n🔍 Rechercher un film")
    print("Entrez le titre du film: ", terminator: "")

    guard let title = readLine(), !title.isEmpty else {
        print("❌ Titre invalide")
        return
    }

    if let movie = findMovie(byTitle: title, in: movies) {
        print("\n✅ Film trouvé:")
        displayMovie(movie)
    } else {
        print("❌ Film non trouvé")
    }
}

@MainActor
func filterByGenre() {
    print("\n🎭 Filtrer par genre")
    let genres = getUniqueGenres(from: movies).sorted()

    for (index, genre) in genres.enumerated() {
        print("\(index + 1). \(genre)")
    }

    print("\nChoisissez un genre: ", terminator: "")
    guard let input = readLine(),
          let choice = Int(input),
          choice > 0,
          choice <= genres.count else {
        print("❌ Choix invalide")
        return
    }

    let selectedGenre = genres[choice - 1]
    let filtered = filterMovies(movies) { $0.genre == selectedGenre }

    print("\n📽️ Films du genre \(selectedGenre):")
    for movie in filtered {
        displayMovie(movie)
        print()
    }
}

@MainActor
func displayStatistics() {
    print("\n📊 STATISTIQUES")
    print("🎬 Nombre de films: \(movies.count)")
    print("⭐ Note moyenne: \(String(format: "%.2f", averageRating(of: movies)))/10")

    if let best = bestMovie(in: movies) {
        print("\n🏆 Meilleur film:")
        displayMovie(best)
    }

    print("\n📅 Films par décennie:")
    let byDecade = moviesByDecade(movies)
    for decade in byDecade.keys.sorted() {
        print("\(decade): \(byDecade[decade]!.count) film(s)")
    }
}

@MainActor
func addNewMovie() {
    print("\n➕ Ajouter un film")

    print("Titre: ", terminator: "")
    guard let title = readLine(), !title.isEmpty else {
        print("❌ Titre invalide")
        return
    }

    print("Année de sortie: ", terminator: "")
    guard let yearInput = readLine(),
          let year = Int(yearInput),
          year >= 1900,
          year <= 2100 else {
        print("❌ Année invalide (1900–2100)")
        return
    }

    print("Note (0.0 à 10.0): ", terminator: "")
    guard let ratingInput = readLine(),
          let rating = Double(ratingInput),
          rating >= 0.0,
          rating <= 10.0 else {
        print("❌ Note invalide (0.0–10.0)")
        return
    }

    print("Genre: ", terminator: "")
    guard let genre = readLine(), !genre.isEmpty else {
        print("❌ Genre invalide")
        return
    }

    addMovie(
        title: title,
        year: year,
        rating: rating,
        genre: genre,
        to: &movies
    )

    print("✅ Film ajouté avec succès !")
}

@MainActor
func runApp() {
    var running = true

    while running {
        displayMenu()
        guard let input = readLine() else { continue }

        switch input {
        case "1": displayAllMovies()
        case "2": searchMovie()
        case "3": filterByGenre()
        case "4": displayStatistics()
        case "5": addNewMovie()
        case "6": saveCSV(movies, to: "movies_export.csv")
        case "7": running = false
        default: print("❌ Option invalide")
        }
    }
}

@main
struct MovieManagerApp {
    @MainActor
    static func main() {
        runApp()
    }
}
