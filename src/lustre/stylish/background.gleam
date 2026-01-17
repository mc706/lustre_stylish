//// Background styling functions for lustre_stylish.
////
//// This module provides functions for setting background colors, gradients,
//// and images on elements.
////
//// ## Example
////
//// ```gleam
//// import lustre_stylish as el
//// import lustre/stylish/background
////
//// el.el([
////   background.color(el.rgb(0.9, 0.9, 0.95)),
////   el.padding(20),
//// ], el.text("Light background"))
//// ```

import gleam/float
import gleam/list
import gleam/string
import lustre/attribute
import lustre/stylish/internal/flag
import lustre/stylish/internal/model

/// An attribute that can be attached to an element.
pub type Attribute(msg) =
  model.Attribute(model.Aligned, msg)

/// Configuration for a linear gradient.
pub type GradientConfig {
  GradientConfig(angle: Float, steps: List(model.Color))
}

// ---- BACKGROUND COLOR ----

/// Set the background color.
///
/// ## Example
///
/// ```gleam
/// el.el([background.color(el.rgb(1.0, 1.0, 0.9))], el.text("Yellow background"))
/// ```
pub fn color(bg_color: model.Color) -> Attribute(msg) {
  model.StyleClass(
    flag.bg_color,
    model.Colored(
      "bg-" <> model.format_color_class(bg_color),
      "background-color",
      bg_color,
    ),
  )
}

// ---- BACKGROUND GRADIENTS ----

/// Create a linear gradient background.
///
/// The angle is in radians where 0 is up and pi (~3.14159) is down.
/// Colors will be evenly spaced across the gradient.
///
/// ## Example
///
/// ```gleam
/// el.el([
///   background.gradient(GradientConfig(
///     angle: 0.0,  // Vertical gradient going up
///     steps: [
///       el.rgb(0.0, 0.5, 1.0),  // Blue at bottom
///       el.rgb(1.0, 1.0, 1.0),  // White at top
///     ]
///   ))
/// ], el.text("Gradient background"))
/// ```
pub fn gradient(config: GradientConfig) -> Attribute(msg) {
  case config.steps {
    [] -> model.NoAttribute
    [single_color] ->
      // Single color - just use solid background
      color(single_color)
    _ -> {
      // Multiple colors - create gradient
      let color_classes =
        config.steps
        |> list.map(model.format_color_class)
        |> string.join("-")

      let color_values =
        config.steps
        |> list.map(model.format_color)
        |> string.join(", ")

      let class_name =
        "bg-grad-" <> model.float_class(config.angle) <> "-" <> color_classes

      let css_value =
        "linear-gradient("
        <> float.to_string(config.angle)
        <> "rad, "
        <> color_values
        <> ")"

      model.StyleClass(
        flag.bg_gradient,
        model.Single(class_name, "background-image", css_value),
      )
    }
  }
}

// ---- BACKGROUND IMAGES ----

/// A background image that covers the element, maintaining aspect ratio.
///
/// The image is centered and scaled to cover the entire element,
/// cropping any overflow.
///
/// ## Example
///
/// ```gleam
/// el.el([
///   background.image("/images/hero.jpg"),
///   el.width(el.fill()),
///   el.height(el.px(400)),
/// ], el.none())
/// ```
pub fn image(src: String) -> Attribute(msg) {
  model.Attr(attribute.style(
    "background",
    "url(\"" <> src <> "\") center / cover no-repeat",
  ))
}

/// A background image that fits within the element, maintaining aspect ratio.
///
/// The image is centered and scaled to fit completely within the element
/// without cropping.
///
/// ## Example
///
/// ```gleam
/// el.el([background.uncropped("/images/logo.png")], el.none())
/// ```
pub fn uncropped(src: String) -> Attribute(msg) {
  model.Attr(attribute.style(
    "background",
    "url(\"" <> src <> "\") center / contain no-repeat",
  ))
}

/// A tiled background image (repeats in both x and y directions).
///
/// ## Example
///
/// ```gleam
/// el.el([background.tiled("/images/pattern.png")], el.text("Tiled pattern"))
/// ```
pub fn tiled(src: String) -> Attribute(msg) {
  model.Attr(attribute.style("background", "url(\"" <> src <> "\") repeat"))
}

/// A background image that tiles horizontally.
///
/// ## Example
///
/// ```gleam
/// el.el([background.tiled_x("/images/stripe.png")], el.text("Horizontal tiles"))
/// ```
pub fn tiled_x(src: String) -> Attribute(msg) {
  model.Attr(attribute.style("background", "url(\"" <> src <> "\") repeat-x"))
}

/// A background image that tiles vertically.
///
/// ## Example
///
/// ```gleam
/// el.el([background.tiled_y("/images/stripe.png")], el.text("Vertical tiles"))
/// ```
pub fn tiled_y(src: String) -> Attribute(msg) {
  model.Attr(attribute.style("background", "url(\"" <> src <> "\") repeat-y"))
}
