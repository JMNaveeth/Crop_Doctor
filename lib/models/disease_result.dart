class TopPrediction {
  final String diseaseKey;
  final String name;
  final double confidence;

  const TopPrediction({
    required this.diseaseKey,
    required this.name,
    required this.confidence,
  });

  factory TopPrediction.fromJson(Map<String, dynamic> json) {
    final key = json['diseaseKey']?.toString() ?? json['disease_key']?.toString() ?? '';
    final rawConf = json['confidence'];
    return TopPrediction(
      diseaseKey: key,
      name: json['name']?.toString() ?? key.replaceAll('_', ' '),
      confidence: rawConf is num ? rawConf.toDouble() : 0.0,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'diseaseKey': diseaseKey,
      'name': name,
      'confidence': confidence,
    };
  }
}

class DiseaseResult {
  final String diseaseKey;
  final double confidence;
  final String severity; // none | low | medium | high
  final String englishName;
  final String englishSymptoms;
  final String englishSolution;
  final List<String> englishPrevention;
  final String englishVoiceText;
  final String tamilVoiceText;
  final String sinhalaVoiceText;
  final DateTime scannedAt;
  final String imagePath;

  // Explainable AI, Dynamic CV Severity & Uncertainty fields
  final double? infectedAreaPercent;
  final String? severityStage;
  final List<TopPrediction> topPredictions;
  final String? gradCamBase64;
  final String? xaiMethod;
  final double? uncertaintyEntropy;
  final double? confidenceMargin;
  final String? certaintyLevel;
  final double? inferenceTimeMs;

  const DiseaseResult({
    required this.diseaseKey,
    required this.confidence,
    required this.severity,
    required this.englishName,
    required this.englishSymptoms,
    required this.englishSolution,
    required this.englishPrevention,
    required this.englishVoiceText,
    required this.tamilVoiceText,
    required this.sinhalaVoiceText,
    required this.scannedAt,
    required this.imagePath,
    this.infectedAreaPercent,
    this.severityStage,
    this.topPredictions = const [],
    this.gradCamBase64,
    this.xaiMethod,
    this.uncertaintyEntropy,
    this.confidenceMargin,
    this.certaintyLevel,
    this.inferenceTimeMs,
  });

  String voiceTextFor(String voiceLanguage) {
    switch (voiceLanguage) {
      case 'ta':
        return tamilVoiceText.isNotEmpty ? tamilVoiceText : englishVoiceText;
      case 'si':
        return sinhalaVoiceText.isNotEmpty ? sinhalaVoiceText : englishVoiceText;
      default:
        return englishVoiceText;
    }
  }

