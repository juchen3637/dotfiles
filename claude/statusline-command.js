#!/usr/bin/env node
"use strict";

const fs = require("fs");
const { execSync } = require("child_process");

// --- input ---
let _rawInput = "";
try { _rawInput = fs.readFileSync(0, "utf8"); } catch {}
const input = (() => { try { return JSON.parse(_rawInput); } catch { return {}; } })();
const sessionId = `\x1b[90m${String(input.session_id ?? "")}\x1b[0m`;
const transcript = input.transcript_path;
const model = input.model || {};
const name = `\x1b[95m${String(model.display_name ?? "")}\x1b[0m`.trim();
const CONTEXT_WINDOW = 200_000;
const cwd = input.workspace?.current_dir || input.cwd || process.cwd();

// --- helpers ---
function readJSON(fd) {
  try {
    return JSON.parse(fs.readFileSync(fd, "utf8"));
  } catch {
    return {};
  }
}

function getGitBranch(dir) {
  try {
    return execSync("git rev-parse --abbrev-ref HEAD", {
      cwd: dir,
      encoding: "utf8",
      stdio: ["pipe", "pipe", "ignore"],
      env: { ...process.env, GIT_OPTIONAL_LOCKS: "0" },
    }).trim();
  } catch {
    return null;
  }
}

function getRepoName(dir) {
  try {
    const baseName = require("path").basename(dir);
    return baseName;
  } catch {
    return null;
  }
}

function color(p) {
  if (p >= 90) return "\x1b[31m"; // red
  if (p >= 70) return "\x1b[33m"; // yellow
  return "\x1b[32m"; // green
}
const comma = (n) =>
  new Intl.NumberFormat("en-US").format(
    Math.max(0, Math.floor(Number(n) || 0))
  );

function usedTotal(u) {
  return (
    (u?.input_tokens ?? 0) +
    (u?.output_tokens ?? 0) +
    (u?.cache_read_input_tokens ?? 0) +
    (u?.cache_creation_input_tokens ?? 0)
  );
}

function syntheticModel(j) {
  const m = String(j?.message?.model ?? "").toLowerCase();
  return m === "<synthetic>" || m.includes("synthetic");
}

function assistantMessage(j) {
  return j?.message?.role === "assistant";
}

function subContext(j) {
  return j?.isSidechain === true;
}

function contentNoResponse(j) {
  const c = j?.message?.content;
  return (
    Array.isArray(c) &&
    c.some(
      (x) =>
        x &&
        x.type === "text" &&
        /no\s+response\s+requested/i.test(String(x.text))
    )
  );
}

function parseTs(j) {
  const t = j?.timestamp;
  const n = Date.parse(t);
  return Number.isFinite(n) ? n : -Infinity;
}

function getCcusageCosts() {
  try {
    const out = execSync("ccusage statusline", {
      input: _rawInput,
      encoding: "utf8",
      timeout: 3000,
      stdio: ["pipe", "pipe", "pipe"],
    });
    const m = out.match(/\$(-?[\d.]+)\s+session\s*\/\s*\$(-?[\d.]+)\s+today/);
    if (m) return `\x1b[35m$${m[1]} session\x1b[0m \x1b[90m|\x1b[0m \x1b[33m$${m[2]} today\x1b[0m`;
  } catch {}
  return null;
}

// Find the newest main-context entry by timestamp (not file order)
function newestMainUsageByTimestamp() {
  if (!transcript) return null;
  let latestTs = -Infinity;
  let latestUsage = null;

  let lines;
  try {
    lines = fs.readFileSync(transcript, "utf8").split(/\r?\n/);
  } catch {
    return null;
  }

  for (let i = lines.length - 1; i >= 0; i--) {
    const line = lines[i].trim();
    if (!line) continue;

    let j;
    try {
      j = JSON.parse(line);
    } catch {
      continue;
    }
    const u = j.message?.usage;
    if (
      subContext(j) ||
      syntheticModel(j) ||
      j.isApiErrorMessage === true ||
      usedTotal(u) === 0 ||
      contentNoResponse(j) ||
      !assistantMessage(j)
    )
      continue;

    const ts = parseTs(j);
    if (ts > latestTs) {
      latestTs = ts;
      latestUsage = u;
    }
    else if (ts == latestTs && usedTotal(u) > usedTotal(latestUsage)) {
      latestUsage = u;
    }
  }
  return latestUsage;
}

// --- compute/print ---
const repoName = getRepoName(cwd);
const gitBranch = getGitBranch(cwd);

let locationInfo = "";
if (repoName) {
  locationInfo = `\x1b[94m${repoName}\x1b[0m`;
  if (gitBranch) {
    locationInfo += ` \x1b[90m(\x1b[0m\x1b[92m${gitBranch}\x1b[0m\x1b[90m)\x1b[0m`;
  }
  locationInfo += " | ";
}

const usage = newestMainUsageByTimestamp();
const costs = getCcusageCosts();
const costsLabel = costs ? ` | ${costs}` : "";
const cols = process.stdout.columns || parseInt(process.env.COLUMNS || "120", 10);

const used = usage ? usedTotal(usage) : 0;
const pct = usage && CONTEXT_WINDOW > 0 ? Math.round((used * 1000) / CONTEXT_WINDOW) / 10 : 0;
const usageCountLabel = `\x1b[33m(${comma(used)}/${comma(CONTEXT_WINDOW)})\x1b[0m`;

if (cols >= 100) {
  if (!usage) {
    console.log(
      `${locationInfo}${name}${costsLabel} | \x1b[36mcontext window usage starts after your first question.\x1b[0m\nsession: ${sessionId}`
    );
  } else {
    const usagePercentLabel = `${color(pct)}context used ${pct.toFixed(1)}%\x1b[0m`;
    console.log(
      `${locationInfo}${name} | ${usagePercentLabel} - ${usageCountLabel}${costsLabel}\nsession: ${sessionId}`
    );
  }
} else {
  const ctxLabel = usage
    ? (cols < 60
        ? `${color(pct)}ctx ${pct.toFixed(1)}%\x1b[0m`
        : `${color(pct)}ctx ${pct.toFixed(1)}%\x1b[0m - ${usageCountLabel}`)
    : `\x1b[36mstarting...\x1b[0m`;
  console.log(
    `${locationInfo}${name}\n${ctxLabel}${costsLabel}\nsession: ${sessionId}`
  );
}
