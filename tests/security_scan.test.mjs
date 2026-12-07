import assert from 'node:assert/strict';
import { readdirSync, readFileSync } from 'node:fs';
import { join, relative } from 'node:path';
import { describe, it } from 'node:test';
import { ROOT_DIR } from './_ets_loader.mjs';

const TARGET_EXTS = new Set(['.ets', '.ts', '.mjs', '.js', '.json', '.json5', '.md', '.yml', '.yaml']);
const IGNORE_DIRS = new Set(['.git', 'node_modules', 'oh_modules', '.hvigor', 'build', '.idea']);
const SECRET_PATTERNS = [
  /sk-[A-Za-z0-9_-]{16,}/,
  /Bearer\s+sk-[A-Za-z0-9_-]{10,}/i,
];

function walkFiles(dir) {
  const results = [];
  for (const entry of readdirSync(dir, { withFileTypes: true })) {
    if (IGNORE_DIRS.has(entry.name)) continue;
    const full = join(dir, entry.name);
    if (entry.isDirectory()) {
      results.push(...walkFiles(full));
    } else {
      const dot = entry.name.lastIndexOf('.');
      const ext = dot >= 0 ? entry.name.slice(dot) : '';
      if (TARGET_EXTS.has(ext)) {
        results.push(full);
      }
    }
  }
  return results;
}

describe('Repository Secret Leak Prevention Gate', () => {
  it('contains zero hardcoded API keys or Bearer secrets', () => {
    const violations = [];
    for (const fullPath of walkFiles(ROOT_DIR)) {
      const rel = relative(ROOT_DIR, fullPath).replace(/\\/g, '/');
      if (rel === 'tests/security_scan.test.mjs') continue;

      const content = readFileSync(fullPath, 'utf8');
      const lines = content.split(/\r?\n/);
      lines.forEach((line, idx) => {
        for (const pat of SECRET_PATTERNS) {
          if (pat.test(line)) {
            violations.push(`${rel}:${idx + 1}`);
          }
        }
      });
    }
    assert.deepEqual(violations, [], `Hardcoded secret pattern found at: ${violations.join(', ')}`);
  });
});
