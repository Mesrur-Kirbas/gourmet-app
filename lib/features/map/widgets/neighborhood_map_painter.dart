import 'package:flutter_gourmet_app/features/map/models/demo_map.dart';
import 'package:material_ui/material_ui.dart';

class NeighborhoodMapPainter extends CustomPainter {
  const NeighborhoodMapPainter(this.route);
  final RouteResult? route;

  @override
  void paint(Canvas canvas, Size size) {
    final byId = {
      for (final node in DemoNeighborhoodGraph.nodes) node.id: node,
    };
    final road = Paint()
      ..color = const Color(0xFFCFD8DC)
      ..strokeWidth = 3;
    final highlighted = Paint()
      ..color = const Color(0xFFC81D3C)
      ..strokeWidth = 6
      ..strokeCap = StrokeCap.round;
    final paintedRoads = <String>{};
    for (final entry in DemoNeighborhoodGraph.adjacency.entries) {
      for (final edge in entry.value) {
        final key = entry.key.compareTo(edge.to) <= 0
            ? '${entry.key}-${edge.to}'
            : '${edge.to}-${entry.key}';
        if (!paintedRoads.add(key)) continue;
        final from = byId[entry.key]!;
        final to = byId[edge.to]!;
        canvas.drawLine(_point(from, size), _point(to, size), road);
      }
    }
    final path = route?.nodeIds ?? const <String>[];
    for (var index = 0; index + 1 < path.length; index++) {
      canvas.drawLine(
        _point(byId[path[index]]!, size),
        _point(byId[path[index + 1]]!, size),
        highlighted,
      );
    }
    for (final node in DemoNeighborhoodGraph.nodes) {
      final isPath = path.contains(node.id);
      final paint = Paint()
        ..color = isPath
            ? const Color(0xFFC81D3C)
            : node.isVenue
            ? const Color(0xFFF59E0B)
            : const Color(0xFF455A64);
      canvas.drawCircle(_point(node, size), node.isVenue ? 9 : 6, paint);
    }
  }

  Offset _point(MapNode node, Size size) =>
      Offset(node.x * size.width, node.y * size.height);
  @override
  bool shouldRepaint(NeighborhoodMapPainter oldDelegate) =>
      oldDelegate.route != route;
}
