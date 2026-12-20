// Zero-dependency headless Chrome CDP photo reference & SVG alignment kit (Node >= 22).
// Generates coordinate-gridded photos, 5-value notan studies, Sobel edge maps,
// empirical palette samples, simplified ridgeline contours, onion-skin overlays,
// and 2x2 color/grayscale side-by-side QA comparisons in exact `asobi` world coordinates.

import { spawn } from "node:child_process";
import fs from "node:fs";
import os from "node:os";
import path from "node:path";

const DEFAULT_CHROME = "/Applications/Google Chrome.app/Contents/MacOS/Google Chrome";

function resolveChrome() {
  const candidates = [
    process.env.CHROME_BIN,
    DEFAULT_CHROME,
    "/usr/bin/google-chrome",
    "/usr/bin/chromium",
    "/usr/bin/chromium-browser"
  ].filter(Boolean);

  for (const candidate of candidates) {
    if (fs.existsSync(candidate)) return candidate;
  }
  throw new Error("Could not locate Chrome executable. Set CHROME_BIN to override.");
}

function guessMimeType(filePath) {
  const ext = path.extname(filePath).toLowerCase();
  if (ext === ".png") return "image/png";
  if (ext === ".webp") return "image/webp";
  if (ext === ".svg") return "image/svg+xml";
  if (ext === ".gif") return "image/gif";
  return "image/jpeg";
}

function fileToDataUri(filePath) {
  const abs = path.resolve(filePath);
  if (!fs.existsSync(abs)) {
    throw new Error(`Input file not found: ${abs}`);
  }
  const mime = guessMimeType(abs);
  const b64 = fs.readFileSync(abs).toString("base64");
  return `data:${mime};base64,${b64}`;
}

const CHUNK_SIZE = 256 * 1024;

async function writeChunkedString(evaluate, globalKey, value) {
  await evaluate(`window.${globalKey} = ""`);
  for (let i = 0; i < value.length; i += CHUNK_SIZE) {
    const chunk = value.slice(i, i + CHUNK_SIZE);
    await evaluate(`window.${globalKey} += ${JSON.stringify(chunk)}`);
  }
}

async function readChunkedString(evaluate, expr) {
  const len = await evaluate(`(${expr}).length`);
  if (typeof len !== "number" || len <= 0) {
    throw new Error(`Expected non-empty string for ${expr}`);
  }
  const parts = [];
  for (let i = 0; i < len; i += CHUNK_SIZE) {
    parts.push(await evaluate(`(${expr}).slice(${i}, ${i + CHUNK_SIZE})`));
  }
  return parts.join("");
}

function writeDataUrlPng(dataUrl, outPath) {
  const prefix = "data:image/png;base64,";
  if (!dataUrl?.startsWith(prefix)) {
    throw new Error(`Expected PNG data URL for ${outPath}`);
  }
  fs.writeFileSync(outPath, Buffer.from(dataUrl.slice(prefix.length), "base64"));
}

async function launchChrome(chromePath, userDataDir) {
  const disableGpu = process.platform === "linux" || process.env.CHROME_DISABLE_GPU === "1";
  const args = [
    "--headless=new",
    "--remote-debugging-port=0",
    ...(disableGpu ? ["--disable-gpu"] : []),
    "--disable-crash-reporter",
    "--disable-background-timer-throttling",
    "--disable-backgrounding-occluded-windows",
    "--disable-renderer-backgrounding",
    "--hide-scrollbars",
    "--no-first-run",
    "--no-default-browser-check",
    `--user-data-dir=${userDataDir}`
  ];
  if (process.env.CHROME_NO_SANDBOX === "1") {
    args.push("--no-sandbox", "--disable-dev-shm-usage");
  }
  args.push("about:blank");

  const proc = spawn(chromePath, args, { stdio: ["ignore", "pipe", "pipe"] });

  const wsUrl = await new Promise((resolve, reject) => {
    let stderr = "";
    const timer = setTimeout(() => {
      reject(new Error(`Timed out waiting for Chrome DevTools URL. stderr:\n${stderr}`));
    }, 15000);

    const onData = (chunk) => {
      stderr += chunk.toString("utf8");
      const match = stderr.match(/DevTools listening on (ws:\/\/[^\s]+)/);
      if (match) {
        clearTimeout(timer);
        resolve(match[1]);
      }
    };

    proc.stderr.on("data", onData);
    proc.stdout.on("data", onData);
    proc.once("exit", (code) => {
      clearTimeout(timer);
      reject(new Error(`Chrome exited prematurely (${code}). stderr:\n${stderr}`));
    });
  });

  return { proc, wsUrl };
}

