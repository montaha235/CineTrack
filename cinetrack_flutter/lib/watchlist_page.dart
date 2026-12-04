import 'package:flutter/material.dart';
import 'package:cached_network_image/cached_network_image.dart';

import 'services/watchlist_backend_service.dart';
import 'services/tmdb_service.dart';

class WatchlistPage extends StatefulWidget {
  const WatchlistPage({super.key});

  @override
  State<WatchlistPage> createState() => _WatchlistPageState();
}

class _WatchlistPageState extends State<WatchlistPage>
    with SingleTickerProviderStateMixin {
  late TabController tabController;

  List<Map<String, dynamic>> items = [];
  bool isLoading = true;
  String? errorMessage;

  final List<String> statuses = [
    'À voir',
    'En cours',
    'Vu',
  ];

  @override
  void initState() {
    super.initState();
    tabController = TabController(length: 3, vsync: this);
    loadItems();
  }

  @override
  void dispose() {
    tabController.dispose();
    super.dispose();
  }

  // Conversion du statut Flutter vers MySQL
  String statusToBackend(String status) {
    switch (status) {
      case 'À voir':
        return 'avoir';
      case 'En cours':
        return 'encours';
      case 'Vu':
        return 'vu';
      default:
        return 'avoir';
    }
  }

  // Conversion du statut MySQL vers Flutter
  String statusToDisplay(String? status) {
    switch (status) {
      case 'avoir':
        return 'À voir';
      case 'encours':
        return 'En cours';
      case 'vu':
        return 'Vu';
      default:
        return 'À voir';
    }
  }

  // Charger les films depuis MySQL
  Future<void> loadItems() async {
    try {
      final data = await WatchlistBackendService.getWatchlist();

      if (!mounted) return;

      setState(() {
        items = data.map<Map<String, dynamic>>((item) {
          return Map<String, dynamic>.from(item);
        }).toList();

        isLoading = false;
        errorMessage = null;
      });
    } catch (e) {
      if (!mounted) return;

      setState(() {
        isLoading = false;
        errorMessage = e.toString();
      });
    }
  }

  // Filtrer les films par statut
  List<Map<String, dynamic>> getItemsByStatus(String status) {
    return items.where((item) {
      return statusToDisplay(item['status']?.toString()) == status;
    }).toList();
  }

  // Changer le statut dans MySQL
  Future<void> changeStatus(int id, String status) async {
    try {
      await WatchlistBackendService.updateWatchlistItem(
        id,
        status: statusToBackend(status),
      );

      await loadItems();
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Erreur lors du changement de statut'),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  // Supprimer depuis MySQL
  Future<void> deleteItem(int id) async {
    try {
      await WatchlistBackendService.deleteWatchlistItem(id);

      await loadItems();

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Film supprimé de votre liste'),
          backgroundColor: Colors.green,
        ),
      );
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Erreur lors de la suppression'),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  // Modifier la note et l'avis dans MySQL
  Future<void> editReview(Map<String, dynamic> item) async {
    final result = await showDialog<ReviewData>(
      context: context,
      builder: (dialogContext) {
        return ReviewDialog(
          initialRating:
              (item['userRating'] as num?)?.toDouble() ?? 0,
          initialReview: item['review']?.toString() ?? '',
        );
      },
    );

    if (result == null || !mounted) return;

    try {
      final id = (item['id'] as num).toInt();

      await WatchlistBackendService.updateWatchlistItem(
        id,
        userRating: result.rating,
        review: result.review,
      );

      await loadItems();

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Avis enregistré avec succès ⭐'),
          backgroundColor: Colors.green,
        ),
      );
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Erreur pendant l’enregistrement'),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  // Carte d'un film
  Widget buildItemCard(Map<String, dynamic> item) {
    final title = item['title']?.toString() ?? 'Sans titre';

    // Spring Boot utilise posterPath (camelCase)
    final poster = item['posterPath']?.toString();

    final id = (item['id'] as num).toInt();

    final currentStatus =
        statusToDisplay(item['status']?.toString());

    final rating =
        (item['userRating'] as num?)?.toDouble() ?? 0;

    final review = item['review']?.toString() ?? '';

    return Card(
      color: const Color(0xFF252839),
      margin: const EdgeInsets.symmetric(
        horizontal: 14,
        vertical: 8,
      ),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(14),
      ),
      child: Padding(
        padding: const EdgeInsets.all(10),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Poster
            ClipRRect(
              borderRadius: BorderRadius.circular(9),
              child: poster != null && poster.isNotEmpty
                  ? CachedNetworkImage(
                      imageUrl:
                          '${TmdbService.imageBaseUrl}$poster',
                      width: 85,
                      height: 125,
                      fit: BoxFit.cover,
                      errorWidget: (context, url, error) {
                        return Container(
                          width: 85,
                          height: 125,
                          color: Colors.white12,
                          child: const Icon(
                            Icons.movie,
                            color: Colors.white,
                          ),
                        );
                      },
                    )
                  : Container(
                      width: 85,
                      height: 125,
                      color: Colors.white12,
                      child: const Icon(
                        Icons.movie,
                        color: Colors.white,
                      ),
                    ),
            ),

            const SizedBox(width: 12),

            // Informations
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                    ),
                  ),

                  const SizedBox(height: 8),

                  // Statut
                  DropdownButton<String>(
                    value: currentStatus,
                    isExpanded: true,
                    dropdownColor: const Color(0xFF252839),
                    style: const TextStyle(
                      color: Colors.white,
                    ),
                    items: statuses.map((status) {
                      return DropdownMenuItem<String>(
                        value: status,
                        child: Text(status),
                      );
                    }).toList(),
                    onChanged: (value) {
                      if (value != null) {
                        changeStatus(id, value);
                      }
                    },
                  ),

                  // Note
                  if (rating > 0)
                    Row(
                      children: [
                        const Icon(
                          Icons.star,
                          color: Colors.amber,
                          size: 17,
                        ),
                        const SizedBox(width: 4),
                        Text(
                          '${rating.toStringAsFixed(1)} / 10',
                          style: const TextStyle(
                            color: Colors.white70,
                          ),
                        ),
                      ],
                    ),

                  // Review
                  if (review.isNotEmpty)
                    Padding(
                      padding: const EdgeInsets.only(top: 5),
                      child: Text(
                        review,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          color: Colors.white60,
                          fontSize: 12,
                        ),
                      ),
                    ),

                  // Actions
                  Row(
                    mainAxisAlignment: MainAxisAlignment.end,
                    children: [
                      IconButton(
                        tooltip: 'Mon avis',
                        onPressed: () => editReview(item),
                        icon: const Icon(
                          Icons.edit_note,
                          color: Colors.amber,
                        ),
                      ),
                      IconButton(
                        tooltip: 'Supprimer',
                        onPressed: () => deleteItem(id),
                        icon: const Icon(
                          Icons.delete_outline,
                          color: Colors.redAccent,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  // Contenu de chaque onglet
  Widget buildTabContent(String status) {
    final filteredItems = getItemsByStatus(status);

    if (filteredItems.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(
              Icons.movie_filter_outlined,
              size: 60,
              color: Colors.white38,
            ),
            const SizedBox(height: 12),
            Text(
              'Aucun film dans "$status"',
              style: const TextStyle(
                color: Colors.white70,
              ),
            ),
          ],
        ),
      );
    }

    return RefreshIndicator(
      color: Colors.redAccent,
      onRefresh: loadItems,
      child: ListView.builder(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.only(
          top: 8,
          bottom: 20,
        ),
        itemCount: filteredItems.length,
        itemBuilder: (context, index) {
          return buildItemCard(filteredItems[index]);
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF10121B),

      appBar: AppBar(
        backgroundColor: const Color(0xFF10121B),
        foregroundColor: Colors.white,
        title: const Text('Ma Watchlist ❤️'),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: loadItems,
            tooltip: 'Actualiser',
          ),
        ],
        bottom: TabBar(
          controller: tabController,
          indicatorColor: Colors.redAccent,
          labelColor: Colors.redAccent,
          unselectedLabelColor: Colors.white60,
          tabs: const [
            Tab(text: 'À voir'),
            Tab(text: 'En cours'),
            Tab(text: 'Vu'),
          ],
        ),
      ),

      body: isLoading
          ? const Center(
              child: CircularProgressIndicator(
                color: Colors.redAccent,
              ),
            )
          : errorMessage != null
              ? Center(
                  child: Padding(
                    padding: const EdgeInsets.all(20),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const Icon(
                          Icons.error_outline,
                          color: Colors.redAccent,
                          size: 45,
                        ),
                        const SizedBox(height: 12),
                        const Text(
                          'Erreur de connexion à MySQL',
                          style: TextStyle(color: Colors.white),
                        ),
                        const SizedBox(height: 12),
                        Text(
                          errorMessage!,
                          textAlign: TextAlign.center,
                          style: const TextStyle(
                            color: Colors.white54,
                            fontSize: 12,
                          ),
                        ),
                        const SizedBox(height: 15),
                        ElevatedButton(
                          onPressed: () {
                            setState(() {
                              isLoading = true;
                              errorMessage = null;
                            });
                            loadItems();
                          },
                          child: const Text('Réessayer'),
                        ),
                      ],
                    ),
                  ),
                )
              : TabBarView(
                  controller: tabController,
                  children: statuses.map(buildTabContent).toList(),
                ),
    );
  }
}

