import assert from "node:assert/strict";
import test from "node:test";

import { renderFramesParallel, resolveWorkerCount } from "../lib/studio/sequence/chrome_rasterizer.mjs";

test("resolveWorkerCount respects overrides, CPU caps, short frame clamping, and invalid values", () => {
  assert.equal(resolveWorkerCount(120, { env: {}, availableCpus: 8 }), 6);
  assert.equal(resolveWorkerCount(120, { env: {}, availableCpus: 4 }), 3);
  assert.equal(resolveWorkerCount(120, { env: {}, availableCpus: 1 }), 1);

  assert.equal(resolveWorkerCount(120, { env: { RASTERIZER_WORKERS: "4" }, availableCpus: 8 }), 4);
  assert.equal(resolveWorkerCount(120, { env: { RASTERIZER_WORKERS: "10" }, availableCpus: 8 }), 10);
  assert.equal(resolveWorkerCount(120, { env: { RASTERIZER_WORKERS: "4" }, manifestWorkers: 2 }), 2);

  // Short frame lists clamp down so tiny clips avoid multi-Chrome launch overhead
  assert.equal(resolveWorkerCount(6, { env: { RASTERIZER_WORKERS: "6" }, availableCpus: 8 }), 1);
  assert.equal(resolveWorkerCount(16, { env: { RASTERIZER_WORKERS: "6" }, availableCpus: 8 }), 2);
  assert.equal(resolveWorkerCount(0, { env: { RASTERIZER_WORKERS: "6" }, availableCpus: 8 }), 1);

  // Invalid overrides fall back to CPU-based default
  assert.equal(resolveWorkerCount(120, { env: { RASTERIZER_WORKERS: "0" }, availableCpus: 8 }), 6);
  assert.equal(resolveWorkerCount(120, { env: { RASTERIZER_WORKERS: "abc" }, availableCpus: 8 }), 6);
  assert.equal(resolveWorkerCount(120, { env: { RASTERIZER_WORKERS: "" }, availableCpus: 8 }), 6);
});

test("renderFramesParallel writes frames in strict order despite out-of-order completion", async () => {
  const frames = Array.from({ length: 24 }, (_, idx) => ({ idx }));
  const written = [];

  const workers = Array.from({ length: 4 }, () => ({
    renderFrame: async (frame) => {
      // Earlier frames take longer than later frames to force out-of-order completion.
      const delayMs = ((24 - frame.idx) % 5) * 4;
      await new Promise((resolve) => setTimeout(resolve, delayMs));
      return Buffer.from(`frame-${frame.idx}`);
    }
  }));

  await renderFramesParallel({
    frames,
    workers,
    writeFrame: (buf, idx) => {
      written.push({ idx, text: buf.toString("utf8") });
    }
  });

  assert.equal(written.length, 24);
  for (let i = 0; i < 24; i++) {
    assert.equal(written[i].idx, i);
    assert.equal(written[i].text, `frame-${i}`);
  }
});

test("renderFramesParallel bounds lookahead buffer and handles writer backpressure", async () => {
  const frames = Array.from({ length: 20 }, (_, idx) => ({ idx }));
  const maxLookahead = 6;
  let nextDispatchedMax = -1;
  let writeCount = 0;
  let maxGap = 0;
  const writtenIndices = [];

  const workers = Array.from({ length: 3 }, () => ({
    renderFrame: async (frame) => {
      if (frame.idx > nextDispatchedMax) nextDispatchedMax = frame.idx;
      const gap = nextDispatchedMax - writeCount;
      if (gap > maxGap) maxGap = gap;
      await new Promise((resolve) => setTimeout(resolve, frame.idx === 0 ? 15 : 2));
      return Buffer.from([frame.idx]);
    }
  }));

  await renderFramesParallel({
    frames,
    workers,
    maxLookahead,
    writeFrame: async (buf, idx) => {
      await new Promise((resolve) => setTimeout(resolve, 3));
      writtenIndices.push({ idx, byte: buf[0] });
      writeCount += 1;
    }
  });

  assert.ok(maxGap <= maxLookahead, `Expected lookahead gap <= ${maxLookahead}, got ${maxGap}`);
  assert.equal(writtenIndices.length, 20);
  for (let i = 0; i < 20; i++) {
    assert.deepEqual(writtenIndices[i], { idx: i, byte: i });
  }
});

test("renderFramesParallel aborts on worker error and stops dispatching remaining frames", async () => {
  const frames = Array.from({ length: 30 }, (_, idx) => ({ idx }));
  let renderedCount = 0;

  const workers = Array.from({ length: 3 }, () => ({
    renderFrame: async (frame) => {
      renderedCount += 1;
      await new Promise((resolve) => setTimeout(resolve, 2));
      if (frame.idx === 5) {
        throw new Error("boom at frame 5");
      }
      return Buffer.from([frame.idx]);
    }
  }));

  await assert.rejects(
    () =>
      renderFramesParallel({
        frames,
        workers,
        writeFrame: () => {}
      }),
    /boom at frame 5/
  );

  assert.ok(renderedCount < frames.length, `Expected early abort before all ${frames.length} frames, ran ${renderedCount}`);
});
