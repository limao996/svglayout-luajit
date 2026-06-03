# Example Demos

Comprehensive demo suite for the **Lua SVG Layout Library (LuaJIT version)**, covering every feature with 17 categorized examples.

## Quick Start

```bash
cd example
luajit demo.lua
```

Output SVG files are generated in the `output/` directory.

---

## Demo Overview

The [demo.lua](demo.lua) program demonstrates all library features across 17 progressive steps, from basic "Hello World" to advanced template variables and nine-patch image rendering.

### Step 1–5: Layout Foundations

| Output File | Features Covered | Key Concepts |
|---|---|---|
| `01_hello_world.svg` | Basic Box + Text | Minimal component tree, `render_svg()` |
| `02_styling_basics.svg` | Colors, padding, border_radius | Nested containers, text styling |
| `03_row_column.svg` | Row vs Column | Layout directions, horizontal vs vertical |
| `04_spacer_alignment.svg` | Spacer, justify, align | Elastic spacing, main-axis/cross-axis alignment |
| `05_flex_fill.svg` | flex weights, fill, percentage, margin | Proportional size distribution, `"fill"` and `"50%"` |

### Step 6–7: Components & Text

| Output File | Features Covered | Key Concepts |
|---|---|---|
| `06_shapes.svg` | Rect, Circle, Line, Path | Shape components with stroke and fill |
| `07_text_system.svg` | Text alignment, TextBlock, CJK wrapping | Multi-line text, auto word wrap, line_height |

### Step 8–9: Layout & Effects

| Output File | Features Covered | Key Concepts |
|---|---|---|
| `08_dividers_zstack.svg` | Divider (horizontal/vertical), ZStack | Separator lines, Z-axis layering |
| `09_effects.svg` | shadow, blur, opacity, rotate, clip | Visual effects, SVG filter composition, glow effect |

### Step 10–12: Advanced Styling

| Output File | Features Covered | Key Concepts |
|---|---|---|
| `10_gradients_patterns.svg` | LinearGradient, RadialGradient, Pattern | Gradient/pattern defs, `.ref` reference |
| `11_style_api.svg` | `svg.Style()` chain API, merge() | Compose-style chained styling, Style merging |
| `12_custom_components.svg` | `svg.define()`, `svg.register()` | Stateless component factories, global registration |

### Step 13: Dynamic Content

| Output File | Features Covered | Key Concepts |
|---|---|---|
| `13_builder.svg` | Builder dynamic content | Render-time callback, runtime-aware child generation, `ctx.add()` |

### Step 14: Pagination

| Output File | Features Covered | Key Concepts |
|---|---|---|
| `14_page_1.svg` ... `14_page_N.svg` | `render_pages()`, PageCallback, PageNumber | Auto pagination, pre/overflow/post_fixed regions, page-aware components |

### Step 15: Comprehensive Dashboard

| Output File | Features Covered | Key Concepts |
|---|---|---|
| `15_dashboard.svg` | All features combined | Gradients, shadows, flex layout, custom components, Builder, form mockup, activity feed |

### Step 16: Nine-Patch Deep Dive

| Output File | Features Covered | Key Concepts |
|---|---|---|
| `16_nine_patch_comprehensive.svg` | Nine-patch full feature demo | 6 sub-demos: basic stretch, different fix regions, percentage config, scale, repeat modes, per-block override |

Source images:
- `nine_patch_src.svg` — Gradient frame with corner decorations (102×102)
- `nine_patch_ptn_src.svg` — Pattern tile for repeat mode demos (102×102)

### Step 17: Template Variables

| Output File | Features Covered | Key Concepts |
|---|---|---|
| `17a_template_variables.svg` | Basic var() usage | `{{background}}`, `{{text}}`, `{{font_size}}` placeholders |
| `17b_mixed_variables.svg` | Mixed var + fixed values | Variables in container, text, and shape attributes |
| `17c_shape_variables.svg` | var() in shape components | `{{circle_color}}`, `{{rect_color}}`, `{{corner_radius}}` |

All template variable outputs use `{{name}}` placeholders compatible with Jinja2, Mustache, Handlebars, and dotLiquid.

---

## Output Directory

After running, the `output/` directory contains:
- 17 demo categories (some with multiple files)
- 2 nine-patch source images
- Paginated multi-page output

Expected output: **~25 SVG files** in total.

---

## Code Structure

The demo is organized sequentially, with each step building on concepts from previous steps:

| Step Range | Focus Area | Files |
|---|---|---|
| 1–5 | Layout fundamentals | `01` to `05` |
| 6–7 | Components and typography | `06` to `07` |
| 8–9 | Visual effects and layout patterns | `08` to `09` |
| 10–12 | Styling systems and extensibility | `10` to `12` |
| 13 | Dynamic rendering | `13` |
| 14 | Pagination | `14_page_*` |
| 15 | Integration | `15` |
| 16 | Nine-patch deep dive | `16` |
| 17 | Template variables | `17a`, `17b`, `17c` |
