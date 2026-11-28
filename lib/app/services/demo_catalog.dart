import '../models/movie.dart';

/// Local fixtures only. Metadata and TMDB ratings are sample values, not live data.
abstract final class DemoCatalog {
  static const movies = [
    Movie(
      id: 157336,
      title: 'Interstellar',
      year: 2014,
      genres: 'Sci-Fi, Drama',
      duration: 169,
      tmdbRating: 8.4,
      popularity: 80,
      synopsis:
          'As Earth becomes uninhabitable, a former pilot joins a space mission to find a new home for humanity.',
    ),
    Movie(
      id: 496243,
      title: 'Parasite',
      year: 2019,
      genres: 'Drama, Thriller',
      duration: 132,
      tmdbRating: 8.5,
      popularity: 70,
      synopsis:
          'The Kim family sees a chance to change their lives when their son starts working for the wealthy Park family.',
    ),
    Movie(
      id: 244786,
      title: 'Whiplash',
      year: 2014,
      genres: 'Drama, Music',
      duration: 107,
      tmdbRating: 8.4,
      popularity: 65,
      synopsis:
          'An ambitious young drummer joins an elite jazz ensemble under a demanding instructor.',
    ),
    Movie(
      id: 569094,
      title: 'Spider-Man: Across the Spider-Verse',
      year: 2023,
      genres: 'Animation, Action',
      duration: 140,
      tmdbRating: 8.4,
      popularity: 99,
      synopsis:
          'Miles Morales reunites with Gwen Stacy and travels across the multiverse, where he must find his own path.',
    ),
    Movie(
      id: 872585,
      title: 'Oppenheimer',
      year: 2023,
      genres: 'Drama, History',
      duration: 180,
      tmdbRating: 8.1,
      popularity: 95,
      synopsis:
          'The story of physicist J. Robert Oppenheimer and the moral consequences of developing the atomic bomb.',
    ),
    Movie(
      id: 693134,
      title: 'Dune: Part Two',
      year: 2024,
      genres: 'Sci-Fi, Adventure',
      duration: 167,
      tmdbRating: 8.2,
      popularity: 92,
      synopsis:
          'Paul Atreides joins Chani and the Fremen on Arrakis, facing a choice between love and the fate of the universe.',
    ),
    Movie(
      id: 666277,
      title: 'Past Lives',
      year: 2023,
      genres: 'Drama, Romance',
      duration: 106,
      tmdbRating: 7.8,
      popularity: 60,
      synopsis:
          'Two childhood friends reunite years after being separated, reflecting on love, choices and the lives they could have lived.',
    ),
  ];
}
