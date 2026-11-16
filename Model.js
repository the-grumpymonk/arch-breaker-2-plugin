.pragma library

// Reads the game's save file (~/.local/share/arch-breaker-2/save.json).
// The file is treated as untrusted: only whole, non-negative numbers are kept,
// the list is capped, and anything malformed falls back to "no scores".

var MAX_TOP = 5
var MAX_VALUE = 999999999

function cleanInt(value) {
  if (typeof value !== "number" || !isFinite(value)) return -1
  var n = Math.floor(value)
  if (n < 0 || n > MAX_VALUE) return -1
  return n
}

function todayKey(date) {
  var d = date || new Date()
  var m = d.getMonth() + 1
  var day = d.getDate()
  return String(d.getFullYear()) + (m < 10 ? "0" : "") + m + (day < 10 ? "0" : "") + day
}

function parseSave(text, date) {
  var result = { todayBest: 0, top: [] }
  var data
  try {
    data = JSON.parse(String(text || ""))
  } catch (e) {
    return result
  }
  if (!data || typeof data !== "object") return result

  var daily = data.daily
  if (daily && typeof daily === "object" && !Array.isArray(daily)) {
    var best = cleanInt(daily[todayKey(date)])
    if (best > 0) result.todayBest = best
  }

  var top = Array.isArray(data.top) ? data.top : []
  for (var i = 0; i < top.length && result.top.length < MAX_TOP; i++) {
    var row = top[i]
    if (!Array.isArray(row) || row.length < 3) continue
    var score = cleanInt(row[0])
    var level = cleanInt(row[1])
    var seed = cleanInt(row[2])
    if (score < 0 || level < 0 || seed < 0) continue
    result.top.push({ score: score, level: level, seed: seed })
  }
  return result
}
