require "object"

---@class Player 玩家
---@field name string 玩家名字
Player = Object:extend()

function Player:new(name, is_ai)
    self.name = name
    self.is_ai = is_ai
    self.hand = {}
end