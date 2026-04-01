require "object"

---@class Player 玩家
---@field name string 玩家名字
Player = Object:extend()

function Player:new(name, is_ai)
    self.name = name
    self.is_ai = is_ai
    self.hand = {}
end

function Player:dealBottom()
    print(self.name .. "的手牌：")
    for _, card in ipairs(self.hand) do
        io.write(tostring(card) .. " ")
    end
    while true do
        print("")
        print("请选择扣牌(Q放弃):")
        local cardIndex = io.read()
        if cardIndex == "Q" then
            break
        end
        -- 解析输入的牌索引，支持输入多个牌索引，例如 "1 3 5"
        local cardIndexs = {}
        for index in string.gmatch(cardIndex, "%d+") do
            table.insert(cardIndexs, tonumber(index))
        end
        local selectedCards = {}
        for _, index in ipairs(cardIndexs) do
            if index >= 1 and index <= #self.hand then
                table.insert(selectedCards, self.hand[index])
            end
        end
        table.sort(selectedCards, Card.compare)
        -- 验证牌是否合法: 同色王+一对/两连对 或者 无王+三对
        print("你选择了：")
        for _, card in ipairs(selectedCards) do
            io.write(tostring(card) .. " ")
        end
        print()
    end
    print()
end
