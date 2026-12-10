import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:url_launcher/url_launcher.dart';


const String apiKey = '4586836941700b911b6bcc53ec2abdd7';
const String baseUrl = 'https://api.themoviedb.org/3';
const String imgBase = 'https://image.tmdb.org/t/p/w500';

class Movie {
  final int id;
  final String title;
  final String overview;
  final String? posterPath;
  final double rating;
  final String releaseDate;

  Movie.fromJson(Map<String, dynamic> j)
      : id = j['id'],
        title = j['title'] ?? '',
        overview = j['overview'] ?? '',
        posterPath = j['poster_path'],
        rating = (j['vote_average'] ?? 0).toDouble(),
        releaseDate = j['release_date'] ?? '';

  String? get posterUrl => posterPath == null ? null : '$imgBase$posterPath';
}

Future<List<Movie>> fetchPopularMovies() async {
  final res = await http.get(
      Uri.parse('$baseUrl/movie/popular?api_key=$apiKey&language=fr-FR&page=3'));
  if (res.statusCode != 200) {
    throw Exception('Erreur API : ${res.statusCode}');
  }
  final data = jsonDecode(res.body);
  return (data['results'] as List).map((e) => Movie.fromJson(e)).toList();
}

/// Ouvre la bande-annonce YouTube du film. Retourne false si introuvable.
Future<bool> openTrailer(int movieId) async {
  for (final lang in ['fr-FR', 'en-US']) {
    final res = await http.get(Uri.parse(
        '$baseUrl/movie/$movieId/videos?api_key=$apiKey&language=$lang'));
    if (res.statusCode != 200) continue;
    final list = (jsonDecode(res.body)['results'] as List)
        .where((v) => v['site'] == 'YouTube')
        .toList();
    if (list.isEmpty) continue;
    final video = list.firstWhere((v) => v['type'] == 'Trailer',
        orElse: () => list.first);
    final url = Uri.parse('https://www.youtube.com/watch?v=${video['key']}');
    return launchUrl(url, mode: LaunchMode.externalApplication);
  }
  return false;
}