import 'package:flutter/material.dart';
import 'package:cached_network_image/cached_network_image.dart';

import 'services/tmdb_service.dart';
import 'services/watchlist_backend_service.dart';

class DetailsPage extends StatefulWidget {
  final int id;
  final String mediaType;

  const DetailsPage({
    super.key,
    required this.id,
    required this.mediaType,
  });

  @override
  State<DetailsPage> createState() => _DetailsPageState();
}

class _DetailsPageState extends State<DetailsPage> {
  final TmdbService service = TmdbService();

  Map<String, dynamic>? details;

  bool isLoading = true;
  bool isAdding = false;
  bool isAlreadyAdded = false;

  String? errorMessage;

  @override
  void initState() {
    super.initState();
    loadDetails();
  }

  Future<void> loadDetails() async {
    try {
      final result = await service.getDetails(
        widget.id,
        widget.mediaType,
      );

      final watchlist = await WatchlistBackendService.getWatchlist();

      final exists = watchlist.any((item) {
        return item['tmdbId'] == widget.id &&
            item['mediaType'] == widget.mediaType;
      });

      if (!mounted) return;

      setState(() {
        details = result;
        isAlreadyAdded = exists;
        isLoading = false;
      });
    } catch (e) {
      if (!mounted) return;

      setState(() {
        errorMessage = 'Impossible de charger les détails.';
        isLoading = false;
      });
    }
  }

  Future<void> addToWatchlist() async {
    if (details == null || isAdding) return;

    setState(() {
      isAdding = true;
    });

    try {
      final item = details!;

      await WatchlistBackendService.addToWatchlist({
        'tmdbId': widget.id,
        'title': item['title'] ?? item['name'] ?? 'Sans titre',
        'mediaType': widget.mediaType,
        'overview': item['overview'] ?? '',
        'posterPath': item['poster_path'],
        'releaseDate':
            item['release_date'] ?? item['first_air_date'] ?? '',
        'voteAverage':
            (item['vote_average'] as num?)?.toDouble() ?? 0.0,
        'status': 'avoir',
      });

      if (!mounted) return;

      setState(() {
        isAdding = false;
        isAlreadyAdded = true;
      });

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Ajouté à votre Watchlist ❤️'),
          backgroundColor: Colors.green,
        ),
      );
    } catch (e) {
      if (!mounted) return;

      setState(() {
        isAdding = false;
      });

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Erreur pendant l’ajout : $e'),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF10121B),
      appBar: AppBar(
        backgroundColor: const Color(0xFF10121B),
        foregroundColor: Colors.white,
        title: const Text('Détails'),
      ),
      body: isLoading
          ? const Center(
              child: CircularProgressIndicator(
                color: Colors.redAccent,
              ),
            )
          : errorMessage != null
              ? Center(
                  child: Text(
                    errorMessage!,
                    style: const TextStyle(color: Colors.white),
                  ),
                )
              : buildContent(),
    );
  }

  Widget buildContent() {
    final item = details!;

    final title = item['title'] ?? item['name'] ?? 'Sans titre';

    final overview =
        item['overview'] ?? 'Aucune description disponible.';

    final poster = item['poster_path'];
    final backdrop = item['backdrop_path'];

    final date =
        item['release_date'] ?? item['first_air_date'] ?? '';

    final rating =
        (item['vote_average'] as num?)?.toDouble() ?? 0;

    final genres = item['genres'] as List<dynamic>? ?? [];

    return SingleChildScrollView(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (backdrop != null)
            CachedNetworkImage(
              imageUrl: '${TmdbService.backdropBaseUrl}$backdrop',
              width: double.infinity,
              height: 230,
              fit: BoxFit.cover,
              placeholder: (context, url) => const SizedBox(
                height: 230,
                child: Center(
                  child: CircularProgressIndicator(
                    color: Colors.redAccent,
                  ),
                ),
              ),
              errorWidget: (context, url, error) =>
                  const SizedBox(height: 230),
            ),

          Padding(
            padding: const EdgeInsets.all(18),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    if (poster != null)
                      ClipRRect(
                        borderRadius: BorderRadius.circular(12),
                        child: CachedNetworkImage(
                          imageUrl:
                              '${TmdbService.imageBaseUrl}$poster',
                          width: 115,
                          height: 170,
                          fit: BoxFit.cover,
                        ),
                      )
                    else
                      Container(
                        width: 115,
                        height: 170,
                        color: Colors.white12,
                        child: const Icon(
                          Icons.movie,
                          color: Colors.white54,
                          size: 40,
                        ),
                      ),

                    const SizedBox(width: 15),

                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            title,
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 22,
                              fontWeight: FontWeight.bold,
                            ),
                          ),

                          const SizedBox(height: 12),

                          Row(
                            children: [
                              const Icon(
                                Icons.star,
                                color: Colors.amber,
                                size: 20,
                              ),
                              const SizedBox(width: 5),
                              Text(
                                '${rating.toStringAsFixed(1)} / 10',
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontSize: 15,
                                ),
                              ),
                            ],
                          ),

                          const SizedBox(height: 10),

                          Text(
                            date.isEmpty ? 'Date inconnue' : date,
                            style: const TextStyle(
                              color: Colors.white70,
                              fontSize: 14,
                            ),
                          ),

                          const SizedBox(height: 10),

                          Text(
                            widget.mediaType == 'movie'
                                ? 'Film'
                                : 'Série',
                            style: const TextStyle(
                              color: Colors.redAccent,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: 25),

                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton.icon(
                    onPressed: isAdding || isAlreadyAdded
                        ? null
                        : addToWatchlist,
                    icon: isAdding
                        ? const SizedBox(
                            width: 18,
                            height: 18,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              color: Colors.white,
                            ),
                          )
                        : Icon(
                            isAlreadyAdded
                                ? Icons.favorite
                                : Icons.favorite_border,
                          ),
                    label: Text(
                      isAdding
                          ? 'Ajout en cours...'
                          : isAlreadyAdded
                              ? 'Déjà dans ma Watchlist'
                              : 'Ajouter à ma Watchlist',
                    ),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.redAccent,
                      disabledBackgroundColor:
                          Colors.redAccent.withValues(alpha: 0.5),
                      foregroundColor: Colors.white,
                      disabledForegroundColor: Colors.white,
                      padding: const EdgeInsets.all(15),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                  ),
                ),

                const SizedBox(height: 25),

                const Text(
                  'Genres',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 19,
                    fontWeight: FontWeight.bold,
                  ),
                ),

                const SizedBox(height: 10),

                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: genres.map((genre) {
                    return Chip(
                      label: Text(genre['name'] ?? ''),
                      backgroundColor: const Color(0xFF292D3E),
                      labelStyle: const TextStyle(
                        color: Colors.white,
                      ),
                    );
                  }).toList(),
                ),

                const SizedBox(height: 25),

                const Text(
                  'Synopsis',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 19,
                    fontWeight: FontWeight.bold,
                  ),
                ),

                const SizedBox(height: 10),

                Text(
                  overview.toString().isEmpty
                      ? 'Aucune description disponible.'
                      : overview,
                  style: const TextStyle(
                    color: Colors.white70,
                    fontSize: 15,
                    height: 1.6,
                  ),
                ),

                const SizedBox(height: 30),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
