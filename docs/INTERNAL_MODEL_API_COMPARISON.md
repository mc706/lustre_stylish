# Internal.Model API Comparison

This document compares the exposed members in elm-ui's `Internal.Model` with the public functions and types in lustre_stylish's `internal/model`.

## Summary

| Category | Elm-UI | Lustre Stylish | Status |
|----------|--------|----------------|--------|
| **Types** | 33 | 25+ | ✅ Most Implemented |
| **Functions** | 62 | 21 | ⚠️ Partial |
| **Coverage** | - | ~60% | 🚧 In Progress |

---

## Type Comparison

### ✅ Types Implemented in Both

| Elm-UI Type | Lustre Stylish Type | Notes |
|-------------|---------------------|-------|
| `Aligned(..)` | `Aligned` | Identical |
| `Angle` | `Angle` | Identical (type alias) |
| `Attribute(..)` | `Attribute(aligned, msg)` | Gleam version is parameterized |
| `Axis(..)` | `Axis` | Identical |
| `Children(..)` | `Children(a)` | Identical |
| `Color(..)` | `Color` | Identical |
| `Description(..)` | `Description` | Identical |
| `Element(..)` | `Element(msg)` | Identical structure |
| `EmbedStyle(..)` | `EmbedStyle` | Identical |
| `FocusStyle` | `FocusStyle` | Identical |
| `Font(..)` | `Font` | Identical |
| `Gathered` | `Gathered(msg)` | Identical |
| `HAlign(..)` | `HAlign` | Identical |
| `HoverSetting(..)` | `HoverSetting` | Identical |
| `LayoutContext(..)` | `LayoutContext` | Identical |
| `Length(..)` | `Length` | Identical |
| `Location(..)` | `Location` | Identical |
| `NearbyChildren(..)` | `NearbyChildren(msg)` | Identical |
| `NodeName(..)` | `NodeName` | Identical |
| `Padding(..)` | `Padding` | Identical |
| `Property(..)` | `Property` | Identical |
| `PseudoClass(..)` | `PseudoClass` | Identical |
| `RenderMode(..)` | `RenderMode` | Identical |
| `Shadow` | `Shadow` | Identical (type alias vs record) |
| `Spacing(..)` | `Spacing` | Identical |
| `Style(..)` | `Style` | Identical |
| `TransformComponent(..)` | `TransformComponent` | Identical |
| `Transformation(..)` | `Transformation` | Identical |
| `VAlign(..)` | `VAlign` | Identical |
| `Variant(..)` | `Variant` | Identical |
| `XYZ` | `XYZ` | Identical (type alias) |

### ⚠️ Type Differences

| Elm-UI | Lustre Stylish | Difference |
|--------|----------------|------------|
| `Option(..)` | `LayoutOption` | Renamed to avoid conflict with Gleam's Option |
| `OptionRecord` | `OptionRecord` | Same structure |

### ❌ Types Not Yet Exposed in Lustre Stylish

None - all core types are present!

---

## Function Comparison

### ✅ Functions Implemented

| Elm-UI Function | Lustre Stylish Function | Status |
|-----------------|-------------------------|--------|
| `addNodeName` | `add_node_name` | ✅ Implemented |
| `alignXName` | `align_x_name` | ✅ Implemented |
| `alignYName` | `align_y_name` | ✅ Implemented |
| `composeTransformation` | `compose_transformation` | ✅ Implemented |
| `createElement` | `create_element` | ✅ Implemented |
| `finalizeNode` | `finalize_node` | ✅ Implemented |
| `floatClass` | `float_class` | ✅ Implemented |
| `formatColor` | `format_color` | ✅ Implemented |
| `formatColorClass` | `format_color_class` | ✅ Implemented |
| `formatDropShadow` | `format_drop_shadow` | ✅ Implemented |
| `formatTextShadow` | `format_text_shadow` | ✅ Implemented |
| `gatherAttrRecursive` | `gather_attr_recursive` | ✅ Implemented |
| `getStyleName` | `get_style_name` | ✅ Implemented |
| `lengthClassName` | `length_class_name` | ✅ Implemented |
| `paddingNameFloat` | `padding_name_float` | ✅ Implemented |
| `renderHeight` | `render_height` | ✅ Implemented |
| `renderWidth` | `render_width` | ✅ Implemented |
| `spacingName` | `spacing_name` | ✅ Implemented |
| - | `transform_class` | ✅ New helper |
| - | `transform_value` | ✅ New helper |
| - | `skippable` | ✅ New helper |

