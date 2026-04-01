require "object"
require "card"
require "player"

---@class Game: Object 游戏
---@field players Player[] 玩家列表
Game = Object:extend()

--- 等级表，如果前三个，输掉直接掉到1级
Game.LEVELS = { 5, 10, 13, 2, 3, 4, 6, 7, 8, 9, 10, 11, 12, 13, 1 }


function Game:new()
    self.players = {
        Player("玩家1", false),
        Player("玩家2", false),
        Player("玩家3", false),
        Player("玩家4", false),
    }
    self.deck = Deck(2)     -- 两副牌

    self.currentDealer = 13 -- 默认先打1、3玩家
    self.level13 = 1
    self.level25 = 1
    self.hands, self.bottomCards = self.deck:deal(4, 8)
end

--- 游戏循环
function Game:loop()
    while true do
        print("=================================================================")
        local currentPlayer = self.currentDealer == 13 and 1 or 2
        print(string.format("当前庄家: %s, 牌面等级: %d, 牌数等级: %d", self.players[currentPlayer].name, self.level13, self.level25))
        local hand = self.hands[currentPlayer]
        table.sort(hand, Card.compare)
        print("当前玩家手牌:")
        for i, card in ipairs(hand) do
            print(string.format("%d: %s", i, tostring(card)))
        end
        print("底牌:")
        for i, card in ipairs(self.bottomCards) do
            print(string.format("%d: %s", i, tostring(card)))
        end
        -- 等待输入
        local str = io.read()
        print(str)
    end
end

