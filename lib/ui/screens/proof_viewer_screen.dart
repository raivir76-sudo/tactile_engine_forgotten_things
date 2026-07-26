import 'dart:typed_data';

import 'package:camera/camera.dart';
import 'package:flutter/material.dart';
import 'package:video_player/video_player.dart';
import 'package:tactile_engine_forgotten_things/models/app_enums.dart';
import 'package:tactile_engine_forgotten_things/models/proof_entry.dart';

class ProofViewerScreen extends StatefulWidget {
  const ProofViewerScreen({
    super.key,
    required this.proof,
  });

  final ProofEntry proof;

  @override
  State<ProofViewerScreen> createState() => _ProofViewerScreenState();
}

class _ProofViewerScreenState extends State<ProofViewerScreen> {
  VideoPlayerController? _videoController;
  Future<void>? _videoInit;
  Future<Uint8List>? _imageData;

  @override
  void initState() {
    super.initState();

    if (widget.proof.type == ProofType.video) {
      final Uri uri = _bestUri(widget.proof.filePath);
      _videoController = VideoPlayerController.contentUri(uri);
      _videoInit = _videoController!.initialize();
    } else {
      _imageData = XFile(widget.proof.filePath).readAsBytes();
    }
  }

  Uri _bestUri(String path) {
    final Uri? parsed = Uri.tryParse(path);
    if (parsed != null && parsed.scheme.isNotEmpty) {
      return parsed;
    }
    return Uri.file(path);
  }

  @override
  void dispose() {
    _videoController?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.proof.type == ProofType.video ? 'Video Proof' : 'Photo Proof'),
      ),
      body: Center(
        child: widget.proof.type == ProofType.video
            ? FutureBuilder<void>(
                future: _videoInit,
                builder: (BuildContext context, AsyncSnapshot<void> snapshot) {
                  if (snapshot.connectionState != ConnectionState.done) {
                    return const CircularProgressIndicator();
                  }

                  if (_videoController == null) {
                    return const Text('Unable to play video.');
                  }

                  return Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: <Widget>[
                      AspectRatio(
                        aspectRatio: _videoController!.value.aspectRatio,
                        child: VideoPlayer(_videoController!),
                      ),
                      const SizedBox(height: 16),
                      FilledButton.icon(
                        onPressed: () {
                          if (_videoController!.value.isPlaying) {
                            _videoController!.pause();
                          } else {
                            _videoController!.play();
                          }
                          setState(() {});
                        },
                        icon: Icon(
                          _videoController!.value.isPlaying
                              ? Icons.pause
                              : Icons.play_arrow,
                        ),
                        label: Text(
                          _videoController!.value.isPlaying ? 'Pause' : 'Play',
                        ),
                      ),
                    ],
                  );
                },
              )
            : FutureBuilder<Uint8List>(
                future: _imageData,
                builder:
                    (BuildContext context, AsyncSnapshot<Uint8List> snapshot) {
                  if (snapshot.connectionState != ConnectionState.done) {
                    return const CircularProgressIndicator();
                  }
                  if (snapshot.hasError || snapshot.data == null) {
                    return const Text('Unable to load image.');
                  }
                  return InteractiveViewer(
                    child: Image.memory(snapshot.data!),
                  );
                },
              ),
      ),
    );
  }
}
