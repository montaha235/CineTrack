package com.cinetrack.backend.controller;

import com.cinetrack.backend.entity.Movie;
import com.cinetrack.backend.repository.MovieRepository;

import org.springframework.http.ResponseEntity;
import org.springframework.web.bind.annotation.*;

import java.util.List;

@RestController
@RequestMapping("/api/movies")
@CrossOrigin(origins = "*")
public class MovieController {

    private final MovieRepository movieRepository;

    public MovieController(MovieRepository movieRepository) {
        this.movieRepository = movieRepository;
    }

    // Get all movies and series
    @GetMapping
    public List<Movie> getAllMovies() {
        return movieRepository.findAll();
    }

    // Get movie by ID
    @GetMapping("/{id}")
    public ResponseEntity<Movie> getMovieById(@PathVariable Long id) {
        return movieRepository.findById(id)
                .map(ResponseEntity::ok)
                .orElse(ResponseEntity.notFound().build());
    }

    // Add a movie or series
    @PostMapping
    public ResponseEntity<Movie> addMovie(@RequestBody Movie movie) {
        Movie savedMovie = movieRepository.save(movie);
        return ResponseEntity.ok(savedMovie);
    }

    // Update movie
    @PutMapping("/{id}")
    public ResponseEntity<Movie> updateMovie(
            @PathVariable Long id,
            @RequestBody Movie movieDetails) {

        return movieRepository.findById(id)
                .map(movie -> {
                    movie.setTmdbId(movieDetails.getTmdbId());
                    movie.setTitle(movieDetails.getTitle());
                    movie.setMediaType(movieDetails.getMediaType());
                    movie.setOverview(movieDetails.getOverview());
                    movie.setPosterPath(movieDetails.getPosterPath());
                    movie.setBackdropPath(movieDetails.getBackdropPath());
                    movie.setReleaseDate(movieDetails.getReleaseDate());
                    movie.setVoteAverage(movieDetails.getVoteAverage());

                    return ResponseEntity.ok(movieRepository.save(movie));
                })
                .orElse(ResponseEntity.notFound().build());
    }

    // Delete movie
    @DeleteMapping("/{id}")
    public ResponseEntity<Void> deleteMovie(@PathVariable Long id) {
        if (!movieRepository.existsById(id)) {
            return ResponseEntity.notFound().build();
        }

        movieRepository.deleteById(id);
        return ResponseEntity.noContent().build();
    }

    // Search by title
    @GetMapping("/search")
    public List<Movie> searchMovies(@RequestParam String title) {
        return movieRepository.findByTitleContainingIgnoreCase(title);
    }

    // Filter by media type
    @GetMapping("/type/{mediaType}")
    public List<Movie> getMoviesByType(@PathVariable String mediaType) {
        return movieRepository.findByMediaType(mediaType);
    }
}
