"""
FastAPI Backend for Crop Doctor.
Provides crop disease detection using MobileNetV2 with:
- Explainable AI (Grad-CAM / Lesion Saliency)
- Dynamic CV infected leaf area % & severity staging
- Top-3 differential diagnosis & Shannon entropy uncertainty
- Human-in-the-loop active learning feedback queue
- Weather-aware preventive disease outbreak risk advisory (Open-Meteo)
"""

import lib.transport
import lib.session
from datetime import datetime, timezone
import io
import json
import logging
import os
from typing import Dict, List, Optional
import uuid

from fastapi import FastAPI, File, Form, HTTPException, Query, UploadFile, status
from fastapi.middleware.cors import CORSMiddleware
import httpx
from PIL import Image
from pydantic import BaseModel, Field

from disease_data import CLASS_NAMES, DISEASE_DATA, get_disease_info
import model_loader

# Configure logging
logging.basicConfig(level=logging.INFO)
logger = logging.getLogger("crop_doctor_api")

app = FastAPI(
    title="Crop Doctor API",
    description="Explainable Crop Disease Detection & Proactive Outbreak Risk Backend",
    version="2.0.0",
)

# CORS configuration for Flutter Mobile/Web
app.add_middleware(
    CORSMiddleware,
    allow_origins=["*"],
    allow_credentials=True,
    allow_methods=["*"],
    allow_headers=["*"],
)

MAX_IMAGE_SIZE_BYTES = 10 * 1024 * 1024  # 10 MB limit
ALLOWED_MIME_TYPES = {
    "image/jpeg",
    "image/jpg",
    "image/png",
    "image/webp",
    "image/bmp",
}

FEEDBACK_FILE = os.path.join(os.path.dirname(__file__), "feedback_queue", "feedback_log.jsonl")

# Major Sri Lankan agricultural regions: coordinates + seasonal baseline fallback
SRI_LANKA_REGIONS: Dict[str, Dict[str, float]] = {
    "Kandy": {"lat": 7.2906, "lon": 80.6337, "temp": 24.5, "humidity": 82.0, "rain": 4.2, "wind": 9.0},
    "Anuradhapura": {"lat": 8.3114, "lon": 80.4037, "temp": 31.0, "humidity": 66.0, "rain": 0.5, "wind": 14.0},
    "Jaffna": {"lat": 9.6615, "lon": 80.0255, "temp": 30.2, "humidity": 71.0, "rain": 0.8, "wind": 16.5},
    "Nuwara Eliya": {"lat": 6.9497, "lon": 80.7891, "temp": 16.8, "humidity": 88.0, "rain": 6.5, "wind": 11.0},
    "Hambantota": {"lat": 6.1429, "lon": 81.1212, "temp": 30.5, "humidity": 70.0, "rain": 0.4, "wind": 18.0},
    "Ratnapura": {"lat": 6.7056, "lon": 80.3847, "temp": 26.8, "humidity": 86.0, "rain": 7.8, "wind": 8.5},
    "Batticaloa": {"lat": 7.7310, "lon": 81.6747, "temp": 29.4, "humidity": 75.0, "rain": 1.8, "wind": 13.0},
    "Kurunegala": {"lat": 7.4818, "lon": 80.3609, "temp": 28.6, "humidity": 76.0, "rain": 2.4, "wind": 10.5},
    "Colombo": {"lat": 6.9271, "lon": 79.8612, "temp": 28.8, "humidity": 80.0, "rain": 3.5, "wind": 12.0},
    "Badulla": {"lat": 6.9934, "lon": 81.0550, "temp": 23.0, "humidity": 79.0, "rain": 3.0, "wind": 9.5},
}


# --- Pydantic Response & Request Models ---

class EnglishText(BaseModel):
    en: str


class EnglishList(BaseModel):
    en: List[str]


class VoiceTextMap(BaseModel):
    en: str
    ta: str
    si: str


class TopPredictionItem(BaseModel):
    disease_key: str
    name: str
    confidence: float


class PredictionResponse(BaseModel):
    success: bool = True
    disease_key: str
    confidence: float
    severity: str
    name: EnglishText
    symptoms: EnglishText
    solution: EnglishText
    prevention: EnglishList
    voice_text: VoiceTextMap
    # Explainable AI, Dynamic CV Severity & Uncertainty fields
    infected_area_percent: float = 0.0
    severity_stage: str = ""
    top_predictions: List[TopPredictionItem] = Field(default_factory=list)
    gradcam_base64: Optional[str] = None
    xai_method: Optional[str] = None
    uncertainty_entropy: float = 0.0
    confidence_margin: float = 0.0
    certainty_level: str = "High Certainty"
    inference_time_ms: float = 0.0


