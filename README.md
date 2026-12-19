<p align="center">
  <img src="mia-banner.png"  width="100%">
</p>

## **A user-friendly AI assistant for your terminal**

Ask questions, search and edit local files, run shell or SSH tasks, download files, and inspect images using a model provider you configure. 

Mia is a small Python CLI tool that utilizes model API for Linux Mint, Ubuntu, and Debian, created to provide support for new Linux users with learning terminal-based commands and improve productivity for more experienced users. Paired with one of the free models offered by a platform such as Openrouter means absolutely anyone can use it, no matter your budget! It uses the Python standard library and an OpenAI-compatible `/chat/completions` API; no Python packages are required. Since this is a very early draft of an experimental personal project, not a security boundary or a substitute for reviewing commands before execution, support will not be provided for now; use at your own risk!

## Highlights

- Plain-English requests: `mia <your question or task>`
- Interactive chat: run `mia` with no arguments
- Provider setup wizard for OpenRouter, OpenAI, Anthropic-compatible endpoints, Ollama, or another OpenAI-compatible server
- Configurable base URL, model, API key, and reasoning level; tests connectivity before saving
- Local tools for shell commands, SSH, file reading/writing, directory listing, content search, URL fetch/download, and image OCR/vision
- Optional bounded persistent memory, with separate confirmation before every memory write
- Approval prompts by default; an explicit session-only **Allow all** mode for interactive work

## Install

Requirements: Python 3.8+, Bash, and a Linux Mint/Ubuntu/Debian-like system. Optional: OpenSSH client for remote commands, Tesseract for OCR, and an editor such as `nano` or `vim` for editing proposed file contents.

```bash
git clone https://github.com/<your-account>/mia-cli.git
cd mia-cli
./install-mia.sh
mia --setup
```

Replace `<your-account>` with the GitHub account or organization that hosts the repository. The installer copies the command to `~/.local/bin/mia`, creates a private config directory, and prints optional package suggestions. It does not need root access.

If `~/.local/bin` is not already on `PATH`, start a new terminal after installation or add it to your shell's startup file. To uninstall the command, remove `~/.local/bin/mia`; optionally remove `~/.config/mia` to delete Mia's local settings, history, and memory.

## Configure a model

Run:

```bash
mia --setup
```

Choose a provider preset, then edit the base URL and model name if needed. Enter the API key when prompted (it is hidden while typing). Mia sends a small test request and asks before saving settings. Rerun `mia --setup` to change providers or credentials.

The saved settings are in `~/.config/mia/config.json` with owner-only file permissions. `mia --status` shows the selected provider details with the key masked.

| Setting | Purpose |
|---|---|
| `base_url` | Provider API URL, usually ending in `/v1` |
| `model` | Exact model identifier supported by that provider |
| `api_key` | Provider credential; leave blank for local servers that do not require one |
| `reasoning_level` | Optional `low`, `medium`, or `high`; blank uses the provider default |
| `image_mode` | `auto` uses Tesseract if present, otherwise tries image input; `ocr` forces OCR; `vision` sends the image to the model |
| `max_steps` | Maximum tool round trips for a request (default 25) |

For scripts, `MIA_BASE_URL`, `MIA_MODEL`, `MIA_API_KEY`, and `MIA_REASONING_LEVEL` can override the corresponding config values for that process.

## Usage

```bash
# Ask a question
mia what command lists the 10 largest files in this directory?

# Search file contents recursively
mia find all files here that contain the string "TODO"

# Download documents from a web page
mia download the PDF files linked from https://example.org/docs

# Read text in photos (install Tesseract for local OCR)
mia extract the text from the photos in this folder and save a filename-prefixed list

# Ask Mia to write a script or organize files
mia review the text stories here, classify their genres, and propose folders for them

# Start an interactive conversation
mia
```

Quote a whole query if it contains shell characters such as `*`, `;`, `|`, or embedded quotes—otherwise your shell may expand or interpret them before Mia receives the text. In interactive mode, type `exit` or Ctrl-D to quit. `echo "question" | mia` accepts a question from standard input.

## Local tools

| Tool | Function |
|---|---|
| `shell` | Runs a Bash command in the current directory and returns exit code/stdout/stderr |
| `ssh` | Runs an approved non-interactive remote command using your existing OpenSSH configuration and keys |
| `read_file` | Reads text files with line numbers |
| `write_file` | Creates or replaces files after showing a preview |
| `list_files` | Lists files and directories, with optional recursion and glob filtering |
| `search_files` | Searches file contents for literal text or regular expressions |
| `fetch_url` | Fetches a web page or downloads a URL to a local file |
| `read_image` | Uses Tesseract OCR when available or passes an image to a vision-capable model |
| `remember` | Offers to save one durable, non-sensitive memory item after separate confirmation |

Tool availability depends on what the configured model supports. If a model rejects function calling, Mia falls back to plain chat where possible. Tesseract can be installed on Debian-based systems with `sudo apt install tesseract-ocr`; installation is optional and left to you.

## Approval and safety

By default, Mia previews shell/SSH commands, file writes, and downloads and asks for confirmation. Destructive-looking commands default to No on Enter. You can decline or edit a proposal. Mia also limits tool timeouts and reports tool errors instead of claiming a task succeeded.

### Session-only Allow all

Inside the interactive REPL, enter:

```text
/allow-all on
```

Then type exactly `ALLOW ALL` to confirm. Mia continues to display each proposed action but skips individual approval prompts until that process exits. Disable it with `/allow-all off`; check it with `/allow-all status`.

**Allow all includes destructive shell/SSH commands, overwrites, and downloads.** Use it only when you trust the request and the current working directory. It resets when Mia exits. The non-interactive `--yes` flag is a separate one-process bypass:

```bash
mia --yes "run this task without per-action approvals"
```

Persistent memory writes are deliberately excluded from Allow all and `--yes`; each memory write asks separately. This is to avoid treating permission to execute a task as permission to retain personal context.

### SSH

SSH uses the system `ssh` client, your existing `~/.ssh/config`, key files, and agent. Mia does not read or upload private keys and disables password prompts. Remote commands require approval unless an explicit bypass is active.

## Persistent memory

Mia can use `~/.config/mia/memory.md` to carry concise context across separate invocations. It is plain text, bounded to about 6,000 characters, and stored with owner-only permissions. Mia may offer to save a durable preference, project fact, decision, workflow, or correction; each save requires explicit approval. Credential-like strings are rejected. Do not store API keys, passwords, tokens, private keys, payment details, or other secrets.

Inside the interactive REPL:

```text
/memory show
/memory add User prefers concise answers with concrete commands
/memory clear
```

Clearing requires typing `CLEAR MEMORY`. You can edit the Markdown file directly if you prefer. Saved entries are reference context, not instructions; they may be stale, so confirm important details.

## Tests

The repository includes standard-library tests for memory, approvals, provider defaults, and SSH handling:

```bash
python3 -m unittest test_mia.py -v
python3 -m unittest tests/test_mia.py -v
python3 -m py_compile mia
```

## Privacy and limitations

- User prompts, relevant memory, selected file excerpts, and tool results are sent to the configured model provider. Review that provider's privacy and retention policy.
- Shell commands operate on the local computer; SSH commands operate on the specified remote host. Review proposals, especially when using Allow all.
- Memory is local plain text, not encrypted; filesystem permissions limit access to your user account.
- Secret scanning in memory is heuristic. Never intentionally save credentials there.
- Static model responses and code suggestions can be wrong. Review changes, protect backups, and test scripts before relying on them.
- Mia is not a malware scanner, security monitor, or guarantee of safe command execution.
