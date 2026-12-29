import 'package:flutter_gourmet_app/features/map/models/demo_map.dart';
import 'package:flutter_gourmet_app/features/map/widgets/neighborhood_map_painter.dart';
import 'package:material_ui/material_ui.dart';

class MapPage extends StatefulWidget {
  const MapPage({super.key});
  @override
  State<MapPage> createState() => _MapPageState();
}

class _MapPageState extends State<MapPage> {
  final venues = DemoNeighborhoodGraph.nodes
      .where((node) => node.isVenue)
      .toList();
  String _start = 'a';
  String _target = 'j';
  RouteResult? get _route =>
      DemoNeighborhoodGraph.shortestRoute(_start, _target);
  MapNode _node(String id) =>
      DemoNeighborhoodGraph.nodes.firstWhere((node) => node.id == id);

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Gastronomi haritası')),
    body: ListView(
      padding: const EdgeInsets.all(16),
      children: [
        const Card(
          child: Padding(
            padding: EdgeInsets.all(12),
            child: Text(
              'Demo yol ağıdır: gerçek GPS, konum veya navigasyon verisi kullanılmaz. Maliyetler yaklaşık yürüyüş dakikası simülasyonudur.',
            ),
          ),
        ),
        const SizedBox(height: 12),
        SizedBox(
          height: 310,
          child: CustomPaint(
            painter: NeighborhoodMapPainter(_route),
            child: const SizedBox.expand(),
          ),
        ),
        const SizedBox(height: 16),
        DropdownButtonFormField<String>(
          initialValue: _start,
          decoration: const InputDecoration(
            labelText: 'Başlangıç düğümü',
            border: OutlineInputBorder(),
          ),
          items: DemoNeighborhoodGraph.nodes
              .map(
                (node) =>
                    DropdownMenuItem(value: node.id, child: Text(node.name)),
              )
              .toList(),
          onChanged: (value) {
            if (value != null) {
              setState(() => _start = value);
            }
          },
        ),
        const SizedBox(height: 12),
        DropdownButtonFormField<String>(
          initialValue: _target,
          decoration: const InputDecoration(
            labelText: 'Hedef demo mekan',
            border: OutlineInputBorder(),
          ),
          items: venues
              .map(
                (node) =>
                    DropdownMenuItem(value: node.id, child: Text(node.name)),
              )
              .toList(),
          onChanged: (value) {
            if (value != null) {
              setState(() => _target = value);
            }
          },
        ),
        const SizedBox(height: 18),
        Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Text(
              _route == null
                  ? 'Rota bulunamadı.'
                  : '${_node(_start).name} → ${_node(_target).name}\nEn kısa yol: ${_route!.minutes} dakika\n${_route!.nodeIds.map((id) => _node(id).name).join(' → ')}',
              style: Theme.of(context).textTheme.titleMedium,
            ),
          ),
        ),
      ],
    ),
  );
}
