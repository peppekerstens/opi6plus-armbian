# CIX AIPU NPU and llama.cpp path

- Date: 2026-11-29
- Status: draft, evidence-based
- Question: Is there a path from CIX AIPU NPU to `llama.cpp` LLM inference?

## Short answer

- No CIX plan or reference for `llama.cpp` on AIPU/NPU was found.
- Current practical CIX LLM path is CPU `llama.cpp` (GGUF), per CIX `ai_model_hub`.
- NPU-to-llama.cpp is not a direct port. It needs stable driver/runtime, operator support, and a ggml backend.

## Evidence

### CIX model hub (current LLM path)

- Repo: https://github.com/cixtech/ai_model_hub
- LLM guides exist under `models/Generative_AI/LLM` (Qwen, Llama, DeepSeek, Phi, etc.).
- Example `Qwen2.5-1.5B-Instruct.md` uses:
  - `llama.cpp` build
  - `convert_hf_to_gguf.py`
  - `llama-quantize ... Q4_0`
  - `llama-cli` / `llama-bench` / `llama-perplexity` with CPU `taskset`
- No AIPU/NPU/NOE backend is shown in that guide.

### NPU driver and packaging

| Source | Evidence | Meaning |
|---|---|---|
| [cixtech/cix_opensource__npu_driver](https://github.com/cixtech/cix_opensource__npu_driver) | Public repo, pushed 2026-08-24. 8 stars, 3 open issues. API says `license: null`. Raw `LICENSE` 404. | Driver source is public; license is unconfirmed. |
| [EvilOlaf/cix_opensource__npu_driver](https://github.com/EvilOlaf/cix_opensource__npu_driver) | Fork for Debian package builds. Armbian uses releases. | Packaging path exists. |
| [armbian/build cix-p1.conf](https://github.com/armbian/build/blob/main/config/sources/families/cix-p1.conf) | `MODULES_BLACKLIST="armchina_npu aipu"`. Comment: boot crash risk. | Driver not stable enough for default enable. |
| [armbian/build#9854](https://github.com/armbian/build/pull/9854) | `aipu` blacklisted by default. It can cause panic or kill HDMI. | Known stability risk. |

### Open driver issues (2026-11-29)

| Issue | State | Summary |
|---|---|---|
| [cixtech/npu_driver#2](https://github.com/cixtech/cix_opensource__npu_driver/issues/2) | open | `AIPU_IOCTL_FREE_BUF` trusts `desc->asid`. Every free fails with libaipudrv 4.1.0. |
| [cixtech/npu_driver#3](https://github.com/cixtech/cix_opensource__npu_driver/pull/3) | open | Same issue as PR form. |
| [cixtech/npu_driver#1](https://github.com/cixtech/cix_opensource__npu_driver/pull/1) | open | Port AIPU driver to kernel 7.x APIs. |

## Current LLM pathways

1. **CPU llama.cpp (now).** GGUF, llama.cpp, CPU. Clearest path. Measure tok/s, TTFT, RSS, thermals.
2. **GPU Vulkan llama.cpp (test on hardware).** Possible, but stack match and performance are unknown.
3. **CIX AIPU NPU (not ready).** Needs vendor runtime, toolchain, model conversion, and operators. Not a GGUF drop-in.

## llama.cpp NPU path: required gates

1. **Driver/runtime stability.** Boot-safe driver, stable ioctl/memory management, working user runtime/SDK.
2. **Model/runtime format.** NPU compiler/toolchain, operator coverage for transformer/attention/KV cache/quant.
3. **Inference integration.** Either a ggml backend for AIPU or a bridge runtime. Large engineering effort.
4. **Validation.** Correctness, tok/s, TTFT, memory, thermals, long-run stability.

## Next steps

1. Keep NPU out of first LLM gate.
2. Capture AIPU evidence on hardware: module state, `/dev/aipu*`, `dmesg`, SDK/runtime presence.
3. Run CPU and Vulkan llama.cpp baselines first.
4. Revisit NPU only after a stable driver/runtime and a real LLM operator/runtime path exist.
