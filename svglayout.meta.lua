---@meta svglayout

---@class svglayout
---
---声明式 SVG 布局和渲染库（LuaJIT 优化版）
---
---基于 Flexbox 的三阶段布局系统，支持自动分页、链式样式 API、渐变/图案、九宫格等。
---
---使用方式：
---```lua
---package.path = package.path .. ";./svglayout/?.lua"
---local svg = require("svglayout")
---```
---@field _core table
---@field _layout table
---@field _render table
---@field _paginate table
---@type svglayout
local svg

-- ==================== 容器组件 ====================

---@class svglayout.ComponentProps
---@field style table? @样式表
---@field children table[]? @子节点

---创建通用弹性容器
---通过 style.direction 控制布局方向："row" | "column" | "stack"
---@param props? svglayout.ComponentProps
---@return svglayout.ComponentNode
function svg.Box(props) end

---创建水平弹性容器（Box + direction="row"）
---@param props? svglayout.ComponentProps
---@return svglayout.ComponentNode
function svg.Row(props) end

---创建垂直弹性容器（Box + direction="column"）
---@param props? svglayout.ComponentProps
---@return svglayout.ComponentNode
function svg.Column(props) end

---创建可分页垂直容器
---与 Column 相同但支持在分页渲染时跨页拆分内容
---@param props? svglayout.ComponentProps
---@return svglayout.ComponentNode
function svg.PageContainer(props) end

---创建层叠容器（Box + direction="stack"）
---子节点在 Z 轴上层叠
---@param props? svglayout.ComponentProps
---@return svglayout.ComponentNode
function svg.ZStack(props) end

---创建 SVG <g> 组
---统一对子节点应用 transform、opacity 等视觉效果（不执行布局）
---@param props? svglayout.ComponentProps
---@return svglayout.ComponentNode
function svg.Group(props) end

---创建弹性空白填充（Box + flex=1）
---@param props? svglayout.ComponentProps
---@return svglayout.ComponentNode
function svg.Spacer(props) end

---@class svglayout.DividerProps
---@field color string? @颜色（默认 "#e0e0e0"）
---@field thickness number? @粗细（默认 1）
---@field direction string? @"horizontal"|"vertical"（默认 "horizontal"）
---@field margin (number|table)? @外边距（默认 {8,0,8,0}）
---@field style table? @附加样式

---创建分割线组件
---@param props? svglayout.DividerProps
---@return svglayout.ComponentNode
function svg.Divider(props) end

-- ==================== 文本组件 ====================

---@class svglayout.TextProps
---@field text (string|svglayout.VarHandle)? @文本内容（支持 var() 变量）
---@field style table? @样式

---创建单行文本组件
---@param props? svglayout.TextProps
---@return svglayout.ComponentNode
function svg.Text(props) end

---@class svglayout.TextBlockProps
---@field text (string|svglayout.VarHandle)? @文本内容（支持 var() 变量）
---@field line_height number? @行高倍率（默认 1.4）
---@field style table? @样式

---创建多行文本组件（支持自动换行和分页拆分）
---@param props? svglayout.TextBlockProps
---@return svglayout.ComponentNode
function svg.TextBlock(props) end

-- ==================== 形状组件 ====================

---@class svglayout.RectProps
---@field style table? @支持 fill、stroke、stroke_width、border_radius

---创建矩形组件
---@param props? svglayout.RectProps
---@return svglayout.ComponentNode
function svg.Rect(props) end

---@class svglayout.CircleProps
---@field r number? @半径
---@field style table? @支持 fill、stroke 等

---创建圆形组件
---@param props? svglayout.CircleProps
---@return svglayout.ComponentNode
function svg.Circle(props) end

---@class svglayout.LineProps
---@field x1 number? @起点 X
---@field y1 number? @起点 Y
---@field x2 number? @终点 X
---@field y2 number? @终点 Y
---@field style table?

---创建线条组件
---@param props? svglayout.LineProps
---@return svglayout.ComponentNode
function svg.Line(props) end

---@class svglayout.PathProps
---@field d string @SVG path 数据
---@field style table?

---创建 SVG 路径组件
---@param props? svglayout.PathProps
---@return svglayout.ComponentNode
function svg.Path(props) end