**Total: 21 functions implemented**

---

### ❌ Functions NOT Yet Implemented

| Elm-UI Function | Purpose | Priority |
|-----------------|---------|----------|
| `addWhen` | Conditional attribute | 🔴 High |
| `asColumn` | Layout context helper | 🔴 High |
| `asEl` | Layout context helper | 🔴 High |
| `asGrid` | Layout context helper | 🔴 High |
| `asParagraph` | Layout context helper | 🔴 High |
| `asRow` | Layout context helper | 🔴 High |
| `asTextColumn` | Layout context helper | 🔴 High |
| `boxShadowClass` | Shadow class generation | 🟡 Medium |
| `columnClass` | Column class string | 🟡 Medium |
| `contextClasses` | Context class list | 🔴 High |
| `defaultOptions` | Default OptionRecord | 🔴 High |
| `div` | Create div element | 🔴 High |
| `element` | Create generic element | 🔴 High |
| `embedKeyed` | Embed keyed children | 🔴 High |
| `embedWith` | Embed with options | 🔴 High |
| `extractSpacingAndPadding` | Parse spacing/padding | 🟡 Medium |
| `filter` | Filter attributes | 🟡 Medium |
| `focusDefaultStyle` | Default focus style | 🟡 Medium |
| `formatBoxShadow` | Format box shadow | 🟡 Medium |
| `get` | Get attribute value | 🟡 Medium |
| `getHeight` | Extract height | 🟡 Medium |
| `getSpacing` | Extract spacing | 🟡 Medium |
| `getWidth` | Extract width | 🟡 Medium |
| `gridClass` | Grid class string | 🟡 Medium |
| `htmlClass` | HTML class constant | 🔴 High |
| `isContent` | Check if content length | 🟡 Medium |
| `map` | Map over element | 🔴 High |
| `mapAttr` | Map over attribute | 🔴 High |
| `mapAttrFromStyle` | Map style to attr | 🟡 Medium |
| `noStyleSheet` | No stylesheet embed | 🔴 High |
| `onlyStyles` | Extract only styles | 🟡 Medium |
| `optionsToRecord` | Convert options | 🔴 High |
| `paddingName` | Padding class (Int) | 🟡 Medium |
| `pageClass` | Page class string | 🟡 Medium |
| `paragraphClass` | Paragraph class string | 🟡 Medium |
| `reduceRecursive` | Reduce attributes | 🟡 Medium |
| `reduceStyles` | Reduce styles | 🔴 High |
| `reduceStylesRecursive` | Reduce styles recursively | 🟡 Medium |
| `removeNever` | Remove Never type | 🟢 Low (type system) |
| `renderFontClassName` | Render font class | 🟡 Medium |
| `renderRoot` | Render root element | 🔴 High |
| `renderVariant` | Render variant | 🟡 Medium |
| `rootStyle` | Root stylesheet | 🔴 High |
| `rowClass` | Row class string | 🟡 Medium |
| `singleClass` | Single class helper | 🟡 Medium |
| `tag` | HTML tag helper | 🔴 High |
| `textShadowClass` | Text shadow class | 🟡 Medium |
| `toHtml` | Convert to HTML | 🔴 High |

**Total: 41 functions missing**

---

## Analysis by Category

### 🎯 Critical Functions Needed (Priority 🔴)

