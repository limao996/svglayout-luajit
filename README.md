[![中文文档](https://img.shields.io/badge/Lang-中文-red.svg)](README.md) [![English](https://img.shields.io/badge/Lang-English-blue.svg)](README_EN.md)

# Lua SVG 布局库 — LuaJIT 优化版

![LuaJIT](https://img.shields.io/badge/LuaJIT-2.1-blue.svg)
![License](https://img.shields.io/badge/License-MIT-green.svg)
![Dependencies](https://img.shields.io/badge/Dependencies-0-brightgreen.svg)
![Components](https://img.shields.io/badge/Components-16-orange.svg)
![Speed](https://img.shields.io/badge/Speed-2%E2%80%935x_Lua_5.4-brightgreen)

纯 LuaJIT 实现的声明式 SVG 布局和渲染库，**零外部依赖**。
从 Lua 5.4 移植而来，经 LuaJIT + FFI 极致优化，性能为原版的 **2~5 倍**。

提供 Flexbox 风格的布局系统、丰富的内置组件、自动分页能力和 Compose 风格的链式样式 API。

---

## 特性一览

| 分类 | 能力 |
|---|---|
| **布局引擎** | Flexbox 风格三阶段（测量/分配/布局）；支持 `row`、`column`、`stack` 三种方向；完整 `justify`/`align`/`flex`/`gap`/`fill` |
| **内置组件** | 16 个组件：Box、Text、TextBlock、Rect、Circle、Line、Path、Row、Column、PageContainer、ZStack、Spacer、Divider、Group、Image、Raw |
| **链式样式 API** | Compose Modifier 风格的 `svg.Style()`，30+ 可链式调用方法，支持 `merge`/`apply_to`/`to_table` |
| **自动分页** | 多页渲染，自动识别 `pre_fixed`（页眉）、`overflow`（正文）、`post_fixed`（页脚）三区域 |
| **渐变与图案** | `LinearGradient`、`RadialGradient`、`Pattern` 定义系统，通过 `.ref` 引用 |
| **视觉效果** | 投影（shadow）、高斯模糊（blur）、透明度（opacity）、SVG 变换（transform）、旋转（rotate）、裁剪（clip） |
| **Builder** | 渲染时回调，动态构建子节点，携带布局上下文 |
| **页码感知** | `PageCallback`（回调式）和 `PageNumber`（模板式）两种分页感知组件 |
| **九宫格** | 9 切片图片缩放，支持拉伸和重复模式，单块重复覆盖 |
| **模板变量** | `var()` 系统，SVG 输出 `{{name}}` 占位符，兼容 Jinja2/Mustache 等模板引擎 |
| **自定义组件** | `svg.define()` 无状态工厂 + `svg.register()` 全局注册 |
| **组件协议** | `_measure` / `_render` / `_split` / `_register` 四方法扩展协议 |
| **文本测量** | UTF-8 CJK 感知的文本宽度估算、自动换行、多行分页拆分；FFI 加速 UTF-8 解码 |
| **类型注解** | 完整的 EmmyLua + `svglayout.meta.lua` 类型注解，IDE 智能提示支持 |

### 性能对比（vs Lua 5.4 原版）

| 测试项 | Lua 5.4 | LuaJIT 本版 | 加速比 |
|--------|:-------:|:-----------:|:------:|
| 复杂嵌套 Flex 布局 | 0.160 ms | 0.060 ms | **2.7x** |
| TextBlock CJK 换行 | 0.210 ms | 0.030 ms | **7.0x** |
| Builder 动态内容 | 0.430 ms | 0.130 ms | **3.3x** |
| 分页 40 items 4 页 | 3.590 ms | 0.930 ms | **3.9x** |
| 完整 17 步 Demo | 1.420 ms | 0.460 ms | **3.1x** |
| **总耗时** | **0.619 s** | **0.210 s** | **~3.0x** |

---

## 目录

- [安装](#安装)
- [快速开始](#快速开始)
- [组件参考](#组件参考)
  - [容器组件](#容器组件)
  - [文本组件](#文本组件)
  - [形状组件](#形状组件)
  - [特殊组件](#特殊组件)
- [样式系统](#样式系统)
  - [盒模型](#盒模型)
  - [弹性布局](#弹性布局)
  - [文本样式](#文本样式)
  - [视觉效果](#视觉效果)
  - [形状属性](#形状属性)
- [链式样式 API](#链式样式-api)
- [布局引擎](#布局引擎)
- [渲染系统](#渲染系统)
- [分页系统](#分页系统)
- [渐变与图案定义](#渐变与图案定义)
- [Builder 动态内容](#builder-动态内容)
- [PageCallback 与 PageNumber](#pagecallback-与-pagenumber)
- [九宫格图片](#九宫格图片)
- [模板变量](#模板变量)
- [自定义组件](#自定义组件)
- [组件协议](#组件协议)
- [文本测量](#文本测量)
- [核心工具函数](#核心工具函数)
- [LuaJIT 优化说明](#luajit-优化说明)
- [项目结构](#项目结构)
- [运行示例](#运行示例)
- [许可协议](#许可协议)

---

## 安装

将 `svglayout/` 目录放入 Lua 模块路径即可：

```lua
package.path = package.path .. ";./svglayout/?.lua"
local svg = require("svglayout")
```

**环境要求：** LuaJIT 2.1+（不支持标准 Lua）。

无需任何外部依赖。

---

## 快速开始

### Hello World

```lua
local svg = require("svglayout")

local doc = svg.Box {
    style = {
        width = 800,
        height = 400,
        background = "#f4f4f8",
        padding = 24,
        direction = "column",
        gap = 16,
    },
    children = {
        svg.Text {
            text = "Hello, SVG Layout!",
            style = { height = 40, font_size = 28, font_weight = "bold", color = "#222", text_align = "center" },
        },
        svg.Rect {
            style = { width = 200, height = 100, fill = "#e74c3c", border_radius = 8,
                shadow = { dx = 2, dy = 4, blur = 4, color = "#000", opacity = 0.3 } },
        },
    },
}

local svg_string = svg.render_svg(doc, { width = 800, height = 400 })

local f = io.open("output.svg", "w")
f:write(svg_string)
f:close()
```

### 自动高度渲染

`height` 为 `nil` 或 `"auto"` 时，SVG 输出自动按内容高度裁剪：

```lua
local svg_string = svg.render_svg(doc)  -- 高度自适应
```

### 多页渲染

```lua
local pages = svg.render_pages(doc, { width = 500, height = 700 })
for i, page_svg in ipairs(pages) do
    local f = io.open("page_" .. i .. ".svg", "w")
    f:write(page_svg)
    f:close()
end
```

---

## 组件参考

### 容器组件

容器管理布局方向和子节点定位。所有容器均支持完整的 Flexbox 样式系统。

#### `svg.Box`

通用弹性容器。通过 `style.direction` 控制布局方向。

```lua
svg.Box {
    style = {
        direction = "column",   -- "row" | "column" | "stack"
        width = 400,
        padding = 16,
        gap = 8,
        background = "#fff",
    },
    children = { ... },
}
```

#### `svg.Row`

水平弹性容器。等价于 `Box { style = { direction = "row" } }`。

```lua
svg.Row {
    style = { gap = 12, align = "center", padding = 8 },
    children = {
        svg.Text { text = "Left", style = { font_size = 14 } },
        svg.Spacer {},
        svg.Text { text = "Right", style = { font_size = 14, color = "#888" } },
    },
}
```

#### `svg.Column`

垂直弹性容器。等价于 `Box { style = { direction = "column" } }`。
**注意：** Column 不具有分页拆分能力。如需跨页拆分内容，请使用 `PageContainer`。

```lua
svg.Column {
    style = { gap = 8, padding = 16 },
    children = {
        svg.Text { text = "Item 1", style = { font_size = 14 } },
        svg.Text { text = "Item 2", style = { font_size = 14 } },
    },
}
```

#### `svg.PageContainer`

可分页垂直容器。与 Column 功能相同（`direction = "column"`），但在分页渲染时支持跨页拆分内容。配合 `render_pages()` 使用时，会智能地将子节点分配到多页中，支持 `_splittable` 子组件（如 TextBlock）跨页拆分。

```lua
svg.PageContainer {
    style = { gap = 8, padding = 16, background = "#fff" },
    children = {
        -- 大量子节点，将在分页时自动分配到多页
    },
}
```

**适用场景：** 需要分页拆分的长列表、动态内容区域。普通布局请使用 `Column`。

#### `svg.ZStack`

层叠容器，子节点沿 Z 轴重叠排列。等价于 `Box { style = { direction = "stack" } }`。

```lua
svg.ZStack {
    style = { width = 200, height = 200 },
    children = {
        svg.Rect { style = { width = 200, height = 200, fill = "#3498db" } },
        svg.Text { text = "Overlay", style = { font_size = 24, color = "#fff", text_align = "center" } },
    },
}
```

#### `svg.Group`

SVG `<g>` 组。统一对子节点应用视觉效果（transform、opacity 等）。与 Box 不同，Group 不对子节点执行布局。

```lua
svg.Group {
    style = { transform = "translate(10, 20)", opacity = 0.8 },
    children = {
        svg.Rect { style = { width = 100, height = 50, fill = "#e74c3c" } },
        svg.Circle { style = { cx = 50, cy = 25, r = 20, fill = "#fff" } },
    },
}
```

#### `svg.Spacer`

弹性空白填充。等价于 `Box { style = { flex = 1 } }`。吸收父容器中的剩余空间。

```lua
svg.Row {
    style = { width = 300 },
    children = {
        svg.Text { text = "Left" },
        svg.Spacer {},  -- 将 "Right" 推到最右端
        svg.Text { text = "Right" },
    },
}
```

#### `svg.Divider`

分割线。支持水平和垂直方向。

**属性：**
| 属性 | 类型 | 默认值 | 说明 |
|---|---|---|---|
| `color` | string | `"#e0e0e0"` | 线条颜色 |
| `thickness` | number | `1` | 线条粗细（像素） |
| `direction` | string | `"horizontal"` | `"horizontal"` 或 `"vertical"` |
| `margin` | number/table | `{8,0,8,0}` | 外边距 |

```lua
svg.Divider { color = "#ccc", thickness = 2, margin = { 16, 0 } }
svg.Divider { direction = "vertical", thickness = 1, margin = { 0, 8 } }
```

---

### 文本组件

#### `svg.Text`

单行文本组件。支持颜色、字号、字重、字体族、对齐和行高。

```lua
svg.Text {
    text = "Hello World",
    style = {
        font_size = 18,
        font_weight = "bold",
        color = "#333",
        font_family = "Arial, sans-serif",
        text_align = "center",
    },
}
```

**变量支持：** `text` 属性和样式值（font_size、color 等）支持 `var()` 模板变量：

```lua
svg.Text {
    text = svg.var("title"),
    style = { font_size = svg.var("fs"), color = svg.var("color") },
}
-- 输出：<text font-size="{{fs}}" fill="{{color}}">{{title}}</text>
```

#### `svg.TextBlock`

多行文本组件，支持自动换行和分页拆分。CJK 字符逐字换行；英文按空格分词，超长单词强制截断。

```lua
svg.TextBlock {
    text = "This is a long paragraph that will automatically wrap to fit within the available width. CJK 中文文本支持逐字换行。",
    line_height = 1.6,
    style = { font_size = 14, color = "#444", text_align = "left" },
}
```

**分页拆分：** TextBlock 实现了 `_split` 协议，可在分页渲染时跨页拆分——长文本无缝续接到下一页。

**属性：**
| 属性 | 类型 | 默认值 | 说明 |
|---|---|---|---|
| `text` | string/VarHandle | `""` | 文本内容 |
| `line_height` | number | `1.4` | 行高倍率（相对于 font_size） |
| `style.font_size` | number | `14` | 字体大小（像素） |
| `style.text_align` | string | `"left"` | `"left"`、`"center"` 或 `"right"` |

---

### 形状组件

#### `svg.Rect`

矩形，支持圆角。

```lua
svg.Rect {
    style = {
        width = 200, height = 100,
        fill = "#e74c3c",
        stroke = "#c0392b", stroke_width = 2,
        border_radius = 12,
    },
}
```

#### `svg.Circle`

圆形组件。半径由 `props.r` 或 `style.width`/`style.height` 较小值的一半决定。

```lua
svg.Circle {
    r = 50,  -- 显式指定半径
    style = { fill = "#3498db", stroke = "#2980b9", stroke_width = 2 },
}
```

#### `svg.Line`

线条组件。默认使用边界框对角线；可指定显式端点。

```lua
svg.Line {
    x1 = 0, y1 = 0, x2 = 200, y2 = 100,
    style = { stroke = "#9b59b6", stroke_width = 3 },
}
```

#### `svg.Path`

任意 SVG 路径。

```lua
svg.Path {
    d = "M10 80 C 40 10, 65 10, 95 80 S 150 150, 180 80",
    style = { fill = "none", stroke = "#2ecc71", stroke_width = 3 },
}
```

**形状样式支持：** 所有形状组件在 style 中支持 `fill`、`stroke` 和 `stroke_width`。这些属性支持 `var()` 模板变量和渐变/图案引用。

---

### 特殊组件

#### `svg.Image`

图片嵌入，支持可选的九宫格渲染。

```lua
-- 普通图片
svg.Image {
    href = "photo.png",
    style = { width = 200, height = 150 },
    preserve_aspect_ratio = "xMidYMid meet",
}

-- 九宫格图片（见九宫格章节）
svg.Image {
    href = "frame.png",
    style = { width = 200, height = 150 },
    nine_patch = {
        src_width = 100, src_height = 100,
        left = 20, right = 20, top = 20, bottom = 20,
    },
}
```

#### `svg.Raw`

将原始 SVG 标记直接嵌入输出。

```lua
svg.Raw {
    svg = '<rect x="10" y="10" width="50" height="50" fill="#f00"/>',
    style = { background = "#f0f0f0", padding = 8 },
}
```

`style` 仍然作为包装器生效，因此 background、border、opacity 和 transform 效果会对原始 SVG 内容生效。

---

## 样式系统

每个组件接受一个 `style` 表，支持以下属性：

### 盒模型

| 属性 | 类型 | 默认值 | 说明 |
|---|---|---|---|
| `width` | number / string | `"auto"` | 固定像素、`"50%"`（百分比）、`"fill"`（填满父容器）、`"auto"`（自适应内容） |
| `height` | number / string | `"auto"` | 同上；设为 `nil` 时自适应内容 |
| `padding` | number / table | `0` | 数字（统一）、`{t,r,b,l}` 数组、或 `{top,right,bottom,left}` 命名键 |
| `margin` | number / table | `0` | 同 padding 格式 |
| `background` | string / def object | — | 颜色字符串或渐变/图案定义对象 |
| `border` | string / def object | — | 边框颜色或渐变/图案 |
| `border_width` | number | — | 边框线宽（像素） |
| `border_radius` | number | `0` | 圆角半径（像素） |

**间距规范化** 支持多种输入格式：

```lua
-- 以下四种格式均得到 {top=16, right=8, bottom=16, left=8}
padding = 8                     -- 统一：{8,8,8,8}
padding = {16, 8}               -- 垂直，水平：{16,8,16,8}
padding = {16, 8, 12, 4}       -- 上，右，下，左
padding = {top=16, right=8, bottom=12, left=4}  -- 命名键
```

### 弹性布局

| 属性 | 类型 | 默认值 | 说明 |
|---|---|---|---|
| `direction` | string | `"column"` | `"row"`（水平）、`"column"`（垂直）、`"stack"`（层叠） |
| `gap` | number | `0` | 子节点间距（像素） |
| `justify` | string | `"start"` | 主轴对齐：`"start"`、`"center"`、`"end"`、`"space-between"`、`"space-around"` |
| `align` | string | `"stretch"` | 交叉轴对齐：`"start"`、`"center"`、`"end"`、`"stretch"` |
| `flex` | number | `0` | 弹性权重；>0 时按比例分配剩余空间 |
| `fill` | string | — | 简写：`"fill"` 等价于 `flex=1`（通过将 width/height 设为 `"fill"`） |

**Justify 模式可视化：**

```
start:        [child1][child2][child3]          空闲空间 →
center:       ______[child1][child2][child3]______
end:          __________________[child1][child2][child3]
space-between: [child1]______[child2]______[child3]
space-around:  __[child1]______[child2]______[child3]__
```

### 文本样式

| 属性 | 类型 | 默认值 | 说明 |
|---|---|---|---|
| `font_family` | string | `"sans-serif"` | 字体族（应用到 SVG 输出） |
| `font_size` | number | `14` | 字体大小（像素） |
| `font_weight` | string/number | — | `"bold"`、`"normal"`、`700` 等 |
| `color` | string | `"#000"` | 文本颜色 |
| `fill` | string | — | 备选文本颜色（回退到 `color`） |
| `text_align` | string | `"left"` | `"left"`、`"center"`、`"right"` |
| `line_height` | number | `1.2`（Text）/ `1.4`（TextBlock） | 行高倍率 |

### 视觉效果

| 属性 | 类型 | 说明 |
|---|---|---|
| `shadow` | table | `{dx?, dy?, blur?, color?, opacity?}` — 投影 |
| `blur` | number | 高斯模糊半径（像素） |
| `opacity` | number | 透明度 0–1 |
| `transform` | string | 原始 SVG `transform` 属性（如 `"translate(10,20)"`） |
| `rotate` | number / table | 旋转：数字（绕中心）或 `{angle, cx?, cy?}` |
| `clip` | boolean | 裁剪到内容边界（使用含 border_radius 的 clipPath） |

**阴影示例：**

```lua
style = {
    shadow = {
        dx = 3,         -- 水平偏移（默认：2）
        dy = 4,         -- 垂直偏移（默认：2）
        blur = 6,       -- 模糊半径（默认：3）
        color = "#000", -- 阴影颜色（默认："#000000"）
        opacity = 0.4,  -- 阴影透明度（默认：0.35）
    },
}
```

**旋转示例：**

```lua
-- 绕中心旋转
style = { rotate = 45 }

-- 自定义旋转中心
style = { rotate = { angle = 45, cx = 100, cy = 50 } }

-- 百分比旋转中心
style = { rotate = { angle = 90, cx = "50%", cy = "50%" } }
```

**滤镜合成：** 当同时指定 `shadow` 和 `blur` 时，渲染器使用 SVG 滤镜组合它们——阴影基于 `SourceAlpha`（确保形状轮廓投射正确的阴影），模糊基于 `SourceGraphic`，然后合并两者。

### 形状属性

| 属性 | 类型 | 说明 |
|---|---|---|
| `fill` | string / def object | 填充色、渐变或图案 |
| `stroke` | string / def object | 描边色、渐变或图案 |
| `stroke_width` | number | 描边线宽（像素） |

---

## 链式样式 API

`svg.Style()` 提供 Compose Modifier 风格的链式 API，用于构建样式表。每个方法返回 `self` 以支持链式调用。

### 基本用法

```lua
local s = svg.Style()
    :width(200)
    :height(100)
    :background("#e74c3c")
    :border_radius(8)
    :padding(16)
    :shadow({ dx = 2, dy = 3, blur = 4, color = "#000", opacity = 0.3 })
    :direction("column")
    :gap(8)
    :font_size(14)
    :color("#fff")
    :text_align("center")

local box = svg.Box { style = s, children = { ... } }
```

### 带初始属性

```lua
local s = svg.Style({ background = "#f00", padding = 8 })
    :font_size(16)
    :color("#fff")
```

### 合并样式

```lua
local base = svg.Style():font_size(14):color("#333"):padding(8)
local merged = svg.Style():font_size(16):merge(base)
-- merged = { font_size = 16, color = "#333", padding = 8 }
```

### 应用到节点

```lua
local node = svg.Box {}
svg.Style():background("#f00"):padding(8):apply_to(node)
```

### 转换为普通表

```lua
local plain = svg.Style():width(100):height(50):to_table()
-- plain = { width = 100, height = 50 }
```

### 完整方法参考

**尺寸：**
`width(v)`、`height(v)`、`size(w, h)`、`flex(v)`、`fillMaxWidth()`、`fillMaxHeight()`、`fillMaxSize()`

**间距：**
`padding(v)`、`margin(v)` — 支持所有间距格式（数字、数组、命名键）

**背景与边框：**
`background(v)`、`border(v)`、`border_width(v)`、`border_radius(v)`

**填充与描边（形状）：**
`fill(v)`、`stroke(v)`、`stroke_width(v)`

**视觉：**
`shadow(v)`、`blur(v)`、`opacity(v)`、`transform(v)`、`rotate(v)`、`clip(v)`

**布局：**
`direction(v)`、`gap(v)`、`justify(v)`、`align(v)`

**文本：**
`font_size(v)`、`color(v)`、`font_family(v)`、`font_weight(v)`、`text_align(v)`、`line_height(v)`

**元操作：**
`merge(other)`、`apply_to(node)`、`to_table()`

---

## 布局引擎

布局引擎实现了基于 Flexbox 的三阶段系统：

### 阶段 1：测量（Measure）

递归计算每个节点的自然尺寸（无 flex 约束下的原始尺寸）。返回 `[intrinsic_w, intrinsic_h]`。

- 固定尺寸（`width: 200`）直接使用
- 百分比值（`"50%"`）相对于父容器提示值计算
- `"auto"` 使用自然内容尺寸
- 文本组件通过计算字符宽度测量
- 容器组件根据方向聚合子节点尺寸

### 阶段 2：分配（Distribute）

将剩余空间按 flex 权重比例分配给子节点：

```lua
-- 在 600px 容器中，三个子节点 flex 分别为 1、2、3，gap 为 10px
-- 总 flex = 6，剩余空间 = 600 - 20 = 580
-- 子节点 1 获得 580 * 1/6 = 96.67px
-- 子节点 2 获得 580 * 2/6 = 193.33px
-- 子节点 3 获得 580 * 3/6 = 290.00px
```

### 阶段 3：布局（Layout）

在父容器内容区内绝对定位每个子节点，应用 `justify` 和 `align`：

- **`justify`** 控制主轴方向定位
- **`align`** 控制交叉轴方向定位
- `stretch`（默认 align）将子节点扩展填满交叉轴
- Stack 布局将所有子节点放在同一位置（重叠）

### 尺寸解析

[style.lua](svglayout/style.lua) 中的 `resolve_size()` 函数解析尺寸声明：

| 输入 | 模式 | 行为 |
|---|---|---|
| `nil` | `auto` | 自适应内容 |
| `200`（数字） | `fixed` | 精确像素 |
| `"auto"` | `auto` | 自适应内容 |
| `"fill"` | `fill` | 填满父容器（映射为 flex=1） |
| `"50%"` | `fixed` | 父容器百分比 |
| `"100"`（字符串数字） | `fixed` | 解析为像素 |

### 内部盒子结构

布局完成后，每个节点有一个 `_box` 表：

```lua
{
    x = 0, y = 0,            -- 绝对位置（左上角）
    w = 200, h = 100,        -- 总尺寸（含 padding）
    content_x = 16,           -- 内容区左上 X（padding-left 之后）
    content_y = 16,           -- 内容区左上 Y（padding-top 之后）
    content_w = 168,          -- 内容区宽度（减去 padding）
    content_h = 68,           -- 内容区高度（减去 padding）
}
```

### Margin 处理

Margin 在顶层 `layout()` 调用时应用。外层盒子按 margin 尺寸收缩后再进行布局。Margin 不会折叠。

---

## 渲染系统

[render.lua](svglayout/render.lua) 中的渲染系统将布局完成的节点树转换为 SVG 标记。

### 渲染管线

1. **节点遍历：** 递归调用每个节点的 `_render(ctx)` 方法
2. **颜色解析：** `resolve_paint()` 将颜色字符串、渐变/图案对象和 VarHandle 值转换为 SVG 兼容的颜色值
3. **滤镜构建：** `build_filter()` 根据 `shadow` 和 `blur` 样式生成 SVG `<filter>` 定义
4. **裁剪路径：** 当 `clip: true` 时，生成带元素边界框和 `border_radius` 的 `<clipPath>`
5. **盒子包裹：** `render_box()` 用背景 `<rect>` 和 `<g>` 包裹内部 SVG，应用 transform/opacity

### 滤镜架构

[render.lua](svglayout/render.lua#L41-L96) 中的滤镜系统处理阴影和模糊：

- **阴影：** `SourceAlpha` → `feGaussianBlur` → `feOffset` → `feFlood` 着色 → `feComposite` 遮罩 → `feMerge` 与 `SourceGraphic` 合并
- **模糊：** 对 `SourceGraphic` 应用 `feGaussianBlur`
- **组合：** 通过 `feMerge` 合并阴影输出和模糊输出

### 颜色值解析

[render.lua](svglayout/render.lua#L24-L32) 中的 `resolve_paint()` 函数处理三种颜色值：

- **字符串**（如 `"#ff0000"`）：直接返回
- **定义对象**（如 `LinearGradient` 结果）：注册 SVG `<def>` 并返回 `"url(#id)"` 引用
- **VarHandle**：触发 `__tostring` 元方法产生 `"{{name}}"` 占位符

### SVG 输出

顶层 API 组装最终 SVG 文档：

```
<?xml version="1.0" encoding="UTF-8"?>
<svg xmlns="http://www.w3.org/2000/svg" width="..." height="..." viewBox="...">
  <defs>...</defs>
  （渲染内容）
</svg>
```

---

## 分页系统

[paginate.lua](svglayout/paginate.lua) 中的分页系统自动将内容拆分到多页。

### 工作原理

只有 `column` 方向的容器支持分页。其他方向渲染为单页。

#### 三种区域类型

分页时，系统扫描子节点并分类：

```
┌─────────────────────────┐
│  pre_fixed  (页眉)      │  ← 每页顶部重复
│  ─────────────────────── │
│  overflow   (正文)      │  ← 跨页拆分
│  ─────────────────────── │
│  post_fixed (页脚)      │  ← 每页底部重复
└─────────────────────────┘
```

| 区域 | 定义 | 示例 |
|---|---|---|
| `pre_fixed` | 首个超高子节点之前能容纳的节点 | 标题、表头 |
| `overflow` | 首个超高到末位超高之间的节点 | 数据行、长文本 |
| `post_fixed` | 末位超高子节点之后的节点 | 页码、页脚 |

#### 分页填充算法

1. 测量所有子节点高度
2. 识别"超高"子节点（高度超过页高）
3. 从首个超高子节点之前构建 `pre_fixed`（从顶部填充至满）
4. 从末位超高子节点之后构建 `post_fixed`
5. 计算可用 overflow 高度
6. 逐页填充 overflow 子节点：
   - 能装下则加入当前页
   - 若为 `_splittable`（如 TextBlock），则跨页拆分
   - 若不能拆分且装不下，则另起一页（或独占一页）

### 分页 API

```lua
-- 渲染为多个 SVG 字符串
local pages = svg.render_pages(root, { width = 500, height = 700 })
-- 返回：{ "<svg>...</svg>", "<svg>...</svg>", ... }

-- 获取分页后的节点树（不渲染，便于自定义处理）
local nodes = svg.paginate_nodes(root, { width = 500, height = 700 })
-- 返回：{ node_tree_page1, node_tree_page2, ... }
```

### 可拆分组件

组件具有 `_splittable = true` 并实现 `_split(avail_h)` 即为可拆分。目前，`TextBlock` 和 `PageContainer` 是可拆分的。

**TextBlock 拆分：** 计算行数，适合 `avail_h` 的行作为第一页片段，剩余行组成新的 TextBlock 用于后续页面。这使得长文本能够无缝跨页流动。

**PageContainer 拆分：** PageContainer 递归拆分其子节点，保留样式和结构。能容纳的子节点组成第一页；剩余子节点（或拆分片段）继续到下一页。

---

## 渐变与图案定义

[defs.lua](svglayout/defs.lua) 中的定义系统创建 SVG 渐变和图案定义，可通过 `fill`、`stroke` 或 `background` 属性引用。

### LinearGradient（线性渐变）

```lua
local grad = svg.LinearGradient {
    id = "my_grad",                -- 可选，省略时自动生成
    x1 = "0%", y1 = "0%",         -- 起点（默认："0%", "0%"）
    x2 = "100%", y2 = "100%",     -- 终点（默认："100%", "0%"）
    stops = {
        { offset = 0,     color = "#667eea" },
        { offset = 0.5,   color = "#764ba2", opacity = 0.8 },
        { offset = "100%", color = "#f093fb" },
    },
}
-- 通过 .ref 或直接使用
svg.Rect { style = { width = 100, height = 100, fill = grad } }
svg.Box  { style = { width = 100, height = 100, background = grad.ref } }
```

### RadialGradient（径向渐变）

```lua
local grad = svg.RadialGradient {
    cx = "50%", cy = "50%",       -- 中心点（默认："50%", "50%"）
    r = "50%",                     -- 半径（默认："50%"）
    stops = {
        { offset = 0,   color = "#fff" },
        { offset = 1,   color = "#3498db" },
    },
}
svg.Circle { style = { r = 50, fill = grad } }
```

### Pattern（图案）

```lua
local pat = svg.Pattern {
    width = 20, height = 20,       -- 瓦片尺寸
    content = [[
        <rect width="20" height="20" fill="#f0f0f0"/>
        <circle cx="10" cy="10" r="2" fill="#999"/>
    ]],
}
svg.Rect { style = { width = 200, height = 200, fill = pat } }
```

### 定义对象工作原理

每个定义对象有三个字段：

- `ref` — SVG 引用字符串，如 `"url(#lg_42)"`
- `_def` — 原始 SVG `<def>` 元素字符串
- `_register` — 将定义插入渲染上下文 `ctx.defs` 列表的函数

当定义对象用于 `fill`、`stroke` 或 `background` 时，渲染器的 `resolve_paint()` 自动调用 `_register()` 并使用 `ref` 作为颜色值。定义输出在最终 SVG 的 `<defs>` 部分。

---

## Builder 动态内容

[builder.lua](svglayout/builder.lua) 中的 Builder 组件将子节点构建延迟到渲染时，实现数据驱动的动态内容生成。

### 基本用法

```lua
svg.Builder {
    style = { direction = "column", gap = 6 },
    build = function(ctx)
        -- ctx: { width, height, x, y, add(node) }
        local items = {}
        for i = 1, 10 do
            items[#items + 1] = svg.Text {
                text = "Item " .. i,
                style = { font_size = 14, color = "#333" },
            }
        end
        return items
    end,
}
```

### Builder 上下文

`build` 回调接收一个上下文表：

| 字段 | 类型 | 说明 |
|---|---|---|
| `ctx.width` | number | 内容区宽度 |
| `ctx.height` | number | 内容区高度 |
| `ctx.x` | number | 内容区 X 位置 |
| `ctx.y` | number | 内容区 Y 位置 |
| `ctx.add(node)` | function | 动态子节点累加器 |

### 返回格式

`build` 函数支持三种返回格式：

```lua
-- 单个组件（具有 .type 字段的表）
build = function(ctx)
    return svg.Text { text = "Single" }
end

-- 组件数组
build = function(ctx)
    return {
        svg.Text { text = "One" },
        svg.Text { text = "Two" },
    }
end

-- 使用 ctx.add() 累加器
build = function(ctx)
    ctx:add(svg.Text { text = "Dynamic 1" })
    ctx:add(svg.Text { text = "Dynamic 2" })
    -- 无需返回值，ctx.add 收集子节点
end
```

### 动态尺寸自适应

当生成的内容超过 Builder 初始盒子尺寸时，渲染器自动扩展盒子尺寸：

```lua
-- 如果 build() 返回 200px 的内容但盒子只有 100px，
-- 盒子高度将自动扩展到 200px
```

---

## PageCallback 与 PageNumber

[page_callback.lua](svglayout/page_callback.lua) 和 [page_number.lua](svglayout/page_number.lua) 中的这两个分页感知组件，在分页渲染时根据当前页码和总页数动态生成内容。

### PageCallback

接收 `build(page, total)` 回调，在渲染时执行：

```lua
svg.PageCallback {
    style = { height = 32, direction = "row", align = "center", justify = "center", gap = 8 },
    build = function(page, total)
        return {
            svg.Text { text = "第 ", style = { font_size = 12, color = "#888" } },
            svg.Text { text = tostring(page), style = { font_size = 14, color = "#3498db", font_weight = "bold" } },
            svg.Text { text = " / ", style = { font_size = 12, color = "#ccc" } },
            svg.Text { text = tostring(total), style = { font_size = 14, color = "#333", font_weight = "bold" } },
            svg.Text { text = " 页", style = { font_size = 12, color = "#888" } },
        }
    end,
}
```

回调接收：
- `page` — 当前页码（从 1 开始）
- `total` — 总页数

子节点在渲染时会在 PageCallback 盒子内重新布局，布局方向自适应组件的 direction 设置。

### PageNumber

更简洁的模板式页码组件，适合纯文本页码显示：

```lua
svg.PageNumber {
    template = "{page} / {total}",      -- 默认："{page} / {total}"
    text_style = { font_size = 10, color = "#999", font_family = "Arial" },
    style = { height = 20, align = "center", justify = "center" },
}
```

模板支持两个变量：
- `{page}` — 替换为当前页码
- `{total}` — 替换为总页数

**PageNumber 内部工作原理：**
1. `_measure` 阶段：使用占位文本（"1/1"）估算尺寸
2. `_render` 阶段：将 `{page}`/`{total}` 替换为 `ctx.page` 和 `ctx.total_pages` 的实际值，创建 Text 节点并布局

---

## 九宫格图片

[nine_patch.lua](svglayout/nine_patch.lua) 中的九宫格系统通过将源图片划分为 9 个区域，实现可伸缩的图片渲染。

### 网格布局

```
┌──────┬─────────────────┬──────┐
│  tl  │        t        │  tr  │  ← 固定高度顶部行
│ 固定 │    水平拉伸      │ 固定 │
├──────┼─────────────────┼──────┤
│  l   │        c        │  r   │  ← 可拉伸中间区域
│垂直拉│   双向拉伸       │垂直拉│
├──────┼─────────────────┼──────┤
│  bl  │        b        │  br  │  ← 固定高度底部行
│ 固定 │    水平拉伸      │ 固定 │
└──────┴─────────────────┴──────┘
```

- **四角（tl、tr、bl、br）：** 固定尺寸，不被拉伸
- **边缘（t、b）：** 仅水平拉伸
- **边缘（l、r）：** 仅垂直拉伸
- **中心（c）：** 双向拉伸

### 配置

```lua
svg.Image {
    href = "frame.png",
    style = { width = 200, height = 150 },
    nine_patch = {
        src_width = 100,          -- 源图内容区宽度（不含 1px 边框）
        src_height = 100,         -- 源图内容区高度
        left = 20,                -- 左侧固定区宽度（像素或"%"）
        right = 20,               -- 右侧固定区宽度
        top = 20,                 -- 顶部固定区高度
        bottom = 20,              -- 底部固定区高度
        repeat_mode = "no-repeat",-- 可拉伸块的默认重复模式
        block_repeat = {          -- 逐块重复模式覆盖
            c = "repeat",         -- 中心块重复平铺
            t = "repeat-x",       -- 顶部边缘水平重复
        },
        scale = 1,                -- 源素材缩放倍率
    },
}
```

### 重复模式

| 模式 | 说明 |
|---|---|
| `"no-repeat"` | 拉伸块填充可用空间（默认） |
| `"repeat"` | 源块双向平铺 |
| `"repeat-x"` | 水平平铺，垂直拉伸 |
| `"repeat-y"` | 垂直平铺，水平拉伸 |

### 渲染机制

每块使用 SVG `<clipPath>` + `<image>` 渲染：

- **拉伸模式：** 为目标区域创建裁剪路径。源图以非均匀缩放（`preserveAspectRatio="none"`）绘制并裁剪到目标边界。
- **重复模式：** 使用源瓦片创建 `<pattern>` 定义，然后 `<rect>` 以 `fill="url(#pattern_id)"` 填充目标区域。

---

## 模板变量

[variable.lua](svglayout/variable.lua) 中的变量系统支持创建带有动态占位符的 SVG 模板。

### 创建变量

```lua
local title = svg.var("title")
local font_size = svg.var("fs")
local bg_color = svg.var("bg")
```

### 在组件中使用变量

变量可在接受标量值的任何位置使用：

```lua
local doc = svg.Box {
    style = {
        width = svg.var("width"),
        background = svg.var("bg_color"),
    },
    children = {
        svg.Text {
            text = svg.var("heading"),
            style = { font_size = svg.var("fs"), color = svg.var("color") },
        },
        svg.Rect {
            style = { width = 100, height = 50, fill = svg.var("fill") },
        },
    },
}
```

### SVG 输出

变量在 SVG 输出中渲染为 `{{name}}` 占位符：

```xml
<?xml version="1.0" encoding="UTF-8"?>
<svg xmlns="http://www.w3.org/2000/svg" width="{{width}}" height="400" viewBox="0 0 {{width}} 400">
  <rect x="0" y="0" width="{{width}}" height="400" fill="{{bg_color}}"/>
  <text x="400" y="44" font-family="sans-serif" font-size="{{fs}}" fill="{{color}}" text-anchor="middle">{{heading}}</text>
</svg>
```

这些占位符兼容 Jinja2、Mustache、Handlebars 等模板引擎，或使用简单的字符串替换。

### 值解析

| 上下文 | 行为 |
|---|---|
| 字符串值（如 `text`） | `tostring()` → `"{{name}}"` |
| 数值（如 `font_size`） | 布局使用默认值（font_size 默认 14，其他默认 0）；SVG 输出 `"{{name}}"` |
| 颜色值（如 `fill`） | 通过 `__tostring` 渲染为 `"{{name}}"` |
| 不适用 | 复合对象如 `shadow`、`rotate` 不支持变量 |

### 辅助函数

```lua
svg.var("name")              -- 创建变量句柄
svg.VarHandle                 -- 变量句柄类引用
variable.is_var(v)            -- 检查值是否为变量句柄
variable.resolve_numeric(v, default)  -- 用默认值解析（布局阶段）
variable.to_svg_value(v)     -- 转换为 SVG 输出值
```

---

## 自定义组件

### `svg.define()`

从渲染函数创建无状态组件工厂：

```lua
local Badge = svg.define(function(props)
    return svg.Box {
        style = {
            background = props.color or "#3498db",
            border_radius = 12,
            padding = { 4, 10 },
        },
        children = {
            svg.Text {
                text = props.text or "Badge",
                style = { font_size = 12, color = "#fff", text_align = "center" },
            },
        },
    }
end)

-- 像普通组件一样使用
local badge = Badge { text = "New", color = "#e74c3c" }
```

### `svg.register()`

全局注册组件工厂，可通过 `svg[name]` 访问：

```lua
svg.register("Badge", Badge)
local badge = svg.Badge { text = "Global Badge" }
```

### 自定义组件组合

组件可以组合其他自定义组件：

```lua
local Card = svg.define(function(props)
    return svg.Box {
        style = { background = "#fff", border_radius = 8, padding = 16, shadow = { dx = 0, dy = 2, blur = 4, color = "#000", opacity = 0.1 } },
        children = {
            svg.Text { text = props.title, style = { font_size = 18, font_weight = "bold", color = "#333" } },
            svg.Text { text = props.description, style = { font_size = 14, color = "#666", margin = { 8, 0, 0, 0 } } },
        },
    }
end)

local my_card = Card { title = "Hello", description = "This is a card component" }
```

---

## 组件协议

自定义组件通过实现协议方法深入集成到布局系统中：

### `_measure(self, hint_w, hint_h)`

测量组件的自然（固有）尺寸。

- **参数：**
  - `hint_w` — 父容器约束宽度（number 或 nil）
  - `hint_h` — 父容器约束高度（number 或 nil）
- **返回：** `content_width, content_height`（数值，不含 padding）

```lua
function my_component:_measure(hint_w, hint_h)
    -- 计算自然尺寸
    return natural_w, natural_h
end
```

### `_render(self, ctx)`

将组件渲染为 SVG 字符串片段。

- **参数：**
  - `ctx` — 渲染上下文 `{ defs, page?, total_pages? }`
- **返回：** SVG 字符串

```lua
function my_component:_render(ctx)
    local b = self._box
    return '<rect x="' .. b.x .. '" y="' .. b.y .. '" width="' .. b.w .. '" height="' .. b.h .. '" fill="red"/>'
end
```

### `_split(self, avail_h)`

在分页时拆分组件。

- **参数：**
  - `avail_h` — 当前页可用高度
- **返回：** `first_part, rest_part`（两个组件节点），无法拆分时返回 `nil, self`，完全容纳时返回 `self, nil`

```lua
function my_component:_split(avail_h)
    if fully_fits then return self, nil end
    if cannot_split then return nil, self end
    return first_half, second_half
end
```

还需在组件上设置 `_splittable = true` 以启用拆分。

### `_register(self, ctx)`

将定义（渐变、图案、裁剪路径）注册到渲染上下文。

- **参数：**
  - `ctx` — 渲染上下文，包含 `ctx.defs` 数组

```lua
function my_component:_register(ctx)
    table.insert(ctx.defs, '<linearGradient id="custom_grad">...</linearGradient>')
end
```

---

## 文本测量

[text_measure.lua](svglayout/text_measure.lua) 中的文本测量系统提供 UTF-8 感知的文本宽度估算和换行。

### 字符宽度估算

基于 font_size 的系数（**LuaJIT 版使用 FFI 加速 UTF-8 解码**）：

| 字符类型 | 系数 | 示例 |
|---|---|---|
| ASCII 字母/数字 | 0.55 × font_size | `a`、`1`、`X` |
| CJK 字符 | 1.0 × font_size | `中文` |
| ASCII 标点 | 0.35 × font_size | `.,!?:;'"` |

### 换行算法

`wrap()` 函数实现 CJK 感知的换行：

```lua
local lines = measure.wrap(text, max_width, font_size)
```

**换行规则：**
1. 显式 `\n` 创建段落分隔
2. CJK 字符逐个字符换行（每个字符检查宽度限制）
3. ASCII 文本按单词换行（空格分隔）
4. 超出 `max_width` 的单词在限制处强制截断
5. 显式换行产生的空行被保留

### UTF-8 迭代器

两个用于 Unicode 文本处理的迭代器函数（**LuaJIT 版使用 FFI 零拷贝内存访问，比纯 Lua 快 3-5 倍**）：

```lua
-- 仅码点（无字符串分配，更快）
for cp in measure.utf8_iter_cp(text) do
    -- cp 是 Unicode 码点（整数）
end

-- 码点 + 字符子串（用于换行）
for cp, ch in measure.utf8_iter(text) do
    -- cp 是码点，ch 是子串
end
```

---

## 核心工具函数

[core.lua](svglayout/core.lua) 模块提供共享工具函数（**包含数字→字符串缓存优化**）：

| 函数 | 说明 |
|---|---|
| `escape_xml(s)` | 将 `&`、`<`、`>`、`"`、`'` 转义为 XML 实体 |
| `shallow_copy(t)` | 复制表的第一层键值对 |
| `attrs_to_str(attrs)` | 将表序列化为 SVG 属性字符串（键排序，nil/false 跳过；使用缓存加速） |
| `gen_id(prefix)` | 使用计数器生成全局唯一 ID |
| `compute_text_alignment(align, x, w)` | 从对齐方式返回 SVG `text-anchor` 和 X 坐标 |

---

## LuaJIT 优化说明

本版本针对 LuaJIT 2.1 进行了以下极致优化：

### 1. FFI 加速 UTF-8 解码
`_jit.lua` 使用 `ffi.cast("const uint8_t *", s)` 直接访问字符串内存，零拷贝解码 UTF-8 码点。
比纯 Lua 的 `string.byte` 多次调用快 **3-5 倍**。

### 2. JIT 编译器调优
```lua
jit.opt.start("maxtrace=8000", "maxrecord=16000")
```
扩展 JIT trace 限制以适应大型 SVG 布局的热路径。

### 3. 数字→字符串缓存
`to_str()` 预分配 0-200 的字符串表示，运行时避免重复 `tostring()` 构造。
在 `attrs_to_str` 等高频路径中自动使用。

### 4. `table.new` 预分配
使用 `require("table.new")` 在创建数组时预分配容量，减少 table 扩容开销。

### 5. 全局变量本地化
所有模块均将 `type`、`pairs`、`tconcat` 等全局函数局部化，避免 JIT 编译热路径中的 `_G` 查找。

### 6. 模块函数引用缓存
高频调用的模块函数（如 `render.render`、`layout.measure`）在模块加载时缓存为局部变量，减少闭包查找链。

---

## 项目结构

```
svglayout/
├── README.md                          # 中文文档
├── README_EN.md                       # 英文文档（English）
├── LICENSE                            # MIT 许可协议
├── svglayout.meta.lua                 # LuaLS 类型注解（IDE 智能提示）
├── svglayout/                         # 库源代码
│   ├── _jit.lua                       # LuaJIT 优化引导（FFI、JIT 调优、缓存）
│   ├── init.lua                       # 主入口，模块导出
│   ├── core.lua                       # 工具函数：XML 转义、浅拷贝、ID 生成、文本对齐
│   ├── components.lua                 # 所有 16 个内置组件定义
│   ├── layout.lua                     # Flexbox 布局引擎（测量 + 分配 + 布局）
│   ├── render.lua                     # SVG 渲染器（滤镜、裁剪路径、效果）
│   ├── style.lua                      # 样式工具（间距规范化、尺寸解析）
│   ├── style_modifier.lua             # 链式 Style API（30+ 方法）
│   ├── text_measure.lua               # UTF-8 文本测量和换行（FFI 加速）
│   ├── paginate.lua                   # 自动分页系统
│   ├── builder.lua                    # Builder 动态内容组件
│   ├── page_callback.lua              # PageCallback（回调式页码组件）
│   ├── page_number.lua                # PageNumber（模板式页码组件）
│   ├── defs.lua                       # 渐变与图案定义
│   ├── nine_patch.lua                 # 九宫格图片渲染引擎
│   └── variable.lua                   # 模板变量系统
├── example/                           # 示例代码
│   ├── README.md                      # 示例说明文档
│   └── demo.lua                       # 覆盖所有功能的综合示例
└── output/                            # 生成的 SVG 文件（运行示例后产生）
```

### 模块依赖关系图

```
init.lua
  ├── _jit.lua         ← LuaJIT 优化（FFI + JIT 调优）
  ├── core.lua          ← 工具函数
  ├── style.lua         ← 样式工具
  ├── text_measure.lua  ← 文本测量（FFI 加速）
  ├── components.lua    ← 组件定义
  │   └── nine_patch.lua
  ├── layout.lua        ← 布局引擎（table.new 加速）
  ├── render.lua        ← SVG 渲染
  ├── paginate.lua      ← 分页系统
  │   └── layout.lua
  ├── builder.lua       ← 动态 Builder
  │   ├── components.lua
  │   └── layout.lua
  ├── page_callback.lua ← 分页回调
  │   ├── components.lua
  │   └── layout.lua
  ├── page_number.lua   ← 模板页码
  │   ├── components.lua
  │   └── layout.lua
  ├── defs.lua          ← 渐变与图案
  ├── style_modifier.lua ← 链式 API
  └── variable.lua      ← 模板变量
```

---

## 运行示例

```bash
cd example
luajit demo.lua
```

示例程序在 `output/` 目录生成 20+ 个分类 SVG 文件，覆盖：

- Hello World、样式基础
- Row/Column 布局方向
- Spacer 弹性空白和对齐
- Flex 权重、fill 填充、百分比宽度、边距
- 形状组件（Rect、Circle、Line、Path）
- 文本系统（Text、TextBlock、CJK 换行）
- Divider 分割线和 ZStack 层叠
- 视觉效果（shadow、blur、opacity、rotate、clip）
- 渐变与图案
- 链式 Style API
- 自定义组件（define + register）
- Builder 动态内容
- 分页系统（PageCallback + PageNumber）
- 综合仪表盘
- 九宫格完整功能演示
- 模板变量系统

---

## 许可协议

MIT
