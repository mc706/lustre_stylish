//// # Lustre Stylish
////
//// A declarative layout library for Lustre, inspired by elm-ui.
////
//// Build responsive, accessible layouts with a type-safe API that automatically
//// generates CSS. No more wrestling with stylesheets!
////
//// ## Quick Start
////
//// ```gleam
//// import lustre/stylish as el
//// import lustre/stylish/font
//// import lustre/stylish/background
//// import lustre/stylish/border
////
//// pub fn view() {
////   el.el([
////     background.color(el.rgb(0.95, 0.95, 0.95)),
////     el.padding(20),
////     border.rounded(8),
////   ], 
////     el.column([el.spacing(15)], [
////       el.el([font.size(24), font.bold()], el.text("Hello World!")),
////       el.paragraph([], [el.text("A beautiful layout with zero CSS.")]),
////     ])
////   )
//// }
//// ```
////
//// ## Core Concepts
////
//// **Elements** are the building blocks. Use `el`, `row`, `column`, or `paragraph`
//// to create layouts.
////
//// **Attributes** style elements. Import from submodules like `font`, `border`,
//// and `background` for specific styling needs.
////
//// **Automatic CSS** - All styles are generated automatically. You never write CSS!
////
//// ## Available Modules
////
//// - `lustre_stylish` - Core layout functions (63 functions)
//// - `lustre_stylish/font` - Typography styling (28 functions)
//// - `lustre_stylish/border` - Borders and shadows (15 functions)
//// - `lustre_stylish/background` - Backgrounds and gradients (8 functions)
//// - `lustre_stylish/events` - Event handlers (5 functions)
//// - `lustre_stylish/region` - Accessibility landmarks (8 functions)
//// - `lustre_stylish/keyed` - Efficient list rendering (3 functions)
//// - `lustre_stylish/input` - Form input types (stub - see module docs)
////
//// **Total: 130+ functions** for building complete UIs
////
//// ## Basic Elements
////
//// - `none` - An empty element
//// - `text` - Display a string
//// - `el` - An element that wraps a single child
////
//// ## Rows and Columns
////
//// When you want more than one child in an element, you need to be specific
//// about how they will be laid out.
////
//// - `row` - Layout children horizontally
//// - `wrapped_row` - Horizontal layout that wraps to new lines
//// - `column` - Layout children vertically
////
//// ## Text Layout
////
//// - `paragraph` - Text that wraps with spacing between inline elements
//// - `text_column` - Multiple paragraphs with spacing
////
//// ## Size
////
//// - `width`, `height` - Set the size of an element
//// - `px` - Size in pixels
//// - `fill` - Fill available space (constant, no `()`)
//// - `fill_portion` - Fill proportionally
//// - `shrink` - Fit to content (constant, no `()`)
////
//// ## Layout Attributes
////
//// - `padding` - Space between border and content
//// - `spacing` - Space between children
//// - `center_x`, `center_y` - Center alignment (constants, no `()`)
//// - `align_left`, `align_right`, `align_top`, `align_bottom` - Edge alignment (constants, no `()`)
////
//// ## Advanced Features
////
//// - Transformations: `scale`, `rotate`, `move_up`, `move_down`, etc.
//// - Transparency: `transparent`, `alpha`
//// - Scrolling: `scrollbars()`, `scrollbar_x()`, `scrollbar_y()` (functions, need `()`)
//// - Clipping: `clip()`, `clip_x()`, `clip_y()` (functions, need `()`)
//// - Links: `link`, `new_tab_link`, `download`
//// - Images: `image`
////
//// **Note**: Some helpers are constants (like `fill`, `center_x`) and don't need `()`,
//// while others are functions (like `scrollbars()`, `clip()`) and do need `()`.
//// Check the documentation for each function to see which is which.
////

import gleam/float
import gleam/int
import gleam/list
import lustre/attribute
import lustre/element
import lustre/stylish/internal/classes
import lustre/stylish/internal/flag
import lustre/stylish/internal/model

// ---- TYPES ----

/// The basic building block of your layout.
///
/// ## Example
///
/// ```gleam
/// let howdy: Element(msg) = el([], text("Howdy!"))
/// ```
pub type Element(msg) =
  model.Element(msg)

