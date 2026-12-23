#!/bin/bash
# Installs Model Jutsu (character swap by Model Chief, GPL-3.0) and its 8 model files on a Runpod ComfyUI pod.
# Run it in the pod's web terminal once ComfyUI has opened in your browser. Safe to run again: finished files are skipped.
C=/workspace/runpod-slim/ComfyUI
M=$C/models
[ -d "$C/custom_nodes" ] || { echo "ComfyUI is not ready yet. Open it in your browser first, then run this again."; exit 1; }

echo "1 of 3: the Model Jutsu nodes"
cd "$C/custom_nodes"
if [ ! -d ComfyUI-ModelJutsu ]; then
  git clone -q --depth 1 https://github.com/ainjection/ComfyUI-ModelJutsu || { echo "Could not download the nodes"; exit 1; }
fi
mkdir -p "$C/user/default/workflows"
cp "ComfyUI-ModelJutsu/example_workflows/Model Jutsu.json" "$C/user/default/workflows/"

echo "2 of 3: the 8 model files (about 60 GB)"
HF=https://huggingface.co
get() {   # folder, address. Downloads to a .part file first, so a half file never looks finished.
  f="$M/$1/$(basename "$2")"; mkdir -p "$M/$1"
  if [ -s "$f" ]; then echo "  have  $(basename "$f")"; return; fi
  wget -q -c -O "$f.part" "$2" && mv "$f.part" "$f" && echo "  done  $(basename "$f")" || echo "  FAILED $(basename "$f")"
}
get diffusion_models   $HF/Comfy-Org/MiniMax-H3/resolve/main/diffusion_models/minimax_h3_ref2va_pruned_int8_convrot.safetensors &
get text_encoders      $HF/Comfy-Org/MiniMax-H3/resolve/main/text_encoders/qwen3vl_32b_minimax_h3_nvfp4_awq.safetensors &
get text_encoders      $HF/Comfy-Org/Qwen3.8-27B/resolve/main/text_encoders/qwen3.8_27b_wxa8_gptq.safetensors &
get vae                $HF/Comfy-Org/MiniMax-H3/resolve/main/vae/minimax_h3_video_vae_fp16.safetensors &
get vae                $HF/Comfy-Org/MiniMax-H3/resolve/main/vae/minimax_h3_audio_vae_fp32.safetensors &
get loras              $HF/lightx2v/Minimax-h3-Turbo/resolve/main/minimax_h3_fl2v_turbo_8step_v1.0_768p_comfyui_bf16.safetensors &
get loras              $HF/akatz-ai/MiniMax-H3-Character-Swap-LoRA/resolve/main/h3_character_swap_v1.5.safetensors &
get background_removal $HF/Comfy-Org/BiRefNet/resolve/main/background_removal/birefnet.safetensors &
wait
[ "$(ls $M/diffusion_models/minimax_h3_ref2va_pruned_int8_convrot.safetensors $M/text_encoders/qwen3vl_32b_minimax_h3_nvfp4_awq.safetensors $M/text_encoders/qwen3.8_27b_wxa8_gptq.safetensors $M/vae/minimax_h3_video_vae_fp16.safetensors $M/vae/minimax_h3_audio_vae_fp32.safetensors $M/loras/minimax_h3_fl2v_turbo_8step_v1.0_768p_comfyui_bf16.safetensors $M/loras/h3_character_swap_v1.5.safetensors $M/background_removal/birefnet.safetensors 2>/dev/null | wc -l)" = 8 ] || { echo "Some files did not finish. Run this script again."; exit 1; }

echo "3 of 3: restarting ComfyUI"
P=$(pgrep -f 'main.py' | head -1)
if [ -n "$P" ]; then
  W=$(readlink /proc/$P/cwd); mapfile -d '' A < /proc/$P/cmdline; mapfile -d '' V < /proc/$P/environ
  if ! grep -q w3a8 "$C/comfy/quant_ops.py"; then   # the prompt writer file needs ComfyUI 0.47 or newer
    echo "  this ComfyUI is too old, updating it to 0.49.0"
    cd "$C" && git fetch -q --depth 1 origin tag v0.49.0 && git checkout -q -f v0.49.0 && env "${V[@]}" "${A[0]}" -m pip install -q -r requirements.txt || { echo "The ComfyUI update failed"; exit 1; }
  fi
  kill $P; sleep 8
  pgrep -f 'main.py' >/dev/null || (cd "$W" && nohup env "${V[@]}" "${A[@]}" > /comfy_restart.log 2>&1 &) </dev/null >/dev/null 2>&1
fi
echo "ALL DONE. Wait one minute, then refresh ComfyUI in your browser."
