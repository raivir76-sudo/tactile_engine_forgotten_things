import 'package:camera/camera.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:tactile_engine_forgotten_things/models/app_enums.dart';
import 'package:tactile_engine_forgotten_things/providers/app_provider.dart';
import 'package:tactile_engine_forgotten_things/services/capture_service.dart';

class CaptureProofScreen extends StatefulWidget {
  const CaptureProofScreen({
    super.key,
    required this.routineId,
    required this.itemId,
  });

  final String routineId;
  final String itemId;

  @override
  State<CaptureProofScreen> createState() => _CaptureProofScreenState();
}

class _CaptureProofScreenState extends State<CaptureProofScreen> {
  final CaptureService _captureService = CaptureService();

  CameraController? _controller;
  bool _loading = true;
  bool _isRecording = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    _initializeCamera();
  }

  Future<void> _initializeCamera() async {
    try {
      final CameraController controller = await _captureService.createController();
      if (!mounted) {
        await controller.dispose();
        return;
      }
      setState(() {
        _controller = controller;
        _loading = false;
      });
    } catch (e) {
      setState(() {
        _error = 'Camera unavailable: $e';
        _loading = false;
      });
    }
  }

  Future<void> _capturePhoto() async {
    final CameraController? controller = _controller;
    if (controller == null || !controller.value.isInitialized) {
      return;
    }

    final String path = await _captureService.capturePhoto(controller);
    await context.read<AppProvider>().attachProof(
          routineId: widget.routineId,
          itemId: widget.itemId,
          filePath: path,
          type: ProofType.image,
        );

    if (!mounted) {
      return;
    }
    Navigator.of(context).pop();
  }

  Future<void> _toggleRecording() async {
    final CameraController? controller = _controller;
    if (controller == null || !controller.value.isInitialized) {
      return;
    }

    if (_isRecording) {
      final String path = await _captureService.stopRecording(controller);
      await context.read<AppProvider>().attachProof(
            routineId: widget.routineId,
            itemId: widget.itemId,
            filePath: path,
            type: ProofType.video,
          );

      if (!mounted) {
        return;
      }

      setState(() {
        _isRecording = false;
      });
      Navigator.of(context).pop();
      return;
    }

    await _captureService.startRecording(controller);
    setState(() {
      _isRecording = true;
    });
  }

  @override
  void dispose() {
    _controller?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Capture Proof')),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : _error != null
              ? Center(child: Text(_error!))
              : Stack(
                  children: <Widget>[
                    Positioned.fill(child: CameraPreview(_controller!)),
                    Positioned(
                      left: 16,
                      right: 16,
                      bottom: 24,
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                        children: <Widget>[
                          FloatingActionButton(
                            heroTag: 'photo_btn',
                            onPressed: _isRecording ? null : _capturePhoto,
                            child: const Icon(Icons.photo_camera_outlined),
                          ),
                          FloatingActionButton(
                            heroTag: 'video_btn',
                            onPressed: _toggleRecording,
                            backgroundColor: _isRecording
                                ? Theme.of(context).colorScheme.error
                                : Theme.of(context).colorScheme.primary,
                            child: Icon(
                              _isRecording
                                  ? Icons.stop_circle_outlined
                                  : Icons.videocam_outlined,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
    );
  }
}
