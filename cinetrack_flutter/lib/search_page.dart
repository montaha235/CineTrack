import 'package:flutter/material.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'services/tmdb_service.dart';
import 'details_page.dart';

class SearchPage extends StatefulWidget {
  const SearchPage({super.key});

  @override
  State<SearchPage> createState() => _SearchPageState();
}

class _SearchPageState extends State<SearchPage> {
  final TmdbService service = TmdbService();
  final TextEditingController controller = TextEditingController();

  List<dynamic> results = [];
  bool isLoading = false;
  String errorMessage = '';

  Future<void> search(String query) async {
    if (query.trim().isEmpty) {
      setState(() {
        results = [];
        errorMessage = '';
        isLoading = false;
      });
      return;
    }

    setState(() {
      isLoading = true;
      errorMessage = '';
    });

    try {
      final data = await service.searchMoviesAndSeries(query);

      if (!mounted) return;

      setState(() {
        results = data;
        isLoading = false;
      });
    } catch (e) {
      if (!mounted) return;

      setState(() {
        errorMessage = 'Erreur pendant la recherche.';
        isLoading = false;
      });
    }
  }

  void openDetails(Map<String, dynamic> item) {
    final mediaType = item['media_type'] ?? 'movie';

    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => DetailsPage(
          id: item['id'],
          mediaType: mediaType,
        ),
      ),
    );
  }

  @override
  void dispose() {
    controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF10121B),
      appBar: AppBar(
        backgroundColor: const Color(0xFF10121B),
        foregroundColor: Colors.white,
        title: const Text('Recherche'),
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(16),
            child: TextField(
              controller: controller,
              onChanged: search,
              style: const TextStyle(color: Colors.white),
              decoration: InputDecoration(
                hintText: 'Rechercher un film ou une série...',
                hintStyle: const TextStyle(color: Colors.white54),
                prefixIcon: const Icon(
                  Icons.search,
                  color: Colors.white70,
                ),
                filled: true,
                fillColor: const Color(0xFF252839),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(15),
                  borderSide: BorderSide.none,
                ),
              ),
            ),
          ),

          if (isLoading)
            const Padding(
              padding: EdgeInsets.all(20),
              child: CircularProgressIndicator(color: Colors.redAccent),
            ),

          if (errorMessage.isNotEmpty)
            Padding(
              padding: const EdgeInsets.all(16),
              child: Text(
                errorMessage,
                style: const TextStyle(color: Colors.redAccent),
              ),
            ),

          Expanded(
            child: results.isEmpty
                ? Center(
                    child: Text(
                      controller.text.isEmpty
                          ? 'Cherche ton film ou ta série préférée'
                          : isLoading
                              ? 'Recherche...'
                              : 'Aucun résultat trouvé',
                      style: const TextStyle(color: Colors.white70),
                      textAlign: TextAlign.center,
                    ),
                  )
                : ListView.builder(
                    itemCount: results.length,
                    itemBuilder: (context, index) {
                      final item = results[index];
                      final title =
                          item['title'] ?? item['name'] ?? 'Sans titre';
                      final poster = item['poster_path'];
                      final mediaType = item['media_type'] ?? 'movie';

                      return ListTile(
                        contentPadding: const EdgeInsets.symmetric(
                          horizontal: 16,
                          vertical: 8,
                        ),
                        onTap: () => openDetails(
                          Map<String, dynamic>.from(item),
                        ),
                        leading: ClipRRect(
                          borderRadius: BorderRadius.circular(8),
                          child: poster != null
                              ? CachedNetworkImage(
                                  imageUrl:
                                      '${TmdbService.imageBaseUrl}$poster',
                                  width: 60,
                                  height: 85,
                                  fit: BoxFit.cover,
                                )
                              : Container(
                                  width: 60,
                                  height: 85,
                                  color: Colors.white12,
                                  child: const Icon(
                                    Icons.movie,
                                    color: Colors.white54,
                                  ),
                                ),
                        ),
                        title: Text(
                          title,
                          style: const TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        subtitle: Text(
                          mediaType == 'movie' ? 'Film' : 'Série',
                          style: const TextStyle(color: Colors.white60),
                        ),
                        trailing: const Icon(
                          Icons.arrow_forward_ios,
                          color: Colors.white54,
                          size: 16,
                        ),
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }
}
