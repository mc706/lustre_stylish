# Lustre Stylish: Direct elm-ui to Gleam Translation Project Plan

## Project Overview

**Goal:** Create a direct, faithful translation of elm-ui to Gleam, preserving:
- Functionality
- Naming conventions (adapted to Gleam idioms)
- File and directory structure
- End behavior and API surface
- Performance characteristics

**Target Framework:** Lustre (Gleam's Elm-like web framework)

**Source:** elm-ui v1.1.8 (https://github.com/mdgriffith/elm-ui)

---

## Project Philosophy

Unlike `lustre_elephants` (which was a reimagining), `lustre_stylish` will be a **direct translation**:

1. **One-to-one file mapping**: Each elm-ui module gets a corresponding Gleam module
2. **Preserve architecture**: Maintain elm-ui's internal design decisions
3. **Keep naming**: Adapt Elm naming to Gleam conventions (snake_case, etc.) but preserve semantic meaning
4. **Match behavior**: Ensure identical rendering and layout behavior
5. **Maintain performance**: Keep the static/dynamic stylesheet approach

### 🎯 CRITICAL: Translation-First Approach

**MATCH ELM-UI STRUCTURE EXACTLY DURING INITIAL PORT**

- ✅ Follow elm-ui's code organization precisely
- ✅ Keep functions inline if elm-ui has them inline
- ✅ Preserve nesting and structure patterns
- ✅ Match line-by-line where possible
- ❌ Do NOT refactor for "better organization" during translation
- ❌ Do NOT extract helper functions unless elm-ui has them
- ❌ Do NOT "improve" the architecture

**Rationale:** 
- Accurate translation first, optimization later
- Easier to verify correctness against source
- Refactoring can happen AFTER port is complete and tested
- Changes during translation introduce bugs and drift

**After Port Completion:**
- Then we can refactor for Gleam idioms
- Then we can optimize for performance
- Then we can improve organization

---

## Source Code Structure Analysis

### elm-ui Directory Structure

```
elm-ui/src/
├── Element.elm                    (Main public API - 1687 lines)
├── Element/
│   ├── Background.elm            (Background colors, images, gradients)
│   ├── Border.elm                (Border styles, rounded corners, glow)
│   ├── Events.elm                (Mouse and keyboard event handlers)
│   ├── Font.elm                  (Typography - family, size, weight, etc.)
│   ├── Input.elm                 (Form inputs - text, button, checkbox, etc.)
│   ├── Keyed.elm                 (Keyed children for efficient rendering)
│   ├── Lazy.elm                  (Lazy rendering optimization)
│   └── Region.elm                (ARIA/accessibility regions)
└── Internal/
    ├── Flag.elm                  (Bit flags for attribute tracking)
    ├── Grid.elm                  (CSS Grid layout support)
    ├── Model.elm                 (Core types and rendering - 3551 lines)
    └── Style.elm                 (CSS generation and static styles - 1799 lines)
```

### Target Gleam Structure

```
lustre_stylish/src/
├── lustre_stylish.gleam          (Main public API, re-exports)
├── lustre_stylish/
│   ├── element.gleam             (Core element creation functions)
│   ├── element/
│   │   ├── background.gleam      
│   │   ├── border.gleam          
│   │   ├── events.gleam          
│   │   ├── font.gleam            
│   │   ├── input.gleam           
│   │   ├── keyed.gleam           
│   │   ├── lazy.gleam            
│   │   └── region.gleam          
│   └── internal/
│       ├── flag.gleam            
│       ├── grid.gleam            
│       ├── model.gleam           
│       └── style.gleam           
```

---

## Translation Strategy

### Phase 1: Core Infrastructure (Foundation)
**Goal:** Establish the type system and internal machinery

#### 1.1 Internal Types (`internal/model.gleam`)
**Status:** ✅ Complete  
**Elm Source:** `Internal/Model.elm` (lines 1-400)  
**Actual LOC:** ~420 lines

**Tasks:**
- [x] Define core types:
  - [x] `Element(msg)` - Main element type
  - [x] `Attribute(msg)` - Attribute type
  - [x] `Length` - Sizing type (Px, Fill, Content, etc.)
  - [x] `Color` - RGBA color type
  - [x] `LayoutContext` - Row, Column, El, Grid, etc.
  - [x] `Style` - CSS style representation
  - [x] `Transformation` - Transforms (rotate, scale, move)
  - [x] `Font` - Font family types
  - [x] `Description` - ARIA descriptions
- [x] Define attribute tracking:
  - [x] `Aligned` - Alignment state
  - [x] `HAlign`, `VAlign` - Horizontal/vertical alignment
  - [x] `Location` - Nearby element positioning
  - [x] `NodeName` - HTML node name handling
- [x] Define rendering types:
  - [x] `EmbedStyle` - Stylesheet embedding modes
  - [x] `RenderMode` - Static/dynamic stylesheet options
  - [x] `Children` - Keyed vs Unkeyed children
  - [x] `NearbyChildren` - Behind/InFront elements
  - [x] `Gathered` - Collected attributes during rendering

**Translation Notes:**
- ✅ Elm's union types → Gleam custom types
- ✅ Elm's type aliases → Gleam type aliases
- ✅ Elm's extensible records → Gleam records (non-extensible)
- ✅ Preserved discriminated unions for pattern matching
- ⚠️  Renamed `Option` type to `LayoutOption` to avoid conflict with gleam/option

#### 1.2 Flag System (`internal/flag.gleam`)
**Status:** ✅ Complete  
**Elm Source:** `Internal/Flag.elm`  
**Actual LOC:** ~330 lines

**Tasks:**
- [x] Implement bit flag system for attribute tracking
- [x] Create flag constants for each attribute type (49 flags total)
- [x] Implement flag operations:
  - [x] `present(flag, field)` - Check if flag is set
  - [x] `add(flag, field)` - Add flag to field
  - [x] `none()` - Empty flag field
  - [x] `merge(field1, field2)` - Merge two fields
- [x] Map Elm's Int-based flags to Gleam approach

**Translation Notes:**
- ✅ Used Gleam's `int.bitwise_and`, `int.bitwise_or`, `int.bitwise_shift_left`
- ✅ Implemented log_base_2 helper for value() function
- ✅ All 49 flags defined and mapped correctly

#### 1.3 Style Generation (`internal/style.gleam`)
**Status:** � In Progress (20% complete)  
**Elm Source:** `Internal/Style.elm` (1799 lines)  
**Estimated LOC:** 1800-2000 lines  
**Actual LOC so far:** ~350 lines (foundation)

**Completed:**
- [x] CSS class name constants (all 60+ classes)
- [x] `classes()` function returning class names
- [x] `dot()` helper for CSS selectors
- [x] Internal Rule and Class types
- [x] Rule rendering infrastructure
- [x] Basic `rules()` and `viewport_rules()` functions

**Tasks:**
- [ ] Implement static stylesheet generation:
  - [ ] Base reset styles
  - [ ] Layout classes (row, column, grid, etc.)
  - [ ] Alignment classes
  - [ ] Size classes (width, height, fill, etc.)
  - [ ] Spacing and padding utilities
  - [ ] Font size utilities
  - [ ] Transform utilities
  - [ ] Pseudo-class styles (hover, focus, active)
- [ ] Implement dynamic stylesheet generation:
  - [ ] Style deduplication
  - [ ] CSS rule rendering
  - [ ] Font family handling with adjustments
  - [ ] Shadow rendering
  - [ ] Border rendering
  - [ ] Grid template rendering
- [ ] Generate `viewportRules` (html/body defaults)

**Translation Notes:**
- Large module - consider breaking into sub-modules
- String building is critical path - use efficient concatenation
- Preserve elm-ui's class naming scheme exactly
- ⚠️  Renamed `opaque` to `opaque_class` (Gleam keyword conflict)
- ⚠️  Renamed `test` to `condition` in Supports type (Gleam keyword conflict)

#### 1.4 Core Rendering (`internal/model.gleam` - rendering functions)
**Status:** 🔴 Not Started  
**Elm Source:** `Internal/Model.elm` (lines 400-1800)  
**Estimated LOC:** 1200-1500 lines

**Tasks:**
- [ ] Implement `gatherAttrRecursive`:
  - [ ] Collect attributes from attribute list
  - [ ] Build class names string
  - [ ] Extract styles for dynamic stylesheet
  - [ ] Handle transformations
  - [ ] Process nearby elements
- [ ] Implement `createElement`:
  - [ ] Fold over children
  - [ ] Collect styles from children
  - [ ] Build Styled or Unstyled element
- [ ] Implement `finalizeNode`:
  - [ ] Create VirtualDom nodes
  - [ ] Handle layout context (row/column/el)
  - [ ] Add alignment wrappers when needed
- [ ] Implement `renderWidth` and `renderHeight`:
  - [ ] Generate classes for Length values
  - [ ] Handle Min/Max constraints
  - [ ] Generate flex-grow rules for Fill
- [ ] Implement `embedWith` and `embedKeyed`:
  - [ ] Embed static stylesheet (once)
  - [ ] Generate dynamic stylesheet from collected styles
  - [ ] Deduplicate styles
- [ ] Implement `renderRoot`:
  - [ ] Top-level layout wrapper
  - [ ] Apply root styles (font, color, size)
  - [ ] Embed stylesheets

**Translation Notes:**
- VirtualDom integration with Lustre
- Elm's Html types → Lustre's element types
- Preserve lazy evaluation where possible
- Style deduplication is critical for performance

---

### Phase 2: Public API - Core Elements (`element.gleam`)
**Status:** 🔴 Not Started  
**Elm Source:** `Element.elm` (1687 lines)  
**Estimated LOC:** 1500-1700 lines

#### 2.1 Basic Elements
**Tasks:**
- [ ] `none()` - Empty element
- [ ] `text(String)` - Text node
- [ ] `el(List(Attribute(msg)), Element(msg))` - Single child container

#### 2.2 Layout Elements
**Tasks:**
- [ ] `row(List(Attribute(msg)), List(Element(msg)))` - Horizontal layout
- [ ] `column(List(Attribute(msg)), List(Element(msg)))` - Vertical layout
- [ ] `wrapped_row(List(Attribute(msg)), List(Element(msg)))` - Wrapping horizontal layout

#### 2.3 Text Layout
**Tasks:**
- [ ] `paragraph(List(Attribute(msg)), List(Element(msg)))` - Paragraph with line wrapping
- [ ] `text_column(List(Attribute(msg)), List(Element(msg)))` - Column optimized for text

#### 2.4 Data Tables
**Tasks:**
- [ ] `table` - Table with column definitions
- [ ] `indexed_table` - Table with row indices
- [ ] Column type and builder

#### 2.5 Size Attributes
**Tasks:**
- [ ] `width(Length)` - Set width
- [ ] `height(Length)` - Set height
- [ ] `px(Int)` - Pixel length
- [ ] `fill()` - Fill available space
- [ ] `fill_portion(Int)` - Proportional fill
- [ ] `shrink()` - Content-sized
- [ ] `maximum(Int, Length)` - Max constraint
- [ ] `minimum(Int, Length)` - Min constraint

#### 2.6 Padding & Spacing
**Tasks:**
- [ ] `padding(Int)` - Uniform padding
- [ ] `padding_xy(Int, Int)` - Horizontal/vertical padding
- [ ] `padding_each({top, right, bottom, left})` - Individual padding
- [ ] `spacing(Int)` - Space between children
- [ ] `spacing_xy(Int, Int)` - Horizontal/vertical spacing
- [ ] `space_evenly()` - Distribute space evenly

#### 2.7 Alignment
**Tasks:**
- [ ] `center_x()`, `center_y()` - Center alignment
- [ ] `align_left()`, `align_right()`, `align_top()`, `align_bottom()`

#### 2.8 Transparency & Transforms
**Tasks:**
- [ ] `transparent()`, `alpha(Float)` - Opacity
- [ ] `rotate(Float)`, `scale(Float)` - Transforms
- [ ] `move_up(Int)`, `move_down(Int)`, `move_left(Int)`, `move_right(Int)` - Translation

#### 2.9 Clipping & Scrolling
**Tasks:**
- [ ] `clip()`, `clip_x()`, `clip_y()` - Overflow clipping
- [ ] `scrollbars()`, `scrollbar_x()`, `scrollbar_y()` - Scrolling

#### 2.10 Nearby Elements
**Tasks:**
- [ ] `above(Element(msg))` - Position element above
- [ ] `below(Element(msg))` - Position element below
- [ ] `on_right(Element(msg))` - Position element on right
- [ ] `on_left(Element(msg))` - Position element on left
- [ ] `in_front(Element(msg))` - Position element in front
- [ ] `behind_content(Element(msg))` - Position element behind

#### 2.11 Links & Images
**Tasks:**
- [ ] `link({url, label})` - Standard link
- [ ] `new_tab_link({url, label})` - New tab link
- [ ] `download(url)`, `download_as({url, filename})` - Download links
- [ ] `image({src, description})` - Image element

#### 2.12 Color Helpers
**Tasks:**
- [ ] `rgb(Float, Float, Float)` - RGB color
- [ ] `rgba(Float, Float, Float, Float)` - RGBA color
- [ ] `rgb255(Int, Int, Int)` - RGB with 0-255 values
- [ ] `rgba255(Int, Int, Int, Int)` - RGBA with 0-255 values
- [ ] `from_rgb({r, g, b})` - Convert from record
- [ ] `to_rgb(Color)` - Convert to record

#### 2.13 Layout Function
**Tasks:**
- [ ] `layout(List(Attribute(msg)), Element(msg))` - Root layout with default options
- [ ] `layout_with(List(Option), List(Attribute(msg)), Element(msg))` - Root layout with options
- [ ] Option types:
  - [ ] `no_static_stylesheet()` - Disable static stylesheet
  - [ ] `force_hover()` - Force hover styles (testing)
  - [ ] `no_hover()` - Disable hover styles (mobile)
  - [ ] `focus_style(FocusStyle)` - Custom focus styling

#### 2.14 Utilities
**Tasks:**
- [ ] `map(fn(a) -> b, Element(a))` - Map element messages
- [ ] `map_attribute(fn(a) -> b, Attribute(a))` - Map attribute messages
- [ ] `html(element.Element(msg))` - Embed raw Lustre HTML
- [ ] `html_attribute(attribute.Attribute(msg))` - Embed raw Lustre attribute
- [ ] `explain(Color)` - Debug mode - highlight layout boxes

---

### Phase 3: Element Submodules

#### 3.1 Background (`element/background.gleam`)
**Status:** 🔴 Not Started  
**Elm Source:** `Element/Background.elm`  
**Estimated LOC:** 150-200 lines

**Tasks:**
- [ ] `color(Color)` - Background color
- [ ] `gradient({angle, steps})` - Linear gradient
- [ ] `image(String)` - Background image
- [ ] `tiled(String)` - Tiled background image
- [ ] `tiled_x(String)` - Horizontally tiled
- [ ] `tiled_y(String)` - Vertically tiled

#### 3.2 Border (`element/border.gleam`)
**Status:** 🔴 Not Started  
**Elm Source:** `Element/Border.elm`  
**Estimated LOC:** 200-250 lines

**Tasks:**
- [ ] `color(Color)` - Border color
- [ ] `width(Int)` - Border width (all sides)
- [ ] `width_each({top, right, bottom, left})` - Individual border widths
- [ ] `rounded(Int)` - Border radius (all corners)
- [ ] `rounded_each({top_left, top_right, bottom_left, bottom_right})` - Individual radii
- [ ] `dashed()`, `dotted()`, `solid()` - Border styles
- [ ] `glow(Color, Float)` - Box shadow glow
- [ ] `inner_glow(Color, Float)` - Inner box shadow
- [ ] `shadow({offset, size, blur, color})` - Box shadow

#### 3.3 Font (`element/font.gleam`)
**Status:** 🔴 Not Started  
**Elm Source:** `Element/Font.elm`  
**Estimated LOC:** 300-400 lines

**Tasks:**
- [ ] `color(Color)` - Text color
- [ ] `size(Int)` - Font size
- [ ] `family(List(Font))` - Font family stack
- [ ] Font types:
  - [ ] `serif()`, `sans_serif()`, `monospace()` - Generic families
  - [ ] `typeface(String)` - Specific font name
  - [ ] `external({name, url})` - External font (@import)
  - [ ] `font_with({name, adjustments, variants})` - Font with adjustments
- [ ] `align_left()`, `align_right()`, `center()`, `justify()` - Text alignment
- [ ] `letter_spacing(Float)` - Letter spacing
- [ ] `word_spacing(Float)` - Word spacing
- [ ] `underline()`, `strike()` - Text decoration
- [ ] `italic()` - Font style
- [ ] `light()`, `regular()`, `medium()`, `semi_bold()`, `bold()`, `heavy()` - Font weights
- [ ] `variant(FontVariant)` - Font variants (small-caps, etc.)
- [ ] `glow(Color, Float)` - Text shadow glow
- [ ] `shadow({offset, blur, color})` - Text shadow

#### 3.4 Input (`element/input.gleam`)
**Status:** 🔴 Not Started  
**Elm Source:** `Element/Input.elm`  
**Estimated LOC:** 500-600 lines

**Tasks:**
- [ ] `button({on_press, label})` - Button
- [ ] `text({on_change, text, placeholder, label})` - Text input
- [ ] `multiline({on_change, text, placeholder, label, spellcheck})` - Textarea
- [ ] `username({on_change, text, placeholder, label})` - Username input
- [ ] `new_password({on_change, text, placeholder, label, show})` - New password input
- [ ] `current_password({on_change, text, placeholder, label, show})` - Current password input
- [ ] `email({on_change, text, placeholder, label})` - Email input
- [ ] `search({on_change, text, placeholder, label})` - Search input
- [ ] `checkbox({on_check, checked, icon, label})` - Checkbox
- [ ] `radio({on_select, options, selected, label})` - Radio buttons
- [ ] `slider({on_change, min, max, value, label, thumb})` - Slider
- [ ] Label types and positioning
- [ ] Placeholder types
- [ ] Spellcheck options

#### 3.5 Events (`element/events.gleam`)
**Status:** 🔴 Not Started  
**Elm Source:** `Element/Events.elm`  
**Estimated LOC:** 100-150 lines

**Tasks:**
- [ ] `on_click(msg)` - Click event
- [ ] `on_double_click(msg)` - Double click event
- [ ] `on_mouse_down(msg)` - Mouse down event
- [ ] `on_mouse_up(msg)` - Mouse up event
- [ ] `on_mouse_enter(msg)` - Mouse enter event
- [ ] `on_mouse_leave(msg)` - Mouse leave event
- [ ] `on_focus(msg)` - Focus event
- [ ] `on_lose_focus(msg)` - Blur event

#### 3.6 Region (`element/region.gleam`)
**Status:** 🔴 Not Started  
**Elm Source:** `Element/Region.elm`  
**Estimated LOC:** 100-150 lines

**Tasks:**
- [ ] `description(String)` - ARIA description
- [ ] `heading(Int)` - Heading level (h1-h6)
- [ ] `main_content()` - Main content region
- [ ] `navigation()` - Navigation region
- [ ] `footer()` - Footer region
- [ ] `aside()` - Complementary content
- [ ] `announce()` - Live region (polite)
- [ ] `announce_urgently()` - Live region (assertive)

#### 3.7 Keyed (`element/keyed.gleam`)
**Status:** 🔴 Not Started  
**Elm Source:** `Element/Keyed.elm`  
**Estimated LOC:** 100-150 lines

**Tasks:**
- [ ] `row(List(Attribute(msg)), List(#(String, Element(msg))))` - Keyed row
- [ ] `column(List(Attribute(msg)), List(#(String, Element(msg))))` - Keyed column
- [ ] `wrapped_row(List(Attribute(msg)), List(#(String, Element(msg))))` - Keyed wrapped row

#### 3.8 Lazy (`element/lazy.gleam`)
**Status:** 🔴 Not Started  
**Elm Source:** `Element/Lazy.elm`  
**Estimated LOC:** 50-100 lines

**Tasks:**
- [ ] `lazy(fn() -> Element(msg))` - Lazy element (0 args)
- [ ] `lazy2(fn(a) -> Element(msg), a)` - Lazy element (1 arg)
- [ ] `lazy3(fn(a, b) -> Element(msg), a, b)` - Lazy element (2 args)
- [ ] `lazy4(fn(a, b, c) -> Element(msg), a, b, c)` - Lazy element (3 args)
- [ ] `lazy5(fn(a, b, c, d) -> Element(msg), a, b, c, d)` - Lazy element (4 args)

---

### Phase 4: Grid Support (`internal/grid.gleam`)
**Status:** 🔴 Not Started  
**Elm Source:** `Internal/Grid.elm`  
**Estimated LOC:** 300-400 lines

**Tasks:**
- [ ] Implement CSS Grid layout support
- [ ] Grid template generation
- [ ] Cell positioning
- [ ] Spanning rows/columns
- [ ] Grid gap/spacing

---

## Translation Guidelines

### Elm → Gleam Naming Conventions

| Elm | Gleam | Example |
|-----|-------|---------|
| `camelCase` | `snake_case` | `onClick` → `on_click` |
| Type constructors | Type constructors | `Just x` → `Some(x)` |
| Module names | Module names | `Element.Font` → `element/font` |
| `exposing (..)` | Public functions | Explicit exports |

### Type Translations

| Elm Type | Gleam Type | Notes |
|----------|------------|-------|
| `type alias` | `pub type` | Gleam has no type aliases for custom types |
| `Maybe a` | `Option(a)` | Use `gleam/option` |
| `Result e a` | `Result(a, e)` | Note: order reversed! |
| `List a` | `List(a)` | Use `gleam/list` |
| `String` | `String` | Direct mapping |
| `Int` | `Int` | Direct mapping |
| `Float` | `Float` | Direct mapping |
| `Bool` | `Bool` | Direct mapping |
| `()` | `Nil` | Unit type |
| `Cmd msg` | `Effect(msg)` | Lustre effects |
| `Html msg` | `Element(msg)` | Lustre elements |

### Pattern Matching

Elm's exhaustive pattern matching → Gleam's exhaustive pattern matching (very similar!)

### Recursive Functions

Elm allows direct recursion → Gleam requires tail-call optimization awareness

### Module Organization

- Elm's nested module exposure → Gleam's file-based modules
- `Internal.*` modules remain internal (not in `gleam.toml` exports)

---

## Testing Strategy

### Unit Tests
**Location:** `test/`

**Priority Modules to Test:**
1. `internal/flag.gleam` - Flag operations
2. `internal/model.gleam` - Type transformations
3. `internal/style.gleam` - CSS generation
4. Color functions - RGBA conversions
5. Length calculations - Min/Max/Fill logic

### Integration Tests
**Goal:** Ensure rendering matches elm-ui output

**Approach:**
1. Port elm-ui examples to lustre_stylish
2. Compare generated HTML structure
3. Compare generated CSS classes
4. Visual regression testing (screenshot comparison)

### Test Files from elm-ui
- `tests/` - Port existing test suite
- `tests-rendering/` - Port rendering tests
- `benchmarks/` - Port performance benchmarks

---

## Performance Considerations

### Critical Paths (from elm-ui experience)
1. **Attribute gathering** - `gatherAttrRecursive` is called for every element
2. **Style deduplication** - `reduceStyles` must be fast (use Set for O(1) lookups)
3. **CSS generation** - String concatenation (use StringBuilder pattern)
4. **Layout rendering** - VirtualDom node creation

### Optimization Strategies
1. Use tail-recursive functions where possible
2. Minimize allocations in hot paths
3. Leverage Gleam's immutable data structures efficiently
4. Consider using `gleam/dict` and `gleam/set` for lookups
5. Profile with real-world usage

---

## Documentation Plan

### API Documentation
- [ ] Module-level docs for each public module
- [ ] Function-level docs with examples
- [ ] Type documentation
- [ ] Port elm-ui's excellent documentation

### Guides
- [ ] Getting Started guide
- [ ] Migration guide (from elm-ui)
- [ ] Layout guide
- [ ] Styling guide
- [ ] Performance guide

### Examples
- [ ] Basic examples (layouts, text, colors)
- [ ] Form examples (all input types)
- [ ] Real-world examples (todo app, dashboard, etc.)
- [ ] Port elm-ui examples

---

## Success Criteria

### Functional Parity
- [ ] All elm-ui public API functions implemented
- [ ] Identical rendering output (HTML structure)
- [ ] Identical CSS generation
- [ ] All examples ported and working

### Performance Parity
- [ ] Comparable or better render performance
- [ ] Comparable or better style generation performance
- [ ] Memory usage within 20% of elm-ui

### Quality
- [ ] 80%+ test coverage
- [ ] All tests passing
- [ ] Documentation complete
- [ ] Zero compiler warnings

---

## Timeline Estimate

### Phase 1: Core Infrastructure (4-6 weeks)
- Week 1-2: Internal types and flags
- Week 3-4: Style generation
- Week 5-6: Core rendering

### Phase 2: Public API (3-4 weeks)
- Week 1-2: Basic elements, layout, sizing
- Week 3-4: Alignment, transforms, colors, utilities

### Phase 3: Submodules (4-5 weeks)
- Week 1: Background, Border
- Week 2: Font
- Week 3: Input
- Week 4: Events, Region, Keyed, Lazy

### Phase 4: Grid & Polish (2-3 weeks)
- Week 1: Grid implementation
- Week 2-3: Testing, documentation, examples

**Total Estimate: 13-18 weeks** (3-4.5 months)

---

## Risk Assessment

### High Risk
1. **VirtualDom integration** - Lustre's VirtualDom may differ from Elm's
2. **Performance** - Gleam compilation may have different characteristics
3. **Type system differences** - Some Elm patterns may not translate directly

### Medium Risk
1. **Lazy evaluation** - Gleam is strict, Elm is lazy
2. **Extensible records** - Elm has them, Gleam doesn't
3. **Bitwise operations** - Flag system may need rework

### Low Risk
1. **Naming conventions** - Straightforward translation
2. **Pattern matching** - Very similar between languages
3. **Basic types** - Direct mapping

---

## Notes

### Differences from lustre_elephants
- **Direct translation** vs reimagining
- **File-for-file mapping** vs consolidated modules
- **Preserve elm-ui names** vs new naming
- **Maintain elm-ui architecture** vs new architecture

### Why Direct Translation?
1. **Proven design** - elm-ui's architecture is battle-tested
2. **Migration path** - Easier for elm-ui users to adopt
3. **Documentation reuse** - Can adapt existing docs
4. **Bug-for-bug** - Understand elm-ui's quirks first, improve later

### Future Enhancements (Post-v1.0)
- Gleam-specific optimizations
- Additional features beyond elm-ui
- Better Lustre integration
- Enhanced developer experience

---

## Getting Started

### Next Steps
1. ✅ Create project plan (this document)
2. ✅ Set up project structure
3. ✅ Create `internal/flag.gleam`
4. ✅ Create `internal/model.gleam` (types only)
5. 🔄 Create `internal/style.gleam` (static stylesheet)

### Development Workflow
1. Pick a module from the plan
2. Read the Elm source carefully
3. Translate types first
4. Translate functions one-by-one
5. Write tests
6. Document
7. Move to next module

---

*Last Updated: 2026-01-16*
*Status: Phase 1 - In Progress (1.1 ✅, 1.2 ✅, 1.3 🔄)*