class CDPClient {
  constructor(wsUrl) {
    this.ws = new WebSocket(wsUrl);
    this.nextId = 1;
    this.pending = new Map();
  }

  async connect() {
    await new Promise((resolve, reject) => {
      this.ws.addEventListener("open", resolve, { once: true });
      this.ws.addEventListener("error", (err) => reject(new Error(`WebSocket error: ${err?.message || err}`)), {
        once: true
      });
    });

    this.ws.addEventListener("message", (event) => {
      const msg = JSON.parse(String(event.data));
      if (msg.id && this.pending.has(msg.id)) {
        const { resolve, reject } = this.pending.get(msg.id);
        this.pending.delete(msg.id);
        if (msg.error) {
          reject(new Error(`CDP error ${msg.error.code}: ${msg.error.message}`));
        } else {
          resolve(msg.result);
        }
      }
    });

    const rejectAll = (reason) => {
      for (const { reject } of this.pending.values()) {
        reject(new Error(reason));
      }
      this.pending.clear();
    };
    this.ws.addEventListener("close", () => rejectAll("CDP WebSocket closed unexpectedly"));
    this.ws.addEventListener("error", (err) => rejectAll(`CDP WebSocket error: ${err?.message || err}`));
  }

  send(method, params = {}, sessionId = undefined) {
    const id = this.nextId++;
    const payload = sessionId ? { id, method, params, sessionId } : { id, method, params };
    return new Promise((resolve, reject) => {
      this.pending.set(id, { resolve, reject });
      this.ws.send(JSON.stringify(payload));
    });
  }

  close() {
    try {
      this.ws.close();
    } catch {
      // ignore close errors
    }
  }
}

async function withChromePage(callback) {
  const chromePath = resolveChrome();
  const userDataDir = fs.mkdtempSync(path.join(os.tmpdir(), "asobi-photo-ref-"));
  const { proc, wsUrl } = await launchChrome(chromePath, userDataDir);
  const client = new CDPClient(wsUrl);

  try {
    await client.connect();
    const { targetInfos } = await client.send("Target.getTargets");
    let pageTarget = targetInfos.find((t) => t.type === "page");
    if (!pageTarget) {
      const created = await client.send("Target.createTarget", { url: "about:blank" });
      pageTarget = { targetId: created.targetId };
    }
    const { sessionId } = await client.send("Target.attachToTarget", {
      targetId: pageTarget.targetId,
      flatten: true
    });
    await client.send("Page.enable", {}, sessionId);
    await client.send("Runtime.enable", {}, sessionId);

    const evaluate = async (expression) => {
      const res = await client.send(
        "Runtime.evaluate",
        {
          expression,
          awaitPromise: true,
          returnByValue: true
        },
        sessionId
      );
      if (res.exceptionDetails) {
        const msg = res.exceptionDetails.exception?.description || res.exceptionDetails.text;
        throw new Error(`Browser script error: ${msg}`);
      }
      return res.result?.value;
    };

    return await callback({ evaluate });
  } finally {
    client.close();
    proc.stdout?.destroy();
    proc.stderr?.destroy();
    proc.unref?.();
    if (proc.exitCode === null) {
      try {
        proc.kill("SIGKILL");
      } catch {
        // ignore kill failures
      }
    }
    try {
      fs.rmSync(userDataDir, { recursive: true, force: true });
    } catch {
      // ignore cleanup failures
    }
  }
}

