import torch
from flask import Flask, request, jsonify
from flask_cors import CORS
from transformers import RobertaForSequenceClassification, AutoTokenizer
from underthesea import word_tokenize

# ========== Khởi tạo Flask App ==========
app = Flask(__name__)
CORS(app)  # Cho phép Flutter gọi API cross-origin

# ========== Load PhoBERT Model ==========
MODEL_NAME = "wonrax/phobert-base-vietnamese-sentiment"
print("Loading PhoBERT model... (this may take a minute)")
model = RobertaForSequenceClassification.from_pretrained(MODEL_NAME)
tokenizer = AutoTokenizer.from_pretrained(MODEL_NAME, use_fast=False)
model.eval()  # Chuyển sang chế độ inference
print("Model loaded successfully!")

# ========== Labels ==========
LABELS = ["NEG", "POS", "NEU"]


def word_segment(text: str) -> str:
    """Tách từ tiếng Việt sử dụng underthesea.
    
    PhoBERT yêu cầu đầu vào phải được tách từ trước.
    Ví dụ: 'mô hình rất hay' -> 'mô_hình rất hay'
    """
    return word_tokenize(text, format="text")


def predict_sentiment(text: str) -> dict:
    """Dự đoán cảm xúc cho một đoạn văn bản tiếng Việt."""
    # Bước 1: Tách từ
    segmented_text = word_segment(text)

    # Bước 2: Tokenize
    input_ids = torch.tensor([tokenizer.encode(segmented_text)])

    # Bước 3: Inference
    with torch.no_grad():
        output = model(input_ids)

    # Bước 4: Softmax để lấy xác suất
    probabilities = output.logits.softmax(dim=-1).tolist()[0]

    # Bước 5: Lấy label có xác suất cao nhất
    max_idx = probabilities.index(max(probabilities))

    return {
        "text": text,
        "segmented_text": segmented_text,
        "sentiment": LABELS[max_idx],
        "confidence": round(probabilities[max_idx], 4),
        "probabilities": {
            "NEG": round(probabilities[0], 4),
            "POS": round(probabilities[1], 4),
            "NEU": round(probabilities[2], 4),
        }
    }


# ========== API Endpoints ==========

@app.route("/", methods=["GET"])
def home():
    return jsonify({
        "message": "PhoBERT Vietnamese Sentiment Analysis API",
        "endpoints": {
            "/predict": "POST - Phân tích cảm xúc văn bản tiếng Việt"
        }
    })


@app.route("/predict", methods=["POST"])
def predict():
    """
    API phân tích cảm xúc.
    Request body (JSON): { "text": "Văn bản tiếng Việt cần phân tích" }
    """
    data = request.get_json()

    if not data or "text" not in data:
        return jsonify({"error": "Missing 'text' field in request body"}), 400

    text = data["text"].strip()
    if not text:
        return jsonify({"error": "Text cannot be empty"}), 400

    try:
        result = predict_sentiment(text)
        return jsonify(result)
    except Exception as e:
        return jsonify({"error": str(e)}), 500


# ========== Run Server ==========
if __name__ == "__main__":
    app.run(host="0.0.0.0", port=5001, debug=True)
