# AVIR-KIE: Key Information Extraction from Vietnamese Invoices & Receipts

**Deep learning-based layout analysis and key information extraction (KIE) for Vietnamese invoices and retail receipts**, built as a Vision-Language Model pipeline (Qwen3-VL 8B + 4-bit QLoRA) with a FastAPI backend and a Next.js web app.

> Capstone project (AIP491), B.Sc. in Artificial Intelligence, FPT University Ho Chi Minh City, 2026.

<p align="center"><img src="backend/templates_images/highland_template.jpg" width="260" alt="Sample receipt"/></p>

---

## 1. Highlights

| Metric | Result |
| :--- | :--- |
| **Macro-F1** (1,166-document held-out test set) | **93.35%** |
| Line-item recall | **98.63%** |
| Out-of-domain F1 / item recall (499 real MC-OCR receipts) | **74.1% / 88.3%** |
| Inference latency | **8.25 s / document** on one RTX 5060 Ti 16 GB |

Compared with earlier paradigms on the same test data:

| Approach | Macro-F1 |
| :--- | :--- |
| Regex + OCR (rule-based) | 52.42% |
| OCR + LLM (two-stage) | 66.93% |
| MiniCPM-V (zero-shot VLM) | 42.92% |
| **Qwen3-VL 8B + QLoRA + Prompt v2 (ours)** | **93.35%** |

## 2. What it does

- Replaces a fragile multi-stage OCR pipeline (CRAFT → VietOCR → PhoBERT / LayoutLMv3) with a single **end-to-end vision-language model** that reads an invoice image and returns structured JSON (key fields and line items).
- **Fine-tuning:** Qwen3-VL (8B) with 4-bit QLoRA (rank 16, alpha 32) and a hierarchical multi-line output schema ("Prompt v2").
- **Data:** ~12K Vietnamese invoice/receipt images (synthetic templates rendered with Playwright, real photos, MC-OCR 2021), labelled with a hybrid OCR + LLM (Gemini) pipeline.
- **Preprocessing:** YOLO11s-Pose quadrilateral detection for perspective correction, EXIF normalisation.
- **Accounting check:** automatic arithmetic cross-verification (line items vs. subtotal / tax / total).
- **App:** FastAPI inference service + Next.js dashboard (upload, extraction, history, chat), mobile capture page, Supabase or SQLite storage.

## 3. Tech stack

Python, PyTorch, Hugging Face Transformers, PEFT / QLoRA, bitsandbytes, PaddleOCR, YOLO, PhoBERT, LayoutLMv3, FastAPI, Next.js (TypeScript, Tailwind), Supabase / PostgreSQL, Docker.

## 4. Repository Structure

