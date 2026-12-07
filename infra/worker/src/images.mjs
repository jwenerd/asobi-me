import fs from "node:fs";
import path from "node:path";

const ATTACHMENT_PATTERNS = [
  /!\[[^\]]*\]\((https:\/\/(?:github\.com\/user-attachments\/assets\/|private-user-images\.githubusercontent\.com\/)[^)\s]+)\)/g,
  /<img[^>]+src=["'](https:\/\/(?:github\.com\/user-attachments\/assets\/|private-user-images\.githubusercontent\.com\/)[^"'\s]+)["']/gi,
  /(https:\/\/github\.com\/user-attachments\/assets\/[a-zA-Z0-9-]+)/g
];

const MIME_EXT = {
  "image/png": "png",
  "image/jpeg": "jpg",
  "image/jpg": "jpg",
  "image/webp": "webp",
  "image/gif": "gif",
  "image/svg+xml": "svg"
};

export function extractAttachmentUrls(markdown) {
  const text = String(markdown ?? "");
  const urls = new Set();
  for (const regex of ATTACHMENT_PATTERNS) {
    regex.lastIndex = 0;
    let match;
    while ((match = regex.exec(text)) !== null) {
      urls.add(match[1]);
    }
  }
  return [...urls];
}

export async function downloadAttachments({ urls, destDir, token, fetchImpl = fetch }) {
  if (!urls || urls.length === 0) return [];
  fs.mkdirSync(destDir, { recursive: true });

  const saved = [];
  for (let i = 0; i < urls.length; i += 1) {
    const url = urls[i];
    try {
      const res = await fetchImpl(url, {
        headers: token ? { Authorization: `Bearer ${token}` } : {},
        redirect: "follow"
      });
      if (!res.ok) {
        console.warn(`Failed to download attachment ${url}: HTTP ${res.status}`);
        continue;
      }

      const contentType = (res.headers.get("content-type") || "").split(";")[0].trim().toLowerCase();
      const ext = MIME_EXT[contentType] || "png";
      const filePath = path.join(destDir, `attachment-${i + 1}.${ext}`);
      const buf = Buffer.from(await res.arrayBuffer());
      fs.writeFileSync(filePath, buf);
      saved.push(filePath);
    } catch (err) {
      console.warn(`Error downloading attachment ${url}:`, err.message);
    }
  }
  return saved;
}
