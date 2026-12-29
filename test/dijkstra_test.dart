import 'package:flutter_gourmet_app/features/map/models/demo_map.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('Dijkstra finds a route in the weighted demo graph', () {
    final route = DemoNeighborhoodGraph.shortestRoute('a', 'n');
    expect(route, isNotNull);
    expect(route!.nodeIds.first, 'a');
    expect(route.nodeIds.last, 'n');
    expect(route.minutes, greaterThan(0));
  });
}
