package com.cinetrack.backend.controller;

import com.cinetrack.backend.entity.WatchlistItem;
import com.cinetrack.backend.repository.WatchlistRepository;

import org.springframework.http.ResponseEntity;
import org.springframework.security.core.Authentication;
import org.springframework.web.bind.annotation.*;

import java.util.List;

@RestController
@CrossOrigin(origins = "*")
public class WatchlistController {

    private final WatchlistRepository repository;

    public WatchlistController(WatchlistRepository repository) {
        this.repository = repository;
    }

    // GET /api/films ou /api/watchlist
    // GET avec filtre ?statut=avoir|encours|vu
    @GetMapping({"/api/films", "/api/watchlist"})
    public List<WatchlistItem> getWatchlist(
            @RequestParam(required = false) String statut,
            Authentication authentication) {

        String userId = authentication.getName();

        if (statut != null && !statut.isBlank()) {
            return repository.findByUserIdAndStatus(userId, statut);
        }

        return repository.findByUserId(userId);
    }

    // Ancienne route conservée pour Flutter
    @GetMapping("/api/watchlist/status/{status}")
    public List<WatchlistItem> getByStatus(
            @PathVariable String status,
            Authentication authentication) {

        return repository.findByUserIdAndStatus(
                authentication.getName(), status);
    }

    // POST /api/films ou /api/watchlist
    @PostMapping({"/api/films", "/api/watchlist"})
    public ResponseEntity<?> addToWatchlist(
            @RequestBody WatchlistItem item,
            Authentication authentication) {

        if (item.getTmdbId() == null
                || item.getTitle() == null
                || item.getMediaType() == null) {

            return ResponseEntity.badRequest()
                    .body("Informations du film manquantes");
        }

        String userId = authentication.getName();
        item.setUserId(userId);

        if (item.getStatus() == null || item.getStatus().isBlank()) {
            item.setStatus("avoir");
        }

        var existing = repository.findByUserIdAndTmdbIdAndMediaType(
                userId, item.getTmdbId(), item.getMediaType());

        if (existing.isPresent()) {
            return ResponseEntity.ok(existing.get());
        }

        return ResponseEntity.ok(repository.save(item));
    }

    // PUT /api/films/{id} ou /api/watchlist/{id}
    @PutMapping({"/api/films/{id}", "/api/watchlist/{id}"})
    public ResponseEntity<WatchlistItem> updateWatchlistItem(
            @PathVariable Long id,
            @RequestBody WatchlistItem details,
            Authentication authentication) {

        String userId = authentication.getName();

        return repository.findById(id)
                .filter(item -> userId.equals(item.getUserId()))
                .map(item -> {
                    if (details.getStatus() != null) {
                        item.setStatus(details.getStatus());
                    }
                    if (details.getUserRating() != null) {
                        item.setUserRating(details.getUserRating());
                    }
                    if (details.getReview() != null) {
                        item.setReview(details.getReview());
                    }
                    return ResponseEntity.ok(repository.save(item));
                })
                .orElse(ResponseEntity.notFound().build());
    }

    // DELETE /api/films/{id} ou /api/watchlist/{id}
    @DeleteMapping({"/api/films/{id}", "/api/watchlist/{id}"})
    public ResponseEntity<Void> deleteWatchlistItem(
            @PathVariable Long id,
            Authentication authentication) {

        String userId = authentication.getName();

        var item = repository.findById(id)
                .filter(w -> userId.equals(w.getUserId()));

        if (item.isEmpty()) {
            return ResponseEntity.notFound().build();
        }

        repository.delete(item.get());
        return ResponseEntity.noContent().build();
    }
}
