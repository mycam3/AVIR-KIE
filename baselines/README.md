# Comparative Baseline Implementations

This directory preserves the standalone implementations and inference scripts for the baseline architectures evaluated in **Chapter III (Literature Review)** and **Chapter VI (Results & Discussion)** of the Capstone Project:

## 1. Architectural Taxonomy

| Generation | Document AI Paradigm | Source Script | Benchmark Role |
| :--- | :--- | :--- | :--- |
| **Gen 1** | Two-Stage Heuristic | `baseline_rule_based.py` | DeepSeek-OCR text recognition paired with regular expression coordinate matching (Macro-F1: 52.42%). |
| **Gen 2** | Two-Stage Cascaded OCR+NLP | `baseline_craft_vietocr.py` & `baseline_phobert_ner.py` | CRAFT character affinity detector + VietOCR Transformer recognition + PhoBERT token classifier. |
| **Gen 3** | Multimodal Discriminative Transformer | `baseline_layoutlmv3.py` | LayoutLMv3 multimodal token classification with 2D bounding boxes (requires external OCR). |
| **Gen 4** | End-to-End Generative VLM | `training/train_qwen3_vl_qlora_v2.py` | Proposed Qwen3-VL (8B) adapted via 4-bit QLoRA and hierarchical Prompt v2 (Macro-F1: 93.35%). |

## 2. Why Preserve Baseline Scripts?

1. **Empirical Reproducibility:** Substantiates all baseline figures reported in Table VI.1 (Phase 1 Screening) and Table VI.4 (Per-field breakdowns).
2. **Examiner Verification:** Proves to the thesis evaluation committee that baseline comparisons were empirically evaluated on identical Vietnamese test data, rather than sourced from external literature.