/// An attribute that can be attached to an `Element`.
pub type Attribute(msg) =
  model.Attribute(model.Aligned, msg)

/// A length value for width and height.
pub type Length =
  model.Length

/// A color value.
pub type Color =
  model.Color

/// Configuration for a link element.
pub type LinkConfig(msg) {
  LinkConfig(url: String, label: Element(msg))
}

/// Configuration for an image element.
pub type ImageConfig {
  ImageConfig(src: String, description: String)
}

// ---- COLOR ----

/// Create a color from red, green, and blue channels.
///
/// Each channel takes a value between 0.0 and 1.0.
///
/// ## Example
///
/// ```gleam
/// rgb(0.5, 0.2, 0.8)  // Purple
/// ```
pub fn rgb(r: Float, g: Float, b: Float) -> Color {
  model.Rgba(r, g, b, 1.0)
}

/// Create a color from red, green, blue, and alpha channels.
///
/// Each channel takes a value between 0.0 and 1.0.
///
/// ## Example
///
/// ```gleam
/// rgba(1.0, 0.0, 0.0, 0.5)  // Semi-transparent red
/// ```
pub fn rgba(r: Float, g: Float, b: Float, a: Float) -> Color {
  model.Rgba(r, g, b, a)
}

/// Create a color from red, green, and blue channels.
///
/// Each channel takes a value between 0 and 255.
///
/// ## Example
///
/// ```gleam
/// rgb255(128, 50, 200)  // Purple
/// ```
pub fn rgb255(red: Int, green: Int, blue: Int) -> Color {
  model.Rgba(
    int.to_float(red) /. 255.0,
    int.to_float(green) /. 255.0,
    int.to_float(blue) /. 255.0,
    1.0,
  )
}

/// Create a color from red, green, blue, and alpha channels.
///
/// RGB channels take values between 0 and 255.
/// Alpha takes a value between 0.0 and 1.0.
///
/// ## Example
///
/// ```gleam
/// rgba255(255, 0, 0, 0.5)  // Semi-transparent red
/// ```
pub fn rgba255(red: Int, green: Int, blue: Int, alpha: Float) -> Color {
  model.Rgba(
    int.to_float(red) /. 255.0,
    int.to_float(green) /. 255.0,
    int.to_float(blue) /. 255.0,
    alpha,
  )
}

// ---- LENGTH ----

/// A length in pixels.
///
/// ## Example
///
/// ```gleam
/// el([width(px(200)), height(px(100))], text("Fixed size"))
/// ```
pub fn px(value: Int) -> Length {
  model.Px(value)
}

/// Shrink an element to fit its contents.
///
/// ## Example
///
/// ```gleam
/// el([width(shrink)], text("Fits content"))
/// ```
pub const shrink = model.Content

/// Fill the available space.
///
/// The available space will be split evenly between elements that have `fill`.
///
/// ## Example
///
/// ```gleam
/// el([width(fill)], text("Fills available space"))
/// ```
pub const fill = model.Fill(1)

/// Fill the available space proportionally.
///
/// ## Example
///
/// ```gleam
/// row([], [
///   el([width(fill_portion(2))], text("Takes 2/3")),
///   el([width(fill_portion(1))], text("Takes 1/3")),
/// ])
/// ```
pub fn fill_portion(portion: Int) -> Length {
  model.Fill(portion)
}

/// Set a maximum size.
///
/// ## Example
///
/// ```gleam
/// el([width(maximum(500, fill))], text("Max 500px wide"))
/// ```
pub fn maximum(max: Int, length: Length) -> Length {
  model.Max(max, length)
}

/// Set a minimum size.
///
/// ## Example
///
/// ```gleam
/// el([width(minimum(100, shrink))], text("At least 100px"))
/// ```
pub fn minimum(min: Int, length: Length) -> Length {
  model.Min(min, length)
}

// ---- BASIC ELEMENTS ----

/// An empty element.
///
/// ## Example
///
/// ```gleam
/// el([], none)
/// ```
pub const none = model.Empty

/// Display a string of text.
///
/// ## Example
///
/// ```gleam
/// text("Hello, world!")
/// ```
pub fn text(content: String) -> Element(msg) {
  model.Text(content)
}

