-- [[ 升级 (Sheng Ji) - 核心引擎版 ]] --
local math = require("math")
math.randomseed(os.time())

-- --- ANSI 颜色配置 ---
local colors = {
    reset = "\27[0m",
    red = "\27[31m",
    yellow = "\27[33m",
    cyan = "\27[36m",
    bg_green = "\27[42;30m"
}

-- --- 常量定义 ---
local SUITS = {"♠", "♥", "♣", "♦"} -- 1:Spade, 2:Heart, 3:Club, 4:Diamond
local RANKS = {"2", "3", "4", "5", "6", "7", "8", "9", "10", "J", "Q", "K", "A"}
local POINT_MAP = {["5"] = 5, ["10"] = 10, ["K"] = 10}

-- --- 游戏全局配置 ---
local Game = {
    trump_suit = "♥", -- 当前主花色
    trump_rank = "2", -- 当前打几 (等级)
    deck = {},
    players = {},
    bottom_cards = {},
    collected_points = 0,
    current_dealer = 1 -- 庄家索引
}

-- --- 卡牌对象与逻辑 ---
local function create_card(suit, rank, is_joker)
    local card = { suit = suit, rank = rank, is_joker = is_joker }
    
    -- 计算绝对权重 (用于比大小)
    function card:get_power(lead_suit)
        if self.rank == "Big" then return 100 end
        if self.rank == "Small" then return 99 end
        
        local p = 0
        if self.rank == Game.trump_rank then p = 80 end -- 级牌
        if self.suit == Game.trump_suit then p = p + 40 end -- 主牌
        
        -- 基础分数：查找RANK索引
        local r_idx = 0
        for i, r in ipairs(RANKS) do if r == self.rank then r_idx = i break end end
        p = p + r_idx
        
        -- 如果不是主牌也不是首领花色，权重极低
        if self.suit ~= Game.trump_suit and self.suit ~= lead_suit and p < 80 then
            p = p - 100 
        end
        return p
    end

    function card:display()
        local icon = self.suit .. self.rank
        if self.is_joker then icon = "Joker:" .. self.rank end
        local fmt = (self.suit == "♥" or self.suit == "♦") and colors.red or colors.cyan
        return fmt .. icon .. colors.reset
    end

    return card
end

-- --- 初始化牌堆 (2副牌) ---
function Game:init_deck()
    self.deck = {}
    for i = 1, 2 do
        for _, s in ipairs(SUITS) do
            for _, r in ipairs(RANKS) do table.insert(self.deck, create_card(s, r, false)) end
        end
        table.insert(self.deck, create_card("Non", "Small", true))
        table.insert(self.deck, create_card("Non", "Big", true))
    end
end

-- --- 玩家 AI 逻辑 ---
local Player = {}
function Player:new(name, is_ai)
    local obj = { name = name, is_ai = is_ai, hand = {}, points = 0 }
    setmetatable(obj, { __index = self })
    return obj
end

function Player:sort_hand()
    table.sort(self.hand, function(a, b)
        local pa = a:get_power(Game.trump_suit)
        local pb = b:get_power(Game.trump_suit)
        if a.suit ~= b.suit then return a.suit < b.suit end
        return pa > pb
    end)
end

-- 检查手中是否有特定花色
function Player:has_suit(suit)
    local count = 0
    for _, c in ipairs(self.hand) do
        -- 注意：在升级中，主级牌和Joker都属于主花色
        local is_trump = (c.suit == Game.trump_suit or c.rank == Game.trump_rank or c.is_joker)
        local target_is_trump = (suit == Game.trump_suit)
        
        if target_is_trump then
            if is_trump then count = count + 1 end
        else
            if c.suit == suit and not is_trump and c.rank ~= Game.trump_rank then
                count = count + 1
            end
        end
    end
    return count > 0
end

-- AI 出牌：必须符合跟牌规则
function Player:think_play(lead_suit)
    local choice_idx = 1
    if lead_suit then
        -- 尝试寻找同花色
        for i, c in ipairs(self.hand) do
            -- 这里简化逻辑：如果是首领花色就出一张最小的
            if c.suit == lead_suit then choice_idx = i break end
        end
    end
    return table.remove(self.hand, choice_idx)
end

-- --- 核心流程 ---

function Game:run_round()
    self:init_deck()
    -- 洗牌
    for i = #self.deck, 2, -1 do
        local j = math.random(i)
        self.deck[i], self.deck[j] = self.deck[j], self.deck[i]
    end

    -- 发牌 (每人25张，留8张底牌)
    for i = 1, 100 do
        local p_idx = (i - 1) % 4 + 1
        table.insert(self.players[p_idx].hand, self.deck[i])
    end
    for i = 101, 108 do table.insert(self.bottom_cards, self.deck[i]) end
    
    for _, p in ipairs(self.players) do p:sort_hand() end

    local current_turn_starter = self.current_dealer
    
    -- 开始25轮出牌
    for round = 1, 25 do
        -- 清理终端
        os.execute("clear")
        print(colors.bg_green .. "当前主花色: " .. Game.trump_suit .. " 级牌: " .. Game.trump_rank .. colors.reset)
        print(string.format("\n%s--- 第 %d 轮 (当前得分: %d) ---%s", colors.bg_green, round, self.collected_points, colors.reset))
        local trick = {}
        local lead_suit = nil
        
        for i = 0, 3 do
            local p_idx = (current_turn_starter + i - 1) % 4 + 1
            local p = self.players[p_idx]
            local card
            
            if p.is_ai then
                card = p:think_play(lead_suit)
                print(p.name .. " 出了: " .. card:display())
            else
                -- 玩家交互
                for i, c in ipairs(p.hand) do io.write(i .. ":" .. c:display() .. " ") end
                io.write("\n轮到你了，请选择编号: ")
                local idx = tonumber(io.read()) or 1
                card = table.remove(p.hand, idx)
            end
            
            if i == 0 then lead_suit = card.suit end
            table.insert(trick, {card = card, p_idx = p_idx})
        end

        -- 判定谁最大
        local winner_node = trick[1]
        for j = 2, 4 do
            if trick[j].card:get_power(lead_suit) > winner_node.card:get_power(lead_suit) then
                winner_node = trick[j]
            end
        end

        -- 计算这轮分数
        local round_pts = 0
        for _, node in ipairs(trick) do
            round_pts = round_pts + (POINT_MAP[node.card.rank] or 0)
        end
        
        -- 如果是抓分方(2, 4号)获胜，加分
        if winner_node.p_idx == 2 or winner_node.p_idx == 4 then
            self.collected_points = self.collected_points + round_pts
        end

        print(colors.yellow .. self.players[winner_node.p_idx].name .. " 赢得了本轮！得分: " .. round_pts .. colors.reset)
        current_turn_starter = winner_node.p_idx
    end
    
    print("\n游戏结束！最终得分: " .. self.collected_points)
end

-- --- 启动 ---
Game.players = {
    Player:new("你(玩家)", false),
    Player:new("AI_东", true),
    Player:new("AI_北(队友)", true),
    Player:new("AI_西", true)
}

Game:run_round()