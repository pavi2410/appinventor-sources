import fs from 'node:fs';
import path from 'node:path';
import { playwrightLauncher } from '@web/test-runner-playwright';

const ROOT = process.env.WTR_ROOT || process.cwd();

function urlFor(rel) {
  const abs = path.join(ROOT, rel);
  if (!fs.existsSync(abs)) {
    throw new Error('Missing test asset: ' + rel + ' under ' + ROOT);
  }
  return '/' + rel.split(path.sep).join('/');
}

function listJs(relDir) {
  const dir = path.join(ROOT, relDir);
  if (!fs.existsSync(dir)) {
    throw new Error('Missing test directory: ' + relDir);
  }
  return fs.readdirSync(dir)
    .filter((name) => name.endsWith('.js'))
    .sort()
    .map((name) => urlFor(path.join(relDir, name)));
}

const NM = 'appinventor/blocklyeditor/wtr/node_modules';
const prelude = [
  urlFor(NM + '/mocha/mocha.js'),
  urlFor('appinventor/blocklyeditor/tests/index.js'),
  urlFor('appinventor/blocklyeditor/messages.nocache.js'),
  urlFor('appinventor/lib/closure-compiler/base.js'),
  urlFor('appinventor/blocklyeditor/blockly-all.js'),
  urlFor('appinventor/blocklyeditor/component-types.js'),
  urlFor('appinventor/appengine/war/static/js/scroll-options-13.5.1.min.js'),
  urlFor('appinventor/appengine/war/static/js/workspace-search-13.5.1.min.js'),
  urlFor('appinventor/appengine/war/static/js/block-dynamic-connection-13.5.1.min.js'),
  urlFor('appinventor/appengine/war/static/js/blockly-field-colour-13.5.1.min.js'),
  urlFor('appinventor/appengine/war/static/js/workspace-multiselect-pr154-4ae05c1.min.js'),
  urlFor(NM + '/chai/chai.js'),
  urlFor('appinventor/blocklyeditor/tests/testCommon.js'),
];

const suites = [
  ...listJs('appinventor/blocklyeditor/tests/com/google/appinventor/mocha'),
  urlFor('appinventor/blocklyeditor/BlocklyEvalTest.js'),
  ...listJs('appinventor/blocklyeditor/tests/com/google/appinventor/blocklyeditor'),
];

const firefoxPath = process.env.FIREFOX_BIN;
const chromiumPath = process.env.CHROMIUM_BIN || process.env.CHROME_BIN;

function browserLauncher() {
  if (process.env.WTR_BROWSER === 'chromium') {
    return playwrightLauncher({
      product: 'chromium',
      launchOptions: {
        ...(chromiumPath ? { executablePath: chromiumPath } : {}),
        args: ['--no-sandbox', '--disable-dev-shm-usage'],
      },
    });
  }
  return playwrightLauncher({
    product: 'firefox',
    launchOptions: {
      ...(firefoxPath ? { executablePath: firefoxPath } : {}),
    },
  });
}

export default {
  rootDir: process.env.WTR_SERVE_ROOT || ROOT,
  files: [process.env.WTR_BOOTSTRAP || 'appinventor/blocklyeditor/wtr/bootstrap.js'],
  concurrency: 1,
  concurrentBrowsers: 1,
  browsers: [browserLauncher()],
  testFramework: {
    config: {
      ui: 'tdd',
      timeout: 10000,
    },
  },
  testRunnerHtml: (testFramework) => `<!DOCTYPE html>
<html>
  <body>
    ${prelude.map((src) => `<script src="${src}"></script>`).join('\n    ')}
    <script>
      window.__AI_WTR_SUITES__ = ${JSON.stringify(suites)};
    </script>
    <script type="module" src="${testFramework}"></script>
  </body>
</html>`,
};
