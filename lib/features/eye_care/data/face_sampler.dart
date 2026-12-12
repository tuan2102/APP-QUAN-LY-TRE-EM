import 'dart:async';
import 'dart:io' show Platform;
import 'dart:math' as math;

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
  const SampleResult({this.face, this.frameLuma, this.blinks, this.blinkUnreliable = false}) : error = null;

  const SampleResult.failed(SampleError this.error)
    : face = null,
      frameLuma = null,
      blinks = null,
      blinkUnreliable = false;

  /// Trung vị các khung hình thấy mặt; null = không thấy mặt.
  final FaceSample? face;

  /// Độ sáng trung bình khung hình (0..255).
  final double? frameLuma;

  /// Chỉ có khi đo chớp mắt và máy xử lý đủ nhanh.
  final BlinkStats? blinks;

  /// Đã thử đếm chớp mắt nhưng máy xử lý quá chậm (ít khung hình/giây).
  final bool blinkUnreliable;

  final SampleError? error;
}

/// Mở camera trước (ResolutionPreset.low), đọc vài khung hình, chạy ML Kit Face Detection
/// NGAY TRÊN MÁY rồi đóng camera. Không lưu, không gửi ảnh - chỉ trả về con số.
class FaceSampler {
  FaceSampler();

  /// Bỏ vài khung đầu cho camera kịp chỉnh sáng.
  static const _skipFirst = 6;

  /// Đếm chớp mắt cần ít nhất chừng này khung hình/giây (một cái chớp chỉ 0,1-0,4 giây).
  static const minBlinkFps = 8.0;

  FaceDetector? _detector;
  CameraDescription? _front;
  bool _busy = false;

  bool get isSupported => !kIsWeb && Platform.isAndroid;

