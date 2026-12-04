package com.cinetrack.backend.repository;

import com.cinetrack.backend.entity.Movie;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.stereotype.Repository;

import java.util.Optional;
import java.util.List;

@Repository
public interface MovieRepository extends JpaRepository<Movie, Long> {

    Optional<Movie> findByTmdbId(Long tmdbId);

    List<Movie> findByMediaType(String mediaType);

    List<Movie> findByTitleContainingIgnoreCase(String title);
}
