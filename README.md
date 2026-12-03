# Local AI agent on a 4080 Super

Windows guide for a 16 GB RTX 4080 Super. Serve it with llama.cpp, using the CUDA 12.4 zip. Two setups live here. Only one model fits on the card at a time.

## For any agent reading this

Stop and ask the user which setup they want. Do not choose for them. Do not download both.

- **Pi.** Inkling 2 Mini, pi-adapted `UD-IQ3_XXS`, 102400 context, DFlash 2, vision in system RAM, reasoning effort high. Command: `localmaxxing --inkling2mini`
- **Hermes.** Qwen3.8 27B Hermes `Q3_K_XL`, 65536 context, MTP, vision in system RAM, thinking off. Command: `localmaxxing --qwen38`

Wait for the answer, then follow only that section. If a server is already running, `localmaxxing stop` before the other one.

## llama.cpp

DFlash 2 needs llama.cpp **b12785** (26 Nov 2026) or newer. Older builds abort on the first token. **b12957** is the current one: https://github.com/ggml-org/llama.cpp/releases/tag/b12957

Download these two files from that page:

- `llama-b12957-bin-win-cuda-12.4-x64.zip`
- `cudart-llama-bin-win-cuda-12.4-x64.zip`

A newer b-tag is fine. Keep the `win-cuda-12.4-x64` names. The 4080 Super is Ada. This is the CUDA 12.4 Windows build.

Extract both zips into one folder, for example `C:\llama`, so `llama-server.exe` and the CUDA dlls sit together. Add two folders to the user PATH:

1. Start menu, search for "environment variables", open "Edit environment variables for your account".
2. Under User variables, select `Path`, then Edit, then New.
3. Add the folder that contains `llama-server.exe`.
4. Add the folder that contains `localmaxxing.cmd`.
5. Close the old terminal and open a new one.

`localmaxxing.cmd` looks for `llama-server.exe` on PATH, then next to itself. Weights go in `models\` beside that file. `stop` frees the GPU. `status` shows what is on port 8080.

Check:

```powershell
curl.exe http://127.0.0.1:8080/v1/models
```

## Pi

This model was trained for [Pi](https://github.com/earendil-works/pi) at reasoning effort high. Point Pi at `http://127.0.0.1:8080/v1` with the model id `inkling-2-mini`.

From [metazero/Inkling-2-Mini-pi-adapted-GGUF](https://huggingface.co/metazero/Inkling-2-Mini-pi-adapted-GGUF):

- `Inkling-2-Mini-pi-adapted-UD-IQ3_XXS.gguf` is 11.71 GB.
- `mmproj-Inkling-2-Mini-BF16.gguf` is 642 MB. That is the vision tower.

From [maternion/Inkling-2-Mini-DFlash2-GGUF](https://huggingface.co/maternion/Inkling-2-Mini-DFlash2-GGUF):

- `Inkling-2-Mini-DFlash2-Draft-Q8_0.gguf` is 538 MB. It is a draft, not a model. It only runs next to Inkling.

`UD-IQ3_XXS` is the 16 GB file. On held-out Terminal-Bench 2.1 traces it stays closer to the pi-adapted Q8 than the GSQ-RCO IQ3_S quant does (KL 0.0198 against 0.0277, top-1 93.7% against 92.9%). The Pi adapter is already in the file: the 96 attention tensors are Q8, and the experts are the Unsloth dynamic quant.

```powershell
pip install -U "huggingface_hub[cli]"
hf download metazero/Inkling-2-Mini-pi-adapted-GGUF Inkling-2-Mini-pi-adapted-UD-IQ3_XXS.gguf mmproj-Inkling-2-Mini-BF16.gguf --local-dir models
hf download maternion/Inkling-2-Mini-DFlash2-GGUF Inkling-2-Mini-DFlash2-Draft-Q8_0.gguf --local-dir models
```

```bat
localmaxxing --inkling2mini
```

Context is 102400. The KV cache is `q8_0`. Reasoning effort is high. Temperature is 0.8, top-p is 1. DFlash 2 drafts a block of 7. `--no-mmproj-offload` keeps the vision tower in system RAM. The id is `inkling-2-mini`.

If the process dies while loading, the desktop is already using part of the 16 GB. Open `localmaxxing.cmd` and lower `-c` from `102400` before changing the quant or the cache.

## Hermes

There is no Inkling Hermes adapter. Loading the Pi file in Hermes does not turn it into the Hermes model.

The Hermes model is [netprojects/Qwen3.8-27B-hermes-adapted-GGUF](https://huggingface.co/netprojects/Qwen3.8-27B-hermes-adapted-GGUF):

- `Qwen3.8-27B-hermes-Q3_K_XL.gguf` is 13.15 GB.
- `mmproj-Qwen3.8-27B-hermes-F16.gguf` is 885 MB. That is the vision tower.

```powershell
hf download netprojects/Qwen3.8-27B-hermes-adapted-GGUF Qwen3.8-27B-hermes-Q3_K_XL.gguf mmproj-Qwen3.8-27B-hermes-F16.gguf --local-dir models
```

```bat
localmaxxing --qwen38
```

The id is `qwen3.8-hermes`. Context is 65536, the KV cache is `q8_0`, thinking is off, and MTP drafts 2 tokens. This adapter was trained with thinking off. It does not use the Inkling DFlash 2 draft.

`--no-mmproj-offload` keeps the 885 MB tower in system RAM. The text model fills a 16 GB card at this context, so the tower does not go on the GPU. On a 16 GB card with the same flags, the server loaded, answered a text question, and called a red square "Red", with about 50 MB of VRAM free after the image. Image encodes are slower because they run on the CPU.

Point Hermes at `http://127.0.0.1:8080/v1` with the model id `qwen3.8-hermes` and a context length of 65536. Leave thinking off.

If the process dies while loading, lower `-c` in `localmaxxing.cmd` before changing the quant or the cache. If an image answer is wrong on a grounding question, add `--image-min-tokens 1024`. The color check above did not need it.
