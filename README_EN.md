[![中文文档](https://img.shields.io/badge/Lang-中文-red.svg)](README.md) [![English](https://img.shields.io/badge/Lang-English-blue.svg)](README_EN.md)

# Lua SVG Layout Library — LuaJIT Optimized

![LuaJIT](https://img.shields.io/badge/LuaJIT-2.1-blue.svg)
![License](https://img.shields.io/badge/License-MIT-green.svg)
![Dependencies](https://img.shields.io/badge/Dependencies-0-brightgreen.svg)
![Components](https://img.shields.io/badge/Components-16-orange.svg)
![Speed](https://img.shields.io/badge/Speed-2%E2%80%935x_Lua_5.4-brightgreen)

A LuaJIT-powered declarative SVG layout and rendering library with **zero external dependencies**.
Ported from Lua 5.4, optimized via LuaJIT + FFI for **2–5x speedup** over the original.

Provides a Flexbox-style layout system, 16 built-in components, automatic pagination, and a Compose-style chained styling API.

---

## Features

| Category | Features |
|---|---|
| **Layout Engine** | Flexbox-style measure/distribute/layout three-phase system; `row`, `column`, `stack` directions; full `justify`/`align`/`flex`/`gap`/`fill` |
| **Built-in Components** | 16 components: Box, Text, TextBlock, Rect, Circle, Line, Path, Row, Column, PageContainer, ZStack, Spacer, Divider, Group, Image, Raw |
| **Chained Style API** | Compose Modifier-inspired `svg.Style()` with 30+ chainable methods, `merge`/`apply_to`/`to_table` |
| **Auto Pagination** | Multi-page rendering with `pre_fixed` (header), `overflow` (content), `post_fixed` (footer) region detection |
| **Gradient & Pattern** | `LinearGradient`, `RadialGradient`, `Pattern` definition system, `.ref` references |
| **Visual Effects** | Drop shadow, Gaussian blur, opacity, SVG transform, rotation, clip |
| **Builder** | Render-time callback for dynamic child generation with layout context |
| **Page Awareness** | `PageCallback` (callback-based) and `PageNumber` (template-based) pagination components |
| **Nine-Patch** | 9-slice image scaling with stretch and repeat modes, per-block overrides |
| **Template Variables** | `var()` system producing `{{name}}` placeholders, compatible with Jinja2/Mustache |
| **Custom Components** | `svg.define()` factories + `svg.register()` global registration |
| **Component Protocol** | `_measure` / `_render` / `_split` / `_register` extensibility protocol |
| **Text Measurement** | UTF-8 CJK-aware width estimation, word wrapping, page-split support; FFI-accelerated decoding |
| **Type Annotations** | Full EmmyLua + `svglayout.meta.lua` for IDE intelligence |

### Performance (vs Lua 5.4 original)

| Benchmark | Lua 5.4 | LuaJIT | Speedup |
|-----------|:-------:|:------:|:-------:|
| Nested Flex Layout | 0.160 ms | 0.060 ms | **2.7x** |
| TextBlock CJK Wrap | 0.210 ms | 0.030 ms | **7.0x** |
| Builder Dynamic | 0.430 ms | 0.130 ms | **3.3x** |
| Pagination 40 items | 3.590 ms | 0.930 ms | **3.9x** |
| Full 17-step Demo | 1.420 ms | 0.460 ms | **3.1x** |
| **Total** | **0.619 s** | **0.210 s** | **~3.0x** |

---

## Table of Contents

- [Installation](#installation)
- [Quick Start](#quick-start)
- [Component Reference](#component-reference)
- [Style System](#style-system)
- [Chained Style API](#chained-style-api)
- [Layout Engine](#layout-engine)
- [Rendering System](#rendering-system)
- [Pagination System](#pagination-system)
- [Gradients & Patterns](#gradients--patterns)
- [Builder Dynamic Content](#builder-dynamic-content)
- [PageCallback & PageNumber](#pagecallback--pagenumber)
- [Nine-Patch Images](#nine-patch-images)
- [Template Variables](#template-variables)
- [Custom Components](#custom-components)
- [Component Protocol](#component-protocol)
- [Text Measurement](#text-measurement)
- [Core Utilities](#core-utilities)
- [LuaJIT Optimizations](#luajit-optimizations)
- [Project Structure](#project-structure)
- [Running Demo](#running-demo)
- [License](#license)

---

## Installation

Add `svglayout/` to your Lua module path:

```lua
package.path = package.path .. ";./svglayout/?.lua"
local svg = require("svglayout")
```

**Requires:** LuaJIT 2.1+ (not compatible with standard Lua).

Zero external dependencies.

---

## Quick Start

### Hello World

```lua
local svg = require("svglayout")

local doc = svg.Box {
    style = {
        width = 800, height = 400, background = "#f4f4f8",
        padding = 24, direction = "column", gap = 16,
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
local f = io.open("output.svg", "w"); f:write(svg_string); f:close()
```

### Auto Height

```lua
local svg_string = svg.render_svg(doc)  -- height auto
```

### Multi-page Rendering

```lua
local pages = svg.render_pages(doc, { width = 500, height = 700 })
for i, page_svg in ipairs(pages) do
    io.open("page_" .. i .. ".svg", "w"):write(page_svg):close()
end
```

---

## Component Reference

### Containers

All containers support the full Flexbox style system (direction, justify, align, flex, gap, etc).

| Component | Description |
|-----------|-------------|
| `Box` | Generic flex container (`style.direction`: `"row"`/`"column"`/`"stack"`) |
| `Row` | Horizontal flex container (Box + `direction="row"`) |
| `Column` | Vertical flex container (Box + `direction="column"`, **no** page-split) |
| `PageContainer` | Page-splittable vertical container (for `render_pages()`) |
| `ZStack` | Stacked container, children overlap on Z-axis |
| `Group` | SVG `<g>` group, applies visual effects without layout |
| `Spacer` | Elastic blank filler (Box + `flex=1`) |
| `Divider` | Horizontal/vertical divider line |

### Text Components

| Component | Description |
|-----------|-------------|
| `Text` | Single-line text; supports `var()` in text and style values |
| `TextBlock` | Multi-line text with CJK-aware auto-wrap and page-split |

### Shape Components

| Component | Description |
|-----------|-------------|
| `Rect` | Rectangle with rounded corners, fill, stroke |
| `Circle` | Circle with fill, stroke |
| `Line` | Line segment |
| `Path` | Arbitrary SVG path data |

### Special Components

| Component | Description |
|-----------|-------------|
| `Image` | Image embedding with optional nine-patch rendering |
| `Raw` | Raw SVG markup embedding |

### Advanced Components

| Component | Description |
|-----------|-------------|
| `Builder` | Render-time callback for dynamic child generation |
| `PageCallback` | Callback-based page number component (`build(page, total)`) |
| `PageNumber` | Template-based page number (`{page} / {total}`) |

---

## Style System

### Box Model

| Property | Type | Default | Description |
|----------|------|---------|-------------|
| `width` | number/string | `"auto"` | Fixed px, `"50%"` (percentage), `"fill"`, `"auto"` |
| `height` | number/string | `"auto"` | Same; `nil` = auto |
| `padding` | number/table | `0` | Single, `{t,r,b,l}`, or `{top,right,bottom,left}` |
| `margin` | number/table | `0` | Same format as padding |
| `background` | string/def | — | Color string or gradient/pattern object |
| `border` | string/def | — | Border color |
| `border_width` | number | — | Border width (px) |
| `border_radius` | number | `0` | Corner radius (px) |

### Flex Layout

| Property | Type | Default | Values |
|----------|------|---------|--------|
| `direction` | string | `"column"` | `"row"`, `"column"`, `"stack"` |
| `gap` | number | `0` | Spacing between children (px) |
| `justify` | string | `"start"` | `"start"`, `"center"`, `"end"`, `"space-between"`, `"space-around"` |
| `align` | string | `"stretch"` | `"start"`, `"center"`, `"end"`, `"stretch"` |
| `flex` | number | `0` | Flex weight (>0 distributes remaining space proportionally) |

### Text Style

| Property | Type | Default | Description |
|----------|------|---------|-------------|
| `font_family` | string | `"sans-serif"` | Font family |
| `font_size` | number | `14` | Font size (px) |
| `font_weight` | string/number | — | `"bold"`, `"normal"`, `700`, etc. |
| `color` | string | `"#000"` | Text color |
| `text_align` | string | `"left"` | `"left"`, `"center"`, `"right"` |
| `line_height` | number | `1.2`/`1.4` | Line height multiplier |

### Visual Effects

| Property | Type | Description |
|----------|------|-------------|
| `shadow` | table | `{dx?, dy?, blur?, color?, opacity?}` |
| `blur` | number | Gaussian blur radius (px) |
| `opacity` | number | Opacity 0–1 |
| `transform` | string | Raw SVG `transform` attribute |
| `rotate` | number/table | Rotation: number (center) or `{angle, cx?, cy?}` |
| `clip` | boolean | Clip to content bounds |

### Shape Attributes

| Property | Type | Description |
|----------|------|-------------|
| `fill` | string/def | Fill color, gradient, or pattern |
| `stroke` | string/def | Stroke color |
| `stroke_width` | number | Stroke width (px) |

---

## Chained Style API

`svg.Style()` provides a Compose Modifier-style chained API.

```lua
local s = svg.Style():width(200):height(100):background("#e74c3c"):border_radius(8)
    :padding(16):shadow({dx=2,dy=3,blur=4,color="#000",opacity=0.3})
    :direction("column"):gap(8):font_size(14):color("#fff"):text_align("center")
local box = svg.Box { style = s, children = { ... } }
```

Methods: `width`, `height`, `size`, `flex`, `fillMaxWidth/Height/Size`, `padding`, `margin`, `background`, `border`, `border_width`, `border_radius`, `fill`, `stroke`, `stroke_width`, `shadow`, `blur`, `opacity`, `transform`, `rotate`, `clip`, `direction`, `gap`, `justify`, `align`, `font_size`, `color`, `font_family`, `font_weight`, `text_align`, `line_height`, `merge`, `apply_to`, `to_table`.

---

## Layout Engine

Three-phase Flexbox system:

1. **Measure** — Recursively compute intrinsic sizes
2. **Distribute** — Allocate remaining space by flex weights
3. **Layout** — Position children with justify and align

---

## Rendering System

Converts the laid-out node tree into SVG markup:

1. Recursive `_render(ctx)` calls
2. `resolve_paint()` for colors/gradients/variables
3. `build_filter()` for shadow/blur SVG filters
4. `render_box()` for background rect + `<g>` wrapper

---

## Pagination System

Only `column`-direction containers support pagination. The system auto-detects three regions: `pre_fixed` (repeated header), `overflow` (page-split content), `post_fixed` (repeated footer).

```lua
local pages = svg.render_pages(root, { width = 500, height = 700 })
local nodes = svg.paginate_nodes(root, { width = 500, height = 700 })
```

---

## Gradients & Patterns

```lua
local lg = svg.LinearGradient { x1 = "0%", y1 = "0%", x2 = "100%", y2 = "100%",
    stops = { { offset = 0, color = "#667eea" }, { offset = 1, color = "#764ba2" } } }
local rg = svg.RadialGradient { cx = "50%", cy = "50%", r = "50%",
    stops = { { offset = 0, color = "#fff" }, { offset = 1, color = "#3498db" } } }
local pt = svg.Pattern { width = 20, height = 20,
    content = '<circle cx="10" cy="10" r="3" fill="#3498db" opacity="0.3"/>' }
```

---

## Builder Dynamic Content

```lua
svg.Builder {
    style = { direction = "column", gap = 6 },
    build = function(ctx)
        for i = 1, 10 do
            ctx:add(svg.Text { text = "Item "..i, style = { font_size = 14 } })
        end
    end,
}
```

---

## PageCallback & PageNumber

```lua
svg.PageCallback {
    style = { height = 32, direction = "row", align = "center", justify = "center" },
    build = function(page, total)
        return { svg.Text { text = page.." / "..total, style = { font_size = 14 } } }
    end,
}
svg.PageNumber { template = "{page} / {total}", text_style = { font_size = 10, color = "#999" } }
```

---

## Nine-Patch Images

9-slice image scaling via `svg.Image` + `nine_patch` config:

```lua
svg.Image {
    href = "frame.png",
    style = { width = 200, height = 150 },
    nine_patch = { src_width = 100, src_height = 100, left = 20, right = 20, top = 20, bottom = 20 },
}
```

---

## Template Variables

```lua
local doc = svg.Box {
    style = { width = svg.var("width"), background = svg.var("bg") },
    children = { svg.Text { text = svg.var("heading"), style = { font_size = svg.var("fs") } } },
}
-- Output: <text font-size="{{fs}}">{{heading}}</text>
```

---

## Custom Components

```lua
local Badge = svg.define(function(props)
    return svg.Box { style = { background = props.color, border_radius = 12, padding = {4,10} },
        children = { svg.Text { text = props.text, style = { font_size = 12, color = "#fff" } } } }
end)
svg.register("WarningBadge", function(props) ... end)
```

---

## Component Protocol

| Method | Purpose | Returns |
|--------|---------|---------|
| `_measure(self, hint_w, hint_h)` | Measure intrinsic size | `content_width, content_height` |
| `_render(self, ctx)` | Render to SVG string | SVG string |
| `_split(self, avail_h)` | Split for pagination | `first_part, rest_part` |
| `_register(self, ctx)` | Register defs | — |

---

## Text Measurement

- ASCII letters/digits: 0.55x font_size
- CJK characters: 1.0x font_size
- ASCII punctuation: 0.35x font_size

**LuaJIT version uses FFI zero-copy memory access for UTF-8 decoding (3-5x faster than pure Lua).**

---

## Core Utilities

| Function | Description |
|----------|-------------|
| `escape_xml(s)` | Escape XML special characters |
| `shallow_copy(t)` | First-level table copy |
| `attrs_to_str(attrs)` | Serialize table to SVG attributes (cached) |
| `gen_id(prefix)` | Unique ID generator |
| `compute_text_alignment(align, x, w)` | SVG text-anchor + x coordinate |

---

## LuaJIT Optimizations

1. **FFI UTF-8** — Zero-copy memory access via `ffi.cast("const uint8_t *", s)`
2. **JIT Tuning** — `jit.opt.start("maxtrace=8000", "maxrecord=16000")`
3. **Number→String Cache** — Pre-allocated 0–200 strings in `to_str()`
4. **`table.new`** — Pre-allocated table capacity
5. **Global Localization** — All modules localize `type`, `pairs`, `tconcat`, etc.
6. **Module Reference Caching** — High-frequency calls cached at load time

---

## Project Structure

```
svglayout/
├── README.md                          # Chinese docs
├── README_EN.md                       # English docs
├── LICENSE                            # MIT
├── svglayout.meta.lua                 # LuaLS type annotations
├── svglayout/                         # Source code
│   ├── _jit.lua                       # LuaJIT optimization bootstrap
│   ├── init.lua                       # Entry point
│   ├── core.lua                       # Utility functions
│   ├── components.lua                 # 16 built-in components
│   ├── layout.lua                     # Flexbox layout engine
│   ├── render.lua                     # SVG renderer
│   ├── style.lua                      # Style utilities
│   ├── style_modifier.lua             # Chained Style API
│   ├── text_measure.lua               # UTF-8 text measurement
│   ├── paginate.lua                   # Pagination system
│   ├── builder.lua                    # Builder component
│   ├── page_callback.lua              # PageCallback component
│   ├── page_number.lua                # PageNumber component
│   ├── defs.lua                       # Gradients & patterns
│   ├── nine_patch.lua                 # Nine-patch engine
│   └── variable.lua                   # Template variables
├── example/
│   └── demo.lua                       # Comprehensive demo (17 steps)
└── output/                            # Generated SVG files
```

---

## Running Demo

```bash
cd example
luajit demo.lua
```

Generates 20+ SVG files in `output/`, covering all features from Hello World to template variables.

---

## License

MIT
