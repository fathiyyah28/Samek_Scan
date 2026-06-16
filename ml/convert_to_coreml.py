import os
import tensorflow as tf

# Suppress warnings if coremltools is not installed yet
try:
    import coremltools as ct
except ImportError:
    ct = None

BASE_DIR = os.path.dirname(os.path.abspath(__file__))
MODEL_PATH = os.path.join(BASE_DIR, 'model.keras')
COREML_PATH = os.path.join(BASE_DIR, 'SamekScanClassifier.mlmodel')

def convert():
    if ct is None:
        print("Error: 'coremltools' package is not installed. Please install it using: pip install coremltools")
        return

    if not os.path.exists(MODEL_PATH):
        print(f"Error: Keras model {MODEL_PATH} not found. Please run train.py first.")
        return
        
    print("Loading Keras model...")
    keras_model = tf.keras.models.load_model(MODEL_PATH)
    
    # Get input layer name from Keras model
    input_name = keras_model.inputs[0].name.split(':')[0]
    print(f"Model input layer name: {input_name}")
    
    print("Converting Keras model to CoreML format...")
    
    # CoreML expects images as input.
    # The Keras model contains a Rescaling(1./255) layer as its first layer.
    # Therefore, we configure the CoreML input to accept a standard image 
    # and pass it without scaling (scale=1.0) because Rescaling is handled inside the model graph.
    image_input = ct.ImageType(
        name=input_name,
        shape=(1, 224, 224, 3),
        scale=1.0,
        bias=[0, 0, 0]
    )
    
    classifier_config = ct.ClassifierConfig(['Asli', 'Mesin'])
    
    # Perform conversion
    model_coreml = ct.convert(
        keras_model,
        inputs=[image_input],
        classifier_config=classifier_config
    )
    
    # Set model metadata
    model_coreml.author = "Samek-Scan Team"
    model_coreml.license = "MIT"
    model_coreml.short_description = "Classifies Sulam Kapalo Samek (handmade vs machine embroidery) using macro-texture images."
    
    # Save the CoreML model
    model_coreml.save(COREML_PATH)
    print(f"CoreML model successfully converted and saved to {COREML_PATH}")

if __name__ == "__main__":
    convert()
