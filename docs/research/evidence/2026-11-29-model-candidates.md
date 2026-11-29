# Model candidates for first Orange Pi 6 Plus LLM tests

- Date: 2026-11-29
- Status: draft, no hardware validation

## Selection rule

- Use GGUF models with llama.cpp.
- Start with small instruct models. Measure quality, tok/s, TTFT, RSS, and thermals.
- Record exact file name, quantization, checksum, and source URL before download.

## Candidates

| Priority | Model | Quant | Why | Risk |
|---:|---|---|---|---|
| 1 | Qwen3.5 4B Instruct | Q4_K_M | Public OPi6+ report showed usable prompt/gen speed with patched Vulkan | Vulkan/userspace patch dependency |
| 2 | Qwen3.5 2B Instruct | Q4_K_M | Lower memory/thermal load if 4B is too slow | Lower answer quality |
| 3 | Qwen3 4B Instruct | Q4_K_M | Non-thinking fallback if Qwen3.5 path is unstable | Tool behavior may differ |
| 4 | Qwen3 1.7B/2B Instruct | Q4_K_M | Fast fallback for baseline sanity | May repeat 0.6B-class quality limits |

## Sources to pin before hardware

- Hugging Face model card and exact GGUF file.
- SHA256 from model host.
- llama.cpp commit used for build.

## Do not do now

- Do not download large model files in this repo.
- Do not claim performance before measured runs.