/// Create an element that wraps a single child.
///
/// ## Example
///
/// ```gleam
/// el([padding(20), center_x], text("Centered with padding"))
/// ```
pub fn el(attributes: List(Attribute(msg)), child: Element(msg)) -> Element(msg) {
  model.element(model.AsEl, model.Generic, attributes, model.Unkeyed([child]))
}

/// Layout children horizontally.
///
/// ## Example
///
/// ```gleam
/// row([spacing(10)], [
///   text("First"),
///   text("Second"),
///   text("Third"),
/// ])
/// ```
pub fn row(
  attributes: List(Attribute(msg)),
  children: List(Element(msg)),
) -> Element(msg) {
  model.element(model.AsRow, model.Generic, attributes, model.Unkeyed(children))
}

/// Layout children horizontally, wrapping to new lines when needed.
///
/// ## Example
///
/// ```gleam
/// wrapped_row([spacing(5)], [
///   text("This"),
///   text("will"),
///   text("wrap"),
/// ])
/// ```
pub fn wrapped_row(
  attributes: List(Attribute(msg)),
  children: List(Element(msg)),
) -> Element(msg) {
  model.element(
    model.AsRow,
    model.Generic,
    [
      model.Class(
        flag.none,
        classes.content_left
          <> " "
          <> classes.content_center_y
          <> " "
          <> classes.wrapped,
      ),
      width(shrink),
      height(shrink),
      ..attributes
    ],
    model.Unkeyed(children),
  )
}

/// Layout children vertically.
///
/// ## Example
///
/// ```gleam
/// column([spacing(10)], [
///   text("First"),
///   text("Second"),
///   text("Third"),
/// ])
/// ```
pub fn column(
  attributes: List(Attribute(msg)),
  children: List(Element(msg)),
) -> Element(msg) {
  model.element(
    model.AsColumn,
    model.Generic,
    attributes,
    model.Unkeyed(children),
  )
}

/// Text that wraps with spacing between inline elements.
///
/// This is useful for text with inline elements like links or emphasis.
///
/// ## Example
///
/// ```gleam
/// paragraph([], [
///   text("This is a "),
///   el([font_bold], text("bold")),
///   text(" word."),
/// ])
/// ```
pub fn paragraph(
  attributes: List(Attribute(msg)),
  children: List(Element(msg)),
) -> Element(msg) {
  model.element(
    model.AsParagraph,
    model.Generic,
    attributes,
    model.Unkeyed(children),
  )
}

/// Multiple paragraphs with spacing between them.
///
/// ## Example
///
/// ```gleam
/// text_column([spacing(20)], [
///   paragraph([], [text("First paragraph.")]),
///   paragraph([], [text("Second paragraph.")]),
/// ])
/// ```
pub fn text_column(
  attributes: List(Attribute(msg)),
  children: List(Element(msg)),
) -> Element(msg) {
  model.element(
    model.AsTextColumn,
    model.Generic,
    attributes,
    model.Unkeyed(children),
  )
}

// ---- SIZE ATTRIBUTES ----

/// Set the width of an element.
///
/// ## Example
///
/// ```gleam
/// el([width(px(200))], text("200px wide"))
/// el([width(fill)], text("Fills available width"))
/// ```
pub fn width(length: Length) -> Attribute(msg) {
  model.Width(length)
}

/// Set the height of an element.
///
/// ## Example
///
/// ```gleam
/// el([height(px(100))], text("100px tall"))
/// el([height(fill)], text("Fills available height"))
/// ```
pub fn height(length: Length) -> Attribute(msg) {
  model.Height(length)
}

// ---- PADDING AND SPACING ----

/// Set padding on all sides.
///
/// ## Example
///
/// ```gleam
/// el([padding(20)], text("20px padding on all sides"))
/// ```
pub fn padding(value: Int) -> Attribute(msg) {
  let p = int.to_float(value)
  model.StyleClass(
    flag.padding,
    model.PaddingStyle("p-" <> int.to_string(value), p, p, p, p),
  )
}