  factory DiseaseResult.fromJson(Map<String, dynamic> json, {String? fallbackImagePath}) {
    // 1. Disease key
    final diseaseKey = json['diseaseKey']?.toString() ??
        json['disease_key']?.toString() ??
        'Unknown_Disease';

    // 2. Confidence
    final rawConf = json['confidence'];
    final double confidence = rawConf is num ? rawConf.toDouble() : 0.0;

    // 3. Severity
    final severity = json['severity']?.toString() ?? 'medium';

    // 4. English Name
    String englishName = '';
    if (json['englishName'] != null) {
      englishName = json['englishName'].toString();
    } else if (json['name'] is Map) {
      englishName = json['name']['en']?.toString() ?? '';
    } else if (json['en_name'] != null) {
      englishName = json['en_name'].toString();
    } else if (json['name'] != null) {
      englishName = json['name'].toString();
    }
    if (englishName.isEmpty) {
      englishName = diseaseKey.replaceAll('_', ' ');
    }

    // 5. English Symptoms
    String englishSymptoms = '';
    if (json['englishSymptoms'] != null) {
      englishSymptoms = json['englishSymptoms'].toString();
    } else if (json['symptoms'] is Map) {
      englishSymptoms = json['symptoms']['en']?.toString() ?? '';
    } else if (json['en_symptoms'] != null) {
      englishSymptoms = json['en_symptoms'].toString();
    } else if (json['symptoms'] != null) {
      englishSymptoms = json['symptoms'].toString();
    }

    // 6. English Solution
    String englishSolution = '';
    if (json['englishSolution'] != null) {
      englishSolution = json['englishSolution'].toString();
    } else if (json['solution'] is Map) {
      englishSolution = json['solution']['en']?.toString() ?? '';
    } else if (json['en_solution'] != null) {
      englishSolution = json['en_solution'].toString();
    } else if (json['solution'] != null) {
      englishSolution = json['solution'].toString();
    }

    // 7. English Prevention Tips
    List<String> englishPrevention = [];
    if (json['englishPrevention'] is List) {
      englishPrevention = (json['englishPrevention'] as List).map((e) => e.toString()).toList();
    } else if (json['prevention'] is Map && json['prevention']['en'] is List) {
      englishPrevention = (json['prevention']['en'] as List).map((e) => e.toString()).toList();
    } else if (json['en_prevention'] is List) {
      englishPrevention = (json['en_prevention'] as List).map((e) => e.toString()).toList();
    } else if (json['prevention'] is List) {
      englishPrevention = (json['prevention'] as List).map((e) => e.toString()).toList();
    }

    // 8. Voice texts
    String enVoice = '';
    String taVoice = '';
    String siVoice = '';

    if (json['englishVoiceText'] != null) {
      enVoice = json['englishVoiceText'].toString();
    } else if (json['voice_text'] is Map) {
      enVoice = json['voice_text']['en']?.toString() ?? '';
      taVoice = json['voice_text']['ta']?.toString() ?? '';
      siVoice = json['voice_text']['si']?.toString() ?? '';
    } else if (json['en_voice'] != null) {
      enVoice = json['en_voice'].toString();
    }

    if (json['tamilVoiceText'] != null) {
      taVoice = json['tamilVoiceText'].toString();
    } else if (taVoice.isEmpty && json['ta_voice'] != null) {
      taVoice = json['ta_voice'].toString();
    }

    if (json['sinhalaVoiceText'] != null) {
      siVoice = json['sinhalaVoiceText'].toString();
    } else if (siVoice.isEmpty && json['si_voice'] != null) {
      siVoice = json['si_voice'].toString();
    }

    if (enVoice.isEmpty) {
      enVoice = '$englishName was detected. $englishSymptoms Treatment: $englishSolution';
    }

    // 9. ScannedAt
    DateTime scannedAt = DateTime.now();
    if (json['scannedAt'] != null) {
      final parsed = DateTime.tryParse(json['scannedAt'].toString());
      if (parsed != null) scannedAt = parsed;
    }

    // 10. Image Path
    final imagePath = json['imagePath']?.toString() ?? fallbackImagePath ?? '';

    // 11. Optional XAI, Dynamic CV Severity & Uncertainty fields
    double? readDouble(String camel, String snake) {
      final val = json[camel] ?? json[snake];
      return val is num ? val.toDouble() : null;
    }

    String? readString(String camel, String snake) {
      final val = json[camel] ?? json[snake];
      if (val == null) return null;
      final str = val.toString();
      return str.isEmpty ? null : str;
    }

    final rawTop = json['topPredictions'] ?? json['top_predictions'];
    List<TopPrediction> topPredictions = const [];
    if (rawTop is List) {
      topPredictions = rawTop
          .whereType<Map>()
          .map((e) => TopPrediction.fromJson(Map<String, dynamic>.from(e)))
          .toList();
    }

    return DiseaseResult(
      diseaseKey: diseaseKey,
      confidence: confidence,
      severity: severity,
      englishName: englishName,
      englishSymptoms: englishSymptoms,
      englishSolution: englishSolution,
      englishPrevention: englishPrevention,
      englishVoiceText: enVoice,
      tamilVoiceText: taVoice,
      sinhalaVoiceText: siVoice,
      scannedAt: scannedAt,
      imagePath: imagePath,
      infectedAreaPercent: readDouble('infectedAreaPercent', 'infected_area_percent'),
      severityStage: readString('severityStage', 'severity_stage'),
      topPredictions: topPredictions,
      gradCamBase64: readString('gradCamBase64', 'gradcam_base64'),
      xaiMethod: readString('xaiMethod', 'xai_method'),
      uncertaintyEntropy: readDouble('uncertaintyEntropy', 'uncertainty_entropy'),
      confidenceMargin: readDouble('confidenceMargin', 'confidence_margin'),
      certaintyLevel: readString('certaintyLevel', 'certainty_level'),
      inferenceTimeMs: readDouble('inferenceTimeMs', 'inference_time_ms'),
    );
  }

