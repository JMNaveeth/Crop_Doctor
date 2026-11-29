"""
Crop Doctor - MobileNetV2 Transfer Learning Training Script
Dataset: PlantVillage (38 classes, ~54,306 images)
Target Model: backend/models/crop_disease_model.h5
"""

import os
import sys
import json
import logging
from typing import Tuple

logging.basicConfig(level=logging.INFO, format="%(asctime)s [%(levelname)s] %(message)s")
logger = logging.getLogger("TrainCropDoctor")

def check_dependencies():
    """Verify TensorFlow and GPU availability."""
    try:
        import tensorflow as tf
        logger.info(f"TensorFlow Version: {tf.__version__}")
        gpus = tf.config.list_physical_devices('GPU')
        if gpus:
            logger.info(f"GPU detected: {gpus}")
        else:
            logger.warning("No GPU detected. Training on CPU will be slower. Google Colab GPU recommended.")
        return tf
    except ImportError:
        logger.error("TensorFlow is not installed. Run: pip install tensorflow")
        sys.exit(1)

def build_model(tf, num_classes: int = 38, input_shape: Tuple[int, int, int] = (224, 224, 3)):
    """
    Builds MobileNetV2 transfer learning architecture.
    Pre-trained on ImageNet with frozen feature extractor and custom classification head.
    """
    from tensorflow.keras.applications import MobileNetV2
    from tensorflow.keras import layers, models

    # Base pre-trained model
    base_model = MobileNetV2(
        input_shape=input_shape,
        include_top=False,
        weights="imagenet",
    )
    base_model.trainable = False  # Freeze base feature extractor for Phase 1

    # Data augmentation pipeline
    data_augmentation = models.Sequential([
        layers.RandomFlip("horizontal_and_vertical"),
        layers.RandomRotation(0.15),
        layers.RandomZoom(0.15),
        layers.RandomContrast(0.1),
    ], name="data_augmentation")

    # Inputs and preprocessing
    inputs = layers.Input(shape=input_shape)
    x = data_augmentation(inputs)
    # MobileNetV2 expects [-1, 1] input range
    x = layers.Rescaling(1.0 / 127.5, offset=-1.0)(x)
    x = base_model(x, training=False)

    # Classification Head
    x = layers.GlobalAveragePooling2D(name="global_avg_pool")(x)
    x = layers.BatchNormalization()(x)
    x = layers.Dense(256, activation="relu", name="dense_256")(x)
    x = layers.Dropout(0.35, name="dropout")(x)
    outputs = layers.Dense(num_classes, activation="softmax", name="predictions")(x)

    model = models.Model(inputs=inputs, outputs=outputs, name="CropDoctor_MobileNetV2")
    return model, base_model

