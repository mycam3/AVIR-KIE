# AVIR-KIE: Key Information Extraction from Vietnamese Invoices & Receipts

**Deep learning-based layout analysis and key information extraction (KIE) for Vietnamese invoices and retail receipts**, built as a Vision-Language Model pipeline (Qwen3-VL 8B + 4-bit QLoRA) with a FastAPI backend and a Next.js web app.

> Capstone project (AIP491), B.Sc. in Artificial Intelligence, FPT University Ho Chi Minh City, 2026.

<p align="center"><img src="assets/demo_extraction.jpg" width="900" alt="AVIR-KIE web app: a receipt image on the left, extracted seller, timestamp, line items and total on the right, with an arithmetic check"/></p>
<p align="center"><em>Web app: upload or photograph a receipt, get structured fields and line items, with an automatic check that items add up to the total.</em></p>

---

## 1. Highlights

| Metric | Result |
| :--- | :--- |
| **Macro-F1** (1,166-document held-out test set) | **93.35%** |
| Line-item recall | **98.63%** |
| Out-of-domain F1 / item recall (499 real MC-OCR receipts) | **74.1% / 88.3%** |
| Inference latency | **8.25 s / document** on one RTX 5060 Ti 16 GB |

Compared with earlier paradigms on the same 1,166-receipt test set:

| Approach | Latency | Item recall | Macro-F1 |
| :--- | ---: | ---: | ---: |
| DeepSeek-OCR + Regex (rule-based) | 7.78 s | 32.42% | 52.42% |
| DeepSeek-OCR + Qwen2.5-7B (OCR + LLM) | 12.57 s | 86.38% | 66.93% |
| MiniCPM-V 2.6 8B (zero-shot VLM) | 15.60 s | 54.22% | 42.92% |
| Qwen3-VL 8B base (zero-shot, Prompt v2) | 22.72 s | 97.94% | 86.89% |
| **Qwen3-VL 8B + QLoRA + Prompt v2 (ours)** | **8.25 s** | **98.63%** | **93.35%** |

## 2. What it does

- Replaces a fragile multi-stage OCR pipeline (CRAFT → VietOCR → PhoBERT / LayoutLMv3) with a single **end-to-end vision-language model** that reads an invoice image and returns structured JSON (key fields and line items).
- **Fine-tuning:** Qwen3-VL (8B) with 4-bit QLoRA (rank 16, alpha 32) and a hierarchical multi-line output schema ("Prompt v2").
- **Data:** 12,799 Vietnamese receipt images: 9,975 synthetic (14 templates rendered with Playwright), 1,678 real captures, and 1,146 MC-OCR 2021 receipts as an out-of-domain reference. Split 9,322 / 1,165 / 1,166 (train / val / test). Labelled with a hybrid OCR + LLM (Gemini) pipeline.
- **Preprocessing:** YOLO11s-Pose quadrilateral detection for perspective correction, EXIF normalisation.
- **Accounting check:** sums the line-item amounts and flags the receipt for manual review when the difference from the printed total exceeds 5%.
- **App:** FastAPI inference service + Next.js dashboard (upload, extraction, history, chat), mobile capture page, Supabase or SQLite storage.

## 3. Architecture

<p align="center"><img src="assets/architecture.png" width="850" alt="Offline adaptation pipeline (data synthesis, preprocessing, QLoRA fine-tuning, adapter export) feeding an online runtime microservice (ingestion, GPU inference, output validation, web UI)"/></p>

- **Offline:** synthesize and capture data, preprocess, fine-tune Qwen3-VL-8B-Instruct with 4-bit NF4 QLoRA (r = 16, alpha = 32, dropout 0.05, on all attention and MLP projections). One epoch (1,166 steps) took about 4 hours with 7.2 GB peak VRAM on a 16 GB consumer GPU.
- **Online:** FastAPI receives an image, runs the 4-bit base model + LoRA adapter, validates the JSON schema and the arithmetic, and returns results to the Next.js UI.

## 4. Results

<p align="center"><img src="assets/overall_performance.png" width="850" alt="Bar chart of Macro-F1, exact match and line-item recall for seven systems; the proposed Qwen3-VL LoRA v2 leads with 93.3% Macro-F1 and 98.6% item recall"/></p>

**Accuracy vs. speed.** Fine-tuning is the only approach that is both accurate (over 90% Macro-F1) and fast (under 10 s per receipt). It is also almost 3x faster than the zero-shot base model.

<p align="center"><img src="assets/ablation.png" width="800" alt="Ablation: Macro-F1 and line-item recall for zero-shot vs QLoRA under Prompt v1 and Prompt v2"/></p>

**Per field.** Header fields (seller, timestamp, total) reach 98 to 99% F1. The hardest fields are item quantity and unit price.

<p align="center"><img src="assets/per_field_f1.png" width="850" alt="Heatmap of F1 per field for each system across 8 receipt fields"/></p>

**Out of domain.** On 499 real MC-OCR 2021 receipts the model was never trained on, it reaches 74.1% Macro-F1, 88.3% item recall and 98.4% valid JSON.

## 5. Tech stack

Python, PyTorch, Hugging Face Transformers, PEFT / QLoRA, bitsandbytes, PaddleOCR, YOLO, PhoBERT, LayoutLMv3, FastAPI, Next.js (TypeScript, Tailwind), Supabase / PostgreSQL, Docker.

## 6. Repository Structure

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


## 7. Hardware Environment

All experiments, fine-tuning checkpoints, and latency measurements were executed on the team's dedicated workstation:
- **GPU:** NVIDIA GeForce RTX 5060 Ti (16 GB GDDR7, 128-bit bus width, 448 GB/s bandwidth)
- **CPU:** AMD Ryzen 7 7700X (8 cores / 16 threads, up to 5.4 GHz)
- **System Memory:** 32 GB DDR5-5600
- **Operating System:** Pop!_OS 22.04 LTS (Kernel 6.9.3-generic, Driver 580.173.02, CUDA 13.0)

---

## 8. Dataset, model weights and demo video

- **Dataset:** [Cammy154/vietinvoice-kie](https://huggingface.co/datasets/Cammy154/vietinvoice-kie) on Hugging Face (synthetic 10K set and real-world set; access on request).
- **LoRA checkpoint** (~61 MB) and **demo video**: [Demo](https://drive.google.com/file/d/1_A5RiDu60fMadp8g7Isn39i6Ry0bjaK9/view?usp=drive_link)
- Five sample receipts are included in `backend/templates_images/` for a quick test.

## 9. Team

Capstone team GSU26AI01, supervised by Mr. Nguyễn Hồng Hải (FPT University HCMC):
Hà Minh Dũng (lead), Nguyễn Phước Đại, **Nguyễn Thị Mỹ Cẩm**, Nguyễn Khắc Vương.

### My contribution (Nguyễn Thị Mỹ Cẩm, AI Engineer)

- **Real-world data:** collected and curated **VietInvoice-Real**, 1,678 photos of physical Vietnamese receipts used for training and for testing on real capture conditions.
- **Performance profiling:** measured inference latency and GPU memory for the benchmarked models, the basis of the latency vs. Macro-F1 analysis (QLoRA model: 8.25 s/receipt vs. 22.72 s for the zero-shot base).
- **Frontend:** built the Next.js 14 + Tailwind CSS web app: extraction view, side-by-side model comparison, Q&A chat, receipt history and the mobile capture page.
