//// Border styling functions for lustre_stylish.
////
//// This module provides functions for styling borders, including:
//// - Border color and width
//// - Border styles (solid, dashed, dotted)
//// - Rounded corners
//// - Box shadows and glows
////
//// ## Example
////
//// ```gleam
//// import lustre_stylish as el
//// import lustre/stylish/border
////
//// el.el([
////   border.color(el.rgb(0.5, 0.5, 0.5)),
////   border.width(2),
////   border.rounded(8),
////   border.solid(),
//// ], el.text("Bordered box"))
//// ```

import gleam/float
import gleam/int
import lustre/stylish/internal/classes
import lustre/stylish/internal/flag
import lustre/stylish/internal/model

/// An attribute that can be attached to an element.
pub type Attribute(msg) =
  model.Attribute(model.Aligned, msg)

/// Configuration for a box shadow.
pub type ShadowConfig {
  ShadowConfig(
    offset: #(Float, Float),
    size: Float,
    blur: Float,
    color: model.Color,
  )
}

/// Configuration for rounded corners on each side.
pub type RoundEachConfig {
  RoundEachConfig(
    top_left: Int,
    top_right: Int,
    bottom_left: Int,
    bottom_right: Int,
  )
}

/// Configuration for border width on each side.
pub type WidthEachConfig {
  WidthEachConfig(top: Int, right: Int, bottom: Int, left: Int)
}

// ---- BORDER COLOR ----

/// Set the border color.
///
/// ## Example
///
/// ```gleam
/// el.el([border.color(el.rgb(0.0, 0.0, 0.0))], el.text("Black border"))
/// ```
pub fn color(border_color: model.Color) -> Attribute(msg) {
  model.StyleClass(
    flag.border_color,
    model.Colored(
      "bc-" <> model.format_color_class(border_color),
      "border-color",
      border_color,
    ),
  )
}

// ---- BORDER WIDTH ----

/// Set border width on all sides.
///
/// ## Example
///
/// ```gleam
/// el.el([border.width(2)], el.text("2px border all around"))
/// ```
pub fn width(size: Int) -> Attribute(msg) {
  model.StyleClass(
    flag.border_style,
    model.BorderWidth("b-" <> int.to_string(size), size, size, size, size),
  )
}

/// Set horizontal and vertical border widths.
///
/// ## Example
///
/// ```gleam
/// el.el([border.width_xy(2, 4)], el.text("2px horizontal, 4px vertical"))
/// ```
pub fn width_xy(x: Int, y: Int) -> Attribute(msg) {
  model.StyleClass(
    flag.border_style,
    model.BorderWidth(
      "b-" <> int.to_string(x) <> "-" <> int.to_string(y),
      y,
      x,
      y,
      x,
    ),
  )
}

/// Set border width on each side independently.
///
/// ## Example
///
/// ```gleam
/// el.el([
///   border.width_each(WidthEachConfig(
///     top: 1,
///     right: 2,
///     bottom: 3,
///     left: 4,
///   ))
/// ], el.text("Custom borders"))
/// ```
pub fn width_each(config: WidthEachConfig) -> Attribute(msg) {
  // Optimize common cases
  case
    config.top == config.bottom && config.left == config.right,
    config.top == config.right
  {
    True, True -> width(config.top)
    True, False -> width_xy(config.left, config.top)
    False, _ ->
      model.StyleClass(
        flag.border_style,
        model.BorderWidth(
          "b-"
            <> int.to_string(config.top)
            <> "-"
            <> int.to_string(config.right)
            <> "-"
            <> int.to_string(config.bottom)
            <> "-"
            <> int.to_string(config.left),
          config.top,
          config.right,
          config.bottom,
          config.left,
        ),
      )
  }
}

// ---- BORDER STYLES ----

/// Solid border line.
///
/// ## Example
///
/// ```gleam
/// el.el([border.width(2), border.solid], el.text("Solid border"))
/// ```
pub const solid: Attribute(msg) = model.Class(
  flag.border_style,
  classes.border_solid,
)

/// Dashed border line.
///
/// ## Example
///
/// ```gleam
/// el.el([border.width(2), border.dashed], el.text("Dashed border"))
/// ```
pub const dashed: Attribute(msg) = model.Class(
  flag.border_style,
  classes.border_dashed,
)

/// Dotted border line.
///
/// ## Example
///
/// ```gleam
/// el.el([border.width(2), border.dotted], el.text("Dotted border"))
/// ```
pub const dotted: Attribute(msg) = model.Class(
  flag.border_style,
  classes.border_dotted,
)

