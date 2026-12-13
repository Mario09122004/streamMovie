import 'package:flutter_test/flutter_test.dart';
import 'package:movies_app/core/format.dart';
import 'package:movies_app/models/movie_model.dart';

void main() {
  test('las fechas usan dd/mm/aaaa', () {
    expect(formatDate(DateTime(2026, 3, 5)), '05/03/2026');
  });

  test('un reestreno con fecha antigua no la anuncia como próximo estreno', () {
    final movie = MovieModel.fromJson({'id': 1, 'status': 'upcoming', 'releaseDate': '1979-04-12'});
    expect(movie.heroBadgeLabel, 'PRÓXIMO ESTRENO');
  });
}
