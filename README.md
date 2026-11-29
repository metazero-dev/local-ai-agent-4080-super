# Inkling 2 Mini on a 4080 Super

The 4080 Super is Ada Lovelace, 16 GB. Serve it with llama.cpp. The CUDA 12 builds cover this card. The CUDA 13 packages are the Blackwell ones.

These are the settings running here: IQ3_S, the BF16 vision projector loaded with the model, 64k context, fp8 KV cache, reasoning effort high, temperature 0.8, top-p 1. The server name is `inkling-2-mini`.

Use llama.cpp build **b12611** (21 Nov 2026) or newer. **b12845** is a current one: https://github.com/ggml-org/llama.cpp/releases/tag/b12845

| System | Files |
| --- | --- |
| Linux | `llama-b12845-bin-ubuntu-cuda-12.8-x64.tar.gz` and `cudart-llama-b12845-bin-ubuntu-cuda-12.8-x64.tar.gz` |
| Windows | `llama-b12845-bin-win-cuda-12.4-x64.zip` and `cudart-llama-bin-win-cuda-12.4-x64.zip` |

A newer b-tag is fine. Take the CUDA 12 archive from the table.

## Weights

From [ISTA-DASLab/Inkling-2-Mini-GSQ-RCO-GGUF](https://huggingface.co/ISTA-DASLab/Inkling-2-Mini-GSQ-RCO-GGUF):

- `Inkling-2-Mini-GSQ-RCO-IQ3_S.gguf` is 11.4 GB. About 10.5 GB lands on the GPU. The token embedding stays in system RAM.
- `mmproj-Inkling-2-Mini-BF16.gguf` is 642 MB. That is the vision tower.

```bash
pip install -U "huggingface_hub[cli]"
hf download ISTA-DASLab/Inkling-2-Mini-GSQ-RCO-GGUF \
  Inkling-2-Mini-GSQ-RCO-IQ3_S.gguf \
  mmproj-Inkling-2-Mini-BF16.gguf \
  --local-dir models
```

## Start

On Windows, from a new terminal, once the folder is on PATH:

```bat
localmaxxing --inkling2mini
```

`stop` frees the GPU. `status` shows what is on port 8080. That is the same command used here. The Windows file is `localmaxxing.cmd`, and Windows finds it when you type `localmaxxing`.

Extract both Windows zips into one folder, for example `C:\llama`, so `llama-server.exe` and the CUDA dlls sit together. Clone this repo somewhere else, download the two weights into its `models` folder, then add both folders to the user PATH:

1. Start menu, search for "environment variables", open "Edit environment variables for your account".
2. Under User variables, select `Path`, then Edit, then New.
3. Add the folder that contains `llama-server.exe`.
4. Add the folder that contains `localmaxxing.cmd`.
5. Close the old terminal and open a new one. `setx` from an existing window does not update that window.

`localmaxxing.cmd` looks for `llama-server.exe` on PATH, then next to itself. The weights stay in `models\` beside the cmd file.

Linux is `./serve.sh`, which passes the same flags.

That script is:

```bash
llama-server \
  -m models/Inkling-2-Mini-GSQ-RCO-IQ3_S.gguf \
  --mmproj models/mmproj-Inkling-2-Mini-BF16.gguf \
  --alias inkling-2-mini \
  -ngl 99 \
  -c 65536 \
  -ctk f8_e4m3 \
  -ctv f8_e4m3 \
  --reasoning on \
  --reasoning-effort high \
  --temp 0.8 \
  --top-p 1 \
  --host 127.0.0.1 \
  --port 8080
```

`--mmproj` is the vision tower, loaded in-process. `-ctk` and `-ctv` are the fp8 KV cache. A 4080 Super has 16 GB, which is the card this context was sized for.

If the process dies while loading, the desktop is already using part of the 16 GB. Lower `-c` to `32768` and try again.

Check:

```bash
curl -s http://127.0.0.1:8080/v1/models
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
