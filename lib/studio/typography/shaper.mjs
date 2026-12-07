import fs from "node:fs";
import { createRequire } from "node:module";
import path from "node:path";

const require = createRequire(import.meta.url);

function loadOpentype() {
  const candidates = [
    "opentype.js",
    process.env.STUDIO_NODE_MODULES && path.join(process.env.STUDIO_NODE_MODULES, "opentype.js"),
    "/opt/studio-node/node_modules/opentype.js"
  ].filter(Boolean);

  let lastError = null;
  for (const candidate of candidates) {
    try {
      const mod = require(candidate);
      return mod.default || mod;
    } catch (err) {
      lastError = err;
    }
  }
  throw new Error(
    `Could not load opentype.js (${lastError?.message || "not installed"}). Run \`npm install\` in the repository root.`
  );
}

function loadFont(opentype, fontPath) {
  const buf = fs.readFileSync(fontPath);
  const arrayBuf = buf.buffer.slice(buf.byteOffset, buf.byteOffset + buf.byteLength);
  return opentype.parse(arrayBuf);
}

function measureGlyphHeight(font, char, size) {
  const glyph = font.charToGlyph(char);
  if (!glyph || glyph.index === 0) return null;

  const box = glyph.getPath(0, 0, size).getBoundingBox();
  const h = box.y2 - box.y1;
  return Number.isFinite(h) && h > 0 ? h : null;
}

function convertPathCommands(rawCommands) {
  const out = [];
  let curX = 0;
  let curY = 0;
  let startX = 0;
  let startY = 0;
  let inContour = false;

  for (const cmd of rawCommands) {
    switch (cmd.type) {
      case "M":
        if (inContour) {
          out.push(["close"]);
        }
        curX = cmd.x;
        curY = cmd.y;
        startX = cmd.x;
        startY = cmd.y;
        inContour = true;
        out.push(["move", cmd.x, cmd.y]);
        break;
      case "L":
        curX = cmd.x;
        curY = cmd.y;
        out.push(["line", cmd.x, cmd.y]);
        break;
      case "Q": {
        const c1x = curX + (2.0 / 3.0) * (cmd.x1 - curX);
        const c1y = curY + (2.0 / 3.0) * (cmd.y1 - curY);
        const c2x = cmd.x + (2.0 / 3.0) * (cmd.x1 - cmd.x);
        const c2y = cmd.y + (2.0 / 3.0) * (cmd.y1 - cmd.y);
        curX = cmd.x;
        curY = cmd.y;
        out.push(["cubic", c1x, c1y, c2x, c2y, cmd.x, cmd.y]);
        break;
      }
      case "C":
        curX = cmd.x;
        curY = cmd.y;
        out.push(["cubic", cmd.x1, cmd.y1, cmd.x2, cmd.y2, cmd.x, cmd.y]);
        break;
      case "Z":
        if (inContour) {
          curX = startX;
          curY = startY;
          out.push(["close"]);
          inContour = false;
        }
        break;
      default:
        break;
    }
  }

  if (inContour) {
    out.push(["close"]);
  }

  return out;
}

function handleInspect(opentype, req) {
  const font = loadFont(opentype, req.fontPath);
  return {
    ok: true,
    unitsPerEm: font.unitsPerEm,
    ascender: font.ascender,
    descender: font.descender,
    numGlyphs: font.glyphs.length
  };
}

function handleShape(opentype, req) {
  const font = loadFont(opentype, req.fontPath);
  const text = String(req.text ?? "");
  const size = Number(req.size ?? 18);
  const tracking = Number(req.tracking ?? 0);
  const scale = size / font.unitsPerEm;

  const os2 = font.tables?.os2;
  const xHeight = os2 && os2.sxHeight > 0
    ? os2.sxHeight * scale
    : (measureGlyphHeight(font, "x", size) ?? size * 0.5);
  const capHeight = os2 && os2.sCapHeight > 0
    ? os2.sCapHeight * scale
    : (measureGlyphHeight(font, "H", size) ?? font.ascender * scale);

  const chars = Array.from(text);
  const glyphs = [];
  let penX = 0;
  let prevGlyph = null;

  for (let index = 0; index < chars.length; index += 1) {
    const ch = chars[index];
    const glyph = font.charToGlyph(ch);
    if (index > 0 && prevGlyph) {
      penX += font.getKerningValue(prevGlyph, glyph) * scale + tracking;
    }

    const advance = (glyph.advanceWidth || 0) * scale;
    const glyphPath = glyph.getPath(penX, 0, size);
    const commands = convertPathCommands(glyphPath.commands);

    glyphs.push({
      char: ch,
      index,
      penX,
      advance,
      commands
    });

    penX += advance;
    prevGlyph = glyph;
  }

  return {
    ascent: font.ascender * scale,
    descent: font.descender * scale,
    xHeight,
    capHeight,
    totalAdvance: penX,
    glyphs
  };
}

function main() {
  const input = fs.readFileSync(0, "utf8");
  const req = JSON.parse(input);
  const opentype = loadOpentype();

  const result = req.action === "inspect"
    ? handleInspect(opentype, req)
    : handleShape(opentype, req);

  process.stdout.write(JSON.stringify(result));
}

try {
  main();
} catch (err) {
  process.stderr.write(`${err?.stack || err?.message || String(err)}\n`);
  process.exit(1);
}
