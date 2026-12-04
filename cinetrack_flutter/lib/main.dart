import 'package:flutter/material.dart';
import 'package:cached_network_image/cached_network_image.dart';

import 'login_page.dart';
import 'watchlist_page.dart';
import 'services/tmdb_service.dart';
import 'services/backend_service.dart';
import 'services/auth_service.dart';
import 'search_page.dart';
import 'details_page.dart';
import 'statistics_page.dart';
void main() {
  runApp(const CineTrackApp());
}

class CineTrackApp extends StatelessWidget {
  const CineTrackApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'CineTrack',
      theme: ThemeData.dark(),
      initialRoute: '/',
      routes: {
        '/': (context) => const LoginPage(),
        '/home': (context) => const HomePage(),
      },
    );
  }
}

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  final TmdbService service = TmdbService();

  List<dynamic> movies = [];
  List<dynamic> series = [];
  List<dynamic> backendMovies = [];

  bool isLoading = true;
  bool backendLoading = true;

  String errorMessage = '';
  String backendError = '';

  @override
  void initState() {
    super.initState();
    loadMedia();
    loadBackendMovies();
  }

  // Charger les films et séries depuis TMDB
  Future<void> loadMedia() async {
    try {
      final movieData = await service.getPopularMovies();
      final seriesData = await service.getPopularSeries();

      if (!mounted) return;

      setState(() {
        movies = movieData;
        series = seriesData;
        isLoading = false;
        errorMessage = '';
      });
    } catch (e) {
      if (!mounted) return;

      setState(() {
        errorMessage = 'Impossible de charger les films et séries.';
        isLoading = false;
      });
    }
  }

  // Charger les films depuis Spring Boot / MySQL
  Future<void> loadBackendMovies() async {
    try {
      final data = await BackendService.getAllMovies();

      if (!mounted) return;

      setState(() {
        backendMovies = data;
        backendLoading = false;
        backendError = '';
      });
    } catch (e) {
      if (!mounted) return;

      setState(() {
        backendError = 'Impossible de contacter le Backend.';
        backendLoading = false;
      });
    }
  }

  // Actualiser toutes les données
  Future<void> refreshAll() async {
    await Future.wait([
      loadMedia(),
      loadBackendMovies(),
    ]);
  }

  void openSearch() {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => const SearchPage(),
      ),
    );
  }

  void openDetails(int id, String mediaType) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => DetailsPage(
          id: id,
          mediaType: mediaType,
        ),
      ),
    );
  }

  // Déconnexion
  Future<void> confirmLogout() async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          backgroundColor: const Color(0xFF252839),
          title: const Text(
            'Déconnexion',
            style: TextStyle(color: Colors.white),
          ),
          content: const Text(
            'Voulez-vous vraiment vous déconnecter ?',
            style: TextStyle(color: Colors.white70),
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.pop(dialogContext, false);
              },
              child: const Text('Annuler'),
            ),
            TextButton(
              onPressed: () {
                Navigator.pop(dialogContext, true);
              },
              child: const Text(
                'Déconnexion',
                style: TextStyle(color: Colors.redAccent),
              ),
            ),
          ],
        );
      },
    );

    if (confirm == true && mounted) {
      await AuthService.logout(context);
    }
  }

  // Liste horizontale TMDB
  Widget buildMediaList(List<dynamic> items, String mediaType) {
    return SizedBox(
      height: 245,
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        itemCount: items.length,
        itemBuilder: (context, index) {
          final item = items[index];
          final poster = item['poster_path'];
          final title = item['title'] ?? item['name'] ?? 'Sans titre';

          return GestureDetector(
            onTap: () => openDetails(item['id'], mediaType),
            child: Container(
              width: 145,
              margin: const EdgeInsets.only(right: 14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  ClipRRect(
                    borderRadius: BorderRadius.circular(12),
                    child: poster != null
                        ? CachedNetworkImage(
                            imageUrl:
                                '${TmdbService.imageBaseUrl}$poster',
                            width: 145,
                            height: 190,
                            fit: BoxFit.cover,
                          )
                        : Container(
                            width: 145,
                            height: 190,
                            color: Colors.white12,
                            child: const Icon(Icons.movie),
                          ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    title,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                      fontSize: 13,
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  // Section classique
  Widget buildSection(
    String title,
    List<dynamic> items,
    String type,
  ) {
    return Padding(
      padding: const EdgeInsets.only(left: 16, top: 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 20,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 14),
          buildMediaList(items, type),
        ],
      ),
    );
  }

  // Section des films enregistrés dans MySQL
  Widget buildBackendSection() {
    return Padding(
      padding: const EdgeInsets.only(left: 16, top: 25),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            '🗄️ Films enregistrés (MySQL)',
            style: TextStyle(
              color: Colors.white,
              fontSize: 20,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 14),

          if (backendLoading)
            const Center(
              child: CircularProgressIndicator(
                color: Colors.redAccent,
              ),
            )
          else if (backendError.isNotEmpty)
            Text(
              backendError,
              style: const TextStyle(color: Colors.redAccent),
            )
          else if (backendMovies.isEmpty)
            const Padding(
              padding: EdgeInsets.only(right: 16),
              child: Text(
                'Aucun film enregistré dans MySQL pour le moment.',
                style: TextStyle(color: Colors.white70),
              ),
            )
          else
            SizedBox(
              height: 245,
              child: ListView.builder(
                scrollDirection: Axis.horizontal,
                itemCount: backendMovies.length,
                itemBuilder: (context, index) {
                  final item = backendMovies[index];

                  final poster = item['posterPath'];
                  final title = item['title'] ?? 'Sans titre';
                  final rating = item['voteAverage'];

                  return Container(
                    width: 145,
                    margin: const EdgeInsets.only(right: 14),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        ClipRRect(
                          borderRadius: BorderRadius.circular(12),
                          child: poster != null &&
                                  poster.toString().isNotEmpty
                              ? CachedNetworkImage(
                                  imageUrl:
                                      '${TmdbService.imageBaseUrl}$poster',
                                  width: 145,
                                  height: 190,
                                  fit: BoxFit.cover,
                                  errorWidget: (context, url, error) {
                                    return Container(
                                      width: 145,
                                      height: 190,
                                      color: Colors.white12,
                                      child: const Icon(Icons.movie),
                                    );
                                  },
                                )
                              : Container(
                                  width: 145,
                                  height: 190,
                                  color: Colors.white12,
                                  child: const Icon(Icons.movie),
                                ),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          title,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.bold,
                            fontSize: 13,
                          ),
                        ),
                        if (rating != null)
                          Text(
                            '⭐ $rating',
                            style: const TextStyle(
                              color: Colors.white70,
                              fontSize: 12,
                            ),
                          ),
                      ],
                    ),
                  );
                },
              ),
            ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF10121B),
      appBar: AppBar(
        backgroundColor: const Color(0xFF10121B),
        title: const Text(
          'CineTrack 🎬',
          style: TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.bold,
          ),
        ),
        actions: [
          IconButton(
            onPressed: openSearch,
            icon: const Icon(Icons.search, color: Colors.white),
          ),
          IconButton(
            onPressed: loadBackendMovies,
            icon: const Icon(Icons.cloud_sync, color: Colors.white),
            tooltip: 'Actualiser les films MySQL',
          ),
          IconButton(
            onPressed: confirmLogout,
            icon: const Icon(Icons.logout, color: Colors.redAccent),
            tooltip: 'Déconnexion',
          ),
        ],
      ),
      body: isLoading
          ? const Center(
              child: CircularProgressIndicator(
                color: Colors.redAccent,
              ),
            )
          : errorMessage.isNotEmpty
              ? Center(
                  child: Text(
                    errorMessage,
                    style: const TextStyle(color: Colors.white),
                  ),
                )
              : RefreshIndicator(
                  onRefresh: refreshAll,
                  child: ListView(
                    children: [
                      Padding(
                        padding: const EdgeInsets.all(16),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text(
                              'Bienvenue sur CineTrack 👋',
                              style: TextStyle(
                                color: Colors.white,
                                fontSize: 22,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            const SizedBox(height: 6),
                            const Text(
                              'Découvre tes prochains films préférés.',
                              style: TextStyle(color: Colors.white70),
                            ),
                            const SizedBox(height: 18),
                            GestureDetector(
                              onTap: openSearch,
                              child: Container(
                                padding: const EdgeInsets.all(15),
                                decoration: BoxDecoration(
                                  color: const Color(0xFF252839),
                                  borderRadius: BorderRadius.circular(14),
                                ),
                                child: const Row(
                                  children: [
                                    Icon(
                                      Icons.search,
                                      color: Colors.white70,
                                    ),
                                    SizedBox(width: 12),
                                    Text(
                                      'Rechercher un film ou une série...',
                                      style: TextStyle(
                                        color: Colors.white60,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                      buildSection(
                        '🔥 Films populaires',
                        movies,
                        'movie',
                      ),
                      buildSection(
                        '📺 Séries populaires',
                        series,
                        'tv',
                      ),
                      buildBackendSection(),
                      const SizedBox(height: 25),
                    ],
                  ),
                ),
      bottomNavigationBar: BottomNavigationBar(
  backgroundColor: const Color(0xFF1B1E2B),
  selectedItemColor: Colors.redAccent,
  unselectedItemColor: Colors.white54,
  currentIndex: 0,
  type: BottomNavigationBarType.fixed,
  onTap: (index) {
    if (index == 1) {
      openSearch();
    } else if (index == 2) {
      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (context) => const WatchlistPage(),
        ),
      );
    } else if (index == 3) {
      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (context) => const StatisticsPage(),
        ),
      );
    }
  },
  items: const [
    BottomNavigationBarItem(
      icon: Icon(Icons.home),
      label: 'Accueil',
    ),
    BottomNavigationBarItem(
      icon: Icon(Icons.search),
      label: 'Recherche',
    ),
    BottomNavigationBarItem(
      icon: Icon(Icons.favorite),
      label: 'Ma liste',
    ),
    BottomNavigationBarItem(
      icon: Icon(Icons.bar_chart),
      label: 'Statistiques',
    ),
  ],
),
    );
  }
}
