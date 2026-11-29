# Crop Doctor — Machine Learning Model Weights

Place the trained model file in this directory:

- **File Path**: `backend/models/crop_disease_model.h5`
- **Architecture**: MobileNetV2 Transfer Learning
- **Input Dimensions**: `224x224x3` (RGB normalized to `[-1, 1]` or `[0, 1]`)
- **Output Classes**: 38 classes matching `CLASS_NAMES` in `backend/disease_data.py`

### How to train and obtain `crop_disease_model.h5`:

1. **Option A (Google Colab - Recommended)**:
   - Upload `backend/train_plantvillage_colab.ipynb` to [Google Colab](https://colab.research.google.com).
   - Set Hardware Accelerator to **T4 GPU** (`Runtime` -> `Change runtime type`).
   - Run all cells. Training takes ~12-15 minutes and automatically downloads `crop_disease_model.h5`.
   - Copy `crop_disease_model.h5` into this `backend/models/` folder.

2. **Option B (Local Machine)**:
   - Run: `python train_model.py --data_dir /path/to/plantvillage`