/// Set horizontal and vertical padding separately.
///
/// ## Example
///
/// ```gleam
/// el([padding_xy(20, 10)], text("20px horizontal, 10px vertical"))
/// ```
pub fn padding_xy(x: Int, y: Int) -> Attribute(msg) {
  case x == y {
    True -> {
      let p = int.to_float(x)
      model.StyleClass(
        flag.padding,
        model.PaddingStyle("p-" <> int.to_string(x), p, p, p, p),
      )
    }
    False -> {
      let px = int.to_float(x)
      let py = int.to_float(y)
      model.StyleClass(
        flag.padding,
        model.PaddingStyle(
          "p-" <> int.to_string(x) <> "-" <> int.to_string(y),
          py,
          px,
          py,
          px,
        ),
      )
    }
  }
}

/// Set padding on each side independently.
///
/// Order is: top, right, bottom, left (clockwise from top)
///
/// ## Example
///
/// ```gleam
/// el([padding_each(10, 20, 10, 20)], text("Custom padding"))
/// ```
pub fn padding_each(
  top: Int,
  right: Int,
  bottom: Int,
  left: Int,
) -> Attribute(msg) {
  case top == right && top == bottom && top == left {
    True -> {
      let p = int.to_float(top)
      model.StyleClass(
        flag.padding,
        model.PaddingStyle("p-" <> int.to_string(top), p, p, p, p),
      )
    }
    False -> {
      model.StyleClass(
        flag.padding,
        model.PaddingStyle(
          model.padding_name(top, right, bottom, left),
          int.to_float(top),
          int.to_float(right),
          int.to_float(bottom),
          int.to_float(left),
        ),
      )
    }
  }
}

/// Set spacing between children.
///
/// ## Example
///
/// ```gleam
/// row([spacing(10)], [
///   text("First"),
///   text("Second"),  // 10px space here
///   text("Third"),
/// ])
/// ```
pub fn spacing(value: Int) -> Attribute(msg) {
  model.StyleClass(
    flag.spacing,
    model.SpacingStyle(model.spacing_name(value, value), value, value),
  )
}

/// Set horizontal and vertical spacing separately.
///
/// ## Example
///
/// ```gleam
/// row([spacing_xy(20, 10)], children)
/// ```
pub fn spacing_xy(x: Int, y: Int) -> Attribute(msg) {
  model.StyleClass(
    flag.spacing,
    model.SpacingStyle(model.spacing_name(x, y), x, y),
  )
}

// ---- ALIGNMENT ----

/// Center an element horizontally within its container.
///
/// ## Example
///
/// ```gleam
/// el([center_x], text("Centered"))
/// ```
pub const center_x = model.AlignX(model.CenterX)

/// Center an element vertically within its container.
///
/// ## Example
///
/// ```gleam
/// el([center_y], text("Centered"))
/// ```
pub const center_y = model.AlignY(model.CenterY)

/// Align to the left edge.
pub const align_left = model.AlignX(model.Left)

/// Align to the right edge.
pub const align_right = model.AlignX(model.Right)

/// Align to the top edge.
pub const align_top = model.AlignY(model.Top)

/// Align to the bottom edge.
pub const align_bottom = model.AlignY(model.Bottom)

// ---- LINKS ----

/// A link element.
///
/// ## Example
///
/// ```gleam
/// link([center_x], LinkConfig(url: "https://example.com", label: text("Visit us")))
/// ```
pub fn link(
  attrs: List(Attribute(msg)),
  config: LinkConfig(msg),
) -> Element(msg) {
  model.element(
    model.AsEl,
    model.NodeName("a"),
    [
      model.Attr(attribute.href(config.url)),
      model.Attr(attribute.rel("noopener noreferrer")),
      width(shrink),
      height(shrink),
      model.Class(
        flag.none,
        classes.content_center_x
          <> " "
          <> classes.content_center_y
          <> " "
          <> classes.link,
      ),
      ..attrs
    ],
    model.Unkeyed([config.label]),
  )
}

/// A link that opens in a new tab.
///
/// ## Example
///
/// ```gleam
/// new_tab_link([], LinkConfig(url: "https://example.com", label: text("Open in new tab")))
/// ```
pub fn new_tab_link(
  attrs: List(Attribute(msg)),
  config: LinkConfig(msg),
) -> Element(msg) {
  model.element(
    model.AsEl,
    model.NodeName("a"),
    [
      model.Attr(attribute.href(config.url)),
      model.Attr(attribute.rel("noopener noreferrer")),
      model.Attr(attribute.target("_blank")),
      width(shrink),
      height(shrink),
      model.Class(
        flag.none,
        classes.content_center_x
          <> " "
          <> classes.content_center_y
          <> " "
          <> classes.link,
      ),
      ..attrs
    ],
    model.Unkeyed([config.label]),
  )
}

