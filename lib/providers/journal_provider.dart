import 'package:flutter/foundation.dart';
import '../models/publication.dart';
import '../services/openalex_service.dart';

class JournalProvider extends ChangeNotifier {
  final OpenAlexService _service = OpenAlexService();

  bool _isLoading = false;
  String? _errorMessage;
  List<Publication> _publications = [];
  Map<int, int> _trendData = {}; // Maps year to publication count

  // State Getters
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;
  List<Publication> get publications => _publications;
  Map<int, int> get trendData => _trendData;

  // Computed Getters
  int get totalPublications => _publications.length;

  Publication? get topInfluentialPaper {
    if (_publications.isEmpty) return null;
    
    // The publications should already be sorted by the API, but to be safe 
    // we manually reduce the list to find the one with the maximum citations.
    return _publications.reduce((curr, next) => 
        curr.citationCount > next.citationCount ? curr : next);
  }

  double get averageCitationCount {
    if (_publications.isEmpty) return 0.0;
    int totalCitations = _publications.fold(0, (sum, pub) => sum + pub.citationCount);
    return totalCitations / _publications.length;
  }

  String get topJournal {
    if (_publications.isEmpty) return 'N/A';
    Map<String, int> journalCounts = {};
    for (var pub in _publications) {
      if (pub.journalName.isNotEmpty && pub.journalName != 'Unknown Journal') {
        journalCounts[pub.journalName] = (journalCounts[pub.journalName] ?? 0) + 1;
      }
    }
    if (journalCounts.isEmpty) return 'N/A';
    return journalCounts.entries.reduce((a, b) => a.value > b.value ? a : b).key;
  }

  String get topAuthor {
    if (_publications.isEmpty) return 'N/A';
    Map<String, int> authorCounts = {};
    for (var pub in _publications) {
      for (var author in pub.authors) {
        if (author.isNotEmpty) {
          authorCounts[author] = (authorCounts[author] ?? 0) + 1;
        }
      }
    }
    if (authorCounts.isEmpty) return 'N/A';
    return authorCounts.entries.reduce((a, b) => a.value > b.value ? a : b).key;
  }


  // Fetch Action
  Future<void> fetchData(String topic) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      _publications = await _service.searchPublications(topic);
      _calculateTrendData();
    } catch (e) {
      _errorMessage = e.toString();
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  // Helper method to group publications by year
  void _calculateTrendData() {
    _trendData = {};
    for (var pub in _publications) {
      if (pub.publicationYear > 0) {
        _trendData[pub.publicationYear] = (_trendData[pub.publicationYear] ?? 0) + 1;
      }
    }
  }
}