```text
AVIR-KIE/
├── README.md                      # Comprehensive user & examiner guide
├── requirements.txt               # Unified Python dependencies
├── start_demo.bat                 # 1-Click launcher for Windows
├── start_demo.sh                  # 1-Click launcher for Linux / Mac
├── docker-compose.yml             # Containerized full-stack deployment
│
├── backend/                       # FastAPI Asynchronous Microservice (Port 8000)
│   ├── api.py                     # Main API router (/predict, /chat, /history, /gpu)
│   ├── two_stage_spatial.py       # Two-Stage Hybrid Baseline (PaddleOCR + Spatial Grouping + Qwen2.5)
│   ├── auth_routes.py             # Multi-tenant auth & 1-click demo accounts
│   ├── database.py                # Supabase PostgreSQL & local SQLite ledger
│   ├── document_processor.py      # EXIF normalization and image bounding
│   ├── yolo_cropper.py            # YOLO11s-Pose quadrilateral perspective correction
│   ├── inference_engine.py        # PEFT adapter dispatcher & clean VRAM eviction
│   ├── supabase_client.py         # Cloud image upload & synchronization
│   └── templates_images/          # 5 retail preset samples (WinMart, Highlands, etc.)
│
├── frontend/                      # Next.js 14 Single-Page Application (Port 3000)
│   ├── src/app/page.tsx           # Interactive 4-tab dashboard
│   ├── src/app/mobile-capture/    # Lightweight smartphone camera uploader
│   ├── package.json               # Next.js & Tailwind dependencies
│   └── next.config.ts             # API reverse proxy rewrites
│
├── training/                      # Qwen3-VL 4-Bit QLoRA Fine-Tuning & Serving Suite
│   ├── serve_qwen3.py             # High-performance FastAPI GPU inference engine (PEFT & Two-Stage)
│   ├── train_qwen3_vl_qlora_v2.py # Core training script with token masking collator fix
│   ├── prepare_dataset.py         # Prompt v2 JSONL formatting pipeline
│   ├── chat_template.jinja        # Multimodal chat prompt template
│   └── adapter_config.json        # LoRA rank=16, alpha=32 target module config
│
├── evaluation/                    # Rigorous Benchmarking Suite
│   ├── benchmark_vietinvoice_1166.py # Evaluation on 1,166 held-out test split
│   ├── benchmark_mcocr_499.py     # Out-of-domain evaluation on 499 physical receipts
│   └── kie_full_evaluator.py      # Metric calculations (Exact Match, Levenshtein, F1)
│
├── baselines/                     # Comparative Baseline Models (Defense Evidence)
│   ├── README.md                  # Detailed paradigm taxonomy and rationale
│   ├── baseline_rule_based.py     # Gen 1: DeepSeek-OCR + Heuristic Regex
│   ├── baseline_craft_vietocr.py  # Gen 2: CRAFT text detector + VietOCR recognizer
│   ├── baseline_phobert_ner.py    # Gen 2: PhoBERT token classification
│   └── baseline_layoutlmv3.py     # Gen 3: LayoutLMv3 multimodal transformer
│
└── notebooks/                     # Cloud Reproducibility Notebooks
    ├── PhoBERT_Kaggle_v2.ipynb    # PhoBERT training on Kaggle
    └── LayoutLMv3_Kaggle_v2.ipynb # LayoutLMv3 multimodal training on Kaggle
```

---

## 5. Quick Start (Running the Live Demo)

### Option A: 1-Click Launch (Windows)
Double-click `start_demo.bat`. This automatically:
1. Starts the FastAPI backend on `http://localhost:8000`
2. Starts the Next.js frontend on `http://localhost:3000`
3. Opens your default web browser to `http://localhost:3000`

### Option B: 1-Click Launch (Linux / macOS)
```bash
chmod +x start_demo.sh
./start_demo.sh
```

### Option C: Manual Launch
0. **Config (optional):** copy `backend/.env.example` to `backend/.env` and `frontend/.env.example` to `frontend/.env.local`. Without Supabase credentials the backend falls back to a local SQLite database.
1. **Backend:**
   ```bash
   pip install -r requirements.txt
   cd backend
   python -m uvicorn api:app --host 0.0.0.0 --port 8000
   ```
2. **Frontend:**
   ```bash
   cd frontend
   npm install
   npm run build
   npm run start -- -p 3000
   ```
3. Open `http://localhost:3000` in your browser. Log in with one of the local demo accounts seeded in `database/seed_data.sql`.

---

## 6. Hardware Environment

All experiments, fine-tuning checkpoints, and latency measurements were executed on the team's dedicated workstation:
- **GPU:** NVIDIA GeForce RTX 5060 Ti (16 GB GDDR7, 128-bit bus width, 448 GB/s bandwidth)
- **CPU:** AMD Ryzen 7 7700X (8 cores / 16 threads, up to 5.4 GHz)
- **System Memory:** 32 GB DDR5-5600
- **Operating System:** Pop!_OS 22.04 LTS (Kernel 6.9.3-generic, Driver 580.173.02, CUDA 13.0)

---

## 7. Dataset, model weights and demo video

- **Dataset:** [Cammy154/vietinvoice-kie](https://huggingface.co/datasets/Cammy154/vietinvoice-kie) on Hugging Face (synthetic 10K set and real-world set; access on request).
- **LoRA checkpoint** (~61 MB) and **demo video**: available on request.
- Five sample receipts are included in `backend/templates_images/` for a quick test.

## 8. Team

Capstone team GSU26AI01, supervised by Mr. Nguyễn Hồng Hải (FPT University HCMC):
Hà Minh Dũng (lead), Nguyễn Phước Đại, **Nguyễn Thị Mỹ Cẩm**, Nguyễn Khắc Vương.
