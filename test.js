// node test.js
const fs = require("fs"), assert = require("assert")
const source = fs.readFileSync(__dirname + "/MenuModel.js", "utf8")
const buttonList = eval("(" + source.slice(source.indexOf("function buttonList")) + ")")
const ids = ["apps", "emoji", "settings"]
assert.deepStrictEqual(buttonList([], ids).map(b => b.on), [true, false, true])
assert.deepStrictEqual(
  buttonList([{ id: "emoji" }, { id: "nope" }, { id: "emoji" }, null, { id: "apps", on: false }], ids),
  [{ id: "emoji", on: true }, { id: "apps", on: false }, { id: "settings", on: true }])
console.log("ok")