def train(
    dataset_dir: str,
    output_model_path: str = "models/crop_disease_model.h5",
    batch_size: int = 32,
    epochs_phase1: int = 10,
    epochs_phase2: int = 10,
):
    tf = check_dependencies()
    from tensorflow.keras import optimizers, callbacks

    os.makedirs(os.path.dirname(output_model_path), exist_ok=True)

    logger.info(f"Loading PlantVillage dataset from: {dataset_dir}")
    if not os.path.exists(dataset_dir):
        logger.error(f"Dataset directory '{dataset_dir}' does not exist.")
        logger.info("Please download the PlantVillage dataset using:")
        logger.info("  kaggle datasets download -d emmarex/plantdisease")
        sys.exit(1)

    # 1. Load Train and Validation Splits
    has_train_subfolder = os.path.isdir(os.path.join(dataset_dir, "train"))
    has_val_subfolder = os.path.isdir(os.path.join(dataset_dir, "val"))

    if has_train_subfolder and has_val_subfolder:
        logger.info(f"Detected dedicated 'train' and 'val' directories inside {dataset_dir}.")
        train_dir = os.path.join(dataset_dir, "train")
        val_dir = os.path.join(dataset_dir, "val")

        train_ds = tf.keras.utils.image_dataset_from_directory(
            train_dir,
            seed=42,
            image_size=(224, 224),
            batch_size=batch_size,
            label_mode="categorical",
        )

        val_ds = tf.keras.utils.image_dataset_from_directory(
            val_dir,
            seed=42,
            image_size=(224, 224),
            batch_size=batch_size,
            label_mode="categorical",
        )
    else:
        train_ds = tf.keras.utils.image_dataset_from_directory(
            dataset_dir,
            validation_split=0.2,
            subset="training",
            seed=42,
            image_size=(224, 224),
            batch_size=batch_size,
            label_mode="categorical",
        )

        val_ds = tf.keras.utils.image_dataset_from_directory(
            dataset_dir,
            validation_split=0.2,
            subset="validation",
            seed=42,
            image_size=(224, 224),
            batch_size=batch_size,
            label_mode="categorical",
        )

    class_names = train_ds.class_names
    num_classes = len(class_names)
    logger.info(f"Identified {num_classes} classes.")

    # Save class names mapping
    class_map_file = os.path.join(os.path.dirname(output_model_path), "class_names.json")
    with open(class_map_file, "w") as f:
        json.dump(class_names, f, indent=2)
    logger.info(f"Saved class names to {class_map_file}")

    # Optimize pipeline with prefetching
    AUTOTUNE = tf.data.AUTOTUNE
    train_ds = train_ds.prefetch(buffer_size=AUTOTUNE)
    val_ds = val_ds.prefetch(buffer_size=AUTOTUNE)

    # 2. Build Model
    model, base_model = build_model(tf, num_classes=num_classes)
    model.summary()

    # Callbacks
    cb_list = [
        callbacks.EarlyStopping(monitor="val_loss", patience=4, restore_best_weights=True),
        callbacks.ReduceLROnPlateau(monitor="val_loss", factor=0.2, patience=2, min_lr=1e-6),
        callbacks.ModelCheckpoint(
            output_model_path,
            monitor="val_accuracy",
            save_best_only=True,
            verbose=1,
        ),
    ]

    # --- Phase 1: Train Top Classification Head ---
    logger.info(">>> Phase 1: Training Classification Head (Base Model Frozen) <<<")
    model.compile(
        optimizer=optimizers.Adam(learning_rate=1e-3),
        loss="categorical_crossentropy",
        metrics=["accuracy"],
    )

    history_phase1 = model.fit(
        train_ds,
        validation_data=val_ds,
        epochs=epochs_phase1,
        callbacks=cb_list,
    )

    # --- Phase 2: Fine-Tuning Top Layers of MobileNetV2 ---
    logger.info(">>> Phase 2: Fine-Tuning MobileNetV2 Base Model <<<")
    base_model.trainable = True
    # Freeze the first 100 layers of MobileNetV2, fine-tune the rest
    for layer in base_model.layers[:100]:
        layer.trainable = False

    model.compile(
        optimizer=optimizers.Adam(learning_rate=1e-5),  # Low learning rate for fine-tuning
        loss="categorical_crossentropy",
        metrics=["accuracy"],
    )

    history_phase2 = model.fit(
        train_ds,
        validation_data=val_ds,
        epochs=epochs_phase2,
        callbacks=cb_list,
    )

    # Save final model
    model.save(output_model_path)
    logger.info(f"Model saved successfully to: {output_model_path}")

    # Export TFLite version
    try:
        tflite_path = output_model_path.replace(".h5", ".tflite")
        converter = tf.lite.TFLiteConverter.from_keras_model(model)
        tflite_model = converter.convert()
        with open(tflite_path, "wb") as f:
            f.write(tflite_model)
        logger.info(f"Exported TFLite model to: {tflite_path}")
    except Exception as e:
        logger.warning(f"TFLite export error: {e}")

if __name__ == "__main__":
    import argparse
    parser = argparse.ArgumentParser(description="Train MobileNetV2 on PlantVillage dataset")
    parser.add_argument("--data_dir", type=str, default="data/plantvillage", help="Path to PlantVillage dataset folder")
    parser.add_argument("--output", type=str, default="models/crop_disease_model.h5", help="Output .h5 model path")
    parser.add_argument("--epochs", type=int, default=10, help="Epochs per phase")
    parser.add_argument("--batch_size", type=int, default=32, help="Batch size")

    args = parser.parse_args()
    train(
        dataset_dir=args.data_dir,
        output_model_path=args.output,
        batch_size=args.batch_size,
        epochs_phase1=args.epochs,
        epochs_phase2=args.epochs,
    )