function buildBrowserHelpersSource() {
  return `
    function loadImage(src) {
      return new Promise((resolve, reject) => {
        const img = new Image();
        img.onload = () => resolve(img);
        img.onerror = () => reject(new Error("Failed to decode image data URI"));
        img.src = src;
      });
    }

    function drawCover(ctx, img, w, h) {
      const iw = img.naturalWidth || img.width || w;
      const ih = img.naturalHeight || img.height || h;
      const scale = Math.max(w / iw, h / ih);
      const dw = iw * scale;
      const dh = ih * scale;
      const dx = (w - dw) / 2;
      const dy = (h - dh) / 2;
      ctx.drawImage(img, dx, dy, dw, dh);
    }

    function luminance(r, g, b) {
      return 0.2126 * r + 0.7152 * g + 0.0722 * b;
    }

    function rgbToHex(r, g, b) {
      const toHex = (n) => Math.max(0, Math.min(255, Math.round(n))).toString(16).padStart(2, "0");
      return ("#" + toHex(r) + toHex(g) + toHex(b)).toUpperCase();
    }

    function perpendicularDist(pt, a, b) {
      const dx = b[0] - a[0];
      const dy = b[1] - a[1];
      if (dx === 0 && dy === 0) return Math.hypot(pt[0] - a[0], pt[1] - a[1]);
      return Math.abs(dy * pt[0] - dx * pt[1] + b[0] * a[1] - b[1] * a[0]) / Math.hypot(dx, dy);
    }

    function douglasPeucker(points, epsilon) {
      if (points.length <= 2) return points;
      let maxDist = 0;
      let index = 0;
      const first = points[0];
      const last = points[points.length - 1];
      for (let i = 1; i < points.length - 1; i++) {
        const d = perpendicularDist(points[i], first, last);
        if (d > maxDist) {
          maxDist = d;
          index = i;
        }
      }
      if (maxDist > epsilon) {
        const left = douglasPeucker(points.slice(0, index + 1), epsilon);
        const right = douglasPeucker(points.slice(index), epsilon);
        return left.slice(0, -1).concat(right);
      }
      return [first, last];
    }

    function round1(n) {
      return Math.round(n * 10) / 10;
    }

    window.__analyzePhoto = async (cfg) => {
      const { paperW, paperH, scale, gridStep, subgridStep, samples } = cfg;
      const photoUri = cfg.photoUri || window.__photoUri;
      const w = Math.round(paperW * scale);
      const h = Math.round(paperH * scale);
      const halfW = paperW / 2;
      const halfH = paperH / 2;

      const img = await loadImage(photoUri);

      const baseCanvas = document.createElement("canvas");
      baseCanvas.width = w;
      baseCanvas.height = h;
      const baseCtx = baseCanvas.getContext("2d");
      drawCover(baseCtx, img, w, h);
      const srcData = baseCtx.getImageData(0, 0, w, h);
      const pixels = srcData.data;

      // 1. Coordinate-gridded photo (labeled directly in asobi world coords)
      const gridCanvas = document.createElement("canvas");
      gridCanvas.width = w;
      gridCanvas.height = h;
      const gctx = gridCanvas.getContext("2d");
      gctx.drawImage(baseCanvas, 0, 0);

      const toPxX = (wx) => (wx + halfW) * scale;
      const toPxY = (wy) => (wy + halfH) * scale;

      // Minor gridlines
      gctx.save();
      gctx.strokeStyle = "rgba(255, 255, 255, 0.24)";
      gctx.lineWidth = Math.max(1, scale * 0.2);
      gctx.beginPath();
      for (let x = -Math.floor(halfW / subgridStep) * subgridStep; x <= halfW; x += subgridStep) {
        if (x % gridStep === 0) continue;
        const px = toPxX(x);
        gctx.moveTo(px, 0);
        gctx.lineTo(px, h);
      }
      for (let y = -Math.floor(halfH / subgridStep) * subgridStep; y <= halfH; y += subgridStep) {
        if (y % gridStep === 0) continue;
        const py = toPxY(y);
        gctx.moveTo(0, py);
        gctx.lineTo(w, py);
      }
      gctx.stroke();

      // Major gridlines
      gctx.strokeStyle = "rgba(0, 230, 255, 0.55)";
      gctx.lineWidth = Math.max(1.2, scale * 0.35);
      gctx.beginPath();
      for (let x = -Math.floor(halfW / gridStep) * gridStep; x <= halfW; x += gridStep) {
        if (x === 0) continue;
        const px = toPxX(x);
        gctx.moveTo(px, 0);
        gctx.lineTo(px, h);
      }
      for (let y = -Math.floor(halfH / gridStep) * gridStep; y <= halfH; y += gridStep) {
        if (y === 0) continue;
        const py = toPxY(y);
        gctx.moveTo(0, py);
        gctx.lineTo(w, py);
      }
      gctx.stroke();

      // Dashed origin axes x=0 and y=0
      gctx.strokeStyle = "rgba(255, 70, 70, 0.9)";
      gctx.lineWidth = Math.max(1.8, scale * 0.5);
      gctx.setLineDash([scale * 3, scale * 2]);
      gctx.beginPath();
      gctx.moveTo(toPxX(0), 0);
      gctx.lineTo(toPxX(0), h);
      gctx.moveTo(0, toPxY(0));
      gctx.lineTo(w, toPxY(0));
      gctx.stroke();
      gctx.setLineDash([]);

      // High-contrast coordinate pills
      const fontSize = Math.max(11, Math.round(scale * 4.2));
      gctx.font = "bold " + fontSize + "px ui-monospace, SFMono-Regular, Menlo, monospace";
      gctx.textBaseline = "middle";
      const drawPill = (label, px, py, color) => {
        const tw = gctx.measureText(label).width;
        const padX = Math.max(4, scale * 1.4);
        const boxW = tw + padX * 2;
        const boxH = fontSize + Math.max(4, scale * 1.2);
        const bx = Math.max(2, Math.min(w - boxW - 2, px - boxW / 2));
        const by = Math.max(2, Math.min(h - boxH - 2, py - boxH / 2));
        gctx.fillStyle = "rgba(12, 16, 22, 0.78)";
        gctx.fillRect(bx, by, boxW, boxH);
        gctx.fillStyle = color;
        gctx.textAlign = "center";
        gctx.fillText(label, bx + boxW / 2, by + boxH / 2 + 0.5);
      };

      for (let x = -Math.floor(halfW / gridStep) * gridStep; x <= halfW; x += gridStep) {
        const px = toPxX(x);
        const col = x === 0 ? "#FF8A8A" : "#7CF3FF";
        drawPill(String(x), px, 16, col);
        drawPill(String(x), px, h - 16, col);
      }
      for (let y = -Math.floor(halfH / gridStep) * gridStep; y <= halfH; y += gridStep) {
        const py = toPxY(y);
        const col = y === 0 ? "#FF8A8A" : "#7CF3FF";
        drawPill(String(y), 26, py, col);
        drawPill(String(y), w - 26, py, col);
      }
      // Faint intersection badges every 2 major steps
      gctx.font = "bold " + Math.max(9, Math.round(scale * 3.1)) + "px ui-monospace, SFMono-Regular, Menlo, monospace";
      for (let x = -Math.floor(halfW / gridStep) * gridStep; x <= halfW; x += gridStep * 2) {
        for (let y = -Math.floor(halfH / gridStep) * gridStep; y <= halfH; y += gridStep * 2) {
          if (Math.abs(x) >= halfW - 10 || Math.abs(y) >= halfH - 10) continue;
          const label = x + "," + y;
          const px = toPxX(x) + 4;
          const py = toPxY(y) + 4;
          const tw = gctx.measureText(label).width;
          gctx.fillStyle = "rgba(12, 16, 22, 0.55)";
          gctx.fillRect(px, py, tw + 6, Math.round(scale * 3.8) + 4);
          gctx.fillStyle = "rgba(255, 255, 255, 0.9)";
          gctx.textAlign = "left";
          gctx.textBaseline = "top";
          gctx.fillText(label, px + 3, py + 2);
        }
      }
      gctx.restore();

      // 2. 5-band posterized grayscale notan value study
      const valCanvas = document.createElement("canvas");
      valCanvas.width = w;
      valCanvas.height = h;
      const vctx = valCanvas.getContext("2d");
      const valImg = vctx.createImageData(w, h);
      const lumBuf = new Float32Array(w * h);
      const bands = [26, 74, 128, 186, 238];

      for (let i = 0; i < w * h; i++) {
        const idx = i * 4;
        const l = luminance(pixels[idx], pixels[idx + 1], pixels[idx + 2]);
        lumBuf[i] = l;
        const bandIdx = l < 51 ? 0 : l < 102 ? 1 : l < 153 ? 2 : l < 204 ? 3 : 4;
        const v = bands[bandIdx];
        valImg.data[idx] = v;
        valImg.data[idx + 1] = v;
        valImg.data[idx + 2] = v;
        valImg.data[idx + 3] = 255;
      }
      vctx.putImageData(valImg, 0, 0);

      // 3. Sobel edge-magnitude map (dark ink edges on crisp white paper)
      const edgeCanvas = document.createElement("canvas");
      edgeCanvas.width = w;
      edgeCanvas.height = h;
      const ectx = edgeCanvas.getContext("2d");
      const edgeImg = ectx.createImageData(w, h);
      edgeImg.data.fill(255);

      for (let y = 1; y < h - 1; y++) {
        for (let x = 1; x < w - 1; x++) {
          const i = y * w + x;
          const tl = lumBuf[i - w - 1];
          const tc = lumBuf[i - w];
          const tr = lumBuf[i - w + 1];
          const ml = lumBuf[i - 1];
          const mr = lumBuf[i + 1];
          const bl = lumBuf[i + w - 1];
          const bc = lumBuf[i + w];
          const br = lumBuf[i + w + 1];
          const gx = -tl + tr - 2 * ml + 2 * mr - bl + br;
          const gy = -tl - 2 * tc - tr + bl + 2 * bc + br;
          const mag = Math.hypot(gx, gy);
          const ink = mag > 190 ? 18 : mag > 110 ? 72 : mag > 62 ? 158 : mag > 36 ? 218 : 255;
          const idx = i * 4;
          edgeImg.data[idx] = ink;
          edgeImg.data[idx + 1] = ink;
          edgeImg.data[idx + 2] = ink;
          edgeImg.data[idx + 3] = 255;
        }
      }
      ectx.putImageData(edgeImg, 0, 0);

      // 4. Empirical palette sampling
      const sampleDefs = samples && Object.keys(samples).length > 0 ? samples : (() => {
        const defaults = {};
        const xs = [-paperW * 0.33, 0, paperW * 0.33];
        const ys = [-paperH * 0.33, 0, paperH * 0.33];
        let n = 1;
        for (const sy of ys) {
          for (const sx of xs) {
            defaults["zone_" + n++] = [round1(sx), round1(sy), round1(Math.min(paperW, paperH) * 0.06)];
          }
        }
        return defaults;
      })();

      const palette = {};
      for (const [name, spec] of Object.entries(sampleDefs)) {
        const [wx, wy, wr = 8] = spec;
        const cx = Math.round(toPxX(wx));
        const cy = Math.round(toPxY(wy));
        const rad = Math.max(2, Math.round(wr * scale));
        const entries = [];
        const step = Math.max(1, Math.floor(rad / 10));
        for (let dy = -rad; dy <= rad; dy += step) {
          for (let dx = -rad; dx <= rad; dx += step) {
            if (dx * dx + dy * dy > rad * rad) continue;
            const px = cx + dx;
            const py = cy + dy;
            if (px < 0 || px >= w || py < 0 || py >= h) continue;
            const idx = (py * w + px) * 4;
            const r = pixels[idx];
            const g = pixels[idx + 1];
            const b = pixels[idx + 2];
            entries.push({ r, g, b, l: luminance(r, g, b) });
          }
        }
        if (entries.length === 0) continue;
        entries.sort((a, b) => a.l - b.l);
        const pick = (q) => entries[Math.min(entries.length - 1, Math.max(0, Math.floor(entries.length * q)))];
        const shadow = pick(0.2);
        const mid = pick(0.5);
        const highlight = pick(0.8);
        const avgLum = entries.reduce((acc, e) => acc + e.l, 0) / entries.length;
        palette[name] = {
          region: [wx, wy, wr],
          shadow: rgbToHex(shadow.r, shadow.g, shadow.b),
          mid: rgbToHex(mid.r, mid.g, mid.b),
          highlight: rgbToHex(highlight.r, highlight.g, highlight.b),
          avg_luminance: Math.round(avgLum * 10) / 10,
          samples: entries.length
        };
      }

      // 5. Sky-to-horizon ridgeline contour detection + Douglas-Peucker simplification
      // Reference sky luminance from top strip of the photo
      let skySum = 0;
      let skyCount = 0;
      const topRows = Math.max(4, Math.floor(h * 0.05));
      for (let y = 0; y < topRows; y += 2) {
        for (let x = 0; x < w; x += 6) {
          skySum += lumBuf[y * w + x];
          skyCount++;
        }
      }
      const skyMean = skySum / Math.max(1, skyCount);
      const rawRidge = [];
      const colStep = Math.max(2, Math.floor(scale * 1.5));
      const maxY = Math.floor(h * 0.65);

      for (let x = 0; x < w; x += colStep) {
        let foundY = Math.floor(h * 0.35);
        for (let y = topRows; y < maxY; y++) {
          const l = lumBuf[y * w + x];
          if (skyMean - l > 26) {
            // Confirm sustained non-sky transition over next 6 pixels
            let darkCount = 0;
            for (let k = 0; k < 8 && y + k < h; k++) {
              if (skyMean - lumBuf[(y + k) * w + x] > 20) darkCount++;
            }
            if (darkCount >= 6) {
              foundY = y;
              break;
            }
          }
        }
        rawRidge.push([x / scale - halfW, foundY / scale - halfH]);
      }

      // Median filter (window 5) to suppress spires/finials/noise spikes when extracting broad ridge
      const smoothRidge = rawRidge.map((pt, idx) => {
        const ys = [];
        for (let j = Math.max(0, idx - 2); j <= Math.min(rawRidge.length - 1, idx + 2); j++) {
          ys.push(rawRidge[j][1]);
        }
        ys.sort((a, b) => a - b);
        return [round1(pt[0]), round1(ys[Math.floor(ys.length / 2)])];
      });

      let epsilon = 1.6;
      let simplified = douglasPeucker(smoothRidge, epsilon);
      while (simplified.length > 48 && epsilon < 8.0) {
        epsilon += 0.4;
        simplified = douglasPeucker(smoothRidge, epsilon);
      }
      while (simplified.length < 28 && epsilon > 0.4) {
        epsilon -= 0.25;
        simplified = douglasPeucker(smoothRidge, epsilon);
      }

      window.__photoRefResults = {
        refGridPng: gridCanvas.toDataURL("image/png"),
        refValuesPng: valCanvas.toDataURL("image/png"),
        refEdgesPng: edgeCanvas.toDataURL("image/png")
      };

      return {
        meta: {
          paper: [paperW, paperH],
          scale,
          output: [w, h],
          source: [img.naturalWidth || img.width, img.naturalHeight || img.height],
          sky_mean_luminance: Math.round(skyMean * 10) / 10
        },
        palette,
        ridge: {
          coordinate_space: "asobi_world",
          paper: [paperW, paperH],
          point_count: simplified.length,
          epsilon: Math.round(epsilon * 100) / 100,
          points: simplified
        }
      };
    };

    window.__comparePhotoSvg = async (cfg) => {
      const { paperW, paperH, scale, opacity } = cfg;
      const photoUri = cfg.photoUri || window.__photoUri;
      const svgUri = cfg.svgUri || window.__svgUri;
      const w = Math.round(paperW * scale);
      const h = Math.round(paperH * scale);

      const [photoImg, svgImg] = await Promise.all([loadImage(photoUri), loadImage(svgUri)]);

      const photoCanvas = document.createElement("canvas");
      photoCanvas.width = w;
      photoCanvas.height = h;
      drawCover(photoCanvas.getContext("2d"), photoImg, w, h);

      const svgCanvas = document.createElement("canvas");
      svgCanvas.width = w;
      svgCanvas.height = h;
      const sctx = svgCanvas.getContext("2d");
      sctx.fillStyle = "#FFFFFF";
      sctx.fillRect(0, 0, w, h);
      sctx.drawImage(svgImg, 0, 0, w, h);

      // 1. Onion-skin overlay
      const onionCanvas = document.createElement("canvas");
      onionCanvas.width = w;
      onionCanvas.height = h;
      const octx = onionCanvas.getContext("2d");
      octx.drawImage(photoCanvas, 0, 0);
      octx.save();
      octx.globalAlpha = opacity;
      octx.drawImage(svgCanvas, 0, 0);
      octx.restore();

      // Subtle coordinate tick border
      octx.save();
      octx.strokeStyle = "rgba(0, 230, 255, 0.7)";
      octx.lineWidth = Math.max(1, scale * 0.35);
      for (let wx = -paperW / 2; wx <= paperW / 2; wx += 40) {
        const px = (wx + paperW / 2) * scale;
        octx.beginPath();
        octx.moveTo(px, 0);
        octx.lineTo(px, 12);
        octx.moveTo(px, h - 12);
        octx.lineTo(px, h);
        octx.stroke();
      }
      for (let wy = -paperH / 2; wy <= paperH / 2; wy += 40) {
        const py = (wy + paperH / 2) * scale;
        octx.beginPath();
        octx.moveTo(0, py);
        octx.lineTo(12, py);
        octx.moveTo(w - 12, py);
        octx.lineTo(w, py);
        octx.stroke();
      }
      octx.restore();

      // 2. 2x2 Color & Grayscale Side-by-Side Comparison
      const makeGray = (srcCanvas) => {
        const g = document.createElement("canvas");
        g.width = w;
        g.height = h;
        const ctx = g.getContext("2d");
        ctx.drawImage(srcCanvas, 0, 0);
        const imgData = ctx.getImageData(0, 0, w, h);
        const d = imgData.data;
        for (let i = 0; i < d.length; i += 4) {
          const l = Math.round(luminance(d[i], d[i + 1], d[i + 2]));
          d[i] = l;
          d[i + 1] = l;
          d[i + 2] = l;
        }
        ctx.putImageData(imgData, 0, 0);
        return g;
      };

      const photoGray = makeGray(photoCanvas);
      const svgGray = makeGray(svgCanvas);

      const sbsCanvas = document.createElement("canvas");
      sbsCanvas.width = w;
      sbsCanvas.height = h;
      const bctx = sbsCanvas.getContext("2d");
      const hw = Math.floor(w / 2);
      const hh = Math.floor(h / 2);

      bctx.fillStyle = "#111";
      bctx.fillRect(0, 0, w, h);
      bctx.drawImage(photoCanvas, 0, 0, hw, hh);
      bctx.drawImage(svgCanvas, hw, 0, w - hw, hh);
      bctx.drawImage(photoGray, 0, hh, hw, h - hh);
      bctx.drawImage(svgGray, hw, hh, w - hw, h - hh);

      // Divider lines
      bctx.strokeStyle = "rgba(255, 255, 255, 0.85)";
      bctx.lineWidth = 2;
      bctx.beginPath();
      bctx.moveTo(hw, 0);
      bctx.lineTo(hw, h);
      bctx.moveTo(0, hh);
      bctx.lineTo(w, hh);
      bctx.stroke();

      // Quadrant labels
      const labelFont = Math.max(12, Math.round(scale * 3.8));
      bctx.font = "bold " + labelFont + "px ui-monospace, SFMono-Regular, Menlo, monospace";
      const drawBadge = (text, x, y) => {
        const tw = bctx.measureText(text).width;
        bctx.fillStyle = "rgba(12, 16, 22, 0.78)";
        bctx.fillRect(x, y, tw + 14, labelFont + 10);
        bctx.fillStyle = "#FFFFFF";
        bctx.textBaseline = "top";
        bctx.textAlign = "left";
        bctx.fillText(text, x + 7, y + 5);
      };
      drawBadge("PHOTO (COLOR)", 10, 10);
      drawBadge("SKETCH SVG (COLOR)", hw + 10, 10);
      drawBadge("PHOTO (GRAYSCALE NOTAN)", 10, hh + 10);
      drawBadge("SKETCH SVG (GRAYSCALE NOTAN)", hw + 10, hh + 10);

      window.__photoRefResults = {
        onionPng: onionCanvas.toDataURL("image/png"),
        sideBySidePng: sbsCanvas.toDataURL("image/png")
      };
      return { ok: true };
    };
  `;
}

