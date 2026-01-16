# Type Mappings: elm-ui → lustre_stylish

This document tracks the type translations from elm-ui to lustre_stylish, ensuring all types are properly reflected in the Gleam implementation.

## Status: ✅ Complete

All types from elm-ui's internal modules have been translated to Gleam.

## Internal.Style Types

| Elm Type | Gleam Type | Location | Status | Notes |
|----------|------------|----------|--------|-------|
| `Class` | `Class` | internal/style.gleam | ✅ | Internal CSS class representation |
| `Rule` | `Rule` | internal/style.gleam | ✅ | 7 variants for CSS rules |
| `StyleClasses` | `StyleClasses` | internal/style.gleam | ✅ | 10 variants (Root, Any, Single, etc.) |
| `Location` | `Location` | internal/style.gleam | ✅ | 6 variants for nearby elements |
| `Alignment` | `Alignment` | internal/style.gleam | ✅ | 6 alignment options |
| `SelfDescriptor` | `SelfDescriptor` | internal/style.gleam | ✅ | Wraps Alignment for self-alignment |
| `ContentDescriptor` | `ContentDescriptor` | internal/style.gleam | ✅ | Wraps Alignment for content alignment |
| `Intermediate` | `Intermediate` | internal/style.gleam | ✅ | CSS generation intermediate representation |

## Internal.Model Types

| Elm Type | Gleam Type | Location | Status | Notes |
|----------|------------|----------|--------|-------|
| `Element msg` | `Element(msg)` | internal/model.gleam | ✅ | 4 variants |
| `EmbedStyle` | `EmbedStyle` | internal/model.gleam | ✅ | 3 variants |
| `LayoutContext` | `LayoutContext` | internal/model.gleam | ✅ | 4 variants |
| `Aligned` | `Aligned` | internal/model.gleam | ✅ | Phantom type |
| `HAlign` | `HAlign` | internal/model.gleam | ✅ | 3 variants |
| `VAlign` | `VAlign` | internal/model.gleam | ✅ | 3 variants |
| `Style` | `Style` | internal/model.gleam | ✅ | 13 variants |
| `Transformation` | `Transformation` | internal/model.gleam | ✅ | 3 variants |
| `PseudoClass` | `PseudoClass` | internal/model.gleam | ✅ | 3 variants (Focus, Hover, Active) |
| `Adjustment` (alias) | `Adjustment` | internal/model.gleam | ✅ | Type alias → Type |
| `Font` | `Font` | internal/model.gleam | ✅ | 6 variants |
| `Variant` | `Variant` | internal/model.gleam | ✅ | Multiple font variants |
| `Property` | `Property` | internal/model.gleam | ✅ | Multiple CSS properties |
| `XYZ` (alias) | `XYZ` | internal/model.gleam | ✅ | Type alias |
| `Angle` (alias) | `Angle` | internal/model.gleam | ✅ | Type alias |
| `Attribute aligned msg` | `Attribute(aligned, msg)` | internal/model.gleam | ✅ | 11 variants |
| `TransformComponent` | `TransformComponent` | internal/model.gleam | ✅ | Transform operations |
| `Description` | `Description` | internal/model.gleam | ✅ | Accessibility descriptions |
| `Length` | `Length` | internal/model.gleam | ✅ | 5 variants (Px, Content, Fill, Min, Max) |
| `Axis` | `Axis` | internal/model.gleam | ✅ | 3 variants (XAxis, YAxis, AllAxis) |
| `Location` | `Location` | internal/model.gleam | ✅ | 6 variants (Above, Below, etc.) |

## Internal.Flag Types

| Elm Type | Gleam Type | Location | Status | Notes |
|----------|------------|----------|--------|-------|
| `Field` | `Field` | internal/flag.gleam | ✅ | Two Int bitfields |
| `Flag` | `Flag` | internal/flag.gleam | ✅ | Flag(Int) or Second(Int) |

## Key Adaptations

### Keyword Conflicts
- `Option` → `LayoutOption` (conflict with gleam/option)
- `opaque` → `opaque_class` (Gleam keyword)
- `test` → `condition` (Gleam keyword)

### Type Alias Handling
Elm's `type alias` becomes Gleam's `pub type`:
```elm
-- Elm
type alias Adjustment =
    { capital : Float
    , lowercase : Float
    , baseline : Float
    , descender : Float
    }
```

```gleam
// Gleam
pub type Adjustment {
  Adjustment(
    capital: Float,
    lowercase: Float,
    baseline: Float,
    descender: Float,
  )
}
```

### Phantom Types
Elm's phantom types are preserved:
```elm
-- Elm
type Aligned
    = Aligned
```

```gleam
// Gleam
pub type Aligned {
  Aligned
}
```

## Helper Functions Added

### internal/style.gleam
- `alignments() -> List(Alignment)` - All alignment options
- `locations() -> List(Location)` - All location options
- `self_name(SelfDescriptor) -> String` - Get CSS class for self alignment
- `content_name(ContentDescriptor) -> String` - Get CSS class for content alignment
- `empty_intermediate(String, String) -> Intermediate` - Create empty intermediate

## Verification

✅ All types compile without errors
✅ All type variants match elm-ui's structure
✅ All helper functions implemented
✅ Keyword conflicts resolved
✅ Documentation complete

## Build Status

```
gleam build
   Compiled in 0.33s
```

No errors, no warnings (except expected unused code warnings for incomplete implementation).
