# Open Access LLM & Compute Guide (2026 Edition)

This guide distinguishes between the memory you need to *store* a model (Total Params) and the power you need to *run* it (Active Params).

---

## 1. 2026 Model Landscape: Total vs. Active
Modern models use **Mixture-of-Experts (MoE)**. This allows a model to have a massive "brain" (Total) while only using a small portion of it for any single word it generates (Active).

* **Meta Llama 4 Family:**
    * **Maverick (400B):** ~400B total / 17B active. Designed for frontier reasoning and 1M context windows.
    * **Scout (109B):** ~109B total / 17B active. The "prosumer" flagship for coding and complex tasks.
    * **Llama 3.3 (70B):** A dense 70B parameter model; highly reliable for general instruction following.
* **DeepSeek-V4:**
    * **Full Weights (1T):** 1 Trillion total / ~32B active parameters. Currently the top-performing open model for software engineering.
    * **Distill Versions (32B / 70B):** Smaller versions distilled from the 1T monster for easier local hosting.
* **Mistral 3 Series:**
    * **Mistral Large 3 (675B):** 675B total / 41B active parameters. Excellent for multilingual and multimodal tasks.
    * **Ministral 3 (3B, 8B, 14B):** Dense, lightweight models designed for edge devices and mobile phones.
* **Qwen 3 / Qwen 3.5:**
    * **Max (397B):** 397B total / 17B active. A hybrid architecture for native multimodal agents.
    * **Qwen 3 Coder (480B):** 480B total / 35B active. Specialized for repository-level code understanding.
* **Google Gemma 3:**
    * **Available Sizes:** 270M, 1B, 4B, 12B, and 27B parameters. Highly optimized for speed and multimodal inputs.

| Model Family | Total Parameters (Memory) | Active Parameters (Speed) | Primary Strength |
| :--- | :--- | :--- | :--- |
| **Gemma 3 (12B)** | 12B (Dense) | 12B | Ultra-fast on laptops |
| **Llama 4 Scout** | 109B (MoE) | 17B | 10M context window |
| **Llama 4 Maverick**| 400B (MoE) | 17B | Frontier-class reasoning |
| **DeepSeek-V4** | 1 Trillion (MoE) | 32B | Best-in-class coding |

---

## 2. Updated Hardware & Pricing Table
**Crucial:** Use the **Total Parameters** to decide which GPU to buy. Use the **Active Parameters** to estimate how many words per second (tokens) you will get.

| Model Tier | Total Params | Min. VRAM (Q4 Quant) | Recommended Hardware | Est. Price (New) |
| :--- | :--- | :--- | :--- | :--- |
| **Entry** | 1B – 14B | 8GB – 12GB | RTX 4060 Ti / 5060 | $350 – $450 |
| **Mid-Range** | 15B – 35B | 16GB – 24GB | RTX 5070 Ti / 4090 | $900 – $1,800 |
| **Workstation**| 70B – 109B | 48GB – 64GB | 2x RTX 5080 / RTX 6000 Ada | $2,500 – $5,000 |
| **Enthusiast** | 400B+ | 256GB+ | Mac Studio (192GB RAM) / Multi-GPU | $6,000 – $12,000 |
| **Enterprise** | 1T+ | 600GB+ | 8x NVIDIA B200 Cluster | $8 - $20 / hr (Rent) |

---

## 3. Why the Distinction Matters



### Memory = Total Parameters
The "Total Parameters" (e.g., Llama 4 Scout's 109B) tells you if the model will fit on your card. If you try to run a 109B model on an 8GB card, it will "offload" to your system RAM, and your speed will drop from 50 words per second to roughly **0.5 words per second**.

### Speed = Active Parameters
The "Active Parameters" (e.g., Llama 4 Maverick's 17B) tells you how fast it will feel once it's loaded. Because Maverick only "wakes up" 17B parameters at a time, it feels as fast as a small model, even though it has the intelligence and memory of a massive 400B model.

---

## 4. Hardware Cheat Sheet
* **The 4-bit Rule:** For a standard "smart" experience (Q4 quantization), you need roughly **0.7GB to 0.8GB of VRAM per 1 Billion Total Parameters**.
* **Mac Advantage:** If you want to run the 400B Maverick model without a $10,000 server, a **Mac Studio with 192GB of Unified Memory** is the only "consumer" way to do it efficiently in 2026.
* **DeepSeek-V4 Note:** This 1T model is massive. Even at 4-bit, it requires ~600GB of VRAM. Unless you have a multi-GPU server, you should run this via **API** or use a **Distilled 70B version**.

## 3. Quick Hardware Advice

### The "Golden Child" (Budget King)
The **RTX 3090 (24GB)** remains the best value for local LLMs in 2026. You can find them used for **$600–$800**. Two of these linked via NVLink or simple PCIe can run 70B models comfortably for under $1,600.

### Apple Silicon (The Mac Advantage)
Macs use **Unified Memory**, meaning the system RAM is shared with the GPU. 
* A **Mac Studio with 128GB RAM** can run massive models (120B+) that would require multiple professional GPUs on a PC.
* **Cost:** High entry point ($4,000+), but extremely power-efficient and simple to set up.

### Fine-Tuning (Personalization)
To fine-tune a model (training it on your own data), use **QLoRA**. 
* An **8B model** can be fine-tuned on a single **24GB GPU**.
* Standard fine-tuning (non-quantized) generally requires **16GB of VRAM per 1 billion parameters**.