"""
Comprehensive tests for Crop Doctor FastAPI Backend.
"""

import io
import pytest
from fastapi.testclient import TestClient
from PIL import Image

from main import app
from disease_data import CLASS_NAMES, DISEASE_DATA
from model_loader import get_active_classes

client = TestClient(app)

def create_test_image(color=(34, 139, 34), size=(224, 224), format="JPEG") -> bytes:
    """Creates an in-memory test image bytes."""
    img = Image.new("RGB", size, color=color)
    buf = io.BytesIO()
    img.save(buf, format=format)
    return buf.getvalue()

def test_root_endpoint():
    response = client.get("/")
    assert response.status_code == 200
    data = response.json()
    assert data["status"] == "healthy"
    assert data["service"] == "Crop Doctor API"

def test_health_endpoint():
    response = client.get("/health")
    assert response.status_code == 200
    data = response.json()
    assert data["status"] == "online"
    assert data["total_classes"] == len(get_active_classes())
    assert "is_fallback_engine" in data

def test_dataset_contains_all_38_classes():
    assert len(CLASS_NAMES) == 38
    assert len(DISEASE_DATA) >= 38

    for class_name in CLASS_NAMES:
        assert class_name in DISEASE_DATA, f"Missing class: {class_name}"
        data = DISEASE_DATA[class_name]
        assert "en_name" in data and len(data["en_name"]) > 0
        assert data["severity"] in ["none", "low", "medium", "high"]
        assert "en_symptoms" in data and len(data["en_symptoms"]) > 0
        assert "en_solution" in data and len(data["en_solution"]) > 0
        assert "en_prevention" in data and isinstance(data["en_prevention"], list)
        assert len(data["en_prevention"]) > 0
        assert "voice_text" in data
        assert "en" in data["voice_text"] and len(data["voice_text"]["en"]) > 0
        assert "ta" in data["voice_text"] and len(data["voice_text"]["ta"]) > 0
        assert "si" in data["voice_text"] and len(data["voice_text"]["si"]) > 0

def test_predict_valid_image():
    image_bytes = create_test_image()
    files = {"file": ("leaf.jpg", image_bytes, "image/jpeg")}
    response = client.post("/predict", files=files)

    assert response.status_code == 200
    data = response.json()
    assert data["success"] is True
    assert data["disease_key"] in get_active_classes()
    assert data["confidence"] > 50.0
    assert data["severity"] in ["none", "low", "medium", "high"]
    assert "en" in data["name"]
    assert "en" in data["symptoms"]
    assert "en" in data["solution"]
    assert isinstance(data["prevention"]["en"], list)
    assert len(data["prevention"]["en"]) > 0
    # Voice texts must contain all 3 languages
    assert "en" in data["voice_text"] and len(data["voice_text"]["en"]) > 0
    assert "ta" in data["voice_text"] and len(data["voice_text"]["ta"]) > 0
    assert "si" in data["voice_text"] and len(data["voice_text"]["si"]) > 0

def test_predict_invalid_image_format():
    files = {"file": ("test.txt", b"This is not an image", "text/plain")}
    response = client.post("/predict", files=files)
    assert response.status_code == 400
    assert "Invalid image format" in response.json()["detail"]

def test_predict_corrupted_image():
    files = {"file": ("corrupt.jpg", b"fake image bytes", "image/jpeg")}
    response = client.post("/predict", files=files)
    assert response.status_code == 400

def test_predict_empty_file():
    files = {"file": ("empty.jpg", b"", "image/jpeg")}
    response = client.post("/predict", files=files)
    assert response.status_code == 400

def test_predict_rejects_non_plant_furniture_table():
    # Brown wooden table image: RGB (139, 69, 19)
    table_bytes = create_test_image(color=(139, 69, 19))
    files = {"file": ("table.jpg", table_bytes, "image/jpeg")}
    response = client.post("/predict", files=files)
    assert response.status_code == 400
    assert "No crop leaf or plant detected" in response.json()["detail"]

def test_predict_rejects_non_plant_chair():
    # Blue plastic/office chair image: RGB (30, 80, 190)
    chair_bytes = create_test_image(color=(30, 80, 190))
    files = {"file": ("chair.jpg", chair_bytes, "image/jpeg")}
    response = client.post("/predict", files=files)
    assert response.status_code == 400
    assert "No crop leaf or plant detected" in response.json()["detail"]