/**
 * Generates visual & numeric reference artifacts from a photograph in `asobi` world coordinates.
 *
 * @param {{
 *   photoPath: string,
 *   outDir: string,
 *   paper?: [number, number],
 *   scale?: number,
 *   grid?: number,
 *   subgrid?: number,
 *   samplesPath?: string | null
 * }} options
 */
export async function analyzePhoto({
  photoPath,
  outDir,
  paper = [480, 270],
  scale = 4,
  grid = 40,
  subgrid = 10,
  samplesPath = null
}) {
  fs.mkdirSync(outDir, { recursive: true });
  const photoUri = fileToDataUri(photoPath);
  const samples = samplesPath ? JSON.parse(fs.readFileSync(path.resolve(samplesPath), "utf8")) : null;

  const { result, refGridPng, refValuesPng, refEdgesPng } = await withChromePage(async ({ evaluate }) => {
    await evaluate(buildBrowserHelpersSource());
    await writeChunkedString(evaluate, "__photoUri", photoUri);
    const data = await evaluate(
      `window.__analyzePhoto(${JSON.stringify({
        paperW: paper[0],
        paperH: paper[1],
        scale,
        gridStep: grid,
        subgridStep: subgrid,
        samples
      })})`
    );
    const gridPng = await readChunkedString(evaluate, "window.__photoRefResults.refGridPng");
    const valuesPng = await readChunkedString(evaluate, "window.__photoRefResults.refValuesPng");
    const edgesPng = await readChunkedString(evaluate, "window.__photoRefResults.refEdgesPng");
    return { result: data, refGridPng: gridPng, refValuesPng: valuesPng, refEdgesPng: edgesPng };
  });

  const gridPath = path.join(outDir, "ref_grid.png");
  const valuesPath = path.join(outDir, "ref_values.png");
  const edgesPath = path.join(outDir, "ref_edges.png");
  const palettePath = path.join(outDir, "ref_palette.json");
  const ridgePath = path.join(outDir, "ref_ridge.json");

  writeDataUrlPng(refGridPng, gridPath);
  writeDataUrlPng(refValuesPng, valuesPath);
  writeDataUrlPng(refEdgesPng, edgesPath);
  fs.writeFileSync(palettePath, JSON.stringify({ meta: result.meta, palette: result.palette }, null, 2));
  fs.writeFileSync(ridgePath, JSON.stringify(result.ridge, null, 2));

  return {
    meta: result.meta,
    files: { gridPath, valuesPath, edgesPath, palettePath, ridgePath }
  };
}