// Données du formulaire Review
class ReviewData {
  final double rating;
  final String review;

  ReviewData({
    required this.rating,
    required this.review,
  });
}

// Fenêtre de saisie de la note et du commentaire
class ReviewDialog extends StatefulWidget {
  final double initialRating;
  final String initialReview;

  const ReviewDialog({
    super.key,
    required this.initialRating,
    required this.initialReview,
  });

  @override
  State<ReviewDialog> createState() => _ReviewDialogState();
}

class _ReviewDialogState extends State<ReviewDialog> {
  late double rating;
  late TextEditingController controller;

  @override
  void initState() {
    super.initState();

    rating = widget.initialRating.clamp(0.0, 10.0);

    controller = TextEditingController(
      text: widget.initialReview,
    );
  }

  @override
  void dispose() {
    controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      backgroundColor: const Color(0xFF252839),

      title: const Text(
        'Mon avis',
        style: TextStyle(color: Colors.white),
      ),

      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text(
              'Note sur 10',
              style: TextStyle(color: Colors.white70),
            ),

            Slider(
              value: rating,
              min: 0,
              max: 10,
              divisions: 20,
              label: rating.toStringAsFixed(1),
              activeColor: Colors.redAccent,
              onChanged: (value) {
                setState(() {
                  rating = value;
                });
              },
            ),

            Text(
              rating.toStringAsFixed(1),
              style: const TextStyle(
                color: Colors.amber,
                fontSize: 22,
                fontWeight: FontWeight.bold,
              ),
            ),

            const SizedBox(height: 15),

            TextField(
              controller: controller,
              maxLines: 4,
              style: const TextStyle(color: Colors.white),
              decoration: const InputDecoration(
                hintText: 'Écris ton avis...',
                hintStyle: TextStyle(color: Colors.white54),
                border: OutlineInputBorder(),
              ),
            ),
          ],
        ),
      ),

      actions: [
        TextButton(
          onPressed: () {
            Navigator.pop(context);
          },
          child: const Text('Annuler'),
        ),

        ElevatedButton(
          onPressed: () {
            Navigator.pop(
              context,
              ReviewData(
                rating: rating,
                review: controller.text.trim(),
              ),
            );
          },
          style: ElevatedButton.styleFrom(
            backgroundColor: Colors.redAccent,
          ),
          child: const Text(
            'Enregistrer',
            style: TextStyle(color: Colors.white),
          ),
        ),
      ],
    );
  }
}