class HealthResponse(BaseModel):
    status: str
    service: str
    version: str
    total_classes: int
    is_fallback_engine: bool


class FeedbackRequest(BaseModel):
    disease_key: str
    confidence: float
    is_accurate: bool
    corrected_disease: Optional[str] = None
    notes: Optional[str] = None


class FeedbackResponse(BaseModel):
    success: bool = True
    feedback_id: str
    total_feedback_count: int
    message: str


class FeedbackStatsResponse(BaseModel):
    total_feedback: int
    accurate_count: int
    flagged_count: int
    user_reported_accuracy_pct: float


class WeatherRiskResponse(BaseModel):
    region: str
    latitude: Optional[float] = None
    longitude: Optional[float] = None
    temperature_c: float
    humidity_pct: float
    precipitation_mm: float
    wind_speed_kmh: float
    overall_risk: str
    risk_score: int
    primary_threat: str
    high_risk_diseases: List[str]
    preventive_advisory: str
    is_live_weather: bool


def _compute_weather_risk(
    region: str,
    temp_c: float,
    humidity_pct: float,
    precip_mm: float,
    wind_kmh: float,
    is_live: bool,
    lat: Optional[float] = None,
    lon: Optional[float] = None,
) -> WeatherRiskResponse:
    """Computes agronomic fungal/bacterial outbreak risk from meteorological variables."""
    score = 15

    # High relative humidity accelerates fungal spore germination
    if humidity_pct >= 85:
        score += 40
    elif humidity_pct >= 75:
        score += 28
    elif humidity_pct >= 65:
        score += 15

    # Active precipitation drives rain-splash spread (Anthracnose, Bacterial Blight, Blast)
    if precip_mm >= 5.0:
        score += 25
    elif precip_mm >= 1.0:
        score += 15
    elif precip_mm > 0.1:
        score += 8

    # Optimal pathogen incubation temperature window (18-28°C for blight/blast; >28°C for mites/canker)
    if 18.0 <= temp_c <= 27.5:
        score += 15
    elif temp_c > 27.5:
        score += 8

    if wind_kmh >= 15.0:
        score += 5

    score = int(min(max(score, 5), 98))

    if score >= 65:
        overall_risk = "high"
    elif score >= 40:
        overall_risk = "medium"
    else:
        overall_risk = "low"

    # Threat profiling by climate signature
    if humidity_pct >= 80 and temp_c <= 22.0:
        primary_threat = "Cool-Wet Blight & Blister Outbreak"
        high_risk_diseases = [
            "Potato Late Blight",
            "Tea Blister Blight",
            "Tomato Late Blight",
        ]
        preventive_advisory = (
            "High leaf wetness risk. Avoid overhead irrigation, ensure canopy airflow, "
            "and inspect lower leaves early morning for water-soaked lesions."
        )
    elif humidity_pct >= 78 or precip_mm >= 2.0:
        primary_threat = "Warm Humid Fungal & Bacterial Spread"
        high_risk_diseases = [
            "Mango Anthracnose",
            "Paddy Rice Blast",
            "Banana Black Sigatoka",
        ]
        preventive_advisory = (
            "Warm humid conditions favor spore germination and rain-splash spread. "
            "Prune dense foliage and apply preventive copper/bio-fungicide before rain."
        )
    elif temp_c >= 29.0 and humidity_pct < 72:
        primary_threat = "Dry-Heat Vector & Mildew Stress"
        high_risk_diseases = [
            "Mango Powdery Mildew",
            "Tomato Yellow Leaf Curl Virus",
            "Pepper Bacterial Spot",
        ]
        preventive_advisory = (
            "Warm drier weather increases whitefly/thrip vector activity and powdery mildew. "
            "Mulch root zones, monitor undersides of leaves, and use neem-based traps."
        )
    else:
        primary_threat = "Balanced Field Conditions"
        high_risk_diseases = [
            "Routine Leaf Spot Monitoring",
            "Early Pest Scouting",
        ]
        preventive_advisory = (
            "Current weather poses low-to-moderate pathogen pressure. "
            "Maintain regular morning scouting and balanced NPK fertilization."
        )

    return WeatherRiskResponse(
        region=region,
        latitude=round(lat, 4) if lat is not None else None,
        longitude=round(lon, 4) if lon is not None else None,
        temperature_c=round(temp_c, 1),
        humidity_pct=round(humidity_pct, 1),
        precipitation_mm=round(precip_mm, 1),
        wind_speed_kmh=round(wind_kmh, 1),
        overall_risk=overall_risk,
        risk_score=score,
        primary_threat=primary_threat,
        high_risk_diseases=high_risk_diseases,
        preventive_advisory=preventive_advisory,
        is_live_weather=is_live,
    )


