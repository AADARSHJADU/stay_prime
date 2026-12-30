// Static frontend call-site hints. Dynamic helpers and indirect calls may be missed.
const fs = require('fs');
const path = require('path');
const parser = require('../client/node_modules/@babel/parser');
const root = path.resolve(__dirname, '..');
const client = path.join(root, 'client/src');
const routes = JSON.parse(fs.readFileSync(path.join(__dirname, 'route-inventory.json'), 'utf8'));
const calls = [];
function files(dir) { return fs.readdirSync(dir, { withFileTypes: true }).flatMap((entry) => entry.isDirectory() ? files(path.join(dir, entry.name)) : /\.(jsx?|tsx?)$/.test(entry.name) ? [path.join(dir, entry.name)] : []); }
function pattern(node) {
  if (!node) return null;
  if (node.type === 'StringLiteral') return node.value;
  if (node.type === 'TemplateLiteral') return node.quasis.map((part, index) => part.value.cooked + (index < node.expressions.length ? ':dynamic' : '')).join('');
  if (node.type === 'BinaryExpression' && node.operator === '+') { const left = pattern(node.left); const right = pattern(node.right); return left === null && right === null ? null : `${left ?? ':dynamic'}${right ?? ':dynamic'}`; }
  return null;
}
function walk(node, cb) { if (!node || typeof node !== 'object') return; cb(node); for (const [key, val] of Object.entries(node)) { if (['loc', 'start', 'end', 'comments', 'tokens'].includes(key)) continue; if (Array.isArray(val)) val.forEach((v) => walk(v, cb)); else if (val && typeof val === 'object') walk(val, cb); } }
for (const file of files(client)) {
  const source = fs.readFileSync(file, 'utf8');
  let ast;
  try { ast = parser.parse(source, { sourceType: 'unambiguous', plugins: ['jsx', 'typescript'] }); } catch { continue; }
  walk(ast, (node) => {
    if (node.type !== 'CallExpression' || node.callee?.type !== 'MemberExpression' || node.callee.object?.name !== 'api') return;
    const method = node.callee.property?.name?.toUpperCase();
    if (!['GET', 'POST', 'PUT', 'PATCH', 'DELETE'].includes(method)) return;
    const p = pattern(node.arguments[0]);
    if (!p?.startsWith('/')) return;
    calls.push({ method, path: p.split('?')[0].replace(/\/$/, ''), file: path.relative(root, file).replaceAll('\\', '/'), line: node.loc.start.line });
  });
}
const normalize = (p) => p.replace(/:dynamic/g, ':id');
const routePattern = (p) => p.replace(/:[^/]+/g, ':id').replace(/\/$/, '');
let out = '# API usage cross-reference\n\nStatic search of frontend `api` calls. A match shows a possible call site, not proof that the button works. Dynamic constants, wrapper helpers, indirect routes and mobile apps may not be detected. No match does not mean an API is unused. Screen-level workflows are in SCREEN-FLOWS.md.\n\n';
for (const route of routes) {
  const matches = calls.filter((c) => c.method === route.method && normalize(c.path) === routePattern(route.path));
  out += `## ${route.method} /api/v1${route.path}\n\n`;
  out += matches.length ? matches.map((c) => `- Frontend call: ${c.file}:${c.line}`).join('\n') + '\n\n' : 'No direct static frontend call found; check the service wrappers, dynamic URLs and mobile implementation.\n\n';
}
fs.writeFileSync(path.join(__dirname, 'API-USAGE-INDEX.md'), out);
console.log(`Indexed ${routes.length} routes and ${calls.length} frontend call sites`);
