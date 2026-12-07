import { readFileSync } from 'node:fs';
import { stripTypeScriptTypes } from 'node:module';
import { dirname, resolve } from 'node:path';
import { fileURLToPath } from 'node:url';

const ROOT_DIR = resolve(dirname(fileURLToPath(import.meta.url)), '..');

/**
 * Load a HarmonyOS .ets source file directly inside Node 24 by stripping
 * ArkTS imports/types and injecting optional mocked globals (e.g. `http`, `console`).
 */
export function loadEtsModule(relPath, mocks = {}) {
  const fullPath = resolve(ROOT_DIR, relPath);
  const rawSource = readFileSync(fullPath, 'utf8');

  // Remove HarmonyOS kit/relative module imports; tests inject explicit mocks instead.
  const withoutImports = rawSource.replace(/^\s*import\s+[\s\S]*?from\s+['"][^'"]+['"];\s*$/gm, '');
  const jsSource = stripTypeScriptTypes(withoutImports, { mode: 'strip' });

  const exportedNames = [];
  const transformed = jsSource.replace(
    /^\s*export\s+(class|function|const|let|async\s+function)\s+([A-Za-z0-9_]+)/gm,
    (_match, kind, name) => {
      exportedNames.push(name);
      return `${kind} ${name}`;
    }
  );

  const exportAssign = exportedNames.map((name) => `exports.${name} = ${name};`).join('\n');
  const argNames = ['exports', ...Object.keys(mocks)];
  const argValues = [{} , ...Object.values(mocks)];

  const fn = new Function(...argNames, `${transformed}\n${exportAssign}\nreturn exports;`);
  return fn(...argValues);
}

export { ROOT_DIR };
