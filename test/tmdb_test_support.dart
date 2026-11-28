import 'dart:convert';
import 'package:http/http.dart' as http;

Map<String, dynamic> movieJson(
  int id, {
  String? title,
  String overview = 'Sinopsis film.',
}) => {
  'id': id,
  'title': title ?? 'Film $id',
  'original_title': 'Original $id',
  'release_date': '2024-06-12',
  'overview': overview,
  'poster_path': '/poster.jpg',
  'runtime': 120,
  'genres': [
    {'id': 18, 'name': 'Drama'},
  ],
  'vote_average': 8.25,
  'popularity': 10.5,
};
Map<String, dynamic> pageJson(List<int> ids, {int page = 1, int total = 1}) => {
  'page': page,
  'total_pages': total,
  'results': ids.map((id) => movieJson(id)).toList(),
};
const imageJson = {
  'images': {
    'secure_base_url': 'https://image.tmdb.org/t/p/',
    'poster_sizes': ['w92', 'w342', 'w500', 'original'],
  },
};
http.Response jsonResponse(Object value, {int status = 200}) => http.Response(
  jsonEncode(value),
  status,
  headers: {'content-type': 'application/json; charset=utf-8'},
);
