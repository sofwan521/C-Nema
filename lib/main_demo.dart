import 'package:flutter/material.dart';
import 'app/app.dart';
import 'app/repositories/demo_movie_repository.dart';

void main() =>
    runApp(CNemaApp(portfolioDemo: true, repository: DemoMovieRepository()));
