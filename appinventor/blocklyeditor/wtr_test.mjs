import fs from 'node:fs';
import path from 'node:path';
import { pathToFileURL } from 'node:url';

const candidates = [
  path.join(process.cwd(), 'wtr/run.mjs'),
  path.join(process.cwd(), 'appinventor/blocklyeditor/wtr/run.mjs'),
  path.join(process.env.RUNFILES_DIR || '', '_main/appinventor/blocklyeditor/wtr/run.mjs'),
  path.join(process.env.JS_BINARY__RUNFILES || '', '_main/appinventor/blocklyeditor/wtr/run.mjs'),
];
const run = candidates.find((p) => p && fs.existsSync(p));
if (!run) {
  throw new Error('Cannot find wtr/run.mjs in ' + candidates.join(', '));
}
await import(pathToFileURL(run).href);
