# NEHA'S BACKEND – DO NOT CHANGE
from flask import Flask, request, jsonify
import os
import sqlite3
import numpy as np
from PIL import Image
import tensorflow as tf

app = Flask(__name__)

UPLOAD_FOLDER = "uploads"
DB_PATH = "database.db"
MODEL_PATH = "herbaura.tflite"
LABELS_PATH = "labels.txt"

os.makedirs(UPLOAD_FOLDER, exist_ok=True)

interpreter = tf.lite.Interpreter(model_path=MODEL_PATH)
interpreter.allocate_tensors()
input_details = interpreter.get_input_details()
output_details = interpreter.get_output_details()

labels = []
with open(LABELS_PATH, "r", encoding="utf-8") as f:
    for line in f:
        line = line.strip()
        if ":" in line:
            labels.append(line.split(":", 1)[1].strip())
        else:
            labels.append(line)

def preprocess_image(image_path):
    img = Image.open(image_path).convert("RGB")
    img = img.resize((224, 224))
    img = np.array(img) / 255.0
    img = np.expand_dims(img, axis=0).astype(np.float32)
    return img

@app.route('/scan_plant', methods=['POST'])
def scan_plant():

    if 'image' not in request.files:
        return jsonify({"error": "No image received"}), 400

    image = request.files['image']
    image_path = os.path.join(UPLOAD_FOLDER, image.filename)
    image.save(image_path)

    input_data = preprocess_image(image_path)

    interpreter.set_tensor(input_details[0]['index'], input_data)
    interpreter.invoke()
    output_data = interpreter.get_tensor(output_details[0]['index'])

    predicted_index = int(np.argmax(output_data))
    confidence = float(np.max(output_data))
    predicted_plant = labels[predicted_index]

    return jsonify({
        "plant_name": predicted_plant,
        "confidence": round(confidence * 100, 2)
    })

if __name__ == '__main__':
    app.run(host='0.0.0.0', port=8000, debug=True)
