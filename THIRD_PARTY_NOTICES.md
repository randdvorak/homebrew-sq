# Third-party notices

## MLX (built into the sq binary)

sq builds and includes MLX and MLX Swift (ml-explore/mlx-swift 0.33.0, MLX 0.32.0), Apple's
machine-learning framework for Apple silicon. It runs the model on the GPU through Metal.

MIT License. Copyright (c) 2023 ml-explore.
Full text: `licenses/mlx-swift-MIT.txt`.

MLX includes third-party software with its own licences (PocketFFT, metal-cpp, gguf-tools,
nlohmann json). Their licence texts are in `licenses/mlx-swift-ACKNOWLEDGMENTS.md`.
MLX Swift depends on swift-numerics (Apple), licensed under the Apache License, Version 2.0
(`licenses/Apache-2.0.txt`).

## Qwen2.5-Coder-1.5B-Instruct (the model, downloaded separately)

The model sq downloads (`model-q4q6.tar`) is a modified version of Qwen2.5-Coder-1.5B-Instruct
by the Qwen team, Alibaba Cloud (https://huggingface.co/Qwen/Qwen2.5-Coder-1.5B-Instruct),
licensed under the Apache License, Version 2.0. Full text: `licenses/Apache-2.0.txt`.

Modifications (by Rand Dvorak, 2026): fine-tuned with LoRA (rank 16) on a synthetic dataset of English requests paired
with macOS Spotlight queries, merged into the base weights, and quantized to mixed 4/6-bit for MLX.
The training data was generated from templates and a list of public Spotlight attribute
names and type identifiers; it contains no personal files or file names.

Note: only the 1.5B (and 7B) Qwen2.5-Coder models are Apache-2.0. The 3B model has a different
licence (Qwen Research License), so it is not distributed with sq.

## Spotlight attribute and type lists (built into the sq binary)

`attr_types.tsv` lists public kMDItem attribute names from Apple's metadata schema. `known_utis.txt`
lists Uniform Type Identifiers declared by macOS and its bundled apps. Both are facts about the
operating system, compiled for this project.
