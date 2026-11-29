"""
FastAPI Backend for Crop Doctor.
Provides crop disease detection using MobileNetV2 with 38 PlantVillage classes.
"""

import io
import logging
from typing import List, Dict, Optional
from fastapi import FastAPI, File, UploadFile, HTTPException, Form, status
from fastapi.middleware.cors import CORSMiddleware
from pydantic import BaseModel, Field
from PIL import Image

from disease_data import DISEASE_DATA, CLASS_NAMES, get_disease_info
import model_loader

# Configure logging
logging.basicConfig(level=logging.INFO)
logger = logging.getLogger("crop_doctor_api")

app = FastAPI(
    title="Crop Doctor API",
    description="Crop Disease Detection Backend for Flutter App (PlantVillage 38 Classes)",
    version="1.0.0",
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

# --- Pydantic Response Models ---

class EnglishText(BaseModel):
    en: str

class EnglishList(BaseModel):
    en: List[str]

class VoiceTextMap(BaseModel):
    en: str
    ta: str
    si: str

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

class HealthResponse(BaseModel):
    status: str
    service: str
    version: str
    total_classes: int
    is_fallback_engine: bool

# --- Endpoints ---

@app.get("/", summary="Root Health Check")
def read_root():
    return {
        "status": "healthy",
        "service": "Crop Doctor API",
        "version": "1.0.0",
        "documentation": "/docs",
    }

@app.get("/health", response_model=HealthResponse, summary="Detailed Service Health")
def get_health():
    return HealthResponse(
        status="online",
        service="Crop Doctor API",
        version="1.0.0",
        total_classes=len(model_loader.get_active_classes()),
        is_fallback_engine=model_loader.is_using_fallback(),
    )

@app.post(
    "/predict",
    response_model=PredictionResponse,
    summary="Predict Plant Disease from Crop Leaf Image",
    responses={
        400: {"description": "Invalid image or format"},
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
        image.verify()  # Verify image integrity
        # Re-open because verify() closes the stream
        image = Image.open(io.BytesIO(image_bytes))
    except Exception as e:
        logger.warning(f"Invalid image file: {e}")
        raise HTTPException(
            status_code=status.HTTP_400_BAD_REQUEST,
            detail="Corrupted or invalid image file.",
        )

    # 4. Botanical Plant Detection Gatekeeper
    # Rejects non-plant objects (furniture, chairs, tables, walls, clothing, electronics)
    is_plant, reason, ratio = model_loader.is_plant_image(image)
    if not is_plant:
        logger.info(f"Non-plant upload rejected: {reason}")
        raise HTTPException(
            status_code=status.HTTP_400_BAD_REQUEST,
            detail="No crop leaf or plant detected. Please upload a clear photo of a crop leaf or fruit.",
        )

    # 5. Predict
    try:
        disease_key, confidence = model_loader.predict_image(image)
    except ValueError as ve:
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

    # 6. Look up disease data (with auto-fallback for any newly trained classes)
    info = get_disease_info(disease_key)

    return PredictionResponse(
        success=True,
        disease_key=disease_key,
        confidence=confidence,
        severity=info["severity"],
        name=EnglishText(en=info["en_name"]),
        symptoms=EnglishText(en=info["en_symptoms"]),
        solution=EnglishText(en=info["en_solution"]),
        prevention=EnglishList(en=info["en_prevention"]),
        voice_text=VoiceTextMap(
            en=info["voice_text"]["en"],
            ta=info["voice_text"]["ta"],
            si=info["voice_text"]["si"],
        ),
    )

if __name__ == "__main__":
    import uvicorn
    uvicorn.run("main:app", host="0.0.0.0", port=8000, reload=True)
