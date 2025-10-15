
import os
from flask import Flask, jsonify, render_template
import pymysql
from dotenv import load_dotenv

load_dotenv()

# --- Config ---
DB_HOST = os.getenv("DB_HOST", "localhost")
DB_USER = os.getenv("DB_USER", "root")
DB_PASS = os.getenv("DB_PASS", "")
DB_NAME = os.getenv("DB_NAME", "bookstore")

S3_BUCKET = os.getenv("S3_BUCKET", "bookstore-covers-estefania")
S3_REGION = os.getenv("S3_REGION", "us-east-2")  # ajusta con tu región real

app = Flask(__name__)

def get_db():
    return pymysql.connect(
        host=DB_HOST,
        user=DB_USER,
        password=DB_PASS,
        database=DB_NAME,
        cursorclass=pymysql.cursors.DictCursor,
    )

def build_cover_url(s3_key, bucket=None):
    bucket = bucket or S3_BUCKET
    return f"https://{bucket}.s3.{S3_REGION}.amazonaws.com/{s3_key}"

@app.get("/health")
def health():
    return {"status": "ok"}

@app.get("/books")
def list_books():
    try:
        conn = get_db()
        with conn.cursor() as cur:
            cur.execute("SELECT id, title, author, price, s3_key, s3_bucket FROM books")
            rows = cur.fetchall()
        conn.close()

        for r in rows:
            key = r.get("s3_key")
            bucket = r.get("s3_bucket") or S3_BUCKET
            r["cover_url"] = build_cover_url(key, bucket)
        return jsonify(rows)
    except Exception as e:
        return jsonify({"error": str(e)}), 500

@app.get("/")
def home():
    return render_template("index.html")

if __name__ == "__main__":
    app.run(host="0.0.0.0", port=int(os.getenv("PORT", "5000")), debug=True)
