// Generates an audit-friendly inventory from the Express routers and existing OpenAPI.
// Run from the repository root: node API_Documentation_App_Developer/generate-reference.cjs
const fs = require('fs');
const path = require('path');
const parser = require('../client/node_modules/@babel/parser');
const root = path.resolve(__dirname, '..');
const spec = JSON.parse(fs.readFileSync(path.join(__dirname, 'openapi-existing.json'), 'utf8'));
const methods = new Set(['get', 'post', 'put', 'patch', 'delete']);
const results = [];
const fileFor = (base, name) => { const p = path.resolve(path.dirname(base), name); return [p, `${p}.js`, path.join(p, 'index.js')].find((f) => fs.existsSync(f) && fs.statSync(f).isFile()); };
const text = (source, node) => source.slice(node.start, node.end);
const relative = (file) => path.relative(root, file).replaceAll('\\', '/');
const controllerCache = new Map();
function controllerExcerpt(ref) {
  if (!ref) return null;
  const split = ref.lastIndexOf(':');
  const filename = path.join(root, ref.slice(0, split));
  const name = ref.slice(split + 1);
  if (!fs.existsSync(filename)) return null;
  if (!controllerCache.has(filename)) {
    const src = fs.readFileSync(filename, 'utf8');
    const ast = parser.parse(src, { sourceType: 'unambiguous', plugins: ['classProperties'] });
    controllerCache.set(filename, { src, ast });
  }
  const { src, ast } = controllerCache.get(filename);
  let found;
  function walk(node) {
    if (!node || typeof node !== 'object' || found) return;
    if ((node.type === 'VariableDeclarator' && node.id?.name === name && node.init) ||
        ((node.type === 'ClassProperty' || node.type === 'ClassMethod') && node.key?.name === name) ||
        (node.type === 'FunctionDeclaration' && node.id?.name === name) ||
        (node.type === 'AssignmentExpression' && node.left?.type === 'MemberExpression' && node.left.object?.name === 'exports' && node.left.property?.name === name)) found = node;
    if (!found) for (const [key, value] of Object.entries(node)) {
      if (['loc', 'start', 'end', 'tokens', 'comments'].includes(key)) continue;
      if (Array.isArray(value)) value.forEach(walk); else if (value && typeof value === 'object') walk(value);
    }
  }
  walk(ast.program);
  if (!found) return null;
  const excerpt = text(src, found);
  // Never include apparent credential literals in generated handoff files.
  if (/-----BEGIN [^-]*PRIVATE KEY-----|sk_(?:live|test)_[A-Za-z0-9]{20,}|AKIA[0-9A-Z]{16}/.test(excerpt)) return null;
  return excerpt;
}