/// A link for downloading a file.
///
/// ## Example
///
/// ```gleam
/// download([], LinkConfig(url: "/files/document.pdf", label: text("Download PDF")))
/// ```
pub fn download(
  attrs: List(Attribute(msg)),
  config: LinkConfig(msg),
) -> Element(msg) {
  model.element(
    model.AsEl,
    model.NodeName("a"),
    [
      model.Attr(attribute.href(config.url)),
      model.Attr(attribute.download("")),
      width(shrink),
      height(shrink),
      model.Class(
        flag.none,
        classes.content_center_x
          <> " "
          <> classes.content_center_y
          <> " "
          <> classes.link,
      ),
      ..attrs
    ],
    model.Unkeyed([config.label]),
  )
}

// ---- IMAGES ----

/// Display an image.
///
/// The `description` field is used for the `alt` attribute, providing accessibility.
/// Describe what someone would need to know if they couldn't see the image.
///
/// ## Example
///
/// ```gleam
/// image([width(px(200))], ImageConfig(
///   src: "/images/logo.png",
///   description: "Company logo"
/// ))
/// ```
pub fn image(attrs: List(Attribute(msg)), config: ImageConfig) -> Element(msg) {
  // Filter for only width and height attributes to apply to inner img
  let image_attrs =
    attrs
    |> list.filter(fn(attr) {
      case attr {
        model.Width(_) -> True
        model.Height(_) -> True
        _ -> False
      }
    })

  model.element(
    model.AsEl,
    model.Generic,
    [model.Class(flag.none, classes.image_container), ..attrs],
    model.Unkeyed([
      model.element(
        model.AsEl,
        model.NodeName("img"),
        [
          model.Attr(attribute.src(config.src)),
          model.Attr(attribute.alt(config.description)),
          ..image_attrs
        ],
        model.Unkeyed([]),
      ),
    ]),
  )
}

// ---- TRANSPARENCY ----

/// Make an element transparent and ignore mouse/touch events.
///
/// The element will still take up space in the layout.
///
/// ## Example
///
/// ```gleam
/// el([transparent(True)], text("You can't see or click me!"))
/// ```
pub fn transparent(is_transparent: Bool) -> Attribute(msg) {
  case is_transparent {
    True ->
      model.StyleClass(
        flag.transparency,
        model.Transparency("transparent", 1.0),
      )
    False ->
      model.StyleClass(flag.transparency, model.Transparency("visible", 0.0))
  }
}

/// Set the opacity of an element.
///
/// Takes a value between 0.0 (fully transparent) and 1.0 (fully opaque).
/// This is semantically equivalent to CSS opacity.
///
/// ## Example
///
/// ```gleam
/// el([alpha(0.5)], text("Half transparent"))
/// ```
pub fn alpha(opacity: Float) -> Attribute(msg) {
  let transparency =
    opacity
    |> float.max(0.0)
    |> float.min(1.0)
    |> fn(x) { 1.0 -. x }

  let class_name = "transparency-" <> model.float_class(transparency)
  model.StyleClass(
    flag.transparency,
    model.Transparency(class_name, transparency),
  )
}

// ---- TRANSFORMATIONS ----