# --- Endpoints ---

@app.get("/", summary="Root Health Check")
def read_root():
    return {
        "status": "healthy",
        "service": "Crop Doctor API",
        "version": "2.0.0",
        "documentation": "/docs",
    }


@app.get("/health", response_model=HealthResponse, summary="Detailed Service Health")
def get_health():
    return HealthResponse(
        status="online",
        service="Crop Doctor API",
        version="2.0.0",
        total_classes=len(model_loader.get_active_classes()),
        is_fallback_engine=model_loader.is_using_fallback(),
    )


@app.post(
    "/predict",
    response_model=PredictionResponse,
    summary="Predict Plant Disease with Grad-CAM XAI & Dynamic CV Severity",
    responses={
        400: {"description": "Invalid image or non-plant object"},
        413: {"description": "Image payload too large"},
        500: {"description": "Inference processing error"},
    },
)
async def predict_crop_disease(
    file: UploadFile = File(...),
    voice_language: Optional[str] = Form(None),
):
    # 1. Validate MIME type
    content_type = file.content_type.lower() if file.content_type else ""
    if content_type not in ALLOWED_MIME_TYPES and not (
        file.filename and file.filename.lower().endswith((".jpg", ".jpeg", ".png", ".webp", ".bmp"))
    ):
        raise HTTPException(
            status_code=status.HTTP_400_BAD_REQUEST,
            detail="Invalid image format. Allowed formats: JPEG, PNG, WEBP, BMP.",
        )

    # 2. Read bytes and check size
    try:
        image_bytes = await file.read()
    except Exception as e:
        logger.error(f"Failed to read upload stream: {e}")
        raise HTTPException(
            status_code=status.HTTP_400_BAD_REQUEST,
            detail="Could not read uploaded file.",
        )

    if len(image_bytes) == 0:
        raise HTTPException(
            status_code=status.HTTP_400_BAD_REQUEST,
            detail="Uploaded file is empty.",
        )

    if len(image_bytes) > MAX_IMAGE_SIZE_BYTES:
        raise HTTPException(
            status_code=status.HTTP_413_REQUEST_ENTITY_TOO_LARGE,
            detail="File size exceeds maximum allowed limit of 10 MB.",
        )

    # 3. Open with Pillow safely
    try:
        image = Image.open(io.BytesIO(image_bytes))
        image.verify()
        image = Image.open(io.BytesIO(image_bytes))
    except Exception as e:
        logger.warning(f"Invalid image file: {e}")
        raise HTTPException(
            status_code=status.HTTP_400_BAD_REQUEST,
            detail="Corrupted or invalid image file.",
        )

    # 4. Botanical Plant Detection Gatekeeper
    is_plant, reason, ratio = model_loader.is_plant_image(image)
    if not is_plant:
        logger.info(f"Non-plant upload rejected: {reason}")
        raise HTTPException(
            status_code=status.HTTP_400_BAD_REQUEST,
            detail="No crop leaf or plant detected. Please upload a clear photo of a crop leaf or fruit.",
        )

    # 5. Run Detailed XAI & Dynamic Severity Prediction
    try:
        pred = model_loader.predict_image_detailed(image)
    except ValueError:
        raise HTTPException(
            status_code=status.HTTP_400_BAD_REQUEST,
            detail="No crop leaf or plant detected. Please upload a clear photo of a crop leaf or fruit.",
        )
    except Exception as e:
        logger.error(f"Inference error: {e}")
        raise HTTPException(
            status_code=status.HTTP_500_INTERNAL_SERVER_ERROR,
            detail="An error occurred while analyzing the crop image.",
        )

    # 6. Look up disease treatment & multi-language TTS guidance
    disease_key = pred["disease_key"]
    info = get_disease_info(disease_key)

    return PredictionResponse(
        success=True,
        disease_key=disease_key,
        confidence=pred["confidence"],
        severity=pred["severity"],
        name=EnglishText(en=info["en_name"]),
        symptoms=EnglishText(en=info["en_symptoms"]),
        solution=EnglishText(en=info["en_solution"]),
        prevention=EnglishList(en=info["en_prevention"]),
        voice_text=VoiceTextMap(
            en=info["voice_text"]["en"],
            ta=info["voice_text"]["ta"],
            si=info["voice_text"]["si"],
        ),
        infected_area_percent=pred["infected_area_percent"],
        severity_stage=pred["severity_stage"],
        top_predictions=[TopPredictionItem(**item) for item in pred["top_predictions"]],
        gradcam_base64=pred["gradcam_base64"],
        xai_method=pred["xai_method"],
        uncertainty_entropy=pred["uncertainty_entropy"],
        confidence_margin=pred["confidence_margin"],
        certainty_level=pred["certainty_level"],
        inference_time_ms=pred["inference_time_ms"],
    )


