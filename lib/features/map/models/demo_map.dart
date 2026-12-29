import 'package:flutter_gourmet_app/core/data_structures/min_heap.dart';

class MapNode {
  const MapNode({
    required this.id,
    required this.name,
    required this.x,
    required this.y,
    this.isVenue = false,
  });
  final String id;
  final String name;
  final double x;
  final double y;
  final bool isVenue;
}

class RoadEdge {
  const RoadEdge(this.to, this.minutes);
  final String to;
  final int minutes;
}

class RouteResult {
  const RouteResult({required this.nodeIds, required this.minutes});
  final List<String> nodeIds;
  final int minutes;
}

class DemoNeighborhoodGraph {
  DemoNeighborhoodGraph._();

  static const nodes = [
    MapNode(id: 'a', name: 'Meydan', x: .08, y: .52),
    MapNode(id: 'b', name: 'Park Girişi', x: .18, y: .28),
    MapNode(id: 'c', name: 'Kütüphane', x: .22, y: .72),
    MapNode(id: 'd', name: 'Çarşı', x: .32, y: .48),
    MapNode(id: 'e', name: 'İskele', x: .38, y: .16),
    MapNode(id: 'f', name: 'Fırın', x: .42, y: .78, isVenue: true),
    MapNode(id: 'g', name: 'Ara Sokak', x: .49, y: .39),
    MapNode(id: 'h', name: 'Köşe', x: .55, y: .62),
    MapNode(id: 'i', name: 'Sahil', x: .61, y: .18),
    MapNode(id: 'j', name: 'Kahve Evi', x: .68, y: .45, isVenue: true),
    MapNode(id: 'k', name: 'Pazar', x: .73, y: .73),
    MapNode(id: 'l', name: 'Pizza Durağı', x: .82, y: .25, isVenue: true),
    MapNode(id: 'm', name: 'Yokuş', x: .88, y: .56),
    MapNode(id: 'n', name: 'Tatlıcı', x: .90, y: .82, isVenue: true),
    MapNode(id: 'o', name: 'Otobüs', x: .98, y: .42),
  ];

  static final adjacency = <String, List<RoadEdge>>{};
  static bool _ready = false;
  static void _addRoad(String first, String second, int minutes) {
    adjacency.putIfAbsent(first, () => []).add(RoadEdge(second, minutes));
    adjacency.putIfAbsent(second, () => []).add(RoadEdge(first, minutes));
  }

  static void _ensureGraph() {
    if (_ready) return;
    _ready = true;
    _addRoad('a', 'b', 3);
    _addRoad('a', 'c', 3);
    _addRoad('a', 'd', 4);
    _addRoad('b', 'e', 4);
    _addRoad('b', 'd', 3);
    _addRoad('c', 'd', 3);
    _addRoad('c', 'f', 4);
    _addRoad('d', 'g', 3);
    _addRoad('e', 'i', 5);
    _addRoad('f', 'h', 4);
    _addRoad('g', 'h', 3);
    _addRoad('g', 'i', 4);
    _addRoad('g', 'j', 4);
    _addRoad('h', 'j', 3);
    _addRoad('h', 'k', 3);
    _addRoad('i', 'j', 3);
    _addRoad('i', 'l', 4);
    _addRoad('j', 'l', 3);
    _addRoad('j', 'm', 4);
    _addRoad('k', 'm', 3);
    _addRoad('k', 'n', 4);
    _addRoad('l', 'o', 3);
    _addRoad('m', 'o', 3);
    _addRoad('m', 'n', 3);
    _addRoad('n', 'o', 4);
  }

  static RouteResult? shortestRoute(String start, String target) {
    _ensureGraph();
    final distances = <String, int>{for (final node in nodes) node.id: 1 << 30};
    final previous = <String, String>{};
    distances[start] = 0;
    final heap = MinHeap<_QueueEntry>((a, b) => a.minutes.compareTo(b.minutes))
      ..add(_QueueEntry(start, 0));
    while (!heap.isEmpty) {
      final current = heap.removeMin();
      if (current.minutes != distances[current.nodeId]) continue;
      if (current.nodeId == target) break;
      for (final edge in adjacency[current.nodeId] ?? const <RoadEdge>[]) {
        final candidate = current.minutes + edge.minutes;
        if (candidate < distances[edge.to]!) {
          distances[edge.to] = candidate;
          previous[edge.to] = current.nodeId;
          heap.add(_QueueEntry(edge.to, candidate));
        }
      }
    }
    if (distances[target] == 1 << 30) return null;
    final path = <String>[target];
    while (path.last != start) {
      path.add(previous[path.last]!);
    }
    return RouteResult(
      nodeIds: path.reversed.toList(),
      minutes: distances[target]!,
    );
  }
}

class _QueueEntry {
  const _QueueEntry(this.nodeId, this.minutes);
  final String nodeId;
  final int minutes;
}
