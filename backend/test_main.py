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