  FaceDetector get _faceDetector => _detector ??= FaceDetector(
    options: FaceDetectorOptions(
      enableClassification: true, // xác suất mở mắt
      enableLandmarks: true, // vị trí 2 mắt -> đo khoảng cách chính xác hơn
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

  /// Đo [frames] khung hình (lấy trung vị cho bớt nhiễu). Nếu có [blinkBurst] thì quay liên tục
  /// trong khoảng đó để đếm chớp mắt. [screenRoll] (độ, từ cảm biến trọng lực) giúp tìm mặt khi
  /// trẻ cầm máy ngang.
  Future<SampleResult> sample({int frames = 1, Duration? blinkBurst, double? screenRoll}) async {
    if (!isSupported) return const SampleResult.failed(SampleError.unsupported);
    if (_busy) return const SampleResult.failed(SampleError.cameraBusy);
    if (!await Permission.camera.isGranted) return const SampleResult.failed(SampleError.permissionDenied);
    _busy = true;
    CameraController? controller;
    Future<void>? inFlight;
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

      final rotations = _Rotations(camera.sensorOrientation, screenRoll);
      final faces = <FaceSample>[];
      final lumas = <double>[];
      final blinkCounter = blinkBurst == null ? null : BlinkCounter();
      final clock = Stopwatch()..start();
      final done = Completer<void>();
      Duration? firstAt;
      Duration? lastAt;
      var processed = 0;
      var seen = 0;

      await controller.startImageStream((image) {
        seen++;
        // Máy đang xử lý khung trước thì bỏ khung này (không dồn hàng, không tốn bộ nhớ)
        if (seen <= _skipFirst || done.isCompleted || inFlight != null) return;
        final at = clock.elapsed;
        // Sao chép byte ngay: bộ đệm của camera được dùng lại cho khung sau
        final frame = _Frame.copy(image);
        inFlight = _detect(frame, rotations).then((face) {
          processed++;
          firstAt ??= at;
          lastAt = at;
          lumas.add(frame.luma);
          if (face != null) faces.add(face);
          blinkCounter?.add(at, face?.eyesOpen);
          final enough = blinkBurst == null ? processed >= frames : at - firstAt! >= blinkBurst;
          if (enough && !done.isCompleted) done.complete();
        }).catchError((Object e) {
          debugPrint('ML Kit lỗi: $e');
        }).whenComplete(() => inFlight = null);
      });
      await done.future.timeout((blinkBurst ?? Duration.zero) + const Duration(seconds: 6));
      await controller.stopImageStream();
      await inFlight;

      BlinkStats? blinks;
      var blinkUnreliable = false;
      if (blinkCounter != null) {
        final seconds = (lastAt! - firstAt!).inMilliseconds / 1000;
        final fps = seconds <= 0 ? 0.0 : (processed - 1) / seconds;
        if (fps >= minBlinkFps) {
          blinks = blinkCounter.stats;
        } else {
          blinkUnreliable = true;
        }
        if (kDebugMode) {
          debugPrint(
            'Đếm chớp mắt: ${blinkCounter.blinks} lần / ${blinkCounter.faceTime.inSeconds}s thấy mặt, '
            '${fps.toStringAsFixed(1)} khung/giây',
          );
        }
      }
      return SampleResult(
        face: FaceSample.median(faces),
        frameLuma: lumas.isEmpty ? null : (lumas..sort())[lumas.length ~/ 2],
        blinks: blinks,
        blinkUnreliable: blinkUnreliable,
      );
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
      try {
        await inFlight;
      } catch (_) {}
      await controller?.dispose();
      _busy = false;
    }
  }

  Future<FaceSample?> _detect(_Frame frame, _Rotations rotations) async {
    for (final rotation in rotations.candidates) {
      final face = await _detectWith(frame, rotation, portraitFrame: rotation == rotations.portrait);
      if (face != null) {
        rotations.found(rotation);
        return face;
      }
    }
    rotations.missed();
    return null;
  }

  Future<FaceSample?> _detectWith(_Frame frame, int degrees, {required bool portraitFrame}) async {
    final rotation = InputImageRotationValue.fromRawValue(degrees) ?? InputImageRotation.rotation0deg;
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
    // So với cạnh ngắn của ảnh: cầm dọc hay ngang thì cùng một khoảng cách vẫn ra cùng tỉ lệ
    final shortSide = math.min(frame.width, frame.height).toDouble();

    double? eyeRatio;
    final left = face.landmarks[FaceLandmarkType.leftEye]?.position;
    final right = face.landmarks[FaceLandmarkType.rightEye]?.position;
    final yaw = face.headEulerAngleY;
    if (left != null && right != null && (yaw == null || yaw.abs() <= 35)) {
      // Quay mặt sang bên thì 2 mắt trông gần nhau hơn -> chia cos(góc quay) để bù
      final yawFix = yaw == null ? 1.0 : math.cos(yaw * math.pi / 180);
      eyeRatio = left.distanceTo(right) / shortSide / yawFix;
    }

    return FaceSample(
      widthRatio: (face.boundingBox.width / shortSide).clamp(0.0, 1.0),
      eyeDistanceRatio: eyeRatio,
      leftEyeOpen: face.leftEyeOpenProbability,
      rightEyeOpen: face.rightEyeOpenProbability,
      headPitch: face.headEulerAngleX,
      headRoll: face.headEulerAngleZ,
      portraitFrame: portraitFrame,
    );
  }

  Future<void> dispose() async {
    await _detector?.close();
    _detector = null;
  }
}

/// Cách xoay ảnh trước khi đưa cho ML Kit. Mặc định theo chiều dọc của máy; nếu cảm biến cho biết
/// máy đang nằm ngang mà chưa thấy mặt thì thử thêm 2 hướng ngang (camera trước: cộng góc xoay).
class _Rotations {
  _Rotations(int sensorOrientation, double? screenRoll) : portrait = sensorOrientation % 360 {
    final roll = screenRoll;
    if (roll != null && roll.abs() >= 45 && roll.abs() <= 135) {
      final preferred = roll > 0 ? 90 : 270;
      _landscape = [(portrait + preferred) % 360, (portrait + 360 - preferred) % 360];
    }
  }

  final int portrait;
  List<int> _landscape = const [];
  int? _locked;
  var _misses = 0;

  List<int> get candidates => _locked != null ? [_locked!] : [portrait, ..._landscape];

  void found(int rotation) => _locked ??= rotation;

  /// Vài khung liền không thấy mặt ở mọi hướng -> chỉ thử chiều dọc cho đỡ tốn.
  void missed() {
    if (_locked == null && ++_misses >= 3) _locked = portrait;
  }
}

class _Frame {
  _Frame(this.bytes, this.width, this.height, this.bytesPerRow)
    : luma = meanLuma(bytes, width: width, height: height, bytesPerRow: bytesPerRow);

  factory _Frame.copy(CameraImage image) {
    final plane = image.planes.first; // NV21: kênh Y (độ sáng) nằm đầu
    return _Frame(Uint8List.fromList(plane.bytes), image.width, image.height, plane.bytesPerRow);
  }

  final Uint8List bytes;
  final int width;
  final int height;
  final int bytesPerRow;
  final double luma;
}

@Riverpod(keepAlive: true)
FaceSampler faceSampler(Ref ref) {
  final sampler = FaceSampler();
  ref.onDispose(sampler.dispose);
  return sampler;
}