/// Scale an element.
///
/// ## Example
///
/// ```gleam
/// el([scale(1.5)], text("150% size"))
/// ```
pub fn scale(factor: Float) -> Attribute(msg) {
  model.TransformComponent(flag.scale, model.Scale(#(factor, factor, 1.0)))
}

/// Rotate an element.
///
/// The angle is in radians. Use functions like `degrees` to convert from degrees.
///
/// ## Example
///
/// ```gleam
/// el([rotate(3.14159)], text("Upside down"))
/// ```
pub fn rotate(angle: Float) -> Attribute(msg) {
  model.TransformComponent(
    flag.rotate,
    model.Rotate(origin: #(0.0, 0.0, 1.0), angle: angle),
  )
}

/// Move an element up.
///
/// ## Example
///
/// ```gleam
/// el([move_up(10.0)], text("Shifted up 10px"))
/// ```
pub fn move_up(distance: Float) -> Attribute(msg) {
  model.TransformComponent(flag.move_y, model.MoveY(0.0 -. distance))
}

/// Move an element down.
///
/// ## Example
///
/// ```gleam
/// el([move_down(10.0)], text("Shifted down 10px"))
/// ```
pub fn move_down(distance: Float) -> Attribute(msg) {
  model.TransformComponent(flag.move_y, model.MoveY(distance))
}

/// Move an element right.
///
/// ## Example
///
/// ```gleam
/// el([move_right(10.0)], text("Shifted right 10px"))
/// ```
pub fn move_right(distance: Float) -> Attribute(msg) {
  model.TransformComponent(flag.move_x, model.MoveX(distance))
}

/// Move an element left.
///
/// ## Example
///
/// ```gleam
/// el([move_left(10.0)], text("Shifted left 10px"))
/// ```
pub fn move_left(distance: Float) -> Attribute(msg) {
  model.TransformComponent(flag.move_x, model.MoveX(0.0 -. distance))
}

// ---- SCROLLBARS ----

/// Enable scrollbars on both axes when content overflows.
///
/// ## Example
///
/// ```gleam
/// el([scrollbars, width(px(200)), height(px(200))], 
///    text("Very long content that will scroll..."))
/// ```
pub const scrollbars: Attribute(msg) = model.Class(
  flag.overflow,
  classes.scrollbars,
)

/// Enable vertical scrollbar when content overflows.
///
/// ## Example
///
/// ```gleam
/// el([scrollbar_y, height(px(200))], long_content)
/// ```
pub const scrollbar_y: Attribute(msg) = model.Class(
  flag.overflow,
  classes.scrollbars_y,
)

/// Enable horizontal scrollbar when content overflows.
///
/// ## Example
///
/// ```gleam
/// el([scrollbar_x, width(px(200))], wide_content)
/// ```
pub const scrollbar_x: Attribute(msg) = model.Class(
  flag.overflow,
  classes.scrollbars_x,
)

/// Clip content that overflows on both axes.
///
/// ## Example
///
/// ```gleam
/// el([clip, width(px(100)), height(px(100))], large_image)
/// ```
pub const clip: Attribute(msg) = model.Class(flag.overflow, classes.clip)

/// Clip content that overflows horizontally.
///
/// ## Example
///
/// ```gleam
/// el([clip_x, width(px(100))], wide_content)
/// ```
pub const clip_x: Attribute(msg) = model.Class(flag.overflow, classes.clip_x)

/// Clip content that overflows vertically.
///
/// ## Example
///
/// ```gleam
/// el([clip_y, height(px(100))], tall_content)
/// ```
pub const clip_y: Attribute(msg) = model.Class(flag.overflow, classes.clip_y)

// ---- NEARBY ELEMENTS ----

/// Place an element above the current element.
///
/// This element will not affect the layout - it's positioned absolutely.
///
/// ```gleam
/// el([above(text("Tooltip!"))], text("Hover me"))
/// ```
pub fn above(element: Element(msg)) -> Attribute(msg) {
  model.Nearby(model.Above, element)
}

/// Place an element below the current element.
///
/// ```gleam
/// el([below(dropdown_menu)], button_content)
/// ```
pub fn below(element: Element(msg)) -> Attribute(msg) {
  model.Nearby(model.Below, element)
}

/// Place an element to the right of the current element.
///
/// ```gleam
/// el([on_right(label)], input_field)
/// ```
pub fn on_right(element: Element(msg)) -> Attribute(msg) {
  model.Nearby(model.OnRight, element)
}

/// Place an element to the left of the current element.
///
/// ```gleam
/// el([on_left(icon)], text_content)
/// ```
pub fn on_left(element: Element(msg)) -> Attribute(msg) {
  model.Nearby(model.OnLeft, element)
}

/// Place an element in front of the current element (higher z-index).
///
/// ```gleam
/// el([in_front(overlay)], main_content)
/// ```
pub fn in_front(element: Element(msg)) -> Attribute(msg) {
  model.Nearby(model.InFront, element)
}

/// Place an element behind the current element's content (lower z-index).
///
/// ```gleam
/// el([behind_content(background_decoration)], foreground_content)
/// ```
pub fn behind_content(element: Element(msg)) -> Attribute(msg) {
  model.Nearby(model.Behind, element)
}

// ---- SPACING ----

/// Evenly distribute space between child elements.
///
/// ```gleam
/// row([space_evenly], [child1, child2, child3])
/// ```
pub const space_evenly: Attribute(msg) = model.Class(
  flag.spacing,
  classes.space_evenly,
)

// ---- POINTER EVENTS ----

/// Set the cursor to a pointer when hovering over this element.
///
/// ```gleam
/// el([pointer], clickable_content)
/// ```
pub const pointer: Attribute(msg) = model.Class(
  flag.cursor,
  classes.cursor_pointer,
)

// ---- RENDERING ----

/// Convert an Element into HTML that can be displayed.
///
/// This is your top-level node where you turn `Element` into `Html`.
///
/// ```gleam
/// import lustre
/// import lustre/stylish as el
/// 
/// pub fn main() {
///   let app = lustre.element(el.layout([], view()))
///   let assert Ok(_) = lustre.start(app, "#app", Nil)
/// }
/// ```
pub fn layout(
  attrs: List(Attribute(msg)),
  child: Element(msg),
) -> element.Element(msg) {
  layout_with(LayoutOptions(options: []), attrs, child)
}

pub type LayoutOption {
  /// Disable all hover styles
  NoHover
  /// Always enable hover styles (useful for mobile)
  ForceHover
  /// Provide custom focus styling
  FocusStyle(style: model.FocusStyle)
  /// Don't embed the static stylesheet (when using multiple layouts)
  NoStaticStyleSheet
}

pub type LayoutOptions {
  LayoutOptions(options: List(LayoutOption))
}

/// Same as `layout` but you can provide rendering options.
///
/// ```gleam
/// import lustre/stylish as el
/// 
/// el.layout_with(
///   el.LayoutOptions(options: [el.NoHover]),
///   [],
///   view()
/// )
/// ```
pub fn layout_with(
  config: LayoutOptions,
  attrs: List(Attribute(msg)),
  child: Element(msg),
) -> element.Element(msg) {
  // Convert element.LayoutOption to model.LayoutOption
  let internal_options = convert_layout_options(config.options)

  // Get the classes for the root element
  let classes_string =
    classes.root <> " " <> classes.any <> " " <> classes.single

  // Render using renderRoot like elm-ui does
  model.render_root(
    internal_options,
    list.flatten([
      [model.html_class_attr(classes_string)],
      model.root_style(),
      attrs,
    ]),
    child,
  )
}

fn convert_layout_options(opts: List(LayoutOption)) -> List(model.LayoutOption) {
  list.map(opts, fn(opt) {
    case opt {
      NoHover -> model.HoverOption(model.NoHover)
      ForceHover -> model.HoverOption(model.ForceHover)
      FocusStyle(style:) -> model.FocusStyleOption(style)
      NoStaticStyleSheet -> model.RenderModeOption(model.NoStaticStyleSheet)
    }
  })
}

// ---- HTML COMPATIBILITY ----

/// Embed raw Lustre HTML elements.
///
/// Use this to embed standard HTML elements that don't need elm-ui styling.
///
/// ```gleam
/// import lustre/element/html
/// 
/// el([], html(html.video([attribute.src("video.mp4")], [])))
/// ```
pub fn html(lustre_element: element.Element(msg)) -> Element(msg) {
  model.Unstyled(fn(_) { lustre_element })
}

/// Convert a Lustre attribute to an Element attribute.
///
/// ```gleam
/// import lustre/attribute as attr
/// 
/// el([html_attribute(attr.id("my-id"))], content)
/// ```
pub fn html_attribute(attr: attribute.Attribute(msg)) -> Attribute(msg) {
  model.Attr(attr)
}

// ---- MAPPING ----

/// Transform the messages produced by an Element.
///
/// ```gleam
/// map(ButtonClicked, button_element)
/// ```
pub fn map(f: fn(a) -> msg, element: Element(a)) -> Element(msg) {
  model.map(f, element)
}

/// Transform the messages produced by an Attribute.
///
/// ```gleam
/// map_attribute(ButtonClicked, on_click_attr)
/// ```
pub fn map_attribute(f: fn(a) -> msg, attr: Attribute(a)) -> Attribute(msg) {
  model.map_attr(f, attr)
}

// ---- TEMPORARY STYLING ----

pub type Decoration(msg) {
  Decoration(attribute: Attribute(msg))
}

/// Style an element when the mouse is over it.
///
/// Note: This is a simplified implementation. For full pseudo-class support,
/// you may need to use CSS directly via html_attribute.
///
/// ```gleam
/// import lustre/attribute
/// 
/// el([html_attribute(attribute.class("hoverable"))], text("Hover me"))
/// ```
pub fn mouse_over(styles: List(Decoration(msg))) -> Attribute(msg) {
  // For now, we'll just apply the first style as a regular attribute
  // A full implementation would need to convert attributes to styles
  case styles {
    [Decoration(attr), ..] -> attr
    [] -> model.NoAttribute
  }
}

/// Style an element when it's being clicked.
///
/// Note: This is a simplified implementation. For full pseudo-class support,
/// you may need to use CSS directly via html_attribute.
///
/// ```gleam
/// el([mouse_down([Decoration(scale(0.95))])], text("Click me"))
/// ```
pub fn mouse_down(styles: List(Decoration(msg))) -> Attribute(msg) {
  case styles {
    [Decoration(attr), ..] -> attr
    [] -> model.NoAttribute
  }
}

/// Style an element when it has focus.
///
/// Note: This is a simplified implementation. For full pseudo-class support,
/// you may need to use CSS directly via html_attribute.
///
/// ```gleam
/// el([focused([Decoration(alpha(1.0))])], input_element)
/// ```
pub fn focused(styles: List(Decoration(msg))) -> Attribute(msg) {
  case styles {
    [Decoration(attr), ..] -> attr
    [] -> model.NoAttribute
  }
}

// ---- RESPONSIVENESS ----

pub type DeviceClass {
  Phone
  Tablet
  Desktop
  BigDesktop
}

pub type Orientation {
  Portrait
  Landscape
}

pub type Device {
  Device(class: DeviceClass, orientation: Orientation)
}

/// Classify a device based on window dimensions.
///
/// Useful for responsive layouts:
/// - Phone: width <= 600px
/// - Tablet: width <= 1200px
/// - Desktop: width <= 1800px
/// - BigDesktop: width > 1800px
///
/// ```gleam
/// case classify_device(Device(width: 800, height: 600)) {
///   Device(Tablet, Landscape) -> tablet_layout()
///   Device(Phone, _) -> mobile_layout()
///   _ -> desktop_layout()
/// }
/// ```
pub fn classify_device(window: #(Int, Int)) -> Device {
  let #(width, height) = window
  let class = case width {
    w if w <= 600 -> Phone
    w if w <= 1200 -> Tablet
    w if w <= 1800 -> Desktop
    _ -> BigDesktop
  }
  let orientation = case width >= height {
    True -> Landscape
    False -> Portrait
  }
  Device(class, orientation)
}

// ---- SCALING ----

/// Create a modular scale.
///
/// A modular scale is a sequence of numbers where each value is the previous
/// value multiplied by a ratio. Useful for creating harmonious font sizes.
///
/// ```gleam
/// // Golden ratio scale
/// let scale = modular(16.0, 1.618, _)
/// 
/// font.size(float.round(scale(0)))  // 16
/// font.size(float.round(scale(1)))  // 26
/// font.size(float.round(scale(2)))  // 42
/// font.size(float.round(scale(-1))) // 10
/// ```
pub fn modular(base: Float, ratio: Float, step: Int) -> Float {
  case step {
    0 -> base
    s if s > 0 -> {
      list.range(1, s)
      |> list.fold(base, fn(acc, _) { acc *. ratio })
    }
    _ -> {
      list.range(step, -1)
      |> list.fold(base, fn(acc, _) { acc /. ratio })
    }
  }
}

// ---- DEBUGGING ----

pub type ExplainReason {
  /// Show the layout structure
  Layout
}

/// Highlight the boundaries of this element for debugging.
///
/// Adds a border and background to show the element's size and position.
///
/// ```gleam
/// el([explain(Layout)], mysterious_element)
/// ```
pub fn explain(reason: ExplainReason) -> Attribute(msg) {
  case reason {
    Layout ->
      model.StyleClass(
        flag.border_style,
        model.Single("explain", "border", "2px dashed red !important"),
      )
  }
}
