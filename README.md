# Inkling 2 Mini on a 4080 Super

The 4080 Super is Ada Lovelace, 16 GB. Serve it with llama.cpp for Windows. Take the CUDA 12.4 zip. The CUDA 13.5 zip in the same release is the Blackwell build.

These are the settings running here: IQ3_S, the BF16 vision projector loaded with the model, 64k context, fp8 KV cache, reasoning effort high, temperature 0.8, top-p 1. The server name is `inkling-2-mini`.

Use llama.cpp build **b12611** (21 Nov 2026) or newer. **b12845** is the current one: https://github.com/ggml-org/llama.cpp/releases/tag/b12845

Download these two files from that page:

- `llama-b12845-bin-win-cuda-12.4-x64.zip`
- `cudart-llama-bin-win-cuda-12.4-x64.zip`

A newer b-tag is fine. Keep the `win-cuda-12.4-x64` names.

## Weights

From [ISTA-DASLab/Inkling-2-Mini-GSQ-RCO-GGUF](https://huggingface.co/ISTA-DASLab/Inkling-2-Mini-GSQ-RCO-GGUF):

- `Inkling-2-Mini-GSQ-RCO-IQ3_S.gguf` is 11.4 GB. About 10.5 GB lands on the GPU. The token embedding stays in system RAM.
- `mmproj-Inkling-2-Mini-BF16.gguf` is 642 MB. That is the vision tower.

In PowerShell, from this folder:

```powershell
pip install -U "huggingface_hub[cli]"
hf download ISTA-DASLab/Inkling-2-Mini-GSQ-RCO-GGUF Inkling-2-Mini-GSQ-RCO-IQ3_S.gguf mmproj-Inkling-2-Mini-BF16.gguf --local-dir models
```

## Start

Extract both zips into one folder, for example `C:\llama`, so `llama-server.exe` and the CUDA dlls sit together. Download the two weights into this repo's `models` folder. Then add both folders to the user PATH:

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

`--mmproj` is the vision tower, loaded in-process. `-ctk` and `-ctv` are the fp8 KV cache. A 4080 Super has 16 GB, which is the card this context was sized for.

If the process dies while loading, the desktop is already using part of the 16 GB. Open `localmaxxing.cmd` and lower `-c` from `65536` to `32768`.

Check:

```powershell
curl.exe http://127.0.0.1:8080/v1/models
```

The id should be `inkling-2-mini`.

## Hermes

```yaml
model:
  default: inkling-2-mini
  provider: llamacpp
  base_url: http://127.0.0.1:8080/v1
  api_key: local
  context_length: 65536
```

`context_length` has to be 65536. If it is smaller, Hermes compresses the chat while the server still has room. Pictures go through the normal chat request once this server is the one Hermes is talking to.
