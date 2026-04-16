# 📧 Local AI Email Auto-Responder

A private, self-hosted system that leverages **n8n** for workflow automation and **Ollama** for local LLM inference. This project ensures your data never leaves your infrastructure.

---

## 🏗️ System Architecture

```mermaid
graph TD
    A[New Email Arrives] --> B[n8n IMAP Trigger]
    B --> C{Loop? / Self?}
    C -- Yes --> D[Stop]
    C -- No --> E[Format Prompt]
    E --> F[Ollama: Llama 3 8B]
    F --> G[Generate Reply]
    G --> H[n8n SMTP Send]
    H --> I[Reply Sent & Threaded]
```

---

## 🚀 Quick Start

### 1. Prerequisites
- **Docker Desktop**: Ensure Docker is installed and running.
- **Hardware**: 8GB+ RAM recommended for running Llama 3.

### 2. Manual Setup
1. **Configure Environment**:
   - Copy `.env.example` to `.env`.
   - Update the variables in `.env` with your specific configuration if needed (optional for local defaults).
2. **Launch Services**:
   ```bash
   docker-compose up -d
   ```

### 3. Automated Setup (Recommended)
Alternatively, run the provided setup script in PowerShell to launch services, automatically pull the AI model, and verify API connectivity:
```powershell
./setup.ps1
```


---

## 🔍 Verification
After setup, you can manually verify the model availability via the Ollama API using PowerShell:
```powershell
# Get available models
$response = Invoke-RestMethod -Uri "http://localhost:11434/api/tags" -Method Get
$response.models | Select-Object name, modified_at
```
Verify that the `llama3:8b` model is listed in the response.

---

## ⚙️ n8n Configuration
1. Access the dashboard at [http://localhost:5678](http://localhost:5678).
2. **Import Workflow**:
   - Go to **Workflows**.
   - Select **Import from File** and choose `workflow.json`.
3. **Set Credentials**:
   - Add **IMAP** and **SMTP** credentials.
   - *Tip: For Gmail, use an **App Password**.*

### 4. Personalization
- Open the **Loop Prevention** node and update `YOUR_EMAIL@EXAMPLE.COM` with your actual address.
- Open the **Send Reply (SMTP)** node and set the `From Email`.

---

## 🛡️ Privacy & Performance
- **100% Local**: No API keys required, no cloud dependencies.
- **Cost-Free**: Run SOTA models without per-token costs.
- **Thread-Aware**: Automatically replies as part of the existing conversation.

---

## 🛠️ Troubleshooting
- **Ollama unreachable?** Ensure the `ollama` service is healthy in Docker (`docker-compose ps`).
- **RAM usage too high?** Try a smaller model like `phi3`.
- **IMAP Errors?** Check if you have enabled IMAP in your email provider settings.

---

*Built with n8n, Ollama, and Docker.*