  /// Note: gradCamBase64 is intentionally omitted so SharedPreferences remains fast & compact.
  Map<String, dynamic> toJson() {
    return {
      'diseaseKey': diseaseKey,
      'confidence': confidence,
      'severity': severity,
      'englishName': englishName,
      'englishSymptoms': englishSymptoms,
      'englishSolution': englishSolution,
      'englishPrevention': englishPrevention,
      'englishVoiceText': englishVoiceText,
      'tamilVoiceText': tamilVoiceText,
      'sinhalaVoiceText': sinhalaVoiceText,
      'scannedAt': scannedAt.toIso8601String(),
      'imagePath': imagePath,
      if (infectedAreaPercent != null) 'infectedAreaPercent': infectedAreaPercent,
      if (severityStage != null) 'severityStage': severityStage,
      if (topPredictions.isNotEmpty)
        'topPredictions': topPredictions.map((e) => e.toJson()).toList(),
      if (xaiMethod != null) 'xaiMethod': xaiMethod,
      if (uncertaintyEntropy != null) 'uncertaintyEntropy': uncertaintyEntropy,
      if (confidenceMargin != null) 'confidenceMargin': confidenceMargin,
      if (certaintyLevel != null) 'certaintyLevel': certaintyLevel,
      if (inferenceTimeMs != null) 'inferenceTimeMs': inferenceTimeMs,
    };
  }

  DiseaseResult copyWith({
    String? diseaseKey,
    double? confidence,
    String? severity,
    String? englishName,
    String? englishSymptoms,
    String? englishSolution,
    List<String>? englishPrevention,
    String? englishVoiceText,
    String? tamilVoiceText,
    String? sinhalaVoiceText,
    DateTime? scannedAt,
    String? imagePath,
    double? infectedAreaPercent,
    String? severityStage,
    List<TopPrediction>? topPredictions,
    String? gradCamBase64,
    String? xaiMethod,
    double? uncertaintyEntropy,
    double? confidenceMargin,
    String? certaintyLevel,
    double? inferenceTimeMs,
  }) {
    return DiseaseResult(
      diseaseKey: diseaseKey ?? this.diseaseKey,
      confidence: confidence ?? this.confidence,
      severity: severity ?? this.severity,
      englishName: englishName ?? this.englishName,
      englishSymptoms: englishSymptoms ?? this.englishSymptoms,
      englishSolution: englishSolution ?? this.englishSolution,
      englishPrevention: englishPrevention ?? this.englishPrevention,
      englishVoiceText: englishVoiceText ?? this.englishVoiceText,
      tamilVoiceText: tamilVoiceText ?? this.tamilVoiceText,
      sinhalaVoiceText: sinhalaVoiceText ?? this.sinhalaVoiceText,
      scannedAt: scannedAt ?? this.scannedAt,
      imagePath: imagePath ?? this.imagePath,
      infectedAreaPercent: infectedAreaPercent ?? this.infectedAreaPercent,
      severityStage: severityStage ?? this.severityStage,
      topPredictions: topPredictions ?? this.topPredictions,
      gradCamBase64: gradCamBase64 ?? this.gradCamBase64,
      xaiMethod: xaiMethod ?? this.xaiMethod,
      uncertaintyEntropy: uncertaintyEntropy ?? this.uncertaintyEntropy,
      confidenceMargin: confidenceMargin ?? this.confidenceMargin,
      certaintyLevel: certaintyLevel ?? this.certaintyLevel,
      inferenceTimeMs: inferenceTimeMs ?? this.inferenceTimeMs,
    );
  }
}
