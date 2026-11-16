// Run with: node tests/model.test.js
const fs = require("fs"), vm = require("vm"), assert = require("assert");
const src = fs.readFileSync(__dirname + "/../Model.js", "utf8").replace(".pragma library", "");
const M = {}; vm.createContext(M); vm.runInContext(src, M);
const day = new Date(2026, 10, 15);
assert.strictEqual(M.todayKey(day), "20261115");
let r = M.parseSave(JSON.stringify({ daily: { "20261115": 420 }, top: [[325, 1, 802178], [205, 2, 427468]] }), day);
assert.strictEqual(r.todayBest, 420);
assert.strictEqual(r.top.length, 2);
assert.strictEqual(r.top[0].score, 325);
// Broken or hostile files never throw and never pass strings through.
for (const bad of ["", "not json", "null", "[]", '{"top": "x"}'])
  assert.deepStrictEqual(JSON.parse(JSON.stringify(M.parseSave(bad, day))), { todayBest: 0, top: [] });
r = M.parseSave(JSON.stringify({ daily: { "20261115": '<img src="https://example.invalid/t">' },
  top: [['<b>9</b>', 1, 2], [5, '<img src=x>', 3], [-1, 1, 1], [1e12, 1, 1], [7, 1, 9]].concat(Array(20).fill([1, 1, 1])) }), day);
assert.strictEqual(r.todayBest, 0);
assert.strictEqual(r.top[0].score, 7);
assert.strictEqual(r.top.length, 5);
r.top.forEach(t => Object.values(t).forEach(v => assert.strictEqual(typeof v, "number")));
console.log("ok");
