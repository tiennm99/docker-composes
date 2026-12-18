# ollama

[Ollama](https://ollama.com/), a server that runs open language models
locally behind an HTTP API. CPU-only by default.

## Run with Docker

```sh
cp .env.example .env
docker compose up -d
docker compose exec ollama ollama pull llama3.2
```

The API answers on `http://localhost:11434`:

```sh
curl http://localhost:11434/api/version
curl http://localhost:11434/api/generate -d '{"model": "llama3.2", "prompt": "Hello", "stream": false}'
```

## Coolify

Create a Docker Compose resource from this directory and set the variables
from `.env.example`. Give `ollama` a domain on port 11434 only if something
outside the server must reach it; apps in the same resource or network reach
it at `http://ollama:11434`. Pull models from the container's terminal.

## Dokploy

Create a Compose service with this directory's `compose.yaml` and set the
variables from `.env.example`. Add a domain for `ollama` on port 11434 only
when it must be reachable from outside, as on Coolify.

## Variables

| Variable | Default | Notes |
| --- | --- | --- |
| `OLLAMA_KEEP_ALIVE` | `5m` | Optional. How long a model stays loaded after the last request. |
| `OLLAMA_CONTEXT_LENGTH` | `4096` | Optional. Default context window for loaded models; while commented out, Ollama picks it from available memory. |
| `OLLAMA_NUM_PARALLEL` | `0` | Optional. Requests each model serves at once; `0` lets the backend choose. |
| `OLLAMA_MEM_LIMIT` | `16g` | Memory cap of `ollama`, swap included. Models load into it, so size it for the largest model. |
| `OLLAMA_PORT` | `11434` | Host port for the API (Docker only). |

The optional variables are commented out in `compose.yaml`; uncomment a line
to use it.

## Storage

| Volume | Holds |
| --- | --- |
| `ollama-data` | Pulled models and manifests |

## Notes

- The API has no authentication. The override publishes it on every host
  interface, so keep the port firewalled, or bind it to loopback by setting
  `OLLAMA_PORT=127.0.0.1:11434`. On a platform, prefer no domain at all.
- `ollama/ollama` publishes no major tag, so the template follows `latest`.
- GPU (NVIDIA): install the NVIDIA Container Toolkit on the host and add this
  to the `ollama` service:

  ```yaml
  deploy:
    resources:
      reservations:
        devices:
          - driver: nvidia
            count: all
            capabilities: [gpu]
  ```

  For AMD, use the `ollama/ollama:rocm` image and pass `/dev/kfd` and
  `/dev/dri` as `devices:`.
