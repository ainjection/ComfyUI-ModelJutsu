# Model Jutsu

Custom nodes for ComfyUI that swap the people in a video with your own photos. Everything runs locally with MiniMax H3.

Made by Model Chief. The original project is https://github.com/ModelChief/ComfyUI-ModelJutsu

> This is a fork by AI Injection. The nodes are Model Chief's work and are unchanged. The only addition (December 2026) is `runpod-install.sh`, which sets everything up on a Runpod ComfyUI pod. Same licence, GPL-3.0.
>
> In the pod's web terminal, once ComfyUI has opened in your browser:
>
> ```
> curl -sL https://raw.githubusercontent.com/ainjection/ComfyUI-ModelJutsu/main/runpod-install.sh | bash
> ```

## Install

### Option 1: download the ZIP (easiest)

1. Click the green **Code** button on this page, then **Download ZIP**.
2. Put the folder inside the ZIP into `ComfyUI/custom_nodes`.
3. Restart ComfyUI.

### Option 2: with the terminal

You need [Git](https://git-scm.com/) for this. Open a terminal in your ComfyUI folder: in Comfy Desktop, click your ComfyUI under **This computer** on the home page and open its **Terminal** tab. Run these two lines, then restart ComfyUI:

```
cd custom_nodes
git clone https://github.com/ModelChief/ComfyUI-ModelJutsu
```

To update later, run `git pull` inside the `ComfyUI-ModelJutsu` folder and restart ComfyUI.

Use only one of the two options. Nothing else to install. The workflow is in `example_workflows`, and the **Start here** note in it lists the model files with their download links.

Needs a recent ComfyUI with the MiniMax H3 nodes.

## The nodes

| Node | What it does |
|---|---|
| **Characters** | Takes up to 4 people's photos and removes the backgrounds |
| **Prompt Maker** | Turns one simple sentence into the full prompt, or makes a prompt sheet for ChatGPT, Claude or Gemini |
| **Swap** | Makes the new video piece by piece along the cuts, with the original sound |
| **Small Faces** (optional) | Redraws faces that are small in the frame |

## License

The code is GPL 3.0, the same license as ComfyUI. The models have their own licenses. The insightface face models are for non-commercial use only.
