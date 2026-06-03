---@class svglayout.paginate
local M = {}

-- Localize globals for LuaJIT performance
local type, pairs, ipairs, tostring, tonumber = type, pairs, ipairs, tostring, tonumber
local setmetatable, getmetatable, require, assert = setmetatable, getmetatable, require, assert
local sformat, sbyte, sgsub, smatch, ssub, sgmatch = string.format, string.byte, string.gsub, string.match, string.sub, string.gmatch
local tconcat, tinsert, tsort = table.concat, table.insert, table.sort
local math_min, math_max, math_floor, math_ceil = math.min, math.max, math.floor, math.ceil

local layout = require("svglayout.layout")
local core = require("svglayout.core")

-- Cache module function references
local layout_layout = layout.layout
local layout_measure = layout.measure
local layout_layout_fixed = layout.layout_fixed
local core_gen_id = core.gen_id

---@class svglayout.PageNode @分页生成的页面节点
---@field type string @节点类型
---@field style table @样式（继承自根节点）
---@field children table[] @该页子节点
---@field _id string @页面 ID
---@field _render (fun(self:table, ctx:table):string)? @渲染方法

---测量子节点在分页中的实际高度
---跳过 flex/fill 声明（避免吞掉整页剩余空间）
---@param child table @子节点
---@param content_w number @内容区宽度
---@return number @占用高度
local function measure_child_height(child, content_w)
    local s = child.style or {}
    if type(s.height) == "number" then
        return s.height
    end
    if type(s.height) == "string" then
        if tonumber(s.height) then
            return tonumber(s.height) ---@type number
        end
    end
    local _, ih = layout_measure(child, content_w, nil)
    return ih
end

---将根节点沿 column 方向按指定页高分页
---仅纵向布局支持分页；非纵向布局直接返回单页
---自动识别三类节点：pre_fixed（每页顶部重复）、overflow（跨页内容）、post_fixed（每页底部重复）
---@param root table @根节点
---@param page_w number @页宽
---@param page_h number @页高
---@return table[] @每页一个根节点结构
function M.paginate(root, page_w, page_h)
    local style = root.style or {}
    if (style.direction or "column") ~= "column" then
        layout_layout(root, 0, 0, page_w, page_h)
        return { root }
    end

    local saved_h = style.height
    style.height = page_h
    layout_layout(root, 0, 0, page_w, page_h)
    style.height = saved_h

    local content_w = root._box.content_w
    local max_h = root._box.content_h
    local gap = style.gap or 0

    -- 创建单页节点
    local function make_page(children)
        return {
            type = root.type,
            style = root.style,
            children = children,
            _id = core_gen_id("page"),
            _render = root._render,
        }
    end

    -- 第一遍扫描：测量所有子节点高度
    local child_heights = {}
    local root_children = root.children
    local n_root = #root_children
    for i = 1, n_root do
        child_heights[i] = measure_child_height(root_children[i], content_w)
    end

    -- 识别首/末位"大节点"（高度超过页高的节点）
    local first_big, last_big
    for i = 1, n_root do
        local ch = child_heights[i]
        if ch > max_h then
            if not first_big then first_big = i end
            last_big = i
        end
    end

    -- 没有大节点：所有子节点一页装下
    if not first_big then
        return { make_page(root_children) }
    end

    -- 构建 pre_fixed：首个大节点之前，逐级检查能否装下
    local pre_fixed = {}
    local pre_total = 0
    for i = 1, first_big - 1 do
        local ch = child_heights[i]
        local need_gap = (#pre_fixed > 0) and gap or 0
        if pre_total + need_gap + ch <= max_h then
            tinsert(pre_fixed, root_children[i])
            pre_total = pre_total + need_gap + ch
        else
            first_big = i
            break
        end
    end

    -- 构建 overflow：从 first_big 到 last_big
    local overflow = {}
    for i = first_big, last_big do
        tinsert(overflow, root_children[i])
    end

    -- 构建 post_fixed：末位大节点之后
    local post_fixed = {}
    local post_total = 0
    for i = last_big + 1, n_root do
        local ch = child_heights[i]
        local need_gap = (#post_fixed > 0) and gap or 0
        tinsert(post_fixed, root_children[i])
        post_total = post_total + need_gap + ch
    end

    -- 计算溢出区域可用高度
    local pre_gap = (#pre_fixed > 0) and gap or 0
    local post_gap = (#post_fixed > 0) and gap or 0
    local overflow_avail = max_h - pre_total - post_total - pre_gap - post_gap

    -- 溢出区太小则将 post_fixed 退回 overflow
    if overflow_avail <= 0 and #post_fixed > 0 then
        for j = 1, #post_fixed do
            tinsert(overflow, post_fixed[j])
        end
        post_fixed = {}
        post_total = 0
        post_gap = 0
        overflow_avail = max_h - pre_total - pre_gap
    end

    if overflow_avail <= 0 then
        overflow_avail = math_max(max_h * 0.5, 1)
    end

    -- 分页处理 overflow 队列
    local pages = {}
    local current = {}
    local used = 0

    local function flush()
        if #current > 0 then
            local page_children = {}
            for j = 1, #pre_fixed do
                tinsert(page_children, pre_fixed[j])
            end
            for j = 1, #current do
                tinsert(page_children, current[j])
            end
            for j = 1, #post_fixed do
                tinsert(page_children, post_fixed[j])
            end
            pages[#pages + 1] = make_page(page_children)
            current = {}
            used = 0
        end
    end

    local queue = {}
    for j = 1, #overflow do
        queue[#queue + 1] = overflow[j]
    end

    local i = 1
    while i <= #queue do
        local child = queue[i]
        local need_gap = (#current > 0) and gap or 0
        local ch = measure_child_height(child, content_w)

        if used + need_gap + ch <= overflow_avail then
            -- 能装下：加入当前页
            current[#current + 1] = child
            used = used + need_gap + ch
            i = i + 1
        elseif child._splittable and child._split then
            -- 可拆分（如 TextBlock）：拆开跨页
            local avail = overflow_avail - used - need_gap
            if avail <= 0 then
                flush()
            else
                layout_layout_fixed(child, 0, 0, content_w, avail)
                local first, rest = child:_split(avail)
                if first then
                    current[#current + 1] = first
                end
                flush()
                if rest then
                    queue[i] = rest
                else
                    i = i + 1
                end
            end
        else
            -- 不可拆分且放不下：独占一页或换页
            if #current == 0 then
                current[#current + 1] = child
                flush()
                i = i + 1
            else
                flush()
            end
        end
    end
    flush()

    -- 对每页重新布局
    for j = 1, #pages do
        local pg = pages[j]
        local s = pg.style
        local saved_h = s and s.height
        if s then s.height = page_h end
        layout_layout(pg, 0, 0, page_w, page_h)
        if s then s.height = saved_h end
    end

    return pages
end

return M
