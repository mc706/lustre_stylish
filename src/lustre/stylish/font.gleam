//// Font styling functions for lustre_stylish.
////
//// This module provides functions for styling text, including:
//// - Font families (typeface, serif, sans-serif, monospace)
//// - Font size and color
//// - Text alignment (left, right, center, justify)
//// - Font weight (bold, light, etc.)
//// - Font styles (italic, underline, strike-through)
//// - Letter and word spacing
////
//// ## Example
////
//// ```gleam
//// import lustre_stylish as el
//// import lustre/stylish/font
////
//// el.el([
////   font.color(el.rgb(0.0, 0.0, 1.0)),
////   font.size(18),
////   font.family([font.typeface("Open Sans"), font.sans_serif]),
//// ], el.text("Stylish text!"))
//// ```
////
//// **Note:** `font.color`, `font.size`, and `font.family` are inherited,
//// meaning you can set them at the top of your view and all subsequent
//// nodes will have that value.

import lustre/stylish/internal/classes
import lustre/stylish/internal/flag
import lustre/stylish/internal/model

/// An attribute that can be attached to an element.
pub type Attribute(msg) =
  model.Attribute(model.Aligned, msg)

/// A font family specification.
pub type Font =
  model.Font

// ---- COLOR AND SIZE ----

/// Set the text color.
///
/// This is inherited by child elements.
///
/// ## Example
///
/// ```gleam
/// el.el([font.color(el.rgb(1.0, 0.0, 0.0))], el.text("Red text"))
/// ```
pub fn color(font_color: model.Color) -> Attribute(msg) {
  model.StyleClass(
    flag.font_color,
    model.Colored(
      "fc-" <> model.format_color_class(font_color),
      "color",
      font_color,
    ),
  )
}

/// Set the font size in pixels.
///
/// This is inherited by child elements.
///
/// ## Example
///
/// ```gleam
/// el.el([font.size(24)], el.text("Large text"))
/// ```
pub fn size(size: Int) -> Attribute(msg) {
  model.StyleClass(flag.font_size, model.FontSize(size))
}

// ---- FONT FAMILIES ----

/// Set the font family stack.
///
/// This is inherited by child elements. Fonts are tried in order until
/// one is available on the user's system.
///
/// ## Example
///
/// ```gleam
/// el.el([
///   font.family([
///     font.typeface("Helvetica Neue"),
///     font.typeface("Helvetica"),
///     font.sans_serif,
///   ])
/// ], el.text("Clean text"))
/// ```
pub fn family(families: List(Font)) -> Attribute(msg) {
  let class_name = "ff-" <> model.render_font_class_name(families)
  model.StyleClass(flag.font_family, model.FontFamily(class_name, families))
}

/// A specific typeface by name.
///
/// ## Example
///
/// ```gleam
/// font.typeface("Open Sans")
/// ```
pub fn typeface(name: String) -> Font {
  model.Typeface(name)
}

/// Generic serif font family.
pub const serif = model.Serif

/// Generic sans-serif font family.
pub const sans_serif = model.SansSerif

/// Generic monospace font family.
pub const monospace = model.Monospace

// TODO: Add external font loading
// pub fn external(config: ExternalFont) -> Font

// ---- TEXT ALIGNMENT ----

/// Align text to the left.
pub const align_left: Attribute(msg) = model.Class(
  flag.font_alignment,
  classes.text_left,
)

/// Align text to the right.
pub const align_right: Attribute(msg) = model.Class(
  flag.font_alignment,
  classes.text_right,
)

/// Center text horizontally.
pub const center: Attribute(msg) = model.Class(
  flag.font_alignment,
  classes.text_center,
)

/// Justify text to both edges.
pub const justify: Attribute(msg) = model.Class(
  flag.font_alignment,
  classes.text_justify,
)

// ---- SPACING ----

/// Set spacing between letters.
///
/// ## Example
///
/// ```gleam
/// el.el([font.letter_spacing(2.0)], el.text("S p a c e d"))
/// ```
pub fn letter_spacing(offset: Float) -> Attribute(msg) {
  model.StyleClass(
    flag.letter_spacing,
    model.Single(
      "ls-" <> model.float_class(offset),
      "letter-spacing",
      model.float_class(offset) <> "px",
    ),
  )
}

/// Set spacing between words.
///
/// ## Example
///
/// ```gleam
/// el.el([font.word_spacing(10.0)], el.text("Wide words"))
/// ```
pub fn word_spacing(offset: Float) -> Attribute(msg) {
  model.StyleClass(
    flag.word_spacing,
    model.Single(
      "ws-" <> model.float_class(offset),
      "word-spacing",
      model.float_class(offset) <> "px",
    ),
  )
}

// ---- FONT STYLES ----

/// Underline text.
pub const underline: Attribute(msg) = model.Class(flag.none, classes.underline)

/// Strike through text.
pub const strike: Attribute(msg) = model.Class(flag.none, classes.strike)

/// Italic text.
pub const italic: Attribute(msg) = model.Class(flag.none, classes.italic)

/// Remove italic styling (useful for overriding inherited italic).
pub const unitalicized: Attribute(msg) = model.Class(
  flag.none,
  classes.text_unitalicized,
)

// ---- FONT WEIGHT ----

/// Font weight 900 (heaviest).
pub const heavy: Attribute(msg) = model.Class(
  flag.font_weight,
  classes.text_heavy,
)

/// Font weight 800.
pub const extra_bold: Attribute(msg) = model.Class(
  flag.font_weight,
  classes.text_extra_bold,
)

/// Font weight 700.
pub const bold: Attribute(msg) = model.Class(flag.font_weight, classes.bold)

/// Font weight 600.
pub const semi_bold: Attribute(msg) = model.Class(
  flag.font_weight,
  classes.text_semi_bold,
)

/// Font weight 500.
pub const medium: Attribute(msg) = model.Class(
  flag.font_weight,
  classes.text_medium,
)

/// Font weight 400 (normal/regular).
pub const regular: Attribute(msg) = model.Class(
  flag.font_weight,
  classes.text_normal_weight,
)

/// Font weight 300.
pub const light: Attribute(msg) = model.Class(
  flag.font_weight,
  classes.text_light,
)

/// Font weight 200.
pub const extra_light: Attribute(msg) = model.Class(
  flag.font_weight,
  classes.text_extra_light,
)

/// Font weight 100 (lightest).
pub const hairline: Attribute(msg) = model.Class(
  flag.font_weight,
  classes.text_thin,
)
// TODO: Add shadow and glow functions
// TODO: Add font variants (small caps, ligatures, etc.)
