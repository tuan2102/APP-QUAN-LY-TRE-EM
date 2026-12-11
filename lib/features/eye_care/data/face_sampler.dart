import 'dart:async';
import 'dart:io' show Platform;

import 'package:camera/camera.dart';
import 'package:flutter/foundation.dart';
import 'package:google_mlkit_face_detection/google_mlkit_face_detection.dart';
import 'package:material_ui/material_ui.dart' show Size;
import 'package:permission_handler/permission_handler.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../domain/eye_guard_logic.dart';

part 'face_sampler.g.dart';

/// Lý do không đo được.
enum SampleError { noCamera, permissionDenied, cameraBusy, unsupported }

class SampleResult {
  const SampleResult.face(FaceSample this.sample) : error = null;

  const SampleResult.noFace() : sample = null, error = null;

  const SampleResult.failed(SampleError this.error) : sample = null;

  final FaceSample? sample;
  final SampleError? error;
}

/// Mở camera trước (ResolutionPreset.low), lấy 1 khung hình, chạy ML Kit Face Detection
/// NGAY TRÊN MÁY rồi đóng camera. Không lưu, không gửi ảnh - chỉ trả về con số.
class FaceSampler {
  FaceSampler();

  FaceDetector? _detector;
  CameraDescription? _front;
  bool _busy = false;

  bool get isSupported => !kIsWeb && Platform.isAndroid;

  FaceDetector get _faceDetector => _detector ??= FaceDetector(
    options: FaceDetectorOptions(
      enableClassification: true, // xác suất mở mắt
      performanceMode: FaceDetectorMode.fast,
      minFaceSize: 0.1,
    ),
  );

  Future<bool> hasPermission() async => isSupported && await Permission.camera.isGranted;

  Future<bool> requestPermission() async {
    if (!isSupported) return false;
    final status = await Permission.camera.request();
    return status.isGranted;
  }

  Future<CameraDescription?> _frontCamera() async {
    if (_front != null) return _front;
    final cameras = await availableCameras();
    if (cameras.isEmpty) return null;
    return _front = cameras.firstWhere(
      (c) => c.lensDirection == CameraLensDirection.front,
      orElse: () => cameras.first,
    );
  }

  /// Đo [frames] khung hình liên tiếp (bỏ vài khung đầu cho camera kịp chỉnh sáng)
  /// rồi lấy trung vị để bớt nhiễu.
  Future<SampleResult> sample({int frames = 1}) async {
    if (!isSupported) return const SampleResult.failed(SampleError.unsupported);
    if (_busy) return const SampleResult.failed(SampleError.cameraBusy);
    if (!await Permission.camera.isGranted) return const SampleResult.failed(SampleError.permissionDenied);
    _busy = true;
    CameraController? controller;
    try {
      final camera = await _frontCamera();
      if (camera == null) return const SampleResult.failed(SampleError.noCamera);
      controller = CameraController(
        camera,
        ResolutionPreset.low,
        enableAudio: false,
        imageFormatGroup: ImageFormatGroup.nv21,
      );
      await controller.initialize();

      final images = <_Frame>[];
      final done = Completer<void>();
      var seen = 0;
      const skipFirst = 4;
      await controller.startImageStream((image) {
        seen++;
        if (seen <= skipFirst || done.isCompleted) return;
        // Sao chép byte ngay: bộ đệm của camera được dùng lại cho khung sau
        images.add(_Frame.copy(image));
        if (images.length >= frames) done.complete();
      });
      await done.future.timeout(const Duration(seconds: 6));
      await controller.stopImageStream();

      final samples = <FaceSample>[];
      for (final frame in images) {
        final s = await _detect(frame, camera.sensorOrientation);
        if (s != null) samples.add(s);
      }
      if (samples.isEmpty) return const SampleResult.noFace();
      samples.sort((a, b) => a.widthRatio.compareTo(b.widthRatio));
      return SampleResult.face(samples[samples.length ~/ 2]);
    } on CameraException catch (e) {
      debugPrint('Camera lỗi: ${e.code} ${e.description}');
      return SampleResult.failed(
        e.code == 'CameraAccessDenied' ? SampleError.permissionDenied : SampleError.cameraBusy,
      );
    } on TimeoutException {
      return const SampleResult.failed(SampleError.cameraBusy);
    } catch (e) {
      debugPrint('Không đo được khuôn mặt: $e');
      return const SampleResult.failed(SampleError.cameraBusy);
    } finally {
      await controller?.dispose();
      _busy = false;
    }
  }

  Future<FaceSample?> _detect(_Frame frame, int sensorOrientation) async {
    final rotation = InputImageRotationValue.fromRawValue(sensorOrientation) ?? InputImageRotation.rotation0deg;
    final input = InputImage.fromBytes(
      bytes: frame.bytes,
      metadata: InputImageMetadata(
        size: Size(frame.width.toDouble(), frame.height.toDouble()),
        rotation: rotation,
        format: InputImageFormat.nv21,
        bytesPerRow: frame.bytesPerRow,
      ),
    );
    final faces = await _faceDetector.processImage(input);
    if (faces.isEmpty) return null;
    // Khuôn mặt lớn nhất = người đang cầm máy
    faces.sort((a, b) => b.boundingBox.width.compareTo(a.boundingBox.width));
    final face = faces.first;
    // Ảnh xoay 90/270 độ -> bề rộng thật của khung hình là chiều cao ảnh gốc
    final rotated = rotation == InputImageRotation.rotation90deg || rotation == InputImageRotation.rotation270deg;
    final uprightWidth = rotated ? frame.height : frame.width;
    return FaceSample(
      widthRatio: (face.boundingBox.width / uprightWidth).clamp(0.0, 1.0),
      leftEyeOpen: face.leftEyeOpenProbability,
      rightEyeOpen: face.rightEyeOpenProbability,
    );
  }

  Future<void> dispose() async {
    await _detector?.close();
    _detector = null;
  }
}

class _Frame {
  _Frame(this.bytes, this.width, this.height, this.bytesPerRow);

  factory _Frame.copy(CameraImage image) {
    final plane = image.planes.first;
    return _Frame(Uint8List.fromList(plane.bytes), image.width, image.height, plane.bytesPerRow);
  }

  final Uint8List bytes;
  final int width;
  final int height;
  final int bytesPerRow;
}

@Riverpod(keepAlive: true)
FaceSampler faceSampler(Ref ref) {
  final sampler = FaceSampler();
  ref.onDispose(sampler.dispose);
  return sampler;
}
