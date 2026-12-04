package com.cinetrack.backend.repository;

import com.cinetrack.backend.entity.WatchlistItem;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.stereotype.Repository;

import java.util.List;
import java.util.Optional;

@Repository
public interface WatchlistRepository extends JpaRepository<WatchlistItem, Long> {

    List<WatchlistItem> findByUserId(String userId);

    List<WatchlistItem> findByUserIdAndStatus(String userId, String status);

    Optional<WatchlistItem> findByUserIdAndTmdbIdAndMediaType(
            String userId,
            Long tmdbId,
            String mediaType
    );

    void deleteByUserIdAndTmdbIdAndMediaType(
            String userId,
            Long tmdbId,
            String mediaType
    );
}
