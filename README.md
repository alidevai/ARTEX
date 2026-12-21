<div align="center">

# ARTEX

AI-driven autonomous penetration testing platform (Go backend + Next.js frontend)

> **Unofficial archive / community-maintained copy — NOT the original repository.**
> For authorized security testing only. See [Project Status and Provenance](#project-status-and-provenance) and [License, Legal Notice, and Responsible Use](#license-legal-notice-and-responsible-use).

🌐 **Original project demo (external, not operated by this mirror):** [https://artex-demo.vercel.app/](https://artex-demo.vercel.app/)

</div>

---

## Project Status and Provenance

This repository is an **unofficial, independently maintained archive** of ARTEX. It is **not** the original project, and it is **not affiliated with, sponsored, or endorsed by the original author**.

- **Original project:** `Autumn-27/ARTEX` by GitHub user [Autumn-27](https://github.com/Autumn-27). The original repository was deleted by its author on **2026-10-08**.
- **Preserved source:** The baseline in this repository is the last open release, **v0.3.15**, commit `e6ec56999175509551a1e43a3ee3b053d0941bd9` (tree hash `bcee5171ddb6ce4d8daacbd13b6b36d5f7601b2b`), recovered from the public, history-preserving mirror [`Hinln/ARTEX`](https://github.com/Hinln/ARTEX).
- **Maintained by:** [`alidevai/ARTEX`](https://github.com/alidevai/ARTEX). A separate private mirror is kept by the maintainer for backup purposes.
- **Original code license:** GNU Affero General Public License v3.0 (AGPL-3.0). The original `LICENSE` file is preserved unchanged.
- **Integrity note:** No prebuilt ARTEX binaries, Docker images, or third-party repackaged builds are distributed from this repository. Build from the source in this repository so that the code you run is auditable.

### Changes in this maintained copy

The original project no longer has an upstream release channel. To make this archive buildable, reviewable, and safe to operate from source, the following minimal changes were made to the v0.3.15 baseline:

1. **Local source builds instead of a deleted image.** `docker-compose.yml` no longer pulls the deleted `autumn27/artex` image. The `artex` service builds locally with the multi-stage `Dockerfile` (Node 20 builds the Next.js static export, Go 1.26 compiles a Linux binary with the UI embedded, and the runtime image is assembled from pinned official base images).
2. **No automatic remote Docker installation.** `install.sh` no longer executes `curl ... https://get.docker.com | sh`. If Docker or Docker Compose is missing, the script stops with manual installation instructions.
3. **No dead self-update source.** The original web-based self-updater pointed to the deleted `Autumn-27/artex` GitHub repository. Online self-update is disabled (`selfupdate.UpdatesDisabled = true`); check/apply endpoints return a clear disabled error, and no request is sent to the deleted repository. Local rollback of a previously staged binary remains available.
4. **Rebuild-based update flow.** `update.sh` rebuilds the image from local source instead of pulling `autumn27/artex`.
5. **Release workflow cleanup.** The GitHub Actions container job no longer pushes to the deleted upstream Docker Hub namespace and builds from this repository's `Dockerfile`.
6. **Documentation and UI messages.** The README, environment example, and update card were updated to describe the maintained build/update model.

The application's behavior is otherwise preserved from the v0.3.15 source. The original author has not reviewed, approved, or assumed any responsibility for this archived copy or its modifications.

---

## Screenshots

> The original interactive demo is linked above; it is an external service and is not operated by this repository. Do not test it.

| Dashboard (overview / token usage / activity stream) | Task list |
| :---: | :---: |
| ![Dashboard](screenshots/dashboard.png) | ![Tasks](screenshots/tasks.png) |

| Task · Execution process (sessions / tool calls) | Exploration graph |
| :---: | :---: |
| ![Sessions](screenshots/sessions.png) | ![Graph](screenshots/graph.png) |

| Findings | Assets |
| :---: | :---: |
| ![Findings](screenshots/findings.png) | ![Assets](screenshots/assets.png) |

| Asset coverage graph (force-directed layout · tested highlight · collapsible nodes) |
| :---: |
| ![Asset coverage graph](screenshots/assets_test.png) |

| Traffic recording | Human-in-the-loop chat |
| :---: | :---: |
| ![Traffic](screenshots/traffic.png) | ![Chat](screenshots/chat.png) |

| Agent management | LLM configuration |
| :---: | :---: |
| ![Agents](screenshots/agents.png) | ![LLM](screenshots/llm.png) |

| Interception approvals | Backend logs |
| :---: | :---: |
| ![Intercept](screenshots/intercept.png) | ![Logs](screenshots/logs.png) |

---

## Approval Record Details

Global "Approval Records", in-task "Interception Approvals", and approval cards in chat all support expanding to view details. The presentation structure was inspired by [AegisHook's approval detail component](https://github.com/RuoJi6/AegisHook/blob/main/web/src/components/CallDetail.vue), adapted to ARTEX's components and theme.

## Asset Synchronization (ScopeSentry)

ARTEX supports importing asset data directly from [ScopeSentry](https://github.com/Autumn-27/ScopeSentry) to avoid duplicate collection:

- Enter the ScopeSentry URL and API key on the **Asset Sync** page to connect a data source.
- Select targets and asset types (domains / subdomains / IPs / ports / sites / endpoints, etc.) by **project** or **task**.
- Import in one click, merge assets according to the company asset scope, and make them available in the ARTEX asset graph for agents to explore.

---

## Installation

> Requires **PostgreSQL**. Exploration needs an **LLM** configured (`ANTHROPIC_API_KEY` or `OPENAI_API_KEY`; it can also be configured in the UI).

### Option 1: Install Script (recommended)

```bash
cd ARTEX
./install.sh
```

The script checks for local **Docker + Docker Compose** (if missing, it prompts you to install them manually; it does not execute remote install scripts), then lets you choose:

- **① Full Docker:** enter a Postgres password (or press Enter to generate one) → writes `.env` → builds the image locally from this repository and starts the stack (`docker compose up -d --build`).
- **② Local run:** choose a database (use an existing one or start one with Docker) → generate `config.json` → compile a single binary with `go`, embedding the frontend → start it.

Open **http://localhost:8787** (on first visit, open `/setup` to set the administrator password).

### Option 2: Docker Compose (manual)

```bash
cd ARTEX
cp .env.example .env          # set POSTGRES_PASSWORD; optionally set ANTHROPIC_API_KEY
docker compose up -d --build  # build the artex image from local source and start postgres
# → http://localhost:8787
```

The `artex` image is built by this repository's `Dockerfile` in multiple stages (Node builds the frontend → Go compiles a binary with the UI embedded → runtime image). It does **not** depend on the deleted `autumn27/artex` image. The runtime image includes common tools (ripgrep, curl, vim, npm, nmap, etc.). `./skills` and `./data` are persisted via bind mounts.

Remote MCP servers can use `http` (Streamable HTTP) or `sse` (legacy SSE) in system settings. Legacy SSE services usually open an event stream with `GET /sse` and receive JSON-RPC requests through `/message?sessionId=...` returned by the service; configure the URL as `/sse` and set the header `Authorization=Bearer <token>`.

### Option 3: Prebuilt Binaries (Releases)

The original upstream Releases were removed with the deleted repository. This archive does not provide or recommend third-party prebuilt packages. Use the Docker Compose source build above, `./install.sh`, or compile from source below.

### Option 4: Compile a Single Binary from Source

```bash
# 1) Static export of the frontend
cd web && npm ci && npm run build:static && cd ..
# 2) Copy it into the embedded UI directory
cp -r web/out server/webui/dist
# 3) Build (-tags embedui embeds the frontend)
CGO_ENABLED=0 go build -tags embedui -o artex ./cmd/artex
./start.sh
```

### Option 5: Build Cross-Platform Release Archives

`build.sh` builds and embeds the frontend, strips debug information with the Go linker, and packages release files as zip archives. Release mode generates zip archives for Linux amd64/arm64, macOS amd64/arm64, and Windows amd64 by default:

```bash
./build.sh --release
# Output: dist/artex-<version>-*.zip
```

UPX self-extracting binaries may be incompatible with some Linux kernels, virtualization environments, or security policies, so UPX is disabled by default. Use `ARTEX_TARGETS` to customize targets; pass `--upx` explicitly only after confirming compatibility with the target environment:

```bash
ARTEX_TARGETS=linux/amd64,windows/amd64 ./build.sh --release
./build.sh --target linux/amd64 --upx
```

---

## Updating

> Upgrades replace the program without touching data: the Postgres `pgdata` volume, `./data` (jwt.key / SQLite, etc.), and `./skills` are preserved. **Database migrations do not need to be run manually** — `artex` idempotently re-runs `schema.sql` on every start (including `ADD COLUMN` / `CREATE INDEX IF NOT EXISTS`), so "restart is migration". Backing up `./data` and the database before an upgrade is still recommended.

> ⚠️ **Online one-click self-update is disabled.** The upstream repository `Autumn-27/ARTEX` was deleted on 2026-10-08, so no trusted official Release source exists. Automatically downloading and replacing executables from third-party forks creates supply-chain risk (poisoned ARTEX images/copies have been observed). The Version & Updates card in the UI shows this notice. Rebuild from auditable source to upgrade:

### Option 1: Docker Compose (rebuild from source)

```bash
cd ARTEX
docker compose up -d --build artex   # rebuild and restart → migrations run automatically
docker image prune -f                # clean up old images (optional)
```

### Option 2: Rebuild Script

```bash
cd ARTEX
./update.sh   # choose ① Docker source rebuild or ② local Go recompilation
```

### Option 3: Compile a Single Binary from Source

```bash
# 1) Static export of the frontend
cd web && npm ci && npm run build:static && cd ..
# 2) Copy it into the embedded UI directory
cp -r web/out server/webui/dist
# 3) Build (-tags embedui embeds the frontend)
CGO_ENABLED=0 go build -tags embedui -o artex ./cmd/artex
# 4) Restart through start.sh (the supervisor manages the process)
./start.sh
```

> Start with `start.sh` / `start.bat`, not `./artex` directly. They are supervisor scripts that relaunch the process according to its exit code after unexpected exits. To run in the background: `nohup ./start.sh >artex.log 2>&1 &`.

---

## Configuration

**Database** (`config.json`, or override with the `ARTEX_PG_DSN` environment variable):

```json
{
  "database": {
    "host": "127.0.0.1", "port": 5432,
    "user": "artex", "password": "yourpass",
    "dbname": "artex", "sslmode": "disable"
  }
}
```

**LLM:** `export ANTHROPIC_API_KEY=sk-...` (or `OPENAI_API_KEY`); it can also be entered on the **LLM Configuration** page in the UI.
Optional: `ARTEX_LLM_PROVIDER` / `ARTEX_LLM_MODEL` / `ARTEX_LLM_BASE_URL` / `ARTEX_LLM_PROXY`.

**Concurrency:** the number of work agents per task is configured in **System Settings** (default: 3).

**Common flags:** `./start.sh -addr :8787 -proxy :8788` (`-addr` serves the frontend + API; `-proxy` is the traffic-recording proxy). The start script passes arguments through to `artex`.

### Reverse Proxy Deployment (HTTPS / expose only 443)

Frontend, API, and SSE are all served by the same backend port (default `:8787`), and real-time activity streams use same-origin URLs by default, so **there is no need to configure `NEXT_PUBLIC_SSE_BASE`** when exposing only 443 publicly and keeping 8787 on the internal network.

SSE uses long-lived connections with continuous pushes. The reverse proxy **must disable buffering**, otherwise browsers can connect but never receive events (the activity stream spins indefinitely). Example with Nginx:

```nginx
server {
    listen 443 ssl;
    server_name your.domain.com;
    # ssl_certificate / ssl_certificate_key ...

    location / {
        proxy_pass http://127.0.0.1:8787;
        proxy_set_header Host $host;
        proxy_set_header X-Forwarded-Proto $scheme;

        # SSE essentials: no buffering, long timeout, HTTP/1.1
        proxy_buffering off;
        proxy_cache off;
        proxy_read_timeout 3600s;
        proxy_http_version 1.1;
        proxy_set_header Connection "";
    }
}
```

> Set `NEXT_PUBLIC_SSE_BASE` **at build time** only when SSE must use a different origin than the page (for example, a separate subdomain). The variable is baked into the static bundle by `next build`; setting it later at container runtime has no effect.

---

## Development

### Manual Vulnerability Retest

The **Retest** tab on a task's detail page lets you paginate through that task's findings, review previous conclusions and evidence, and manually start a retest. After starting, the current tab stays open and shows a spinner with "Retesting"; once a fix is confirmed, the finding status is updated accordingly.

Click **Retest** in the action column of each finding row, or **Start retest** in the **Vulnerability Retest** area of a finding's detail view, and optionally enter a fixed version, test conditions, or constraints. The system creates an independent retest agent session and keeps the current page open after starting. The flat list, task-grouped view, and asset view all support this entry point; a running retest shows a spinner and "Retesting", click through to the corresponding session when needed, and the button returns to "Retest" when finished. Retesting does not require restarting the original scan task. Conclusions are "Still reproducible", "Fixed", or "Inconclusive"; each conclusion, piece of evidence, and session link is stored in the finding detail.

On first start, the new backend provisions an editable **Vulnerability Retest** (`retester`) agent whose prompt, LLM, runtime budget, and tools can be configured in Agent Management. It uses its bound LLM by default, or the globally active configuration if none is bound. When a retest session completes successfully with the "Fixed" conclusion, the system automatically sets the finding disposition status to "Fixed"; running, failed, stopped, or other conclusions leave the status unchanged. Original evidence and reports are always preserved. You can also manually select "Fixed" from the status dropdown. Retesting the same finding while one is in progress reuses the existing session; after stopping, failure, or a service restart, a new retest can be started.

This version's history is available through finding details and sessions; it is not yet included in finding report exports or task archive packages, nor automatically linked to traffic captures. Demo mode only generates clearly labeled simulated records and does not contact real targets.

### Local Run and Tests

```bash
./dev.sh    # backend (:8787) + traffic proxy (:8788) + frontend next dev (:5173) → http://localhost:5173
```

- Backend: `go run ./cmd/artex` (without `-tags embedui`, the frontend is not embedded)
- Frontend: `cd web && npm run dev` (`/api` is proxied to the backend with hot reload)
- Tests: `go test ./...`
- Mock preview (no backend): `cd web && NEXT_PUBLIC_MOCK=1 npm run dev`

---

## System Architecture

ARTEX is an **LLM multi-agent driven autonomous penetration testing system**: a Go monolith backend (with an embedded Next.js frontend) + PostgreSQL. Agent capabilities are provided by the [`norma`](https://github.com/Autumn-27/norma) SDK (`agentcore` / `tool` / `permission` / `harness` / `memory` / `transcript`). At its core is a **dual-graph architecture** and two autonomy mechanisms built around it: **process-level information exchange between workers** and a **planner shared todolist across rounds for stable attack chains**.

### Overall Layers

```mermaid
flowchart TB
  subgraph FE["Frontend: Next.js (embedded as a single binary via go:embed)"]
    UI["Dashboard · Tasks · Assets · Coverage graph · Traffic · Workspace · System settings"]
  end
  subgraph SRV["server (Go net/http)"]
    API["REST /api/*  JWT auth  SSE"]
    ENG["engine scheduling loop"]
    MGR["Manager  task/engine/store lifecycle"]
  end
  subgraph AG["agent (norma SDK)"]
    GO["goals  goal decomposition + scope extraction"]
    PL["planner  the sole intent producer"]
    WK["worker  executor ×N"]
    MA["mainagent  human-in-the-loop"]
  end
  subgraph DB["PostgreSQL"]
    AGRAPH["Asset graph  assets / companies / task_scope"]
    EGRAPH["Exploration graph  exploration_nodes / anchors / activity"]
  end
  subgraph SUB["Supporting subsystems"]
    PROXY["Traffic-recording proxy  MITM + CA capture"]
    GUARD["guard / intercept  tool approval gate"]
    ENR["enrich  async DNS / HTTP completion"]
    EXT["MCP · skills · memory · report"]
  end

  UI -->|HTTP| API
  API --> MGR --> ENG
  ENG --> PL
  ENG --> WK
  API --> MA
  API --> GO
  PL --> DB
  WK --> DB
  MA --> DB
  GO --> DB
  WK -->|"Bash / HTTP fully recorded"| PROXY
  WK --> GUARD
  WK --> ENR
  PL -.-> EXT
  WK -.-> EXT
  MA -.-> EXT
```

| Layer | Responsibility |
| --- | --- |
| **Frontend** | Next.js static export embedded into the single binary via `go:embed`; visualizes tasks, assets, exploration chains, and coverage graphs; human-in-the-loop chat |
| **server** | `net/http` routing + JWT auth + SSE; `Manager` owns task, engine, and DB store lifecycles |
| **engine** | One `plannerLoop` + N worker goroutines per task; intent claiming, timeout/pause/drain |
| **agent** | goals / planner / worker / mainagent; `ToolSet` exposes the dual graph as LLM tools |
| **db** | PostgreSQL persistence for both graphs (pgx); schema is embedded via `go:embed` and applied idempotently at every startup |
| **Support** | Recording MITM proxy, approval gate, async enrichment, MCP/skills/memory/report |

### Dual-Graph Architecture: Exploration Graph + Asset Graph

The system separates "**what is the target**" from "**how far has it been tested**" into two graphs that are independent yet connected by anchors:

- **Asset Graph (globally shared):** the single source of truth for assets across tasks. Nodes are `root_domain / subdomain / ip / service / app / endpoint`, owned by companies. Parent-child relationships and deduplication keys for domain → subdomain → service → endpoint are all computed programmatically; agents only submit raw information.
- **Exploration Graph (per task):** the "thinking and progress" trail of a task. Nodes are `goal / intent / fact / finding / hint`, connected into lineage chains via edges such as `spawns / derived_from / yields / proves`, answering "which direction derived from which facts, and what did it produce?"
- **Anchors connect the two graphs:** `exploration_anchors(node_id, asset_id)` anchors intents, facts, and findings to specific assets — so you can see which assets an exploration direction targeted, and from an asset trace back which intents tested it and which facts were produced. This also powers **asset testing coverage** and the **asset coverage graph** (in-scope assets + tested highlight).

```mermaid
flowchart LR
  subgraph EG["Exploration graph (per task · progression chain)"]
    direction TB
    G["goal"]
    I1["intent A"]
    F1["fact"]
    I2["intent B"]
    FD["finding"]
    G -->|spawns| I1
    I1 -->|yields| F1
    F1 -->|derived_from| I2
    I2 -->|proves| FD
  end
  subgraph AG["Asset graph (globally shared · source of truth)"]
    direction TB
    RD["root_domain"]
    SD["subdomain"]
    SV["service"]
    EP["endpoint"]
    RD --> SD --> SV --> EP
  end
  I1 -. anchor .-> SD
  F1 -. anchor .-> SV
  I2 -. anchor .-> EP
  FD -. anchor .-> EP
```

> Division of labor: the **planner** reads the exploration graph situation, evaluates goals, and only dispatches **intents** to the frontier when there is an uncovered new direction; a **worker** claims **one intent**, executes it with real tools, writes new assets/facts/findings back to both graphs, and stops. The asset graph is shared fact; the exploration graph is the progression chain of each task.

### Engine and Intent Lifecycle (one exploration loop)

The engine is an **event-driven** closed loop: graph changes wake the planner, the planner dispatches intents, workers claim and execute intents and write results back, and write-backs trigger the next round — until the goal is proven (`prove_goal`).

```mermaid
sequenceDiagram
  autonumber
  participant EV as Graph-change debounce
  participant P as planner
  participant FR as frontier intent queue
  participant W as worker
  participant PX as Recording proxy
  participant DB as Dual graph + activity

  EV-->>P: wake up
  P->>DB: read situation (graph_overview prefetch + coverage/scope)
  P->>FR: dispatch 0..N intents (with asset_ids)
  Note over P,FR: most wake-ups dispatch 0 — end when no new direction exists
  W->>FR: claimNext intent
  W->>DB: load raw assets for intent asset_ids as initial context
  W->>PX: execute real tools (Kali / Bash / HTTP)
  PX-->>W: response (fully recorded + CA verification)
  W->>DB: write back fact / asset / finding + per-step activity
  DB-->>EV: graph changed
  EV-->>P: wake up again (closed loop)
```

### Process-Level Information Exchange Between Workers

In a deep exploration, many valuable observations (an error message, a response snippet, a hidden parameter) appear in one worker's **execution process** without necessarily being written as a formal fact. To avoid duplicate work and let workers build on each other's observations, workers can **search execution processes across works**:

- `search_all_worker_traces(q)`: keyword search across **other works' execution processes within the same task** (automatically excluding steps from the worker's own intent); hits include `intent_id`.
- `list_worker_traces` / `get_worker_trace(intent_id, step_ids=[…])`: first see which works ran, then retrieve the full content of specific steps from a work for detailed exchange.

Thus, even if no corresponding fact exists yet in the exploration graph, later workers can reuse observations from others' processes — **information flows between workers at execution-process granularity**, while boundaries remain intact (each worker still only executes the intent it claimed).

```mermaid
flowchart LR
  WA["worker A (intent #12)"] -->|"per-step activity"| ACT[("Exploration graph · activity process store")]
  WB["worker B (intent #34)"] -->|"per-step activity"| ACT
  WC["worker C (intent #56)"] ==>|"1) search_all_worker_traces(q)"| ACT
  ACT ==>|"2) hits from A/B steps (excluding own)"| WC
  WC ==>|"3) get_worker_trace(id, step_ids)"| ACT
  ACT ==>|"4) return full process content"| WC
```

### Planner Shared Todolist Across Rounds → Stable Attack Chains

Real attack chains are often **multi-step sequences with dependencies** (for example: find injection point → obtain credentials → lateral movement → privilege escalation). Dispatching all of these in parallel at once causes chaos. The planner therefore keeps a **per-task planning todolist shared across wake-ups**:

- The planner is event-driven — it wakes whenever the graph changes, but **each wake-up is a fresh session**. The shared todolist lets it **record a serial exploitation chain once** and then **dispatch intents step by step according to dependencies** in later rounds, rather than expanding the whole chain upfront in one round.
- Each round dispatches intents only for the next step whose prerequisites are complete and whose dependency facts exist, updating the list as progress is made (marking steps satisfied by facts as done).

```mermaid
flowchart TB
  subgraph TODO["Shared todolist (per task · persists across wake-ups)"]
    direction LR
    T1["1 injection point  [done]"]
    T2["2 obtain credentials  [in progress]"]
    T3["3 lateral movement  [waiting for prerequisite]"]
    T4["4 privilege escalation  [waiting for prerequisite]"]
    T1 -.prerequisite met.-> T2 -.-> T3 -.-> T4
  end
  R1["Wake-up round 1: dispatch intent ①"] --> T1
  R2["Round 2 (① produced fact): dispatch intent ②"] --> T2
  R3["Round 3 (② produced fact): dispatch intent ③"] --> T3
```

As a result, attack chains progress **stably, without duplication or misordering** even in an "event-driven + stateless session" environment — this is the key to ARTEX autonomously completing multi-step exploitation chains.

---

## Community Information (Historical)

The original README listed a WeChat community group via the **SecSentry** official account. That community belonged to the original project and is not operated or endorsed by this mirror. For this archived copy, use the GitHub repository's issue tracker.

---

## References

- https://github.com/oritera/Cairn
- https://github.com/Autumn-27/ScopeSentry
- https://github.com/Autumn-27/norma
- https://github.com/RuoJi6/AegisHook

---

## License, Legal Notice, and Responsible Use

### Open Source License

This project is licensed under the **GNU Affero General Public License v3.0 (AGPL-3.0)**. The complete terms are in the [LICENSE](LICENSE) file at the repository root. The license is preserved from the original project.

Under AGPL-3.0, anyone may use, modify, and distribute the project, but **derivative works must also be released under AGPL-3.0**. In particular, **if you modify this project and make it available to users over a network (for example, as an online service), you must offer those users the corresponding complete source code** as required by the license.

> The open source license governs copyright permissions and does not, by itself, grant authorization to access or test any third-party system. The responsible-use notice below states the intended scope of use and the expectations for anyone accessing, building, or running this archive. Nothing in this notice is intended to modify, restrict, or waive rights granted by AGPL-3.0 over the licensed code; it is a separate statement of intended use and a condition for accessing this maintained repository.

### Intended Purpose and Continued Maintenance

This archive is maintained to **preserve and continue development of ARTEX as a tool for legitimate, authorized security testing, defensive research, and education**. The maintainer intends to keep the project buildable and usable from auditable source, and may publish maintenance updates such as dependency or build fixes, documentation improvements, bug fixes, and technical enhancements that support **authorized security assessment, lab validation, and defensive research**.

ARTEX is a dual-use security tool. It can perform scanning, interception, traffic recording, exploitation support, and autonomous multi-step testing. Its capabilities must only be used in environments where you have the legal right and explicit authorization to test.

### Authorized Use Only

You may use this software only when **all** of the following are true:

- You are testing systems, applications, networks, or accounts that **you own**, or for which you have **explicit, documented, written authorization** from the rightful owner to perform security testing;
- Your activity is strictly within the **agreed scope, time window, rules of engagement, and safety constraints** of that authorization;
- You comply with all applicable laws, regulations, contracts, and professional standards;
- You take reasonable precautions to avoid disrupting production systems, third-party data, or critical services.

If you do not have authorization, **do not scan, probe, exploit, intercept, or otherwise test the target**. Authorization from a client, employer, or asset owner must be verifiable and specific; public availability of a system does not imply permission to test it.

### Prohibited Use

Use of this software is **strictly prohibited** for:

- Unauthorized access, scanning, enumeration, probing, interception, exploitation, or interference with any system, network, application, account, or data;
- Any activity that violates computer crime, cybersecurity, privacy, data protection, telecommunications, export control, or other applicable laws;
- Deploying malware, ransomware, backdoors, denial-of-service attacks, credential theft, data exfiltration, extortion, fraud, or destructive or disruptive activity;
- Attacking critical infrastructure, healthcare, financial, government, or other systems whose disruption could cause harm or endanger people;
- Harassing, stalking, doxxing, or violating the privacy or rights of any person or organization;
- Evading detection or attribution for unlawful activity, or concealing unauthorized access;
- Any use that violates the rights of the original author, copyright holders, or third parties.

### Legal Compliance and User Responsibility

You are solely responsible for ensuring that your use of ARTEX complies with all applicable laws and regulations in your jurisdiction and in the jurisdiction where any target is located, including but not limited to computer misuse and cybercrime laws, data protection and privacy laws (such as the GDPR where applicable), and contractual obligations. You must obtain legal advice where appropriate.

**The maintainer does not authorize, encourage, or condone any unlawful or unauthorized use of this software.** Any use of this software is at your own risk, and you are solely responsible for your actions and their consequences.

### No Warranty

This software and this repository are provided **"AS IS"** and **"AS AVAILABLE"**, without warranty of any kind, express or implied, including but not limited to warranties of merchantability, fitness for a particular purpose, title, non-infringement, accuracy, availability, or security. The maintainer does not warrant that the software is free of defects, vulnerabilities, or harmful components, or that any scan, test, or result is complete or accurate.

### Limitation of Liability and Indemnification

To the maximum extent permitted by law, the maintainer, contributors, and the original author shall **not be liable** for any direct, indirect, incidental, special, consequential, exemplary, or punitive damages, including loss of data, system damage, service interruption, loss of profits, or legal claims arising from the use, misuse, inability to use, or reliance on this software or this repository.

You agree to **indemnify and hold harmless** the maintainer, contributors, and the original author from and against any claims, liabilities, damages, losses, and expenses (including reasonable legal fees) arising out of your use or misuse of this software or your violation of any law, regulation, or third-party right.

By downloading, building, installing, or using this software or accessing this repository, you acknowledge that you have read, understood, and agreed to this notice. If you do not agree, do not use the software or repository.