/**
 * Generates an onion-skin overlay and 2x2 color/grayscale comparison between photo and SVG.
 *
 * @param {{
 *   photoPath: string,
 *   svgPath: string,
 *   outDir: string,
 *   tag?: string,
 *   paper?: [number, number],
 *   scale?: number,
 *   opacity?: number
 * }} options
 */
export async function comparePhotoSvg({
  photoPath,
  svgPath,
  outDir,
  tag = "check",
  paper = [480, 270],
  scale = 4,
  opacity = 0.5
}) {
  fs.mkdirSync(outDir, { recursive: true });
  const photoUri = fileToDataUri(photoPath);
  const svgUri = fileToDataUri(svgPath);

  const { onionPng, sideBySidePng } = await withChromePage(async ({ evaluate }) => {
    await evaluate(buildBrowserHelpersSource());
    await writeChunkedString(evaluate, "__photoUri", photoUri);
    await writeChunkedString(evaluate, "__svgUri", svgUri);
    await evaluate(
      `window.__comparePhotoSvg(${JSON.stringify({
        paperW: paper[0],
        paperH: paper[1],
        scale,
        opacity
      })})`
    );
    const onion = await readChunkedString(evaluate, "window.__photoRefResults.onionPng");
    const sideBySide = await readChunkedString(evaluate, "window.__photoRefResults.sideBySidePng");
    return { onionPng: onion, sideBySidePng: sideBySide };
  });

  const safeTag = tag.replace(/[^a-zA-Z0-9_-]/g, "-");
  const onionPath = path.join(outDir, `onion_skin_${safeTag}.png`);
  const sideBySidePath = path.join(outDir, `side_by_side_${safeTag}.png`);

  writeDataUrlPng(onionPng, onionPath);
  writeDataUrlPng(sideBySidePng, sideBySidePath);

  return { files: { onionPath, sideBySidePath } };
}
