# Inkling 2 Mini on a 4080 Super

The 4080 Super is a 16 GB Ada card. Serve it with llama.cpp for Windows, using the CUDA 12.4 zip.

This is the Pi setup: the pi-adapted `UD-IQ3_XXS` quant, the BF16 vision projector, a DFlash 2 draft, 81920 context, fp8 KV cache, reasoning effort high, temperature 0.8, top-p 1. The server name is `inkling-2-mini`.

`UD-IQ3_XXS` is the 16 GB file. On held-out Terminal-Bench 2.1 traces it stays closer to the pi-adapted Q8 than the GSQ-RCO IQ3_S quant does (KL 0.0198 against 0.0277, same top-1 93.7% against 92.9%). The Pi adapter is already in the file: the 96 attention tensors are Q8, and the experts are the Unsloth dynamic quant.

DFlash 2 needs llama.cpp **b12785** (26 Nov 2026) or newer. Older builds abort on the first token. **b12957** is the current one: https://github.com/ggml-org/llama.cpp/releases/tag/b12957

Download these two files from that page:

- `llama-b12957-bin-win-cuda-12.4-x64.zip`
- `cudart-llama-bin-win-cuda-12.4-x64.zip`

A newer b-tag is fine. Keep the `win-cuda-12.4-x64` names.

## Weights

From [metazero/Inkling-2-Mini-pi-adapted-GGUF](https://huggingface.co/metazero/Inkling-2-Mini-pi-adapted-GGUF):

- `Inkling-2-Mini-pi-adapted-UD-IQ3_XXS.gguf` is 11.71 GB.
- `mmproj-Inkling-2-Mini-BF16.gguf` is 642 MB. That is the vision tower.

From [maternion/Inkling-2-Mini-DFlash2-GGUF](https://huggingface.co/maternion/Inkling-2-Mini-DFlash2-GGUF):

- `Inkling-2-Mini-DFlash2-Draft-Q8_0.gguf` is 538 MB. It is a draft, not a model. It only runs next to Inkling.

In PowerShell, from this folder:

```powershell
pip install -U "huggingface_hub[cli]"
hf download metazero/Inkling-2-Mini-pi-adapted-GGUF Inkling-2-Mini-pi-adapted-UD-IQ3_XXS.gguf mmproj-Inkling-2-Mini-BF16.gguf --local-dir models
hf download maternion/Inkling-2-Mini-DFlash2-GGUF Inkling-2-Mini-DFlash2-Draft-Q8_0.gguf --local-dir models
```

## Start

Extract both zips into one folder, for example `C:\llama`, so `llama-server.exe` and the CUDA dlls sit together. Download the three weights into this repo's `models` folder. Then add both folders to the user PATH:

1. Start menu, search for "environment variables", open "Edit environment variables for your account".
2. Under User variables, select `Path`, then Edit, then New.
3. Add the folder that contains `llama-server.exe`.
4. Add the folder that contains `localmaxxing.cmd`.
5. Close the old terminal and open a new one.

Then:

```bat
localmaxxing --inkling2mini
```

`stop` frees the GPU. `status` shows what is on port 8080. Windows finds `localmaxxing.cmd` when you type `localmaxxing`. The weights stay in `models\` beside that file. The cmd looks for `llama-server.exe` on PATH, then next to itself.

`--mmproj` is the vision tower. `--spec-type draft-dflash2` is the draft, with a block of 7. `-ctk` and `-ctv` are the fp8 KV cache. Context is 81920.

If the process dies while loading, the desktop is already using part of the 16 GB. Open `localmaxxing.cmd` and lower `-c` from `81920` to `65536`.

Check:

```powershell
curl.exe http://127.0.0.1:8080/v1/models
```

The id should be `inkling-2-mini`.

## Pi

This model was trained for [Pi](https://github.com/earendil-works/pi) at reasoning effort high. Point Pi at `http://127.0.0.1:8080/v1` with the model id `inkling-2-mini`.

## Hermes

There is no Inkling Hermes adapter. `localmaxxing --inkling2mini` is the Pi model. Loading that file in Hermes does not turn it into the Hermes model.

The Hermes model is [netprojects/Qwen3.8-27B-hermes-adapted-GGUF](https://huggingface.co/netprojects/Qwen3.8-27B-hermes-adapted-GGUF):

- `Qwen3.8-27B-hermes-Q3_K_XL.gguf` is 13.15 GB.
- `mmproj-Qwen3.8-27B-hermes-F16.gguf` is 885 MB. That is the vision tower.

```powershell
hf download netprojects/Qwen3.8-27B-hermes-adapted-GGUF Qwen3.8-27B-hermes-Q3_K_XL.gguf mmproj-Qwen3.8-27B-hermes-F16.gguf --local-dir models
```

Then:

```bat
localmaxxing --qwen38
```

That starts a different server. The id is `qwen3.8-hermes`. Context is 65536, the KV cache is `q8_0`, thinking is off, and MTP drafts 2 tokens. This adapter was trained with thinking off.

`--no-mmproj-offload` keeps the 885 MB tower in system RAM. The text model fills a 16 GB card at this context, so the tower does not go on the GPU. On a 16 GB card with the same flags, the server loaded, answered a text question, and called a red square "Red", with about 50 MB of VRAM free after the image. Image encodes are slower because they run on the CPU. That is the right trade when images are rare.

This model does not use the Inkling DFlash 2 draft. `stop` before switching. If the process dies while loading, lower `-c` in `localmaxxing.cmd` before changing the quant or the cache.

Point Hermes at `http://127.0.0.1:8080/v1` with the model id `qwen3.8-hermes` and a context length of 65536. Leave thinking off.

If an image answer is wrong on a grounding question, add `--image-min-tokens 1024`. The color check above did not need it.
