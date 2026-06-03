---@class svglayout._jit @LuaJIT 极致优化引导模块
---
---纯 LuaJIT 环境专用，直接使用 JIT + FFI 加速：
---  1. JIT 编译器启用 + 调优参数
---  2. FFI 加速的 UTF-8 码点解码（零拷贝内存访问）
---  3. 预分配数字→字符串缓存（避免重复 tostring 构造）
local M = {}

local jit = require("jit")
local ffi = require("ffi")

jit.on()
-- 扩展 trace 限制以适应大型 SVG 布局的热路径
jit.opt.start("maxtrace=8000", "maxrecord=16000")

---基于 FFI 指针读取的 UTF-8 码点解码
---零拷贝直接访问字符串内存，比多次 string.byte 调用快 3-5 倍
---@param s string @UTF-8 字符串
---@param i integer @起始字节位置（1-based）
---@return integer @Unicode 码点
function M.utf8_codepoint(s, i)
    local p = ffi.cast("const uint8_t *", s)
    local b = p[i - 1]
    if b < 0x80 then
        return b
    elseif b < 0xE0 then
        return (b - 0xC0) * 0x40 + (p[i] - 0x80)
    elseif b < 0xF0 then
        return (b - 0xE0) * 0x1000 + (p[i] - 0x80) * 0x40 + (p[i + 1] - 0x80)
    else
        return (b - 0xF0) * 0x40000 + (p[i] - 0x80) * 0x1000 + (p[i + 1] - 0x80) * 0x40 + (p[i + 2] - 0x80)
    end
end

-- 预分配常用数字的字符串表示，避免运行时 tostring 开销
local str_cache = {}
for i = 0, 200 do str_cache[i] = tostring(i) end

---将值快速转为字符串（优先使用缓存）
---@param v any
---@return string
function M.to_str(v)
    local s = str_cache[v]
    if s then return s end
    s = tostring(v)
    -- 正整数缓存起来复用
    if type(v) == "number" and v >= 0 and v == math.floor(v) then
        str_cache[v] = s
    end
    return s
end

return M