def test_predict_rejects_non_plant_white_wall():
    # Plain white wall / paper image: RGB (240, 240, 242)
    wall_bytes = create_test_image(color=(240, 240, 242))
    files = {"file": ("wall.jpg", wall_bytes, "image/jpeg")}
    response = client.post("/predict", files=files)
    assert response.status_code == 400
    assert "No crop leaf or plant detected" in response.json()["detail"]


def test_dynamic_custom_disease_classes():
    from disease_data import get_disease_info

    # Test unknown diseased class
    info = get_disease_info("Rice___Brown_spot")
    assert info["en_name"] == "Rice Brown spot"
    assert info["severity"] == "medium"
    assert "Rice" in info["en_symptoms"]
    assert "en" in info["voice_text"]
    assert "ta" in info["voice_text"]
    assert "si" in info["voice_text"]

    # Test unknown healthy class
    info_healthy = get_disease_info("Banana___healthy")
    assert info_healthy["en_name"] == "Banana (Healthy)"
    assert info_healthy["severity"] == "none"


def test_rescaling_detection_prevents_double_scaling():
    import model_loader
    if model_loader._keras_model is not None:
        assert model_loader._expects_raw_255 is True


def test_predict_returns_xai_top3_dynamic_severity_and_entropy():
    import base64
    import numpy as np

    # Create green leaf with visible brown/necrotic lesion patch
    arr = np.full((224, 224, 3), [55, 145, 45], dtype=np.uint8)
    arr[50:150, 50:150] = [140, 75, 25]
    buf = io.BytesIO()
    Image.fromarray(arr).save(buf, format="JPEG")

    files = {"file": ("diseased_leaf.jpg", buf.getvalue(), "image/jpeg")}
    response = client.post("/predict", files=files)
    assert response.status_code == 200

    data = response.json()
    assert isinstance(data["infected_area_percent"], float)
    assert data["infected_area_percent"] > 0.0
    assert len(data["severity_stage"]) > 0
    assert isinstance(data["top_predictions"], list)
    assert 1 <= len(data["top_predictions"]) <= 3
    assert "uncertainty_entropy" in data and 0.0 <= data["uncertainty_entropy"] <= 1.0
    assert "certainty_level" in data and len(data["certainty_level"]) > 0
    assert data["inference_time_ms"] >= 0.0

    # Verify gradcam_base64 decodes cleanly into a valid image
    assert data["gradcam_base64"] is not None
    decoded_img = Image.open(io.BytesIO(base64.b64decode(data["gradcam_base64"])))
    assert decoded_img.size == (224, 224)


def test_feedback_submission_and_stats(monkeypatch, tmp_path):
    import main as backend_main

    temp_log = tmp_path / "feedback_log.jsonl"
    monkeypatch.setattr(backend_main, "FEEDBACK_FILE", str(temp_log))

    resp1 = client.post(
        "/feedback",
        json={"disease_key": "Mango___Anthracnose", "confidence": 88.2, "is_accurate": True},
    )
    assert resp1.status_code == 200
    assert resp1.json()["total_feedback_count"] == 1

    resp2 = client.post(
        "/feedback",
        json={
            "disease_key": "Mango___Cutting_Weevil",
            "confidence": 61.0,
            "is_accurate": False,
            "corrected_disease": "Mango___Anthracnose",
            "notes": "Shadowed leaf margin",
        },
    )
    assert resp2.status_code == 200
    assert resp2.json()["total_feedback_count"] == 2

    stats_resp = client.get("/feedback/stats")
    assert stats_resp.status_code == 200
    stats = stats_resp.json()
    assert stats["total_feedback"] == 2
    assert stats["accurate_count"] == 1
    assert stats["flagged_count"] == 1
    assert stats["user_reported_accuracy_pct"] == 50.0


def test_weather_outbreak_risk_endpoint():
    response = client.get("/weather-risk?region=Kandy")
    assert response.status_code == 200
    data = response.json()
    assert data["region"] == "Kandy"
    assert data["overall_risk"] in ["low", "medium", "high"]
    assert 0 <= data["risk_score"] <= 100
    assert len(data["primary_threat"]) > 0
    assert isinstance(data["high_risk_diseases"], list) and len(data["high_risk_diseases"]) > 0
    assert len(data["preventive_advisory"]) > 0


def test_weather_outbreak_risk_custom_gps_coordinates():
    response = client.get("/weather-risk?lat=6.0535&lon=80.2210&region=Galle")
    assert response.status_code == 200
    data = response.json()
    assert data["region"] == "Galle"
    assert abs(data["latitude"] - 6.0535) < 0.01
    assert abs(data["longitude"] - 80.2210) < 0.01
    assert data["overall_risk"] in ["low", "medium", "high"]
