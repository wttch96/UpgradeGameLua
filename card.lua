require "object"

-- 花色
SUITS = {"♠" , "♥",  "♣", "♦"}
-- 牌面
RANKS = { "2", "3", "4", "5", "6", "7", "8", "9", "10", "J", "Q", "K", "A" }

---@class Card 牌
---@field value number 牌的数值
---@field suit integer 牌的花色
---@field rank integer 牌的牌面
---@field isJoker boolean 是否是王牌
Card = Object:extend()

function Card:new(value)
    self.value = value
    if value > 53 then
        value = value % 54
    end
    if value == 53 then
        self.isJoker = true
        self.rank = 15
    elseif value == 52 then
        self.isJoker = true
        self.rank = 14
    else
        self.isJoker = false
        self.suit = math.floor(value / 13) + 1
        self.rank = value % 13 + 1
    end
end

---转换为字符串
function Card:__tostring()
    -- 如果是红色牌要加颜色，如果是黑色牌要加颜色
    if self.isJoker then
        -- 红底白字 
        return self.rank == 14 and "小王" or "\27[41;37m大王\27[0m"
    else
        return string.format("\27[41;37m%s%s\27[0m", SUITS[self.suit], RANKS[self.rank])
    end
end

function Card:__eq(other)
    return self.suit == other.suit and self.rank == other.rank and self.isJoker == other.isJoker
end

function Card.compare(c1, c2)
    if c1.isJoker and c2.isJoker then
        return c1.rank - c2.rank > 0
    elseif c1.isJoker then
        return true
    elseif c2.isJoker then
        return false
    else
        if c1.suit == c2.suit then
            return c1.rank - c2.rank > 0
        else
            return c1.suit - c2.suit < 0
        end
    end
end


---@class Deck 牌堆
Deck =  Object:extend()

function Deck:new(deckCount)
    self.cards = {}
    for i = 0, deckCount * 54 - 1 do
        table.insert(self.cards, Card(i))
    end
end

function Deck:shuffle()
    for i = #self.cards, 2, -1 do
        local j = math.random(1, i)
        self.cards[i], self.cards[j] = self.cards[j], self.cards[i]
    end
end

function Deck:deal(numPlayers, bottomCards)
    local hands = {}
    for i = 1, numPlayers do
        hands[i] = {}
    end
    for i = 1, #self.cards - bottomCards do
        table.insert(hands[(i - 1) % numPlayers + 1], self.cards[i])
    end
    local bottom = {}
    for i = #self.cards - bottomCards + 1, #self.cards do
        table.insert(bottom, self.cards[i])
    end
    return hands, bottom
end