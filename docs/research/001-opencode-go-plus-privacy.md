# Does OpenCode Go Plus satisfy a strict-privacy claim (zero data retention, no model training, no prompt logging)?

Research note · 2026-12-14, source review updated 2026-12-15 · All sources are first-party (OpenCode V2 docs, OpenCode legal pages, official source code, and upstream providers' own terms/docs). Secondary articles were not used. Web pages were accessed 2026-12-14; source code was reviewed at `anomalyco/opencode` branch `dev`, commit `051784fdcf6dadc91efbf0a23e377dff6f96781c` (2026-12-15).

For the plain-language summary, see [Short answer](#short-answer).

## Short answer

No — not as a blanket claim. The claim only holds *per model*, and it fails outright for several models included in Go Plus:

1. **The Go/Go Plus gateway:** OpenCode's own docs publish a per-model data-retention table. Retention ranges from 0 days (ZDR) to 55 days, and several popular models (Grok 4.7, GPT 6 Luna, Claude Haiku 5.5, Gemini 4 Argon) retain prompts/responses 30–55 days for abuse monitoring at the upstream provider. Endpoints that *train* on request data are blocked by default, but exist in the same plan and can be enabled by a workspace admin. OpenCode states that prompts are passed through and not stored by Anomaly itself, but the Terms explicitly disclaim any control over upstream retention.
2. **The OpenCode software (CLI/TUI/desktop):** sessions are stored locally on your machine (SQLite), and telemetry export is opt-in only (OTLP endpoint environment variable). This layer is close to "logs nothing remotely by default," with two caveats: desktop crash reports go to an error-monitoring vendor, and local logs/heap snapshots can contain prompts and credentials.
3. **Upstream providers:** the four biggest names on Go Plus all log prompts by default — OpenAI ("retained for up to 30 days"), xAI ("stored on our servers … for 30 days for auditing purposes"), Anthropic ("Standard: 30-day retention period" for commercial users), and Google ("logs prompts and responses for a limited period of time" for abuse monitoring; OpenCode's table lists Gemini 4 Argon at 55 days). None of them train on API data by default (explicit in their terms), which is the one leg of the claim that mostly holds.

Not defensible as claims about Go Plus:

- "Zero data retention" — contradicted by OpenCode's own per-model table (30/55-day models included in the plan).
- "No prompt logging" as an absolute — upstream providers log prompts for abuse monitoring by default (OpenAI, xAI, Anthropic, Google), and OpenCode "monitors traffic for abuse" without publishing what that entails.
- "No model training" as an absolute — training-licensed Contributor models are in the Go catalog (blocked by default, admin-opt-in), and the Terms allow content use for service improvement on unpaid accounts.
- Any phrasing that attributes upstream-provider guarantees to OpenCode, or vice versa.

What stays defensible, with citations:

- OpenCode's Privacy Policy states prompts sent through its hosted services are "passed through to the upstream provider" and "not stored" (hosted-agent sessions excepted), and its Terms state "we will not retain your Content" while disclaiming control of upstream retention.
- Go's workspace privacy settings block "paid endpoints that train on request data" by default; enabling them requires an explicit owner/admin action.
- OpenCode publishes a per-model retention table for Go; several models are labeled 0-day retention, while Grok 4.7 / GPT 6 Luna / Claude Haiku 5.5 retain 30 days and Gemini 4 Argon up to 55 days for abuse monitoring — so privacy is a per-model property, and a Go Plus user who stays on "0 days" models can honestly be described as *choosing* a ZDR configuration, not *getting one by default*.
- The open-source app stores sessions and logs locally on your machine; OTLP telemetry export is opt-in and off by default; desktop crash reports go to an error-monitoring vendor and are "designed not to include" prompts, tokens, or file contents.

In plain terms:

> OpenCode itself doesn't keep your prompts — its privacy policy says they're passed through to the upstream model provider, and its terms say it won't retain your content. What happens next depends on the model: OpenCode publishes a retention table for every Go model, from models OpenCode lists as having 0-day retention to models whose providers keep prompts 30–55 days for abuse monitoring, and endpoints that train on your data are blocked unless an admin explicitly turns them on. The app on your machine is the easy part: sessions live in a local database, telemetry export is off unless you opt in, and crash reports are built to exclude prompts and tokens.

---

## 1. What Go Plus is

OpenCode Go is a subscription that routes model requests through OpenCode's gateway. Plans: **Go $10/month, Go Plus $40/month, Go Teams $20/member/month** (Go Plus also in 3/6/12-month terms). It is "completely optional" and "works like any other provider in OpenCode." The API endpoint is `https://opencode.ai/inference/go`, usable from OpenCode (`/connect` → model IDs like `opencode-go/<model-id>`) or from other clients with a Go key.

- Source: [OpenCode Go docs](https://opencode.ai/docs/console/go/)

The models in the Go catalog are **third-party models served by upstream providers** — the docs' privacy footnotes name xAI, OpenAI, Anthropic, Google, DeepSeek, Meta, Moonshot, MiniMax, Alibaba, Reflection, and others. This is the key structural fact: a Go Plus privacy claim is a claim about a *gateway plus a changing set of upstream providers*, not about a single operator's pipeline.

## 2. Layer 1 — The Go Plus subscription/gateway: what OpenCode commits to

### 2.1 Prompts are "passed through … not stored" by Anomaly

The [Privacy Policy](https://opencode.ai/legal/privacy-policy) (effective Dec 1, 2026; text last changed Nov 30, 2026) lists as a category of personal data:

> "**Other Identifying Information that You Voluntarily Choose to Provide** such as information included in conversations or prompts that you submit to AI | Passing through to upstream provider to provide services; **Not stored, except by hosted agents** as described in Integrations with Third-Party Services"

The summary states the same with the hosted-agent carve-out: "Prompts are passed through to the upstream model provider to provide the services and are not stored, except by hosted agents, which keep sessions until 30 days without activity and email records until the inbox is disconnected." The hosted-agent exception applies to agents OpenCode Console hosts for you (Slack, GitHub, Discord, email, Console) — "we store the content of each session … We delete a session and its sandbox 30 days after its last activity" — not to the CLI/TUI using Go.

The [Terms of Use](https://opencode.ai/legal/terms-of-service) (effective Nov 25, 2026) add, under "Your IP":

> "If you use OpenCode with Third Party Models, then your Content will be subject to the data retention policies of the providers of such Third Party Models. **Although we will not retain your Content, we cannot and do not control the retention practices of Third Party Model providers.** You should review the terms and conditions applicable to any Third Party Model…"

And under "What about Third Party Models?": "OpenCode has no control over, and assumes no responsibility for, the content, accuracy, privacy policies, or practices of any providers of Third Party Models."

So: OpenCode's own commitment covers only the hop through its gateway. The strict-privacy claim then lives or dies with the upstream providers — which OpenCode routes to on your behalf.

### 2.2 OpenCode's per-model retention table (the decisive evidence)

The Go docs have a **Privacy** section: "See whether each model [trains on your data](https://opencode.ai/console/go#privacy)" — followed by a "Data retention" table. Reproduced from the [Go docs](https://opencode.ai/docs/console/go/#privacy):

| Model | Data retention (per OpenCode) |
| --- | --- |
| Grok 4.7 | 30 days |
| GPT 6 Luna / GPT 5.6 Luna | 30 days |
| Claude Haiku 5.5 | 30 days |
| Gemini 4 Argon | 55 days |
| GLM-5.3-Flash / GLM-5.4 / GLM-5.3 | 0 days |
| Kimi K3.1 Pro / Kimi K3 | 0 days |
| Qwen4 Max / Qwen3.8 Max / Qwen3.8 Flash / Qwen3.7 Plus | 0 days |
| MiniMax M4 / M3.1 Flash / M3 | 0 days |
| MiMo-V2.6-Pro / Flash, LongCat 2.5, Hy4 (+flash), Step 5 | 0 days |
| DeepSeek V4.1 Flash / V4 Pro | 0 days\* |
| Muse Spark 1.3 / 1.2 Contributor | **Not ZDR** |
| Iceman Contributor Free, SubQ Savant 1.4 Free | **Not ZDR** |
| Beam Contributor | 30 days |
| Muse Ember 1.1 Free | 30 days |

Selected footnotes, quoted exactly:

> "**Grok 4.7:** ZDR disables important API features that depend on stored data… [Learn more](https://docs.x.ai/developers/faq/security#what-is-zero-data-retention-zdr)."
>
> "**GPT 6 Luna / GPT 5.6 Luna:** Abuse monitoring logs are generated for all API feature usage and retained for up to 30 days."
>
> "**Claude Haiku 5.5:** Requests are retained for 30 days in accordance with [Anthropic's Data Policies](https://docs.anthropic.com/en/docs/claude-code/data-usage)."
>
> "**Gemini 4 Argon:** Requests are retained for up to 55 days for abuse monitoring in accordance with [Google's Gemini API Terms](https://ai.google.dev/gemini-api/terms)."
>
> "**Muse Spark 1.3 Contributor:** Heavily discounted token pricing in exchange for **permission to use your prompts and completions to train future Meta models**."
>
> "**Iceman Contributor Free:** Free for a limited time in exchange for **permission to use your prompts and completions to improve the model**."
>
> "**SubQ Savant 1.4 Free:** No data training: your prompts and completions are not used to train models, **but requests are retained and may be reviewed by the provider** to detect misuse."
>
> "**Muse Ember 1.1 Free:** No data training … Data is retained for 30 days."
>
> "**Beam Contributor:** Free in exchange for **permission to use your prompts and completions to train models**. Data is retained for 30 days…"
>
> "**LongCat 2.5:** Hosted in China. Requires **Global** under **Regions**."
>
> "**DeepSeek:** ZDR agreement is renewed monthly. **The current agreement is valid through December 31, 2026.**"

**Consequence for the claim:** "zero data retention" is false for a Go Plus subscription as a whole — the plan includes models that retain 30 or 55 days, and "no model training" is false as an absolute (training-licensed models are in the same catalog; see §2.3). It is true only if scoped to specific models (the "0 days" ones) — and even there, "0 days" is OpenCode's summary label, with the DeepSeek entry explicitly time-limited (see §5).

### 2.3 Workspace privacy settings: training endpoints blocked *by default*

From the [Go docs](https://opencode.ai/docs/console/go/#enable-restricted-models):

> "Workspace privacy settings apply to Go. **By default, paid endpoints that train on request data are blocked**, and allowed regions are **Europe & United States**. Workspaces without saved privacy settings also allow **Global** for requests from China."

An owner/admin can opt in to the exceptions in **Settings › Privacy** (enable Muse Spark/Beam Contributor via "Allow paid endpoints that train on request data"; enable DeepSeek/LongCat via "Global" regions). So the defensible statement is *"training endpoints are blocked by default and require an explicit admin opt-in"* — not "no model training, period."

Note the Terms also reserve an improvement license for unpaid accounts generally:

> "We use Content to provide our Services, comply with applicable law, enforce our terms and policies, and keep our Services safe. In addition, **if you are using the Services through an unpaid account, we may use Content to further develop and improve our Services**, except Content obtained or derived from a Connected Service…, which we never use for that purpose."

Go Plus is a paid subscription, so this clause does not apply to it. It *does* mean a blanket "OpenCode never uses your content to improve anything" would be wrong for unpaid use (e.g., the signed-out free tier), and the docs treat "free models" as a first-class part of the Go catalog ("Beam Contributor: Free", "SubQ Savant 1.4 Free: Free for a limited time" — the [Models docs](https://opencode.ai/docs/models/#free-models) define free as "an `opencode` or `opencode-go` model with no input price").

### 2.4 Gateway-side logging and monitoring: present, not zero

The [Go docs](https://opencode.ai/docs/console/go/#where-can-i-use-it) say:

> "Traffic is **monitored for abuse** that degrades the experience for other users."

and ask clients to "Send a stable session ID in `x-opencode-session` for each conversation so we can **optimize routing and prompt caching**."

Neither statement specifies what abuse-monitoring records contain nor how long they are kept. The Privacy Policy's request-logging statement (written for Connected-Services requests, not inference) is: "Our request logs record limited information about each request, such as the service, the tool used and whether it succeeded, **but not what was sent or returned**. We keep these logs for up to 30 days." There is no equivalent published retention figure for Go inference logs. "No prompt logging" therefore cannot be asserted as an absolute; the supportable wording is that OpenCode says it does not *store* prompts (pass-through) and that its request logs for connected services exclude content — combined with upstream providers' abuse-monitoring retention, which OpenCode does document.

## 3. Layer 2 — The OpenCode software: telemetry and session storage

This layer separates cleanly along one line: what stays in local storage on your machine versus what gets reported to a remote endpoint. Sessions and logs stay local; the only remote reporting paths are opt-in OTLP telemetry export, desktop crash reports, and the website's own analytics.

### 3.1 Sessions and data stay on your machine

- The shared background service stores state in a local SQLite database: "The database normally lives at: `~/.local/share/opencode/opencode.db`" (`OPENCODE_DB` overrides). [Troubleshooting docs](https://opencode.ai/docs/troubleshooting/#service-files)
- Logs: "Installed builds write logs to: `~/.local/share/opencode/log/opencode.log`" ([Troubleshooting](https://opencode.ai/docs/troubleshooting/#read-logs)). In source, the log file is capped at 50 MB and compacted to ~25 MB (`packages/cli-rs/crates/cli/src/telemetry.rs`, `LOG_MAX_BYTES`/`LOG_KEEP_BYTES`).
- The data directory resolves to `$XDG_DATA_HOME` or `~/.local/share/opencode` (`packages/cli-rs/crates/local/src/paths.rs`).

### 3.2 Telemetry is opt-in, not default-on

- Docs: "OpenCode can send its logs and traces to an OpenTelemetry collector … `OTEL_EXPORTER_OTLP_ENDPOINT` … **Unset turns export off.**" ([Troubleshooting › Export telemetry](https://opencode.ai/docs/troubleshooting/#export-telemetry))
- Source confirms: the server's observability layer returns local-only logging when the endpoint is unset — `if (!options.endpoint) return local` (`packages/util/src/observability.ts`); the Rust CLI only starts the OTLP exporter thread when `OTEL_EXPORTER_OTLP_ENDPOINT` is non-empty (`packages/cli-rs/crates/cli/src/telemetry.rs`, `Options::from_env`).
- No analytics SDK was found in the application packages: a repo-wide search for `sentry`/`posthog`/`analytics` matches only the website's provider logos and docs content, not the CLI/TUI/server code. (`packages/data/*` in the monorepo is server-side pipeline code for OpenCode's own services, not code shipped in the client; it was not audited in depth and no claim is made about it.)

### 3.3 Caveats a strict claim must not paper over

- **Desktop crash reports leave your machine.** Privacy Policy: "If the OpenCode desktop app crashes, it may send a crash report … to our error-monitoring service provider … **Crash reports are designed not to include your sign-in tokens, prompts or file contents.**" ("Designed not to include" is the vendor's own hedged wording.)
- **Local logs and diagnostics can contain sensitive data.** The docs tell you to "Remove API keys, authorization headers, prompts, file contents, and other sensitive data before sharing logs," and warn that a heap snapshot "can contain prompts, file contents, and credentials. Do not share it publicly." ([Troubleshooting](https://opencode.ai/docs/troubleshooting/)) — i.e., "nothing is ever logged anywhere" is false even locally; the accurate claim is "logs stay local unless you export them."
- **Website analytics.** opencode.ai (docs + Console) records page views, clicks, sign-in/payment events with account IDs; first-party only ("We collect these records ourselves and don't use third-party analytics services on opencode.ai"), opt-out via Global Privacy Control or settings; records deleted "within a month after they turn 24 months old," with a longer-lived archive. ([Privacy Policy › Product Analytics](https://opencode.ai/legal/privacy-policy#product-analytics))
- **Hosted agents store session content.** If a workspace runs agents hosted by OpenCode Console (Slack/GitHub/Discord/email/Console), OpenCode stores full session content and sandbox files, deleting 30 days after last activity. ([Privacy Policy › Integrations](https://opencode.ai/legal/privacy-policy#integrations))
- **Legacy "share" fields exist but no V2 share command.** The config schema still accepts `share: "manual" | "auto" | "disabled"` ("Control whether sessions may be shared manually, automatically, or not at all") and `enterprise.url` ("Enterprise sharing service configuration") (`packages/schema/src/config.ts`), and the sessions table has a `share_url` column — but that column appears only in V1-migration code, and the V2 CLI command set has no share/upload command. The same schema also describes `username` as "used for telemetry identity"; no code in the V2 packages was found consuming a telemetry identity, and OTLP export remains the only telemetry path.

## 4. Layer 3 — Upstream providers routed through Go Plus (verified first-party)

### 4.1 OpenAI (GPT 6 Luna, GPT 5.6 Luna — "30 days" in OpenCode's table)

From OpenAI's [Data controls in the OpenAI platform](https://developers.openai.com/api/docs/guides/your-data):

> "As of March 1, 2023, **data sent to the OpenAI API is not used to train or improve OpenAI models** (unless you explicitly opt in to share data with us)."

> "**Abuse monitoring logs may contain certain customer content, such as prompts and responses**, as well as metadata derived from that customer content … By default, abuse monitoring logs are generated for all API feature usage and **retained for up to 30 days**, unless longer retention is required by law, or is reasonably necessary to protect our services or any third party from harm."

Zero Data Retention and Modified Abuse Monitoring exist but are "subject to prior approval by OpenAI" — not self-serve, and OpenCode's Go table lists GPT 6/5.6 Luna at 30 days, i.e., Go is *not* routed with OpenAI ZDR.

### 4.2 xAI / SpaceXSI (Grok 4.7 — "30 days" in OpenCode's table)

From xAI's [Security FAQ](https://docs.x.ai/developers/faq/security):

> "By default, **all API requests and responses are stored on our servers (encrypted at rest) for 30 days for auditing purposes** in the event of suspected abuse or misuse. SpaceXSI does not train on this data, and it is automatically deleted after 30 days."

> "ZDR ensures that API request inputs (i.e., your prompt) and outputs … are never persisted to disk. The 30-day audit retention described above does not apply to ZDR-enabled teams."

ZDR is opt-in, team-level — and xAI warns: "For most customers, we do not recommend enabling ZDR." OpenCode's table lists Grok 4.7 at 30 days, so Go routes it on the default (non-ZDR) path.

### 4.3 Anthropic (Claude Haiku 5.5 — "30 days" in OpenCode's table)

From Anthropic's [Commercial Terms of Service](https://www.anthropic.com/legal/commercial-terms) (effective Jun 17, 2025), §B:

> "**Anthropic may not train models on Customer Content from Services.**"

From Anthropic's [Claude Code data usage page](https://docs.anthropic.com/en/docs/claude-code/data-usage) (the page OpenCode's Go footnote links):

> "**Commercial users** … **Standard: 30-day retention period**" and "Anthropic does not train generative models using code or prompts sent to Claude Code under commercial terms, unless the customer has chosen to provide their data to us for model improvement…"
>
> "Zero data retention: available to qualified accounts … **ZDR is not included in the standard Enterprise plan; it is enabled on a per-organization basis by your account team after confirming eligibility**."

### 4.4 Google (Gemini 4 Argon — "55 days" in OpenCode's table)

From Google's [Gemini API Additional Terms of Service](https://ai.google.dev/gemini-api/terms) (effective March 23, 2026), Paid Services:

> "When you use Paid Services … **Google doesn't use your prompts … or responses to improve our products**, and will process your prompts and responses in accordance with the Data Processing Addendum… For Paid Services, **Google logs prompts and responses for a limited period of time, solely for detecting and preventing violations of the Prohibited Use Policy**…"

Google's terms say "a limited period of time" without a number on that page; the "55 days" figure is OpenCode's own statement in the Go table. No-training is confirmed; zero-retention is not.

### 4.5 Training-licensed upstreams (blocked by default in Go)

OpenCode's Go table documents Contributor-tier models (Meta's Muse Spark 1.3/1.2 Contributor, Beam Contributor, Iceman Contributor Free) as explicitly exchanging discounted/free tokens for "permission to use your prompts and completions to train" — cited in §2.2. These are blocked unless a workspace admin enables them (§2.3).

## 5. Limits, ambiguities, and what was not verified

1. **"0 days" is a table label, not a contract.** The Go docs don't define "0 days" beyond the table, don't name the ZDR agreements behind each "0 days" model, and don't state how you'd verify one lapses. The DeepSeek entry is the only one with an expiry ("renewed monthly … valid through December 31, 2026" — 17 days after this note's date).
2. **Anthropic's DPA was not reviewed in full.** The 30-day figure for Claude is corroborated by two first-party sources (OpenCode's Go table; Anthropic's Claude Code data-usage page), but the retention-controlling document for the API is the [Anthropic DPA](https://www.anthropic.com/legal/data-processing-addendum), which was not fetched here.
3. **Google's "55 days"** appears only in OpenCode's table; Google's terms confirm logging "for a limited period of time" without a number (§4.4).
4. **Gateway abuse-monitoring logs** have no published content description or retention period (§2.4). The Privacy Policy's pass-through statement is a present-tense practice description, not a contractual ZDR SLA, and both legal documents reserve the right to change ("We reserve the right to change the Terms at any time").
5. **Console "Settings › Privacy"** is described in one sentence in the Go docs; there is no dedicated docs page for workspace privacy settings (not in the docs or console sitemaps), so the default-blocked behavior can be cited only to the Go docs page.
6. **"Not ZDR"** is not defined anywhere in the docs; from the footnotes it evidently means "provider may retain/train on request data" (SubQ Savant: "requests are retained and may be reviewed by the provider").
7. **Out of scope:** first-party **OpenCode Models** (paid Console models billed from workspace credits) have their own terms; this note covers only Go/Go Plus. V1 OpenCode is also out of scope. Models routed via a workspace's own BYO-key providers (Console Providers) are billed/recorded separately ("Console still records each request and its cost") and are not part of the Go Plus claim.
8. **Source-code observations** are pinned to commit `051784fdcf6dadc91efbf0a23e377dff6f96781c` (branch `dev`) and could change; the MIT-licensed repo is the authoritative reference for the software layer, and the Privacy Policy itself says OSS you run yourself "is subject to the open source license and terms set forth on the applicable repository."

## Bottom line

The full summary lives at the top of this note: see [Short answer](#short-answer).

## Sources

| # | Source | URL |
| --- | --- | --- |
| 1 | OpenCode V2 docs — Go (plans, privacy table, workspace privacy settings, abuse monitoring) | https://opencode.ai/docs/console/go/ |
| 2 | OpenCode Privacy Policy (effective Dec 1, 2026) | https://opencode.ai/legal/privacy-policy |
| 3 | OpenCode Terms of Use (effective Nov 25, 2026) | https://opencode.ai/legal/terms-of-service |
| 4 | OpenCode docs — Console providers (request/cost recording, actor JWT) | https://opencode.ai/docs/console/providers/ |
| 5 | OpenCode docs — Models (free models definition) | https://opencode.ai/docs/models/ |
| 6 | OpenCode docs — Troubleshooting (log/db paths, OTLP opt-in, diagnostics warnings) | https://opencode.ai/docs/troubleshooting/ |
| 7 | OpenCode source, `anomalyco/opencode` @ `051784fdcf6dadc91efbf0a23e377dff6f96781c`: `packages/util/src/observability.ts`, `packages/cli-rs/crates/cli/src/telemetry.rs`, `packages/cli/src/database-path.ts`, `packages/cli-rs/crates/local/src/paths.rs`, `packages/schema/src/config.ts` | https://github.com/anomalyco/opencode |
| 8 | OpenAI — Data controls in the OpenAI platform | https://developers.openai.com/api/docs/guides/your-data |
| 9 | xAI — Security FAQ (retention, ZDR) | https://docs.x.ai/developers/faq/security |
| 10 | Anthropic — Commercial Terms of Service; Claude Code data usage | https://www.anthropic.com/legal/commercial-terms · https://docs.anthropic.com/en/docs/claude-code/data-usage |
| 11 | Google — Gemini API Additional Terms of Service | https://ai.google.dev/gemini-api/terms |