@app.post(
    "/feedback",
    response_model=FeedbackResponse,
    summary="Submit Human-in-the-Loop Diagnosis Feedback",
)
def submit_feedback(payload: FeedbackRequest):
    """Records user verification or correction for active-learning model retraining."""
    feedback_dir = os.path.dirname(FEEDBACK_FILE)
    if feedback_dir:
        os.makedirs(feedback_dir, exist_ok=True)

    feedback_id = f"fb_{uuid.uuid4().hex[:10]}"
    record = {
        "feedback_id": feedback_id,
        "timestamp_utc": datetime.now(timezone.utc).isoformat(),
        "disease_key": payload.disease_key,
        "confidence": payload.confidence,
        "is_accurate": payload.is_accurate,
        "corrected_disease": payload.corrected_disease,
        "notes": payload.notes,
    }

    with open(FEEDBACK_FILE, "a", encoding="utf-8") as f:
        f.write(json.dumps(record) + "\n")

    total_count = 0
    with open(FEEDBACK_FILE, "r", encoding="utf-8") as f:
        for line in f:
            if line.strip():
                total_count += 1

    return FeedbackResponse(
        success=True,
        feedback_id=feedback_id,
        total_feedback_count=total_count,
        message="Thank you! Your feedback has been queued for the next model retraining cycle.",
    )


@app.get(
    "/feedback/stats",
    response_model=FeedbackStatsResponse,
    summary="Active Learning Feedback Queue Statistics",
)
def get_feedback_stats():
    total = 0
    accurate = 0
    if os.path.exists(FEEDBACK_FILE):
        with open(FEEDBACK_FILE, "r", encoding="utf-8") as f:
            for line in f:
                raw = line.strip()
                if not raw:
                    continue
                try:
                    entry = json.loads(raw)
                    total += 1
                    if entry.get("is_accurate") is True:
                        accurate += 1
                except json.JSONDecodeError:
                    continue

    flagged = total - accurate
    accuracy_pct = round((accurate / total) * 100.0, 1) if total > 0 else 100.0
    return FeedbackStatsResponse(
        total_feedback=total,
        accurate_count=accurate,
        flagged_count=flagged,
        user_reported_accuracy_pct=accuracy_pct,
    )


@app.get(
    "/weather-risk",
    response_model=WeatherRiskResponse,
    summary="Proactive Weather-Based Crop Disease Outbreak Risk",
)
async def get_weather_outbreak_risk(
    region: str = Query(default="Kandy"),
    lat: Optional[float] = Query(default=None),
    lon: Optional[float] = Query(default=None),
):
    canonical_region = next(
        (r for r in SRI_LANKA_REGIONS if r.lower() == region.strip().lower()),
        "Kandy",
    )
    baseline = SRI_LANKA_REGIONS[canonical_region]

    if lat is not None and lon is not None:
        target_lat = lat
        target_lon = lon
        display_region = region.strip() or f"Current Location ({lat:.2f}, {lon:.2f})"
    else:
        target_lat = baseline["lat"]
        target_lon = baseline["lon"]
        display_region = canonical_region

    url = (
        f"https://api.open-meteo.com/v1/forecast"
        f"?latitude={target_lat}&longitude={target_lon}"
        f"&current=temperature_2m,relative_humidity_2m,precipitation,wind_speed_10m"
    )

    try:
        async with httpx.AsyncClient(timeout=4.0) as client:
            resp = await client.get(url)
            resp.raise_for_status()
            data = resp.json()
            current = data.get("current", {})
            temp_c = float(current.get("temperature_2m", baseline["temp"]))
            humidity_pct = float(current.get("relative_humidity_2m", baseline["humidity"]))
            precip_mm = float(current.get("precipitation", baseline["rain"]))
            wind_kmh = float(current.get("wind_speed_10m", baseline["wind"]))
            return _compute_weather_risk(
                region=display_region,
                temp_c=temp_c,
                humidity_pct=humidity_pct,
                precip_mm=precip_mm,
                wind_kmh=wind_kmh,
                is_live=True,
                lat=target_lat,
                lon=target_lon,
            )
    except Exception as e:
        logger.info(f"Open-Meteo unavailable ({e}); returning baseline for {display_region}.")
        return _compute_weather_risk(
            region=display_region,
            temp_c=baseline["temp"],
            humidity_pct=baseline["humidity"],
            precip_mm=baseline["rain"],
            wind_kmh=baseline["wind"],
            is_live=False,
            lat=target_lat,
            lon=target_lon,
        )


if __name__ == "__main__":
    import uvicorn
    uvicorn.run("main:app", host="0.0.0.0", port=8000, reload=True)