function scan(file, prefix, inherited = [], chain = []) {
  if (!file || chain.includes(file)) return;
  const source = fs.readFileSync(file, 'utf8');
  const ast = parser.parse(source, { sourceType: 'unambiguous' });
  const imports = {};
  for (const statement of ast.program.body) {
    if (statement.type !== 'VariableDeclaration') continue;
    for (const d of statement.declarations) {
      if (d.id.type === 'Identifier' && d.init?.type === 'CallExpression' && d.init.callee.name === 'require' && d.init.arguments[0]?.type === 'StringLiteral') imports[d.id.name] = fileFor(file, d.init.arguments[0].value);
    }
  }
  let common = [...inherited];
  for (const statement of ast.program.body) {
    const call = statement.type === 'ExpressionStatement' ? statement.expression : null;
    if (call?.type !== 'CallExpression' || call.callee?.type !== 'MemberExpression' || call.callee.object?.name !== 'router') continue;
    const method = call.callee.property.name;
    const args = call.arguments;
    if (method === 'use') {
      const isPath = args[0]?.type === 'StringLiteral';
      const mount = isPath ? args[0].value : '';
      const other = isPath ? args.slice(1) : args;
      const nested = other.find((n) => n.type === 'Identifier' && imports[n.name] && (/\.routes\.js$/i.test(imports[n.name]) || /[\\/]routes[\\/]index\.js$/i.test(imports[n.name])));
      if (nested) scan(imports[nested.name], prefix + (mount === '/' ? '' : mount), common.concat(other.filter((n) => n !== nested).map((n) => text(source, n))), [...chain, file]);
      else common = common.concat(other.map((n) => text(source, n)));
      continue;
    }
    if (!methods.has(method)) continue;
    const paths = args[0]?.type === 'StringLiteral' ? [args[0].value] : args[0]?.type === 'ArrayExpression' ? args[0].elements.filter((n) => n?.type === 'StringLiteral').map((n) => n.value) : [];
    for (const sub of paths) {
    const route = (prefix + (sub === '/' ? '' : sub)) || '/';
    const handlers = args.slice(1).map((n) => text(source, n).replace(/\s+/g, ' '));
    const controllerNode = args.at(-1);
    let controller;
    if (controllerNode?.type === 'MemberExpression' && controllerNode.object?.type === 'Identifier') {
      const imported = imports[controllerNode.object.name];
      if (imported) controller = `${relative(imported)}:${controllerNode.property.name}`;
    }
    results.push({ method: method.toUpperCase(), path: route, middleware: [...common, ...handlers.slice(0, -1)], handler: handlers.at(-1), controller, source: `${relative(file)}:${call.loc.start.line}` });
    }
  }
}
scan(path.join(root, 'backend/src/routes/index.routes.js'), '');
results.sort((a, b) => a.path.localeCompare(b.path) || a.method.localeCompare(b.method));
const groups = {};
const leftovers = [];
for (const r of results) {
  const group = r.path.split('/')[1] || 'system';
  (groups[group] ||= []).push(r);
  const swaggerPath = r.path.replace(/:([A-Za-z0-9_]+)/g, '{$1}');
  if (!spec.paths?.[swaggerPath]?.[r.method.toLowerCase()]) leftovers.push(r);
}
const code = (data) => '```json\n' + JSON.stringify(data, null, 2) + '\n```\n';
let handlerAppendix = '# Backend handler excerpts\n\nThese are source snapshots for routes missing from the existing OpenAPI. They are not complete API contracts: validation, uploads, services and dynamic response fields can live elsewhere. Consult the route middleware and service before implementation.\n\n';
for (const [group, entries] of Object.entries(groups)) {
  let out = `# ${group.toUpperCase()} API reference\n\nBase path: /api/v1. This file is generated from active Express route declarations. Headers, response envelopes and interpretation are in README.md.\n\n`;
  for (const r of entries) {
    const key = r.path.replace(/:([A-Za-z0-9_]+)/g, '{$1}');
    const operation = spec.paths?.[key]?.[r.method.toLowerCase()];
    out += `## ${r.method} /api/v1${r.path}\n\n`;
    if (operation?.summary) out += `${operation.summary}\n\n`;
    if (operation?.description) out += `${operation.description}\n\n`;
    out += `- Route source: ${r.source}\n- Handler: ${r.controller || r.handler || 'Inline route handler'}\n- Applied middleware (in declaration order): ${r.middleware.length ? r.middleware.map((m) => '`' + m + '`').join(', ') : 'None declared in this router'}\n`;
    if (operation) {
      if (operation.security) out += `- OpenAPI security: \`${JSON.stringify(operation.security)}\`\n`;
      if (operation.parameters?.length) out += `\n**Parameters from existing OpenAPI**\n\n${code(operation.parameters)}`;
      if (operation.requestBody) out += `\n**Request body from existing OpenAPI**\n\n${code(operation.requestBody)}`;
      if (operation.responses) out += `\n**Responses from existing OpenAPI**\n\n${code(operation.responses)}`;
      else out += '\nResponse details are not defined in the existing OpenAPI; verify the handler before integrating.\n';
    } else {
      out += '\n**Documentation gap:** Existing OpenAPI has no matching operation. Request fields and exact success/error responses must be confirmed from the handler and validator shown above. Do not assume an empty request body.\n';
      const excerpt = controllerExcerpt(r.controller);
      if (excerpt) {
        out += '\nA source snapshot of the handler is included in `HANDLER-EXCERPTS.md`; the handler can delegate additional behavior to services.\n';
        handlerAppendix += `## ${r.method} /api/v1${r.path}\n\nSource: ${r.controller}\n\n\`\`\`js\n${excerpt}\n\`\`\`\n\n`;
      }
    }
    out += '\n';
  }
  fs.writeFileSync(path.join(__dirname, `${group.toUpperCase()}-ENDPOINTS.md`), out);
}
fs.writeFileSync(path.join(__dirname, 'route-inventory.json'), JSON.stringify(results, null, 2));
fs.writeFileSync(path.join(__dirname, 'HANDLER-EXCERPTS.md'), handlerAppendix);
fs.writeFileSync(path.join(__dirname, 'COVERAGE-GAPS.md'), `# OpenAPI coverage gaps\n\n${results.length} Express routes found; ${leftovers.length} have no matching method and path in the existing OpenAPI. This is a coverage check, not a guarantee that matched documentation is accurate.\n\n` + leftovers.map((r) => `- ${r.method} /api/v1${r.path} — ${r.source}`).join('\n') + '\n');
console.log(JSON.stringify({ routes: results.length, undocumented: leftovers.length, groups: Object.keys(groups) }));