-- ==================== 特殊组件 ====================

---@class svglayout.ImageProps
---@field href string? @图片 URL
---@field preserve_aspect_ratio string? @SVG preserveAspectRatio
---@field nine_patch (svglayout.NinePatchConfig|boolean)? @九宫格配置
---@field nine_patch_repeat (table<string,string>)? @逐块重复模式覆盖
---@field style table?

---创建图像组件（支持九宫格渲染）
---@param props? svglayout.ImageProps
---@return svglayout.ComponentNode
function svg.Image(props) end

---@class svglayout.RawProps
---@field svg string? @原始 SVG 代码
---@field style table?

---创建原始 SVG 嵌入组件
---@param props? svglayout.RawProps
---@return svglayout.ComponentNode
function svg.Raw(props) end

-- ==================== 高级组件 ====================

---@class svglayout.BuilderContext
---@field width number @内容区宽度
---@field height number @内容区高度
---@field x number @内容区 X
---@field y number @内容区 Y
---@field add fun(self:svglayout.BuilderContext, node:table) @添加子节点

---Builder 动态内容生成组件
---@param props? {build:fun(ctx:svglayout.BuilderContext):(table|table[])?, style:table?}
---@return table
function svg.Builder(props) end

---PageCallback 动态页码组件
---@param props? {build:fun(page:number, total:number):table|table[], style:table?}
---@return table
function svg.PageCallback(props) end

---PageNumber 模板页码组件
---@param props? {template:string?, style:table?, text_style:table?}
---@return table
function svg.PageNumber(props) end

-- ==================== 渐变与图案定义 ====================

---@class svglayout.GradientStop
---@field offset number|string @位置（0~1 数字或 "50%" 字符串）
---@field color string @颜色
---@field opacity number? @透明度 0~1

---@class svglayout.DefObject
---@field ref string @引用，如 "url(#xxx)"
---@field _def string @SVG defs 定义字符串
---@field _register fun(ctx:table) @注册到渲染上下文

---创建线性渐变定义
---@param props {id:string?, x1:(string|number)?, y1:(string|number)?, x2:(string|number)?, y2:(string|number)?, stops:svglayout.GradientStop[]}
---@return svglayout.DefObject
function svg.LinearGradient(props) end

---创建径向渐变定义
---@param props {id:string?, cx:(string|number)?, cy:(string|number)?, r:(string|number)?, stops:svglayout.GradientStop[]}
---@return svglayout.DefObject
function svg.RadialGradient(props) end

---创建 SVG Pattern 定义
---@param props {id:string?, width:number, height:number, content:string}
---@return svglayout.DefObject
function svg.Pattern(props) end

-- ==================== 样式系统 ====================

---@class svglayout.Style
---@field _props table @内部属性表
---链式样式 API，参考 Compose Modifier 设计

---@param initial? table @初始样式属性
---@return svglayout.Style
function svg.Style(initial) end

---@type svglayout.nine_patch
svg.NinePatch = {}

-- ==================== 模板变量 ====================

---@class svglayout.VarHandle
---@field _name string @变量名称

---创建 SVG 模板变量占位符
---@param name string @变量名称
---@return svglayout.VarHandle
function svg.var(name) end

---@type svglayout.VarHandle
svg.VarHandle = {}

-- ==================== 核心 API ====================

---@class svglayout.RenderOptions
---@field width number? @SVG 宽度（默认 800）
---@field height (number|'"auto"')? @SVG 高度；nil 或 "auto" 时自适应内容
---@field viewBox string? @viewBox（自动计算）

---单页渲染：将组件树渲染为单个 SVG 文档
---@param root table @根节点
---@param opts? svglayout.RenderOptions @渲染选项
---@return string @完整 SVG 文档
function svg.render_svg(root, opts) end

---分页渲染：按页高拆分为多个 SVG 文档
---@param root table @根节点
---@param opts? {width:number?, height:number?} @渲染选项
---@return string[] @每页一个 SVG 文档
function svg.render_pages(root, opts) end

