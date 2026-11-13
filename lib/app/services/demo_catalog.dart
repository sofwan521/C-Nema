import '../models/movie.dart';

/// Local fixtures only. Metadata and TMDB ratings are sample values, not live data.
abstract final class DemoCatalog {
  static const movies = [
    Movie(
      id: 1,
      title: 'Interstellar',
      year: 2014,
      genres: 'Sci-Fi, Drama',
      duration: 169,
      tmdbRating: 8.4,
      popularity: 80,
      synopsis:
          'Ketika bumi semakin sulit dihuni, seorang mantan pilot bergabung dengan tim penjelajah antariksa untuk mencari rumah baru bagi umat manusia. Perjalanan itu menguji batas waktu, harapan, dan ikatannya dengan keluarga.',
    ),
    Movie(
      id: 2,
      title: 'Parasite',
      year: 2019,
      genres: 'Drama, Thriller',
      duration: 132,
      tmdbRating: 8.5,
      popularity: 70,
      synopsis:
          'Keluarga Kim melihat kesempatan mengubah nasib ketika putra mereka bekerja di rumah keluarga Park. Kedua keluarga semakin dekat, hingga sebuah rahasia mengubah segalanya.',
    ),
    Movie(
      id: 3,
      title: 'Whiplash',
      year: 2014,
      genres: 'Drama, Musik',
      duration: 107,
      tmdbRating: 8.4,
      popularity: 65,
      synopsis:
          'Seorang drummer muda yang ambisius masuk ke kelompok jazz bergengsi. Di bawah arahan seorang pengajar yang keras, ia menghadapi pilihan sulit tentang ambisi dan batas kemampuannya.',
    ),
    Movie(
      id: 4,
      title: 'Spider-Man: Across the Spider-Verse',
      year: 2023,
      genres: 'Animasi, Aksi',
      duration: 140,
      tmdbRating: 8.4,
      popularity: 99,
      synopsis:
          'Miles Morales bertemu kembali dengan Gwen Stacy dan menjelajahi multiverse. Saat para Spider-Man berbeda pendapat tentang cara menghadapi ancaman, Miles harus menentukan jalannya sendiri.',
    ),
    Movie(
      id: 5,
      title: 'Oppenheimer',
      year: 2023,
      genres: 'Drama, Sejarah',
      duration: 180,
      tmdbRating: 8.1,
      popularity: 95,
      synopsis:
          'Kisah fisikawan J. Robert Oppenheimer dalam pengembangan bom atom dan pergulatan moral yang mengikuti pencapaian ilmiah tersebut.',
    ),
    Movie(
      id: 6,
      title: 'Dune: Part Two',
      year: 2024,
      genres: 'Sci-Fi, Petualangan',
      duration: 167,
      tmdbRating: 8.2,
      popularity: 92,
      synopsis:
          'Paul Atreides bergabung dengan Chani dan kaum Fremen di Arrakis. Ia harus memilih antara cinta dan takdir yang dapat menentukan masa depan semesta.',
    ),
    Movie(
      id: 7,
      title: 'Past Lives',
      year: 2023,
      genres: 'Drama, Romantis',
      duration: 106,
      tmdbRating: 7.8,
      popularity: 60,
      synopsis:
          'Dua sahabat masa kecil yang terpisah karena perpindahan keluarga bertemu kembali bertahun-tahun kemudian. Mereka merenungkan cinta, pilihan, dan kehidupan yang mungkin mereka jalani.',
    ),
  ];
}
