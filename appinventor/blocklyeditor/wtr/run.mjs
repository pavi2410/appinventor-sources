import { spawn } from 'node:child_process';
import fs from 'node:fs';
import path from 'node:path';
import { fileURLToPath } from 'node:url';

const here = path.dirname(fileURLToPath(import.meta.url));

function exists(p) {
  try {
    fs.accessSync(p);
    return true;
  } catch {
    return false;
  }
}

function findRunfilesRoot() {
  const starts = [
    process.env.JS_BINARY__RUNFILES,
    process.env.RUNFILES_DIR,
    process.cwd(),
    here,
  ].filter(Boolean);
  for (const start of starts) {
    let dir = start;
    for (let i = 0; i < 12; i++) {
      if (exists(path.join(dir, '_main/appinventor/blocklyeditor/tests/index.js'))) {
        return path.join(dir, '_main');
      }
      if (exists(path.join(dir, 'appinventor/blocklyeditor/tests/index.js'))) {
        return dir;
      }
      const parent = path.dirname(dir);
      if (parent === dir) {
        break;
      }
      dir = parent;
    }
  }
  return process.cwd();
}

const root = findRunfilesRoot();
process.env.WTR_ROOT = root;
process.env.WTR_SERVE_ROOT = root;
process.env.WTR_BOOTSTRAP = 'appinventor/blocklyeditor/wtr/bootstrap.js';
if (!process.env.WTR_BROWSER) {
  process.env.WTR_BROWSER = 'firefox';
}

const wtrBin = path.join(here, 'node_modules/@web/test-runner/dist/bin.js');
const config = path.join(here, 'web-test-runner.config.mjs');
if (!exists(wtrBin)) {
  throw new Error('Missing web-test-runner binary at ' + wtrBin);
}

const child = spawn(process.execPath, [wtrBin, '--config', config], {
  stdio: 'inherit',
  env: process.env,
  cwd: root,
});
child.on('exit', (code, signal) => {
  if (signal) {
    process.kill(process.pid, signal);
  }
  process.exit(code ?? 1);
});