// ---- ROUNDED CORNERS ----

/// Round all corners equally.
///
/// ## Example
///
/// ```gleam
/// el.el([border.rounded(8)], el.text("Rounded corners"))
/// ```
pub fn rounded(radius: Int) -> Attribute(msg) {
  model.StyleClass(
    flag.border_round,
    model.Single(
      "br-" <> int.to_string(radius),
      "border-radius",
      int.to_string(radius) <> "px",
    ),
  )
}

/// Round each corner independently.
///
/// ## Example
///
/// ```gleam
/// el.el([
///   border.round_each(RoundEachConfig(
///     top_left: 0,
///     top_right: 8,
///     bottom_left: 8,
///     bottom_right: 0,
///   ))
/// ], el.text("Custom rounded corners"))
/// ```
pub fn round_each(config: RoundEachConfig) -> Attribute(msg) {
  model.StyleClass(
    flag.border_round,
    model.Single(
      "br-"
        <> int.to_string(config.top_left)
        <> "-"
        <> int.to_string(config.top_right)
        <> "-"
        <> int.to_string(config.bottom_left)
        <> "-"
        <> int.to_string(config.bottom_right),
      "border-radius",
      int.to_string(config.top_left)
        <> "px "
        <> int.to_string(config.top_right)
        <> "px "
        <> int.to_string(config.bottom_right)
        <> "px "
        <> int.to_string(config.bottom_left)
        <> "px",
    ),
  )
}

// ---- SHADOWS ----

/// A glowing effect around the element.
///
/// This is a convenience function that creates a shadow with no offset.
///
/// ## Example
///
/// ```gleam
/// el.el([border.glow(el.rgb(0.0, 0.5, 1.0), 4.0)], el.text("Glowing!"))
/// ```
pub fn glow(glow_color: model.Color, size: Float) -> Attribute(msg) {
  shadow(ShadowConfig(
    offset: #(0.0, 0.0),
    size: size,
    blur: size *. 2.0,
    color: glow_color,
  ))
}

/// An inner glowing effect.
///
/// ## Example
///
/// ```gleam
/// el.el([border.inner_glow(el.rgb(1.0, 1.0, 1.0), 2.0)], el.text("Inner glow"))
/// ```
pub fn inner_glow(glow_color: model.Color, size: Float) -> Attribute(msg) {
  inner_shadow(ShadowConfig(
    offset: #(0.0, 0.0),
    size: size,
    blur: size *. 2.0,
    color: glow_color,
  ))
}

/// Add a drop shadow to the element.
///
/// ## Example
///
/// ```gleam
/// el.el([
///   border.shadow(ShadowConfig(
///     offset: #(2.0, 2.0),
///     size: 0.0,
///     blur: 4.0,
///     color: el.rgba(0.0, 0.0, 0.0, 0.3),
///   ))
/// ], el.text("Drop shadow"))
/// ```
pub fn shadow(config: ShadowConfig) -> Attribute(msg) {
  let #(offset_x, offset_y) = config.offset
  let shade =
    model.Shadow(
      color: config.color,
      offset: #(float.round(offset_x), float.round(offset_y)),
      blur: float.round(config.blur),
      size: float.round(config.size),
    )

  model.StyleClass(
    flag.shadows,
    model.Single(
      model.box_shadow_class(shade),
      "box-shadow",
      model.format_box_shadow(shade),
    ),
  )
}

/// Add an inner shadow to the element.
///
/// Inner shadows are currently rendered as regular shadows.
/// Full inset shadow support may be added in a future version.
///
/// ## Example
///
/// ```gleam
/// el.el([
///   border.inner_shadow(ShadowConfig(
///     offset: #(0.0, 2.0),
///     size: 0.0,
///     blur: 4.0,
///     color: el.rgba(0.0, 0.0, 0.0, 0.2),
///   ))
/// ], el.text("Inset shadow"))
/// ```
pub fn inner_shadow(config: ShadowConfig) -> Attribute(msg) {
  // Note: The current Shadow type doesn't support inset.
  // For now, render as a regular shadow.
  // TODO: Extend Shadow type to support inset shadows
  let #(offset_x, offset_y) = config.offset
  let shade =
    model.Shadow(
      color: config.color,
      offset: #(float.round(offset_x), float.round(offset_y)),
      blur: float.round(config.blur),
      size: float.round(config.size),
    )

  model.StyleClass(
    flag.shadows,
    model.Single(
      model.box_shadow_class(shade),
      "box-shadow",
      model.format_box_shadow(shade),
    ),
  )
}
