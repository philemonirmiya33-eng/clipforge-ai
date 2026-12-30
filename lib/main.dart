import 'dart:io';

import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:share_plus/share_plus.dart';
import 'package:video_player/video_player.dart';

void main() => runApp(const ClipForgeApp());

class ClipForgeApp extends StatelessWidget {
  const ClipForgeApp({super.key});

  @override
  Widget build(BuildContext context) => MaterialApp(
        title: 'ClipForge AI',
        debugShowCheckedModeBanner: false,
        theme: ThemeData(
          brightness: Brightness.dark,
          colorScheme: ColorScheme.fromSeed(
            seedColor: const Color(0xFF9B7BFF),
            brightness: Brightness.dark,
          ),
          scaffoldBackgroundColor: const Color(0xFF101018),
          useMaterial3: true,
        ),
        home: const EditorScreen(),
      );
}

class EditorScreen extends StatefulWidget {
  const EditorScreen({super.key});

  @override
  State<EditorScreen> createState() => _EditorScreenState();
}

class _EditorScreenState extends State<EditorScreen> {
  VideoPlayerController? _controller;
  String? _videoPath;
  String _description = '';
  String _hashtags = '#ClipForge #ShortVideo';
  double _clipStart = 0;
  double _clipEnd = 0;
  bool _busy = false;
  final _captionController = TextEditingController();
  final _descriptionController = TextEditingController();

  @override
  void dispose() {
    _controller?.dispose();
    _captionController.dispose();
    _descriptionController.dispose();
    super.dispose();
  }

  void _message(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message)),
    );
  }

  Future<void> _pickVideo() async {
    final result = await FilePicker.platform.pickFiles(
      type: FileType.video,
      allowMultiple: false,
    );
    final path = result?.files.single.path;
    if (path == null) return;

    final next = VideoPlayerController.file(File(path));
    setState(() => _busy = true);
    try {
      await next.initialize();
      await _controller?.dispose();
      if (!mounted) {
        await next.dispose();
        return;
      }
      setState(() {
        _controller = next;
        _videoPath = path;
        _clipStart = 0;
        _clipEnd = next.value.duration.inMilliseconds.toDouble();
        _busy = false;
      });
    } catch (error) {
      await next.dispose();
      if (!mounted) return;
      setState(() => _busy = false);
      _message('Could not open this video: $error');
    }
  }

  String _time(double milliseconds) {
    final duration = Duration(milliseconds: milliseconds.round());
    final minutes = duration.inMinutes.remainder(60).toString().padLeft(2, '0');
    final seconds = duration.inSeconds.remainder(60).toString().padLeft(2, '0');
    return '$minutes:$seconds';
  }

  void _draftSocialCopy() {
    final name = _videoPath == null
        ? 'your video'
        : _videoPath!.split(Platform.pathSeparator).last;
    setState(() {
      _description =
          'A highlight from $name. Watch the moment, save it, and share it.';
      _hashtags = '#ClipForge #Highlights #Shorts #ContentCreator';
      _descriptionController.text = _description;
    });
    _message('Starter social copy created. Connect an AI provider for generated results.');
  }

  Future<void> _shareSourceVideo() async {
    final path = _videoPath;
    if (path == null) {
      _message('Import a video first.');
      return;
    }
    await Share.shareXFiles([XFile(path)], text: _description);
  }

  @override
  Widget build(BuildContext context) {
    final controller = _controller;
    final duration = controller?.value.duration.inMilliseconds.toDouble() ?? 0;
    return Scaffold(
      appBar: AppBar(
        title: const Text('ClipForge AI'),
        actions: [
          IconButton(
            tooltip: 'Share source video',
            onPressed: _videoPath == null ? null : _shareSourceVideo,
            icon: const Icon(Icons.share_outlined),
          ),
        ],
      ),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(18),
          children: [
            Text('Create your next highlight',
                style: Theme.of(context).textTheme.headlineSmall),
            const SizedBox(height: 6),
            Text('Import, review, and prepare videos for social platforms.',
                style: Theme.of(context).textTheme.bodyMedium),
            const SizedBox(height: 18),
            AspectRatio(
              aspectRatio: 16 / 9,
              child: DecoratedBox(
                decoration: BoxDecoration(
                  color: const Color(0xFF242433),
                  borderRadius: BorderRadius.circular(18),
                ),
                child: controller != null && controller.value.isInitialized
                    ? ClipRRect(
                        borderRadius: BorderRadius.circular(18),
                        child: Stack(
                          alignment: Alignment.center,
                          children: [
                            VideoPlayer(controller),
                            IconButton.filled(
                              iconSize: 36,
                              onPressed: () => setState(() {
                                controller.value.isPlaying
                                    ? controller.pause()
                                    : controller.play();
                              }),
                              icon: Icon(controller.value.isPlaying
                                  ? Icons.pause
                                  : Icons.play_arrow),
                            ),
                          ],
                        ),
                      )
                    : Center(
                        child: _busy
                            ? const CircularProgressIndicator()
                            : const Column(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Icon(Icons.movie_creation_outlined, size: 42),
                                  SizedBox(height: 8),
                                  Text('Your video preview appears here'),
                                ],
                              ),
                      ),
              ),
            ),
            const SizedBox(height: 14),
            FilledButton.icon(
              onPressed: _busy ? null : _pickVideo,
              icon: const Icon(Icons.video_library_outlined),
              label: const Text('Import video'),
            ),
            if (controller != null && controller.value.isInitialized) ...[
              const SizedBox(height: 22),
              Text('Clip range', style: Theme.of(context).textTheme.titleLarge),
              const SizedBox(height: 8),
              Text('${_time(_clipStart)} – ${_time(_clipEnd)}'),
              RangeSlider(
                min: 0,
                max: duration > 0 ? duration : 1,
                values: RangeValues(
                  _clipStart.clamp(0, duration).toDouble(),
                  _clipEnd.clamp(0, duration).toDouble(),
                ),
                onChanged: (range) => setState(() {
                  _clipStart = range.start;
                  _clipEnd = range.end;
                }),
              ),
              Text(
                'Preview range selection only; file trimming/export is not yet connected.',
                style: Theme.of(context).textTheme.bodySmall,
              ),
            ],
            const SizedBox(height: 22),
            Text('Captions & social copy',
                style: Theme.of(context).textTheme.titleLarge),
            const SizedBox(height: 10),
            TextField(
              controller: _captionController,
              decoration: const InputDecoration(
                labelText: 'Caption / subtitle text',
                hintText: 'Type or paste your transcript here',
                border: OutlineInputBorder(),
              ),
              minLines: 2,
              maxLines: 4,
            ),
            const SizedBox(height: 12),
            OutlinedButton.icon(
              onPressed: _draftSocialCopy,
              icon: const Icon(Icons.auto_awesome),
              label: const Text('Draft description & hashtags'),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _descriptionController,
              readOnly: true,
              minLines: 2,
              maxLines: 4,
              decoration: const InputDecoration(
                labelText: 'Description draft',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 10),
            SelectableText(_hashtags),
            const SizedBox(height: 14),
            FilledButton.tonalIcon(
              onPressed: _videoPath == null ? null : _shareSourceVideo,
              icon: const Icon(Icons.ios_share),
              label: const Text('Share video'),
            ),
            const SizedBox(height: 20),
            const Text(
              'Automatic transcription, AI clip detection, rendered exports, and direct social publishing require service integrations. They are not active in this starter build.',
              style: TextStyle(color: Colors.white60, fontSize: 12),
            ),
          ],
        ),
      ),
    );
  }
}
