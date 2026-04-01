require "object"
require "card"
require "player"

---@class Game: Object 游戏
---@field players Player[] 玩家列表
---@field deck Deck 牌堆
Game = Object:extend()

--- 等级表，如果前三个，输掉直接掉到1级
Game.LEVELS = { 5, 10, 13, 2, 3, 4, 6, 7, 8, 9, 10, 11, 12, 13, 1 }

Game.STATUSES = {
    -- 发牌
    DEALING = 0,
    -- 等待扣牌
    WAITING_DEAL_BOTTOM = 1,
}

function Game:new()
    self.players = {
        Player("玩家1", false),
        Player("玩家2", false),
        Player("玩家3", false),
        Player("玩家4", false),
    }
    self.deck = Deck(2)    -- 两副牌

    self.currentDealer = 1 -- 默认先打1、3玩家
    self.level13 = 1
    self.level25 = 1
    self.status = Game.STATUSES.DEALING
end

function Game:deal()
    self.deck:shuffle()
    local hands, bottomCards = self.deck:deal(4, 8)
    self.bottomCards = bottomCards
    -- 第一组先给庄家
    for i, hand in ipairs(hands) do
        local playerIndex = (self.currentDealer + i - 2) % 4 + 1
        table.sort(hand, Card.compare)
        self.players[playerIndex].hand = hand
    end
    self.status = Game.STATUSES.WAITING_DEAL_BOTTOM
end

--- 游戏循环
function Game:loop()
    while true do
        if self.status == Game.STATUSES.DEALING then
            self:deal()
        end
        if self.status == Game.STATUSES.WAITING_DEAL_BOTTOM then
            -- 庄家先说话
            for i = 1, #self.players do
                local playerIndex = (self.currentDealer + i - 2) % 4 + 1
                local player = self.players[playerIndex]
                player:dealBottom()
            end
        end
        -- 等待输入
        local str = io.read()
        print(str)
    end
end
