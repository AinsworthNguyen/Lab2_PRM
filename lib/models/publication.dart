class Publication {
  final String id;
  final String title;
  final int publicationYear;
  final String journalName;
  final int citationCount;
  final List<String> authors;
  final String doi;
  final String abstractText; // Using 'abstractText' as 'abstract' is a reserved keyword in Dart

  Publication({
    required this.id,
    required this.title,
    required this.publicationYear,
    required this.journalName,
    required this.citationCount,
    required this.authors,
    required this.doi,
    required this.abstractText,
  });

  factory Publication.fromJson(Map<String, dynamic> json) {
    // Extract authors from authorships array
    List<String> parsedAuthors = [];
    if (json['authorships'] != null) {
      for (var authorship in json['authorships']) {
        if (authorship['author'] != null && authorship['author']['display_name'] != null) {
          parsedAuthors.add(authorship['author']['display_name']);
        }
      }
    }

    // Extract journal name from primary_location
    String parsedJournal = 'Unknown Journal';
    if (json['primary_location'] != null && 
        json['primary_location']['source'] != null &&
        json['primary_location']['source']['display_name'] != null) {
      parsedJournal = json['primary_location']['source']['display_name'];
    }

    // Reconstruct abstract from abstract_inverted_index
    String parsedAbstract = '';
    if (json['abstract_inverted_index'] != null) {
      parsedAbstract = _reconstructAbstract(Map<String, dynamic>.from(json['abstract_inverted_index']));
    }

    return Publication(
      id: json['id'] ?? '',
      title: json['title'] ?? 'No Title',
      publicationYear: json['publication_year'] ?? 0,
      journalName: parsedJournal,
      citationCount: json['cited_by_count'] ?? 0,
      authors: parsedAuthors,
      doi: json['doi'] ?? '',
      abstractText: parsedAbstract,
    );
  }

  // OpenAlex returns the abstract as an inverted index (word -> list of positions)
  // This helper reconstructs the original text.
  static String _reconstructAbstract(Map<String, dynamic> invertedIndex) {
    int maxIndex = -1;
    Map<int, String> wordMap = {};
    
    invertedIndex.forEach((word, positions) {
      for (var pos in positions) {
        int position = pos as int;
        wordMap[position] = word;
        if (position > maxIndex) {
          maxIndex = position;
        }
      }
    });

    if (maxIndex == -1) return '';

    List<String> abstractWords = List.filled(maxIndex + 1, '');
    wordMap.forEach((pos, word) {
      abstractWords[pos] = word;
    });

    return abstractWords.join(' ').replaceAll(RegExp(r'\s+'), ' ').trim();
  }
}
