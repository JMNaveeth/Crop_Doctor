import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/disease_result.dart';
import '../services/api_service.dart';
import '../utils/constants.dart';

class ScanProvider extends ChangeNotifier {
  final ImagePicker _picker = ImagePicker();

  bool _isAnalyzing = false;
  int _analysisSeconds = 0;
  Timer? _secondsTimer;

  File? _selectedImage;
  DiseaseResult? _currentResult;
  String? _errorMessage;

  List<DiseaseResult> _history = [];

  bool get isAnalyzing => _isAnalyzing;
  int get analysisSeconds => _analysisSeconds;
  File? get selectedImage => _selectedImage;
  DiseaseResult? get currentResult => _currentResult;
  String? get errorMessage => _errorMessage;
  List<DiseaseResult> get history => List.unmodifiable(_history);

  ScanProvider() {
    loadHistory();
  }

  void clearError() {
    _errorMessage = null;
    notifyListeners();
  }

  void _startTimer() {
    _analysisSeconds = 0;
    _secondsTimer?.cancel();
    _secondsTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
      _analysisSeconds++;
      notifyListeners();
    });
  }

  void _stopTimer() {
    _secondsTimer?.cancel();
    _secondsTimer = null;
    _analysisSeconds = 0;
  }

  Future<bool> requestPermissions(ImageSource source) async {
    if (Platform.isAndroid || Platform.isIOS) {
      if (source == ImageSource.camera) {
        final status = await Permission.camera.request();
        if (!status.isGranted) {
          _errorMessage = 'Camera permission is required to take crop photos.';
          notifyListeners();
          return false;
        }
      } else {
        // Storage / photos
        if (Platform.isAndroid) {
          final photoStatus = await Permission.photos.request();
          if (!photoStatus.isGranted) {
            final storageStatus = await Permission.storage.request();
            if (!storageStatus.isGranted && !photoStatus.isGranted) {
              _errorMessage = 'Photo library permission is required to select crop photos.';
              notifyListeners();
              return false;
            }
          }
        } else {
          final status = await Permission.photos.request();
          if (!status.isGranted) {
            _errorMessage = 'Photo library permission is required to select crop photos.';
            notifyListeners();
            return false;
          }
        }
      }
    }
    return true;
  }

  /// Picks and scans image from camera or gallery
  Future<DiseaseResult?> pickAndScanImage({
    required ImageSource source,
    required String voiceLanguage,
    BuildContext? context,
  }) async {
    _errorMessage = null;
    notifyListeners();

    final hasPermission = await requestPermissions(source);
    if (!hasPermission) return null;

    try {
      final XFile? pickedFile = await _picker.pickImage(
        source: source,
        maxWidth: AppConstants.maxImageEdge.toDouble(),
        maxHeight: AppConstants.maxImageEdge.toDouble(),
        imageQuality: 85,
      );

      if (pickedFile == null) {
        return null; // User cancelled
      }

      final file = File(pickedFile.path);
      final fileSize = await file.length();
      if (fileSize > AppConstants.maxImageBytes) {
        _errorMessage = AppConstants.errOversizedImage;
        notifyListeners();
        return null;
      }

      _selectedImage = file;
      _isAnalyzing = true;
      _startTimer();
      notifyListeners();

      DiseaseResult result;
      try {
        result = await ApiService.predictDisease(
          file,
          voiceLanguage: voiceLanguage,
        );
      } catch (apiError) {
        // If the backend specifically rejected the image as a non-plant object, oversized, or invalid,
        // do NOT mask the rejection with offline mock simulation!
        if (apiError is ApiException &&
            (apiError.message == AppConstants.errNonPlantImage ||
                apiError.message == AppConstants.errOversizedImage ||
                apiError.message == AppConstants.errInvalidImage ||
                apiError.message == AppConstants.errLowConfidence)) {
          rethrow;
        }
        // If network failed (e.g. offline field usage), attempt offline diagnostic simulation
        debugPrint('Remote API error ($apiError), attempting offline fallback...');
        result = await ApiService.offlinePredict(file);
      }

      _currentResult = result;
      await saveToHistory(result);

      _isAnalyzing = false;
      _stopTimer();
      notifyListeners();
      return result;
    } catch (e) {
      _isAnalyzing = false;
      _stopTimer();
      _errorMessage = e is ApiException ? e.message : AppConstants.errAnalysisFailed;
      notifyListeners();
      return null;
    }
  }

  /// Persists result to history, maintaining up to 10 items
  Future<void> saveToHistory(DiseaseResult result) async {
    try {
      // Prepend newest result
      _history.insert(0, result);
      if (_history.length > AppConstants.maxHistoryItems) {
        _history = _history.sublist(0, AppConstants.maxHistoryItems);
      }

      final prefs = await SharedPreferences.getInstance();
      final jsonList = _history.map((r) => r.toJson()).toList();
      await prefs.setString(AppConstants.prefsScanHistoryKey, json.encode(jsonList));
      notifyListeners();
    } catch (e) {
      debugPrint('Error saving history: $e');
    }
  }

  /// Loads cached scan results from local storage
  Future<void> loadHistory() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final dataStr = prefs.getString(AppConstants.prefsScanHistoryKey);
      if (dataStr != null) {
        final List decoded = json.decode(dataStr);
        _history = decoded.map((item) => DiseaseResult.fromJson(item)).toList();
        notifyListeners();
      }
    } catch (e) {
      debugPrint('Error loading scan history: $e');
    }
  }

  /// Clears all saved scan results
  Future<void> clearHistory() async {
    _history.clear();
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(AppConstants.prefsScanHistoryKey);
    notifyListeners();
  }

  @override
  void dispose() {
    _secondsTimer?.cancel();
    super.dispose();
  }
}
