# Third-party notices

## llama.cpp / ggml (built into the sq binary)

sq statically links llama.cpp and ggml, release b11429 (llama.cpp 0.6.0, ggml 0.26.0,
commit d812350), built from source with Metal and Accelerate enabled.

MIT License. Copyright (c) 2023-2026 The ggml authors.
Full text: `licenses/llama.cpp-MIT.txt`.

## Qwen2.5-Coder-1.5B-Instruct (the model, downloaded separately)

The model sq downloads (`spotlight-1.5b-q4_k_m.gguf`) is a modified version of
Qwen2.5-Coder-1.5B-Instruct by the Qwen team, Alibaba Cloud
(https://huggingface.co/Qwen/Qwen2.5-Coder-1.5B-Instruct), licensed under the Apache License,
Version 2.0. Full text: `licenses/Apache-2.0.txt`.

Modifications (by Rand Dvorak, 2026): fine-tuned with LoRA (rank 16) on a synthetic dataset of English requests paired
with macOS Spotlight queries, merged into the base weights, converted to GGUF and quantized to
Q4_K_M. The training data was generated from templates and a list of public Spotlight attribute
names and type identifiers; it contains no personal files or file names.

Note: only the 1.5B (and 7B) Qwen2.5-Coder models are Apache-2.0. The 3B model has a different
licence (Qwen Research License), so it is not distributed with sq.

## Spotlight attribute and type lists (built into the sq binary)

`attr_types.tsv` lists public kMDItem attribute names from Apple's metadata schema. `known_utis.txt`
lists Uniform Type Identifiers declared by macOS and its bundled apps. Both are facts about the
operating system, compiled for this project.