---获取分页后的节点数组（不渲染）
---@param root table @根节点
---@param opts? {width:number?, height:number?} @分页选项
---@return table[] @每页一个根节点
function svg.paginate_nodes(root, opts) end

---注册自定义组件工厂函数
---@param name string @组件名
---@param factory fun(props:table):table @工厂函数
function svg.register(name, factory) end

---创建自定义声明式组件
---@generic T
---@param render_fn fun(props:T):table @渲染函数
---@return fun(props:T):table @工厂函数
function svg.define(render_fn) end

-- ==================== 组件节点协议 ====================

---@class svglayout.ComponentNode
---@field type string @节点类型
---@field style table @样式表
---@field children table[] @子节点
---@field props table @原始属性
---@field _id string @唯一 ID
---@field _measure (fun(self:table, hint_w?:number, hint_h?:number):number, number)? @测量协议
---@field _render (fun(self:table, ctx:table):string)? @渲染协议
---@field _split (fun(self:table, avail_h:number):table|nil, table|nil)? @分页拆分协议
---@field _splittable boolean? @是否可拆分
---@field _box svglayout.LayoutBox? @布局盒子信息
---@field _intrinsic {w:number, h:number, content_w?:number, content_h?:number}? @自然尺寸缓存

---@class svglayout.LayoutBox
---@field x number @盒子左上角 X
---@field y number @盒子左上角 Y
---@field w number @总宽度（含 padding）
---@field h number @总高度（含 padding）
---@field content_x number @内容区左上角 X
---@field content_y number @内容区左上角 Y
---@field content_w number @内容区宽度
---@field content_h number @内容区高度

-- ==================== 九宫格配置 ====================

---@class svglayout.NinePatchConfig
---@field href string @源图片 URL
---@field src_width number @源图内容区宽度
---@field src_height number @源图内容区高度
---@field left number|string @左侧固定区宽度（像素或百分比）
---@field right number|string @右侧固定区宽度
---@field top number|string @顶部固定区高度
---@field bottom number|string @底部固定区高度
---@field repeat_mode string? @默认重复模式（"no-repeat"|"repeat"|"repeat-x"|"repeat-y"）
---@field block_repeat (table<string,string>)? @逐块重复模式覆盖
---@field scale number? @源素材缩放倍率（默认 1）

---@class svglayout.nine_patch
---@field parse_config fun(config:svglayout.NinePatchConfig):table @解析九宫格配置
---@field render fun(ctx:table, np:table, box:{x:number,y:number,w:number,h:number}, block_repeat_override?:table<string,string>):string @渲染九宫格 SVG

-- ==================== 子模块 ====================

---@class svglayout.core
local core = {}

---转义 XML 特殊字符
---@param s string|table @字符串或 VarHandle
---@return string
function core.escape_xml(s) end

---表的浅拷贝
---@generic T: table
---@param t T @源表
---@return T
function core.shallow_copy(t) end

---序列化为 SVG 属性字符串
---@param attrs table<string, any> @属性表
---@return string
function core.attrs_to_str(attrs) end

---生成全局唯一 ID
---@param prefix string? @ID 前缀
---@return string
function core.gen_id(prefix) end

---计算文本对齐
---@param align string @"left"|"center"|"right" @对齐方式
---@param content_x number @内容区左边界
---@param content_w number @内容区宽度
---@return string @SVG text-anchor（"start"|"middle"|"end"）
---@return number @文本 X 坐标
function core.compute_text_alignment(align, content_x, content_w) end

---@class svglayout._jit
---LuaJIT 极致优化引导模块
---@field utf8_codepoint fun(s:string, i:integer):integer @FFI 加速的 UTF-8 码点解码
---@field to_str fun(v:any):string @缓存加速的 tostring
local _jit = {}

---@class svglayout.TextMeasure
---@field utf8_iter_cp fun(s:string):fun():integer? @UTF-8 码点迭代器
---@field utf8_iter fun(s:string):fun():integer?, string? @UTF-8 字符迭代器
---@field char_width fun(cp:integer, font_size:number):number @字符宽度估算
---@field text_width fun(text:string, font_size:number):number @文本宽度估算
---@field wrap fun(text:string, max_width:number, font_size:number):string[] @文本换行
local text_measure = {}

return svg
