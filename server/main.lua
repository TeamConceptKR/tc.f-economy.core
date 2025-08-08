local function log(level,msg) if economy_cfg.debug then print(('[ECON:%s] %s'):format(level,msg)) end end

CreateThread(function()
  MySQL.query([[CREATE TABLE IF NOT EXISTS economy_accounts (
    id INT AUTO_INCREMENT PRIMARY KEY,
    unique_id VARCHAR(16) NOT NULL UNIQUE,
    cash INT NOT NULL DEFAULT 0,
    bank INT NOT NULL DEFAULT 0,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP
  )]])
end)

local function ensure_account(uid)
  MySQL.prepare('INSERT IGNORE INTO economy_accounts (unique_id,cash,bank) VALUES (?,?,?)',{uid,economy_cfg.default_cash,economy_cfg.default_bank})
end

local function get_account(uid)
  local r = MySQL.query.await('SELECT cash,bank FROM economy_accounts WHERE unique_id=?',{uid})
  if r and r[1] then return r[1] end
  return { cash=0, bank=0 }
end

local function set_account(uid, data)
  MySQL.prepare('UPDATE economy_accounts SET cash=?, bank=? WHERE unique_id=?',{data.cash,data.bank,uid})
end

AddEventHandler('bdsc:sv:player_loaded', function(player)
  if not player or not player.meta then return end
  ensure_account(player.meta.unique_id)
end)

-- Exports
exports('get_cash', function(src)
  local player = bdsc and bdsc.get_player and bdsc.get_player(src); if not player then return 0 end
  local acc = get_account(player.meta.unique_id)
  return acc.cash
end)

exports('add_cash', function(src, amount)
  local player = bdsc and bdsc.get_player and bdsc.get_player(src); if not player then return false end
  local uid = player.meta.unique_id
  local acc = get_account(uid)
  acc.cash = acc.cash + amount
  set_account(uid, acc)
  return true
end)