These are essential for basic functionality:

1. **Element Creation**
   - `div`, `element`, `tag`
   - `embedKeyed`, `embedWith`
   - `toHtml`

2. **Layout Context Helpers**
   - `asColumn`, `asRow`, `asEl`
   - `asGrid`, `asParagraph`, `asTextColumn`

3. **Class Generation**
   - `htmlClass`, `contextClasses`
   - `columnClass`, `rowClass`, `gridClass`
   - `paragraphClass`, `pageClass`

4. **Options & Configuration**
   - `defaultOptions`, `optionsToRecord`
   - `noStyleSheet`

5. **Style Management**
   - `renderRoot`, `rootStyle`
   - `reduceStyles`

6. **Transformations**
   - `map`, `mapAttr`
   - `addWhen`

### 🟡 Supporting Functions (Priority Medium)

These enhance functionality but aren't critical:

1. **Class Helpers**
   - `boxShadowClass`, `textShadowClass`
   - `singleClass`, `paddingName`

2. **Extractors**
   - `getWidth`, `getHeight`, `getSpacing`
   - `extractSpacingAndPadding`

3. **Utilities**
   - `filter`, `get`, `onlyStyles`
   - `isContent`, `formatBoxShadow`

4. **Style Reducers**
   - `reduceRecursive`, `reduceStylesRecursive`
   - `mapAttrFromStyle`

5. **Font & Variant**
   - `renderFontClassName`, `renderVariant`

### 🟢 Low Priority (Not Critical)

- `removeNever` - Type system difference between Elm and Gleam
- `focusDefaultStyle` - Can use inline default

---

## Implementation Status by Phase

### Phase 1: Core Types ✅
**Status: COMPLETE**
- All 33 types implemented
- Type system fully translated from Elm to Gleam

### Phase 2: Basic Functions 🚧
**Status: IN PROGRESS (34% complete)**
- ✅ 21 of 62 functions implemented
- ❌ 41 functions remaining

### Phase 3: Advanced Features ⏳
**Status: NOT STARTED**
- Element mapping and transformation
- Style reduction and optimization
- Advanced rendering

---

## Recommended Implementation Order

### Immediate (Sprint 1)
1. `defaultOptions` / `optionsToRecord`
2. `noStyleSheet` / `embedKeyed` / `embedWith`
3. `div` / `element` / `tag`
4. `toHtml`

### Short-term (Sprint 2)
5. Layout context helpers (`asRow`, `asColumn`, etc.)
6. Class constants (`htmlClass`, `contextClasses`, etc.)
7. `renderRoot` / `rootStyle`
8. `map` / `mapAttr`

### Medium-term (Sprint 3)
9. Style reducers (`reduceStyles`, `reduceRecursive`)
10. Extractors (`getWidth`, `getHeight`, etc.)
11. Shadow helpers (`boxShadowClass`, `textShadowClass`)
12. Font/variant rendering

### Long-term (Sprint 4)
13. Advanced utilities (`filter`, `get`, `onlyStyles`)
14. Style optimization functions
15. Edge case handlers

---

## Notes

### Gleam vs Elm Differences

1. **Naming**: Gleam uses `snake_case`, Elm uses `camelCase`
2. **Options**: Gleam's `Option(a)` conflicts, so we use `LayoutOption`
3. **Type Parameters**: Gleam requires explicit type parameters (e.g., `Element(msg)`)
4. **Result vs Maybe**: Different error handling patterns
5. **No `Never` type**: Gleam doesn't have Elm's `Never` type

### Coverage Metrics

- **Types**: 100% (33/33) ✅
- **Functions**: 34% (21/62) 🚧
- **Overall API**: 58% (54/95) 🚧

### Next Steps

1. Implement critical functions from Sprint 1
2. Add comprehensive tests for each function
3. Document public API differences
4. Create migration guide from elm-ui to lustre_stylish
