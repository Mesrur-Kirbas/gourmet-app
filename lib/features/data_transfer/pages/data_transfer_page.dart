import 'dart:convert';

import 'package:flutter/services.dart';
import 'package:file_selector/file_selector.dart';
import 'package:flutter_gourmet_app/core/database/gourmet_database.dart';
import 'package:flutter_gourmet_app/features/data_transfer/repositories/json_transfer_repository.dart';
import 'package:material_ui/material_ui.dart';

class DataTransferPage extends StatefulWidget {
  const DataTransferPage({super.key});
  @override
  State<DataTransferPage> createState() => _DataTransferPageState();
}

class _DataTransferPageState extends State<DataTransferPage> {
  final _controller = TextEditingController();
  late final JsonTransferRepository _repository;
  bool _busy = false;
  @override
  void initState() {
    super.initState();
    _repository = JsonTransferRepository(GourmetDatabase.instance);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<void> _export() async {
    setState(() => _busy = true);
    _controller.text = await _repository.exportJson();
    await Clipboard.setData(ClipboardData(text: _controller.text));
    if (mounted) {
      setState(() => _busy = false);
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('JSON panoya kopyalandı.')));
    }
  }

  Future<void> _paste() async {
    final data = await Clipboard.getData(Clipboard.kTextPlain);
    if (data?.text != null) {
      _controller.text = data!.text!;
    }
  }

  static const _jsonType = XTypeGroup(label: 'JSON', extensions: ['json']);

  Future<void> _openFile() async {
    setState(() => _busy = true);
    try {
      final file = await openFile(acceptedTypeGroups: const [_jsonType]);
      if (file != null) {
        final contents = await file.readAsString();
        if (mounted) _controller.text = contents;
      }
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('JSON dosyası açılamadı.')),
        );
      }
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _saveFile() async {
    setState(() => _busy = true);
    try {
      final json = await _repository.exportJson();
      final location = await getSaveLocation(
        acceptedTypeGroups: const [_jsonType],
        suggestedName: 'gourmet-export.json',
      );
      if (location != null) {
        await XFile.fromData(
          Uint8List.fromList(utf8.encode(json)),
          mimeType: 'application/json',
          name: 'gourmet-export.json',
        ).saveTo(location.path);
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('JSON dosyası kaydedildi.')),
          );
        }
      }
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('JSON dosyası kaydedilemedi.')),
        );
      }
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _import() async {
    setState(() => _busy = true);
    try {
      await _repository.importJson(_controller.text);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('JSON başarıyla içe aktarıldı.')),
        );
      }
    } on FormatException catch (error) {
      if (mounted) {
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text(error.message)));
      }
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('İçe aktarma başarısız; mevcut veriler korunuyor.'),
          ),
        );
      }
    }
    if (mounted) {
      setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('JSON aktarımı')),
    body: Padding(
      padding: const EdgeInsets.all(16),
      child: Column(
        children: [
          const Text(
            'JSON verisini dosyayla veya panoyla aktarabilirsin. İçe aktarmak için dosyayı aç veya içeriği alana yapıştır.',
          ),
          const SizedBox(height: 16),
          Expanded(
            child: TextField(
              controller: _controller,
              expands: true,
              maxLines: null,
              minLines: null,
              decoration: const InputDecoration(
                border: OutlineInputBorder(),
                hintText: 'JSON içeriği',
              ),
            ),
          ),
          const SizedBox(height: 12),
          Wrap(
            spacing: 8,
            children: [
              OutlinedButton.icon(
                onPressed: _busy ? null : _openFile,
                icon: const Icon(Icons.folder_open),
                label: const Text('Dosya aç'),
              ),
              FilledButton.icon(
                onPressed: _busy ? null : _saveFile,
                icon: const Icon(Icons.save_alt),
                label: const Text('Dosyaya aktar'),
              ),
              OutlinedButton.icon(
                onPressed: _busy ? null : _paste,
                icon: const Icon(Icons.content_paste),
                label: const Text('Panodan yapıştır'),
              ),
              FilledButton.icon(
                onPressed: _busy ? null : _export,
                icon: const Icon(Icons.ios_share),
                label: const Text('Dışa aktar'),
              ),
              FilledButton.icon(
                onPressed: _busy ? null : _import,
                icon: const Icon(Icons.download),
                label: const Text('İçe aktar'),
              ),
            ],
          ),
        ],
      ),
    ),
  );
}
