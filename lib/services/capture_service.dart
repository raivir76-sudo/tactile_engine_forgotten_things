import 'package:camera/camera.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

class CaptureService {
  List<CameraDescription>? _cameras;

  Future<List<CameraDescription>> getCameras() async {
    _cameras ??= await availableCameras();
    return _cameras!;
  }

  Future<CameraController> createController() async {
    final List<CameraDescription> cameras = await getCameras();
    final CameraDescription camera = cameras.first;
    final CameraController controller = CameraController(
      camera,
      ResolutionPreset.medium,
      enableAudio: true,
      imageFormatGroup: ImageFormatGroup.jpeg,
    );
    await controller.initialize();
    return controller;
  }

  Future<String> nextFilePath(String extension) async {
    final String rootPath = (await getApplicationDocumentsDirectory()).path;

    final String name =
        '${DateTime.now().millisecondsSinceEpoch}.${extension.replaceAll('.', '')}';
    return p.join(rootPath, name);
  }

  Future<String> capturePhoto(CameraController controller) async {
    final XFile file = await controller.takePicture();
    final String targetPath = await nextFilePath('jpg');
    await file.saveTo(targetPath);
    return targetPath;
  }

  Future<void> startRecording(CameraController controller) async {
    await controller.prepareForVideoRecording();
    await controller.startVideoRecording();
  }

  Future<String> stopRecording(CameraController controller) async {
    final XFile file = await controller.stopVideoRecording();
    final String targetPath = await nextFilePath('mp4');
    await file.saveTo(targetPath);
    return targetPath;
  }
}
