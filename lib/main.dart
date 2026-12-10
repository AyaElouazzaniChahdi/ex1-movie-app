import 'package:flutter/material.dart';
import 'movie_service.dart';

void main() => runApp(const MoviesApp());

class MoviesApp extends StatelessWidget {
  const MoviesApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      theme: ThemeData.dark(),
      home: const MoviesPage(),
    );
  }
}

class MoviesPage extends StatefulWidget {
  const MoviesPage({super.key});

  @override
  State<MoviesPage> createState() => _MoviesPageState();
}

class _MoviesPageState extends State<MoviesPage> {
  late Future<List<Movie>> _future;
  Movie? _selected;

  @override
  void initState() {
    super.initState();
    _future = fetchPopularMovies();
  }

  Future<void> _watch(Movie m) async {
    final ok = await openTrailer(m.id);
    if (!ok && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Aucune vidéo disponible')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Movies App')),
      body: FutureBuilder<List<Movie>>(
        future: _future,
        builder: (context, snap) {
          if (snap.connectionState != ConnectionState.done) {
            return const Center(child: CircularProgressIndicator());
          }
          if (snap.hasError) {
            return Center(child: Text('${snap.error}'));
          }
          final movies = snap.data!;
          final current = _selected ?? movies.first;

          return SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: Column(
              children: [
                DropdownButton<int>(
                  isExpanded: true,
                  value: current.id,
                  items: movies
                      .map((m) => DropdownMenuItem(
                    value: m.id,
                    child: Text(m.title, overflow: TextOverflow.ellipsis),
                  ))
                      .toList(),
                  onChanged: (id) => setState(
                          () => _selected = movies.firstWhere((m) => m.id == id)),
                ),
                const SizedBox(height: 16),
                Card(
                  clipBehavior: Clip.antiAlias,
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12)),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      if (current.posterUrl != null)
                        Image.network(current.posterUrl!,
                            width: double.infinity, fit: BoxFit.cover),
                      Padding(
                        padding: const EdgeInsets.all(12),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(current.title,
                                style: const TextStyle(
                                    fontSize: 18, fontWeight: FontWeight.bold)),
                            const SizedBox(height: 4),
                            Text('⭐ ${current.rating.toStringAsFixed(1)}  •  ${current.releaseDate}'),
                            const SizedBox(height: 8),
                            Text(current.overview),
                            const SizedBox(height: 12),
                            SizedBox(
                              width: double.infinity,
                              child: ElevatedButton.icon(
                                onPressed: () => _watch(current),
                                icon: const Icon(Icons.play_arrow),
                                label: const Text('Regarder la bande-annonce'),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}