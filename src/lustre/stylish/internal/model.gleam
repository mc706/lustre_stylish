//// Core types for lustre_stylish.
////
//// This module defines all the fundamental types used throughout the library,
//// including Element, Attribute, Style, and all the supporting types.
////
//// This is a direct translation of elm-ui's Internal.Model module.

import gleam/float
import gleam/int
import gleam/list
import gleam/option.{type Option}
import gleam/set
import gleam/string
import lustre/attribute.{type Attribute as LustreAttribute}
import lustre/element.{type Element as LustreElement}
import lustre/stylish/internal/classes
import lustre/stylish/internal/flag.{type Field, type Flag}
import lustre/stylish/internal/style

// ============================================================================
// CORE ELEMENT TYPE
// ============================================================================

/// The core Element type. An element can be:
/// - Unstyled: A function that creates a Lustre element based on layout context
/// - Styled: An element with associated styles that need to be embedded
/// - Text: Plain text content
/// - Empty: An empty element
pub type Element(msg) {
  Unstyled(fn(LayoutContext) -> LustreElement(msg))
  Styled(
    styles: List(Style),
    html: fn(EmbedStyle, LayoutContext) -> LustreElement(msg),
  )
  Text(String)
  Empty
}

/// Describes how stylesheets should be embedded in the document
pub type EmbedStyle {
  /// No stylesheet embedding (used for nested elements)
  NoStyleSheet
  /// Embed both static and dynamic stylesheets (used for root element)
  StaticRootAndDynamic(options: OptionRecord, styles: List(Style))
  /// Embed only dynamic stylesheet (used when static is already present)
  OnlyDynamic(options: OptionRecord, styles: List(Style))
}

/// The layout context determines how an element should be rendered
pub type LayoutContext {
  AsRow
  AsColumn
  AsEl
  AsGrid
  AsParagraph
  AsTextColumn
}

// ============================================================================
// ATTRIBUTE TYPE
// ============================================================================

/// Attributes that can be applied to elements.
/// The `aligned` phantom type prevents mixing aligned and unaligned attributes
pub type Attribute(aligned, msg) {
  /// No attribute
  NoAttribute
  /// Raw Lustre attribute
  Attr(LustreAttribute(msg))
  /// ARIA/accessibility description
  Describe(Description)
  /// CSS class with flag for deduplication
  Class(flag: Flag, class: String)
  /// Style with flag for deduplication  
  StyleClass(flag: Flag, style: Style)
  /// Vertical alignment
  AlignY(VAlign)
  /// Horizontal alignment
  AlignX(HAlign)
  /// Width sizing
  Width(Length)
  /// Height sizing
  Height(Length)
  /// Nearby positioned element
  Nearby(location: Location, element: Element(msg))
  /// Transform component (move, rotate, scale)
  TransformComponent(flag: Flag, component: TransformComponent)
}

// ============================================================================
// STYLE TYPE
// ============================================================================

/// CSS styles that can be applied to elements
pub type Style {
  /// Generic style with selector and properties
  Style(selector: String, properties: List(Property))
  /// Font family style
  FontFamily(class: String, fonts: List(Font))
  /// Font size style
  FontSize(size: Int)
  /// Single property style (classname, property, value)
  Single(class: String, property: String, value: String)
  /// Colored style (classname, property, color)
  Colored(class: String, property: String, color: Color)
  /// Spacing style (classname, x, y)
  SpacingStyle(class: String, x: Int, y: Int)
  /// Border width style (classname, top, right, bottom, left)
  BorderWidth(class: String, top: Int, right: Int, bottom: Int, left: Int)
  /// Padding style (classname, top, right, bottom, left)
  PaddingStyle(
    class: String,
    top: Float,
    right: Float,
    bottom: Float,
    left: Float,
  )
  /// Grid template style
  GridTemplateStyle(
    spacing: #(Length, Length),
    columns: List(Length),
    rows: List(Length),
  )
  /// Grid position style
  GridPosition(row: Int, col: Int, width: Int, height: Int)
  /// Transform style
  Transform(Transformation)
  /// Pseudo-selector style (hover, focus, active)
  PseudoSelector(pseudo: PseudoClass, styles: List(Style))
  /// Transparency/opacity style
  Transparency(class: String, opacity: Float)
  /// Box shadows style (classname, shadow-string)
  Shadows(class: String, shadow: String)
}

/// CSS property (name, value)
pub type Property {
  Property(name: String, value: String)
}

// ============================================================================
// ALIGNMENT TYPES
// ============================================================================

/// Alignment state of an element
pub type Aligned {
  Unaligned
  Aligned(h_align: Option(HAlign), v_align: Option(VAlign))
}

/// Horizontal alignment options
pub type HAlign {
  Left
  CenterX
  Right
}

/// Vertical alignment options
pub type VAlign {
  Top
  CenterY
  Bottom
}

// ============================================================================
// LENGTH TYPE (Sizing)
// ============================================================================

/// Length specification for width and height
pub type Length {
  /// Fixed pixel size
  Px(Int)
  /// Size to content
  Content
  /// Fill available space (with optional portion for proportional sizing)
  Fill(portion: Int)
  /// Minimum size constraint
  Min(min: Int, length: Length)
  /// Maximum size constraint
  Max(max: Int, length: Length)
}

// ============================================================================
// COLOR TYPE
// ============================================================================

/// RGBA color
pub type Color {
  Rgba(red: Float, green: Float, blue: Float, alpha: Float)
}

// ============================================================================
// TRANSFORM TYPES
// ============================================================================

/// 3D coordinate
pub type XYZ =
  #(Float, Float, Float)

/// Angle in degrees
pub type Angle =
  Float

/// Transformation state
pub type Transformation {
  /// No transformation
  Untransformed
  /// Simple translation
  Moved(XYZ)
  /// Full transformation (translate, scale, rotate-origin, angle)
  FullTransform(translate: XYZ, scale: XYZ, origin: XYZ, angle: Angle)
}

/// Individual transform components
pub type TransformComponent {
  MoveX(Float)
  MoveY(Float)
  MoveZ(Float)
  MoveXYZ(XYZ)
  Rotate(origin: XYZ, angle: Float)
  Scale(XYZ)
}

// ============================================================================
// FONT TYPES
// ============================================================================

/// Font adjustment for vertical metrics
pub type Adjustment {
  Adjustment(
    capital: Float,
    lowercase: Float,
    baseline: Float,
    descender: Float,
  )
}

/// Font family options
pub type Font {
  /// Generic serif font
  Serif
  /// Generic sans-serif font
  SansSerif
  /// Generic monospace font
  Monospace
  /// Specific font by name
  Typeface(String)
  /// External font with @import URL
  ImportFont(name: String, url: String)
  /// Font with adjustments and variants
  FontWith(
    name: String,
    adjustment: Option(Adjustment),
    variants: List(Variant),
  )
}

/// Font variant options (for font-feature-settings)
pub type Variant {
  /// Active variant (e.g., "smcp")
  VariantActive(String)
  /// Disabled variant (e.g., "smcp" 0)
  VariantOff(String)
  /// Indexed variant (e.g., "salt" 2)
  VariantIndexed(name: String, index: Int)
}

// ============================================================================
// DESCRIPTION TYPES (ARIA/Accessibility)
// ============================================================================

/// Accessibility descriptions for elements
pub type Description {
  /// Main content area
  Main
  /// Navigation region
  Navigation
  /// Footer/content info
  ContentInfo
  /// Complementary/aside content
  Complementary
  /// Heading level (1-6)
  Heading(Int)
  /// ARIA label
  Label(String)
  /// Live region (polite)
  LivePolite
  /// Live region (assertive)
  LiveAssertive
  /// Button role
  Button
  /// Paragraph
  Paragraph
}

// ============================================================================
// LOCATION TYPES (Nearby Elements)
// ============================================================================

/// Location for nearby positioned elements
pub type Location {
  Above
  Below
  OnRight
  OnLeft
  InFront
  Behind
}

// ============================================================================
// PSEUDO-CLASS TYPES
// ============================================================================

/// CSS pseudo-classes for interactive styles
pub type PseudoClass {
  Focus
  Hover
  Active
}

// ============================================================================
// AXIS TYPE
// ============================================================================

/// Axis specification for padding/spacing
pub type Axis {
  XAxis
  YAxis
  AllAxis
}

// ============================================================================
// NODE NAME TYPES
// ============================================================================

/// HTML node name
pub type NodeName {
  /// Generic div
  Generic
  /// Specific node name
  NodeName(String)
  /// Embedded node (outer, inner)
  Embedded(outer: String, inner: String)
}

// ============================================================================
// CHILDREN TYPES
// ============================================================================

/// Children can be keyed or unkeyed for efficient rendering
pub type Children(a) {
  Unkeyed(List(a))
  Keyed(List(#(String, a)))
}

/// Nearby children (positioned above, below, etc.)
pub type NearbyChildren(msg) {
  NoNearbyChildren
  ChildrenBehind(List(LustreElement(msg)))
  ChildrenInFront(List(LustreElement(msg)))
  ChildrenBehindAndInFront(
    behind: List(LustreElement(msg)),
    in_front: List(LustreElement(msg)),
  )
}

// ============================================================================
// GATHERED ATTRIBUTES
// ============================================================================

/// Attributes gathered during rendering
pub type Gathered(msg) {
  Gathered(
    node: NodeName,
    attributes: List(LustreAttribute(msg)),
    styles: List(Style),
    children: NearbyChildren(msg),
    has: Field,
  )
}

// ============================================================================
// OPTIONS AND CONFIGURATION
// ============================================================================

/// Rendering mode options
pub type RenderMode {
  /// Default mode with static stylesheet
  Layout
  /// Disable static stylesheet (dynamic only)
  NoStaticStyleSheet
  /// Use virtual CSS (elm-ui compatibility mode)
  WithVirtualCss
}

/// Hover behavior options
pub type HoverSetting {
  /// No hover styles
  NoHover
  /// Allow hover styles (default)
  AllowHover
  /// Force hover styles (for testing)
  ForceHover
}

/// Focus style configuration
pub type FocusStyle {
  FocusStyle(
    border_color: Option(Color),
    shadow: Option(Shadow),
    background_color: Option(Color),
  )
}

/// Box shadow configuration
pub type Shadow {
  Shadow(color: Color, offset: #(Int, Int), blur: Int, size: Int)
}

/// Configuration option (renamed from Option to avoid conflict)
pub type LayoutOption {
  HoverOption(HoverSetting)
  FocusStyleOption(FocusStyle)
  RenderModeOption(RenderMode)
}

/// Resolved option record
pub type OptionRecord {
  OptionRecord(hover: HoverSetting, focus: FocusStyle, mode: RenderMode)
}

// ============================================================================
// SPACING AND PADDING HELPERS
// ============================================================================

/// Spacing specification
pub type Spacing {
  Spaced(class: String, x: Int, y: Int)
}

/// Padding specification
pub type Padding {
  Padding(class: String, top: Float, right: Float, bottom: Float, left: Float)
}

// ============================================================================
// HELPER FUNCTIONS FOR RENDERING
// ============================================================================
// HELPER FUNCTIONS
// ============================================================================

/// Add a node name to an existing node name
pub fn add_node_name(new_node: String, old: NodeName) -> NodeName {
  case old {
    Generic -> NodeName(new_node)
    NodeName(name) -> Embedded(outer: name, inner: new_node)
    Embedded(_, _) -> old
  }
}

/// Get the class name for horizontal alignment
pub fn align_x_name(align: HAlign) -> String {
  case align {
    Left -> classes.aligned_horizontally <> " " <> classes.align_left
    Right -> classes.aligned_horizontally <> " " <> classes.align_right
    CenterX -> classes.aligned_horizontally <> " " <> classes.align_center_x
  }
}

/// Get the class name for vertical alignment
pub fn align_y_name(align: VAlign) -> String {
  case align {
    Top -> classes.aligned_vertically <> " " <> classes.align_top
    Bottom -> classes.aligned_vertically <> " " <> classes.align_bottom
    CenterY -> classes.aligned_vertically <> " " <> classes.align_center_y
  }
}

/// Get the transform class name for a transformation
pub fn transform_class(transform: Transformation) -> Option(String) {
  case transform {
    Untransformed -> option.None
    Moved(#(x, y, z)) ->
      option.Some(
        "mv-"
        <> float_class(x)
        <> "-"
        <> float_class(y)
        <> "-"
        <> float_class(z),
      )
    FullTransform(#(tx, ty, tz), #(sx, sy, sz), #(ox, oy, oz), angle) ->
      option.Some(
        "tfrm-"
        <> float_class(tx)
        <> "-"
        <> float_class(ty)
        <> "-"
        <> float_class(tz)
        <> "-"
        <> float_class(sx)
        <> "-"
        <> float_class(sy)
        <> "-"
        <> float_class(sz)
        <> "-"
        <> float_class(ox)
        <> "-"
        <> float_class(oy)
        <> "-"
        <> float_class(oz)
        <> "-"
        <> float_class(angle),
      )
  }
}

/// Get the transform CSS value for a transformation
pub fn transform_value(transform: Transformation) -> Option(String) {
  case transform {
    Untransformed -> option.None
    Moved(#(x, y, z)) ->
      option.Some(
        "translate3d("
        <> float.to_string(x)
        <> "px, "
        <> float.to_string(y)
        <> "px, "
        <> float.to_string(z)
        <> "px)",
      )
    FullTransform(#(tx, ty, tz), #(sx, sy, sz), #(ox, oy, oz), angle) -> {
      let translate =
        "translate3d("
        <> float.to_string(tx)
        <> "px, "
        <> float.to_string(ty)
        <> "px, "
        <> float.to_string(tz)
        <> "px)"
      let scale =
        "scale3d("
        <> float.to_string(sx)
        <> ", "
        <> float.to_string(sy)
        <> ", "
        <> float.to_string(sz)
        <> ")"
      let rotate =
        "rotate3d("
        <> float.to_string(ox)
        <> ", "
        <> float.to_string(oy)
        <> ", "
        <> float.to_string(oz)
        <> ", "
        <> float.to_string(angle)
        <> "rad)"
      option.Some(translate <> " " <> scale <> " " <> rotate)
    }
  }
}

/// Compose a transformation with a transform component
pub fn compose_transformation(
  transform: Transformation,
  component: TransformComponent,
) -> Transformation {
  case transform {
    Untransformed ->
      case component {
        MoveX(x) -> Moved(#(x, 0.0, 0.0))
        MoveY(y) -> Moved(#(0.0, y, 0.0))
        MoveZ(z) -> Moved(#(0.0, 0.0, z))
        MoveXYZ(xyz) -> Moved(xyz)
        Rotate(xyz, angle) ->
          FullTransform(#(0.0, 0.0, 0.0), #(1.0, 1.0, 1.0), xyz, angle)
        Scale(xyz) ->
          FullTransform(#(0.0, 0.0, 0.0), xyz, #(0.0, 0.0, 1.0), 0.0)
      }
    Moved(#(x, y, z)) ->
      case component {
        MoveX(new_x) -> Moved(#(new_x, y, z))
        MoveY(new_y) -> Moved(#(x, new_y, z))
        MoveZ(new_z) -> Moved(#(x, y, new_z))
        MoveXYZ(xyz) -> Moved(xyz)
        Rotate(xyz, angle) ->
          FullTransform(#(x, y, z), #(1.0, 1.0, 1.0), xyz, angle)
        Scale(scale) -> FullTransform(#(x, y, z), scale, #(0.0, 0.0, 1.0), 0.0)
      }
    FullTransform(#(x, y, z), scaled, origin, angle) ->
      case component {
        MoveX(new_x) -> FullTransform(#(new_x, y, z), scaled, origin, angle)
        MoveY(new_y) -> FullTransform(#(x, new_y, z), scaled, origin, angle)
        MoveZ(new_z) -> FullTransform(#(x, y, new_z), scaled, origin, angle)
        MoveXYZ(new_move) -> FullTransform(new_move, scaled, origin, angle)
        Rotate(new_origin, new_angle) ->
          FullTransform(#(x, y, z), scaled, new_origin, new_angle)
        Scale(new_scale) -> FullTransform(#(x, y, z), new_scale, origin, angle)
      }
  }
}

/// Check if a style can be skipped (already in common_values)
pub fn skippable(flag: Flag, style_val: Style) -> Bool {
  case flag == flag.border_width {
    True ->
      case style_val {
        Single(_, _, val) ->
          case val {
            "0px" | "1px" | "2px" | "3px" | "4px" | "5px" | "6px" -> True
            _ -> False
          }
        _ -> False
      }
    False ->
      case style_val {
        FontSize(i) -> i >= 8 && i <= 32
        PaddingStyle(_, t, r, b, l) ->
          t == b && t == r && t == l && t >=. 0.0 && t <=. 24.0
        _ -> False
      }
  }
}

/// Render width attribute to flags, classes, and styles
pub fn render_width(w: Length) -> #(Field, String, List(Style)) {
  case w {
    Px(px) -> #(
      flag.none,
      classes.width_exact <> " width-px-" <> int.to_string(px),
      [
        Single(
          "width-px-" <> int.to_string(px),
          "width",
          int.to_string(px) <> "px",
        ),
      ],
    )
    Content -> #(
      flag.add(flag.width_content, flag.none),
      classes.width_content,
      [],
    )
    Fill(portion) ->
      case portion == 1 {
        True -> #(flag.add(flag.width_fill, flag.none), classes.width_fill, [])
        False -> #(
          flag.add(flag.width_fill, flag.none),
          classes.width_fill_portion <> " width-fill-" <> int.to_string(portion),
          [
            Single(
              classes.any
                <> "."
                <> classes.row
                <> " > "
                <> style.dot("width-fill-" <> int.to_string(portion)),
              "flex-grow",
              int.to_string(portion * 100_000),
            ),
          ],
        )
      }
    Min(min_size, len) -> {
      let class = "min-width-" <> int.to_string(min_size)
      let style_val =
        Single(class, "min-width", int.to_string(min_size) <> "px")
      let #(new_flag, new_attrs, new_style) = render_width(len)
      #(flag.add(flag.width_between, new_flag), class <> " " <> new_attrs, [
        style_val,
        ..new_style
      ])
    }
    Max(max_size, len) -> {
      let class = "max-width-" <> int.to_string(max_size)
      let style_val =
        Single(class, "max-width", int.to_string(max_size) <> "px")
      let #(new_flag, new_attrs, new_style) = render_width(len)
      #(flag.add(flag.width_between, new_flag), class <> " " <> new_attrs, [
        style_val,
        ..new_style
      ])
    }
  }
}

/// Render height attribute to flags, classes, and styles
pub fn render_height(h: Length) -> #(Field, String, List(Style)) {
  case h {
    Px(px) -> {
      let val = int.to_string(px)
      let name = "height-px-" <> val
      #(flag.none, classes.height_exact <> " " <> name, [
        Single(name, "height", val <> "px"),
      ])
    }
    Content -> #(
      flag.add(flag.height_content, flag.none),
      classes.height_content,
      [],
    )
    Fill(portion) ->
      case portion == 1 {
        True -> #(
          flag.add(flag.height_fill, flag.none),
          classes.height_fill,
          [],
        )
        False -> #(
          flag.add(flag.height_fill, flag.none),
          classes.height_fill_portion
            <> " height-fill-"
            <> int.to_string(portion),
          [
            Single(
              classes.any
                <> "."
                <> classes.column
                <> " > "
                <> style.dot("height-fill-" <> int.to_string(portion)),
              "flex-grow",
              int.to_string(portion * 100_000),
            ),
          ],
        )
      }
    Min(min_size, len) -> {
      let class = "min-height-" <> int.to_string(min_size)
      // This needs to be !important because we're using `min-height: min-content`
      // to correct for safari's incorrect implementation of flexbox.
      let style_val =
        Single(class, "min-height", int.to_string(min_size) <> "px !important")
      let #(new_flag, new_attrs, new_style) = render_height(len)
      #(flag.add(flag.height_between, new_flag), class <> " " <> new_attrs, [
        style_val,
        ..new_style
      ])
    }
    Max(max_size, len) -> {
      let class = "max-height-" <> int.to_string(max_size)
      let style_val =
        Single(class, "max-height", int.to_string(max_size) <> "px")
      let #(new_flag, new_attrs, new_style) = render_height(len)
      #(flag.add(flag.height_between, new_flag), class <> " " <> new_attrs, [
        style_val,
        ..new_style
      ])
    }
  }
}

/// Convert a float to a class name component (multiply by 255 and round)
pub fn float_class(x: Float) -> String {
  int.to_string(float.round(x *. 255.0))
}

/// Format a color as CSS rgba() string
pub fn format_color(color: Color) -> String {
  let Rgba(red, green, blue, alpha) = color
  "rgba("
  <> int.to_string(float.round(red *. 255.0))
  <> ","
  <> int.to_string(float.round(green *. 255.0))
  <> ","
  <> int.to_string(float.round(blue *. 255.0))
  <> ","
  <> float.to_string(alpha)
  <> ")"
}

/// Format a color as a class name component
pub fn format_color_class(color: Color) -> String {
  let Rgba(red, green, blue, alpha) = color
  float_class(red)
  <> "-"
  <> float_class(green)
  <> "-"
  <> float_class(blue)
  <> "-"
  <> float_class(alpha)
}

/// Get the spacing class name
pub fn spacing_name(x: Int, y: Int) -> String {
  "spacing-" <> int.to_string(x) <> "-" <> int.to_string(y)
}

/// Get the padding class name (Float version)
pub fn padding_name_float(
  top: Float,
  right: Float,
  bottom: Float,
  left: Float,
) -> String {
  "pad-"
  <> int.to_string(float.round(top))
  <> "-"
  <> int.to_string(float.round(right))
  <> "-"
  <> int.to_string(float.round(bottom))
  <> "-"
  <> int.to_string(float.round(left))
}

/// Get the length class name for grid templates
pub fn length_class_name(x: Length) -> String {
  case x {
    Px(px) -> int.to_string(px) <> "px"
    Content -> "auto"
    Fill(i) -> int.to_string(i) <> "fr"
    Min(min, len) -> "min" <> int.to_string(min) <> length_class_name(len)
    Max(max, len) -> "max" <> int.to_string(max) <> length_class_name(len)
  }
}

/// Format a drop shadow for CSS
pub fn format_drop_shadow(shadow: Shadow) -> String {
  let Shadow(color, #(offset_x, offset_y), blur, _) = shadow
  string.join(
    [
      float.to_string(int.to_float(offset_x)) <> "px",
      float.to_string(int.to_float(offset_y)) <> "px",
      float.to_string(int.to_float(blur)) <> "px",
      format_color(color),
    ],
    " ",
  )
}

/// Format a text shadow for CSS
pub fn format_text_shadow(shadow: Shadow) -> String {
  let Shadow(color, #(offset_x, offset_y), blur, _) = shadow
  string.join(
    [
      float.to_string(int.to_float(offset_x)) <> "px",
      float.to_string(int.to_float(offset_y)) <> "px",
      float.to_string(int.to_float(blur)) <> "px",
      format_color(color),
    ],
    " ",
  )
}

/// Get the style name (class name) for a style
pub fn get_style_name(style_val: Style) -> String {
  case style_val {
    Shadows(name, _) -> name
    Transparency(name, _) -> name
    Style(class, _) -> class
    FontFamily(name, _) -> name
    FontSize(i) -> "font-size-" <> int.to_string(i)
    Single(class, _, _) -> class
    Colored(class, _, _) -> class
    SpacingStyle(classes, _, _) -> classes
    PaddingStyle(classes, _, _, _, _) -> classes
    BorderWidth(classes, _, _, _, _) -> classes
    GridTemplateStyle(spacing, columns, rows) -> {
      "grid-rows-"
      <> string.join(list.map(rows, length_class_name), "-")
      <> "-cols-"
      <> string.join(list.map(columns, length_class_name), "-")
      <> "-space-x-"
      <> length_class_name(spacing.0)
      <> "-space-y-"
      <> length_class_name(spacing.1)
    }
    GridPosition(row, col, width, height) ->
      "gp grid-pos-"
      <> int.to_string(row)
      <> "-"
      <> int.to_string(col)
      <> "-"
      <> int.to_string(width)
      <> "-"
      <> int.to_string(height)
    PseudoSelector(selector, sub_style) -> {
      let name = case selector {
        Focus -> "fs"
        Hover -> "hv"
        Active -> "act"
      }
      sub_style
      |> list.map(fn(sty) {
        case get_style_name(sty) {
          "" -> ""
          style_name -> style_name <> "-" <> name
        }
      })
      |> string.join(" ")
    }
    Transform(x) -> option.unwrap(transform_class(x), "")
  }
}

// ============================================================================
// CORE RENDERING FUNCTIONS
// ============================================================================

/// Recursively gather attributes and build the final gathered state
/// This is the main workhorse function that processes all attributes
pub fn gather_attr_recursive(
  classes: String,
  node: NodeName,
  has: Field,
  transform: Transformation,
  styles: List(Style),
  attrs: List(LustreAttribute(msg)),
  children: NearbyChildren(msg),
  element_attrs: List(Attribute(aligned, msg)),
) -> Gathered(msg) {
  case element_attrs {
    [] -> {
      // Base case: no more attributes to process
      case transform_class(transform) {
        option.None ->
          Gathered(
            node: node,
            attributes: [attribute.class(classes), ..attrs],
            styles: styles,
            children: children,
            has: has,
          )
        option.Some(class) ->
          Gathered(
            node: node,
            attributes: [attribute.class(classes <> " " <> class), ..attrs],
            styles: [Transform(transform), ..styles],
            children: children,
            has: has,
          )
      }
    }

    [attr, ..remaining] ->
      case attr {
        NoAttribute ->
          gather_attr_recursive(
            classes,
            node,
            has,
            transform,
            styles,
            attrs,
            children,
            remaining,
          )

        Class(flag_val, exact_class_name) ->
          case flag.present(flag_val, has) {
            True ->
              gather_attr_recursive(
                classes,
                node,
                has,
                transform,
                styles,
                attrs,
                children,
                remaining,
              )
            False ->
              gather_attr_recursive(
                exact_class_name <> " " <> classes,
                node,
                flag.add(flag_val, has),
                transform,
                styles,
                attrs,
                children,
                remaining,
              )
          }

        Attr(actual_attribute) ->
          gather_attr_recursive(
            classes,
            node,
            has,
            transform,
            styles,
            [actual_attribute, ..attrs],
            children,
            remaining,
          )

        StyleClass(flag_val, style_val) ->
          case flag.present(flag_val, has) {
            True ->
              gather_attr_recursive(
                classes,
                node,
                has,
                transform,
                styles,
                attrs,
                children,
                remaining,
              )
            False ->
              case skippable(flag_val, style_val) {
                True ->
                  gather_attr_recursive(
                    get_style_name(style_val) <> " " <> classes,
                    node,
                    flag.add(flag_val, has),
                    transform,
                    styles,
                    attrs,
                    children,
                    remaining,
                  )
                False ->
                  gather_attr_recursive(
                    get_style_name(style_val) <> " " <> classes,
                    node,
                    flag.add(flag_val, has),
                    transform,
                    [style_val, ..styles],
                    attrs,
                    children,
                    remaining,
                  )
              }
          }

        TransformComponent(flag_val, component) ->
          gather_attr_recursive(
            classes,
            node,
            flag.add(flag_val, has),
            compose_transformation(transform, component),
            styles,
            attrs,
            children,
            remaining,
          )

        Width(width) ->
          case flag.present(flag.width, has) {
            True ->
              gather_attr_recursive(
                classes,
                node,
                has,
                transform,
                styles,
                attrs,
                children,
                remaining,
              )
            False -> {
              case width {
                Px(px) ->
                  gather_attr_recursive(
                    classes.width_exact
                      <> " width-px-"
                      <> int.to_string(px)
                      <> " "
                      <> classes,
                    node,
                    flag.add(flag.width, has),
                    transform,
                    [
                      Single(
                        "width-px-" <> int.to_string(px),
                        "width",
                        int.to_string(px) <> "px",
                      ),
                      ..styles
                    ],
                    attrs,
                    children,
                    remaining,
                  )

                Content ->
                  gather_attr_recursive(
                    classes <> " " <> classes.width_content,
                    node,
                    flag.add(flag.width_content, flag.add(flag.width, has)),
                    transform,
                    styles,
                    attrs,
                    children,
                    remaining,
                  )

                Fill(portion) ->
                  case portion == 1 {
                    True ->
                      gather_attr_recursive(
                        classes <> " " <> classes.width_fill,
                        node,
                        flag.add(flag.width_fill, flag.add(flag.width, has)),
                        transform,
                        styles,
                        attrs,
                        children,
                        remaining,
                      )
                    False ->
                      gather_attr_recursive(
                        classes
                          <> " "
                          <> classes.width_fill_portion
                          <> " width-fill-"
                          <> int.to_string(portion),
                        node,
                        flag.add(flag.width_fill, flag.add(flag.width, has)),
                        transform,
                        [
                          Single(
                            classes.any
                              <> "."
                              <> classes.row
                              <> " > "
                              <> style.dot(
                              "width-fill-" <> int.to_string(portion),
                            ),
                            "flex-grow",
                            int.to_string(portion * 100_000),
                          ),
                          ..styles
                        ],
                        attrs,
                        children,
                        remaining,
                      )
                  }

                _ -> {
                  let #(add_to_flags, new_class, new_styles) =
                    render_width(width)
                  gather_attr_recursive(
                    classes <> " " <> new_class,
                    node,
                    flag.merge(add_to_flags, flag.add(flag.width, has)),
                    transform,
                    list.append(new_styles, styles),
                    attrs,
                    children,
                    remaining,
                  )
                }
              }
            }
          }

        Height(height) ->
          case flag.present(flag.height, has) {
            True ->
              gather_attr_recursive(
                classes,
                node,
                has,
                transform,
                styles,
                attrs,
                children,
                remaining,
              )
            False -> {
              case height {
                Px(px) -> {
                  let val = int.to_string(px) <> "px"
                  let name = "height-px-" <> val
                  gather_attr_recursive(
                    classes.height_exact <> " " <> name <> " " <> classes,
                    node,
                    flag.add(flag.height, has),
                    transform,
                    [Single(name, "height", val), ..styles],
                    attrs,
                    children,
                    remaining,
                  )
                }

                Content ->
                  gather_attr_recursive(
                    classes.height_content <> " " <> classes,
                    node,
                    flag.add(flag.height_content, flag.add(flag.height, has)),
                    transform,
                    styles,
                    attrs,
                    children,
                    remaining,
                  )

                Fill(portion) ->
                  case portion == 1 {
                    True ->
                      gather_attr_recursive(
                        classes.height_fill <> " " <> classes,
                        node,
                        flag.add(flag.height_fill, flag.add(flag.height, has)),
                        transform,
                        styles,
                        attrs,
                        children,
                        remaining,
                      )
                    False ->
                      gather_attr_recursive(
                        classes
                          <> " "
                          <> classes.height_fill_portion
                          <> " height-fill-"
                          <> int.to_string(portion),
                        node,
                        flag.add(flag.height_fill, flag.add(flag.height, has)),
                        transform,
                        [
                          Single(
                            classes.any
                              <> "."
                              <> classes.column
                              <> " > "
                              <> style.dot(
                              "height-fill-" <> int.to_string(portion),
                            ),
                            "flex-grow",
                            int.to_string(portion * 100_000),
                          ),
                          ..styles
                        ],
                        attrs,
                        children,
                        remaining,
                      )
                  }

                _ -> {
                  let #(add_to_flags, new_class, new_styles) =
                    render_height(height)
                  gather_attr_recursive(
                    classes <> " " <> new_class,
                    node,
                    flag.merge(add_to_flags, flag.add(flag.height, has)),
                    transform,
                    list.append(new_styles, styles),
                    attrs,
                    children,
                    remaining,
                  )
                }
              }
            }
          }

        Describe(description) ->
          case description {
            Main ->
              gather_attr_recursive(
                classes,
                add_node_name("main", node),
                has,
                transform,
                styles,
                attrs,
                children,
                remaining,
              )

            Navigation ->
              gather_attr_recursive(
                classes,
                add_node_name("nav", node),
                has,
                transform,
                styles,
                attrs,
                children,
                remaining,
              )

            ContentInfo ->
              gather_attr_recursive(
                classes,
                add_node_name("footer", node),
                has,
                transform,
                styles,
                attrs,
                children,
                remaining,
              )

            Complementary ->
              gather_attr_recursive(
                classes,
                add_node_name("aside", node),
                has,
                transform,
                styles,
                attrs,
                children,
                remaining,
              )

            Heading(i) ->
              case i <= 1 {
                True ->
                  gather_attr_recursive(
                    classes,
                    add_node_name("h1", node),
                    has,
                    transform,
                    styles,
                    attrs,
                    children,
                    remaining,
                  )
                False ->
                  case i < 7 {
                    True ->
                      gather_attr_recursive(
                        classes,
                        add_node_name("h" <> int.to_string(i), node),
                        has,
                        transform,
                        styles,
                        attrs,
                        children,
                        remaining,
                      )
                    False ->
                      gather_attr_recursive(
                        classes,
                        add_node_name("h6", node),
                        has,
                        transform,
                        styles,
                        attrs,
                        children,
                        remaining,
                      )
                  }
              }

            Paragraph ->
              // Previously we rendered a <p> tag, though apparently this invalidates 
              // the html if it has <div>s inside. Since we can't guarantee that there 
              // are no divs, we need another strategy.
              gather_attr_recursive(
                classes,
                node,
                has,
                transform,
                styles,
                attrs,
                children,
                remaining,
              )

            Button ->
              gather_attr_recursive(
                classes,
                node,
                has,
                transform,
                styles,
                [attribute.attribute("role", "button"), ..attrs],
                children,
                remaining,
              )

            Label(label) ->
              gather_attr_recursive(
                classes,
                node,
                has,
                transform,
                styles,
                [attribute.attribute("aria-label", label), ..attrs],
                children,
                remaining,
              )

            LivePolite ->
              gather_attr_recursive(
                classes,
                node,
                has,
                transform,
                styles,
                [attribute.attribute("aria-live", "polite"), ..attrs],
                children,
                remaining,
              )

            LiveAssertive ->
              gather_attr_recursive(
                classes,
                node,
                has,
                transform,
                styles,
                [attribute.attribute("aria-live", "assertive"), ..attrs],
                children,
                remaining,
              )
          }

        Nearby(location, elem) -> {
          let new_styles = case elem {
            Empty -> styles
            Text(_) -> styles
            Unstyled(_) -> styles
            Styled(styled_styles, _) -> list.append(styles, styled_styles)
          }
          gather_attr_recursive(
            classes,
            node,
            has,
            transform,
            new_styles,
            attrs,
            add_nearby_element(location, elem, children),
            remaining,
          )
        }

        AlignX(x) ->
          case flag.present(flag.x_align, has) {
            True ->
              gather_attr_recursive(
                classes,
                node,
                has,
                transform,
                styles,
                attrs,
                children,
                remaining,
              )
            False -> {
              let new_flags = case x {
                CenterX -> flag.add(flag.center_x, flag.add(flag.x_align, has))
                Right -> flag.add(flag.align_right, flag.add(flag.x_align, has))
                _ -> flag.add(flag.x_align, has)
              }
              gather_attr_recursive(
                align_x_name(x) <> " " <> classes,
                node,
                new_flags,
                transform,
                styles,
                attrs,
                children,
                remaining,
              )
            }
          }

        AlignY(y) ->
          case flag.present(flag.y_align, has) {
            True ->
              gather_attr_recursive(
                classes,
                node,
                has,
                transform,
                styles,
                attrs,
                children,
                remaining,
              )
            False -> {
              let new_flags = case y {
                CenterY -> flag.add(flag.center_y, flag.add(flag.y_align, has))
                Bottom ->
                  flag.add(flag.align_bottom, flag.add(flag.y_align, has))
                _ -> flag.add(flag.y_align, has)
              }
              gather_attr_recursive(
                align_y_name(y) <> " " <> classes,
                node,
                new_flags,
                transform,
                styles,
                attrs,
                children,
                remaining,
              )
            }
          }
      }
  }
}

/// Add a nearby element to the children
fn add_nearby_element(
  location: Location,
  elem: Element(msg),
  existing: NearbyChildren(msg),
) -> NearbyChildren(msg) {
  let nearby = nearby_element(location, elem)
  case existing {
    NoNearbyChildren ->
      case location {
        Behind -> ChildrenBehind([nearby])
        _ -> ChildrenInFront([nearby])
      }
    ChildrenBehind(existing_behind) ->
      case location {
        Behind -> ChildrenBehind([nearby, ..existing_behind])
        _ ->
          ChildrenBehindAndInFront(behind: existing_behind, in_front: [nearby])
      }
    ChildrenInFront(existing_in_front) ->
      case location {
        Behind ->
          ChildrenBehindAndInFront(
            behind: [nearby],
            in_front: existing_in_front,
          )
        _ -> ChildrenInFront([nearby, ..existing_in_front])
      }
    ChildrenBehindAndInFront(existing_behind, existing_in_front) ->
      case location {
        Behind ->
          ChildrenBehindAndInFront(
            behind: [nearby, ..existing_behind],
            in_front: existing_in_front,
          )
        _ ->
          ChildrenBehindAndInFront(behind: existing_behind, in_front: [
            nearby,
            ..existing_in_front
          ])
      }
  }
}

/// Create a nearby element wrapper
fn nearby_element(location: Location, elem: Element(msg)) -> LustreElement(msg) {
  let class_name = case location {
    Above -> string.join([classes.nearby, classes.single, classes.above], " ")
    Below -> string.join([classes.nearby, classes.single, classes.below], " ")
    OnRight ->
      string.join([classes.nearby, classes.single, classes.on_right], " ")
    OnLeft ->
      string.join([classes.nearby, classes.single, classes.on_left], " ")
    InFront ->
      string.join([classes.nearby, classes.single, classes.in_front], " ")
    Behind -> string.join([classes.nearby, classes.single, classes.behind], " ")
  }

  element.element("div", [attribute.class(class_name)], [
    case elem {
      Empty -> element.text("")
      Text(str) -> text_element(str)
      Unstyled(html) -> html(AsEl)
      Styled(_, html) -> html(NoStyleSheet, AsEl)
    },
  ])
}

/// Create a text element with default classes
fn text_element(str: String) -> LustreElement(msg) {
  let text_element_classes =
    classes.any
    <> " "
    <> classes.text
    <> " "
    <> classes.width_content
    <> " "
    <> classes.height_content
  element.element("div", [attribute.class(text_element_classes)], [
    element.text(str),
  ])
}

/// Create a text element that fills available space
fn text_element_fill(str: String) -> LustreElement(msg) {
  let text_element_fill_classes =
    classes.any
    <> " "
    <> classes.text
    <> " "
    <> classes.width_fill
    <> " "
    <> classes.height_fill
  element.element("div", [attribute.class(text_element_fill_classes)], [
    element.text(str),
  ])
}

/// Add nearby children to existing children list
fn add_children(
  existing: List(LustreElement(msg)),
  nearby_children: NearbyChildren(msg),
) -> List(LustreElement(msg)) {
  case nearby_children {
    NoNearbyChildren -> existing
    ChildrenBehind(behind) -> list.append(behind, existing)
    ChildrenInFront(in_front) -> list.append(existing, in_front)
    ChildrenBehindAndInFront(behind, in_front) ->
      list.append(behind, existing) |> list.append(in_front)
  }
}

/// Add nearby children to keyed children list
fn add_keyed_children(
  key: String,
  existing: List(#(String, LustreElement(msg))),
  nearby_children: NearbyChildren(msg),
) -> List(#(String, LustreElement(msg))) {
  case nearby_children {
    NoNearbyChildren -> existing
    ChildrenBehind(behind) ->
      list.append(list.map(behind, fn(x) { #(key, x) }), existing)
    ChildrenInFront(in_front) ->
      list.append(existing, list.map(in_front, fn(x) { #(key, x) }))
    ChildrenBehindAndInFront(behind, in_front) ->
      list.append(list.map(behind, fn(x) { #(key, x) }), existing)
      |> list.append(list.map(in_front, fn(x) { #(key, x) }))
  }
}

/// Main element creation function - processes children and builds final element
pub fn create_element(
  context: LayoutContext,
  children: Children(Element(msg)),
  rendered: Gathered(msg),
) -> Element(msg) {
  // Helper function to gather unkeyed children
  let gather = fn(
    acc: #(List(LustreElement(msg)), List(Style)),
    child: Element(msg),
  ) -> #(List(LustreElement(msg)), List(Style)) {
    let #(htmls, existing_styles) = acc
    case child {
      Unstyled(html) -> #([html(context), ..htmls], existing_styles)

      Styled(styled_styles, html) -> {
        let new_styles = case list.is_empty(existing_styles) {
          True -> styled_styles
          False -> list.append(styled_styles, existing_styles)
        }
        #([html(NoStyleSheet, context), ..htmls], new_styles)
      }

      Text(str) -> {
        // TEXT OPTIMIZATION
        // You can have raw text if the element is an el, and has `width-content` and `height-content`
        let text_elem = case context {
          AsEl -> text_element_fill(str)
          _ -> text_element(str)
        }
        #([text_elem, ..htmls], existing_styles)
      }

      Empty -> #(htmls, existing_styles)
    }
  }

  // Helper function to gather keyed children
  let gather_keyed = fn(
    acc: #(List(#(String, LustreElement(msg))), List(Style)),
    keyed_child: #(String, Element(msg)),
  ) -> #(List(#(String, LustreElement(msg))), List(Style)) {
    let #(key, child) = keyed_child
    let #(htmls, existing_styles) = acc
    case child {
      Unstyled(html) -> #([#(key, html(context)), ..htmls], existing_styles)

      Styled(styled_styles, html) -> {
        let new_styles = case list.is_empty(existing_styles) {
          True -> styled_styles
          False -> list.append(styled_styles, existing_styles)
        }
        #([#(key, html(NoStyleSheet, context)), ..htmls], new_styles)
      }

      Text(str) -> {
        let text_elem = case context {
          AsEl -> text_element_fill(str)
          _ -> text_element(str)
        }
        #([#(key, text_elem), ..htmls], existing_styles)
      }

      Empty -> #(htmls, existing_styles)
    }
  }

  case children {
    Keyed(keyed_children) -> {
      let #(keyed, styles) =
        list.fold_right(keyed_children, #([], []), gather_keyed)
      let new_styles = case list.is_empty(styles) {
        True -> rendered.styles
        False -> list.append(rendered.styles, styles)
      }

      case new_styles {
        [] ->
          Unstyled(finalize_node(
            rendered.has,
            rendered.node,
            rendered.attributes,
            Keyed(add_keyed_children(
              "nearby-element-pls",
              keyed,
              rendered.children,
            )),
            NoStyleSheet,
          ))

        all_styles ->
          Styled(all_styles, fn(embed_style, layout_ctx) {
            finalize_node(
              rendered.has,
              rendered.node,
              rendered.attributes,
              Keyed(add_keyed_children(
                "nearby-element-pls",
                keyed,
                rendered.children,
              )),
              embed_style,
            )(layout_ctx)
          })
      }
    }

    Unkeyed(unkeyed_children) -> {
      let #(unkeyed, styles) =
        list.fold_right(unkeyed_children, #([], []), gather)
      let new_styles = case list.is_empty(styles) {
        True -> rendered.styles
        False -> list.append(rendered.styles, styles)
      }

      case new_styles {
        [] ->
          Unstyled(finalize_node(
            rendered.has,
            rendered.node,
            rendered.attributes,
            Unkeyed(add_children(unkeyed, rendered.children)),
            NoStyleSheet,
          ))

        all_styles ->
          Styled(all_styles, fn(embed_style, layout_ctx) {
            finalize_node(
              rendered.has,
              rendered.node,
              rendered.attributes,
              Unkeyed(add_children(unkeyed, rendered.children)),
              embed_style,
            )(layout_ctx)
          })
      }
    }
  }
}

/// Finalize the node by creating the actual HTML with alignment wrappers if needed
pub fn finalize_node(
  has: Field,
  node: NodeName,
  attributes: List(LustreAttribute(msg)),
  children: Children(LustreElement(msg)),
  embed_mode: EmbedStyle,
) -> fn(LayoutContext) -> LustreElement(msg) {
  fn(parent_context: LayoutContext) -> LustreElement(msg) {
    // Helper to create the node with proper children handling
    let create_node = fn(node_name: String, attrs: List(LustreAttribute(msg))) -> LustreElement(
      msg,
    ) {
      case children {
        Keyed(keyed) -> {
          // Lustre doesn't have a separate keyed node function, 
          // we'll use element.element with keyed children directly
          // The keyed structure is preserved in the children list
          let keyed_html = case embed_mode {
            NoStyleSheet -> keyed
            OnlyDynamic(opts, styles) -> embed_keyed(False, opts, styles, keyed)
            StaticRootAndDynamic(opts, styles) ->
              embed_keyed(True, opts, styles, keyed)
          }
          // Convert keyed list to regular list for rendering
          let children_list = list.map(keyed_html, fn(pair) { pair.1 })
          element.element(node_name, attrs, children_list)
        }

        Unkeyed(unkeyed) ->
          case node_name {
            "div" ->
              element.element("div", attrs, case embed_mode {
                NoStyleSheet -> unkeyed
                OnlyDynamic(opts, styles) ->
                  embed_with(False, opts, styles, unkeyed)
                StaticRootAndDynamic(opts, styles) ->
                  embed_with(True, opts, styles, unkeyed)
              })
            "p" ->
              element.element("p", attrs, case embed_mode {
                NoStyleSheet -> unkeyed
                OnlyDynamic(opts, styles) ->
                  embed_with(False, opts, styles, unkeyed)
                StaticRootAndDynamic(opts, styles) ->
                  embed_with(True, opts, styles, unkeyed)
              })
            _ ->
              element.element(node_name, attrs, case embed_mode {
                NoStyleSheet -> unkeyed
                OnlyDynamic(opts, styles) ->
                  embed_with(False, opts, styles, unkeyed)
                StaticRootAndDynamic(opts, styles) ->
                  embed_with(True, opts, styles, unkeyed)
              })
          }
      }
    }

    let html = case node {
      Generic -> create_node("div", attributes)
      NodeName(node_name) -> create_node(node_name, attributes)
      Embedded(node_name, internal) -> {
        element.element(node_name, attributes, [
          create_node(internal, [
            attribute.class(classes.any <> " " <> classes.single),
          ]),
        ])
      }
    }

    // Add alignment wrappers based on parent context
    case parent_context {
      AsRow -> {
        let has_width_fill =
          flag.present(flag.width_fill, has)
          && !flag.present(flag.width_between, has)

        case has_width_fill {
          True -> html
          False ->
            case flag.present(flag.align_right, has) {
              True -> {
                element.element(
                  "u",
                  [
                    attribute.class(string.join(
                      [
                        classes.any,
                        classes.single,
                        classes.container,
                        classes.content_center_y,
                        classes.align_container_right,
                      ],
                      " ",
                    )),
                  ],
                  [html],
                )
              }
              False ->
                case flag.present(flag.center_x, has) {
                  True -> {
                    element.element(
                      "s",
                      [
                        attribute.class(string.join(
                          [
                            classes.any,
                            classes.single,
                            classes.container,
                            classes.content_center_y,
                            classes.align_container_center_x,
                          ],
                          " ",
                        )),
                      ],
                      [html],
                    )
                  }
                  False -> html
                }
            }
        }
      }

      AsColumn -> {
        let has_height_fill =
          flag.present(flag.height_fill, has)
          && !flag.present(flag.height_between, has)

        case has_height_fill {
          True -> html
          False ->
            case flag.present(flag.center_y, has) {
              True -> {
                element.element(
                  "s",
                  [
                    attribute.class(string.join(
                      [
                        classes.any,
                        classes.single,
                        classes.container,
                        classes.align_container_center_y,
                      ],
                      " ",
                    )),
                  ],
                  [html],
                )
              }
              False ->
                case flag.present(flag.align_bottom, has) {
                  True -> {
                    element.element(
                      "u",
                      [
                        attribute.class(string.join(
                          [
                            classes.any,
                            classes.single,
                            classes.container,
                            classes.align_container_bottom,
                          ],
                          " ",
                        )),
                      ],
                      [html],
                    )
                  }
                  False -> html
                }
            }
        }
      }

      _ -> html
    }
  }
}

// Placeholder functions for embed_with and embed_keyed
// These will be implemented next
fn embed_with(
  static: Bool,
  opts: OptionRecord,
  styles: List(Style),
  children: List(LustreElement(msg)),
) -> List(LustreElement(msg)) {
  let dynamic_stylesheet = {
    let #(_cache, reduced_styles) =
      list.fold(
        styles,
        #(set.new(), render_focus_style(opts.focus)),
        reduce_styles,
      )
    to_stylesheet(opts, reduced_styles)
  }

  case static {
    True -> [static_root(opts), dynamic_stylesheet, ..children]
    False -> [dynamic_stylesheet, ..children]
  }
}

fn embed_keyed(
  static: Bool,
  opts: OptionRecord,
  styles: List(Style),
  children: List(#(String, LustreElement(msg))),
) -> List(#(String, LustreElement(msg))) {
  let dynamic_stylesheet = {
    let #(_cache, reduced_styles) =
      list.fold(
        styles,
        #(set.new(), render_focus_style(opts.focus)),
        reduce_styles,
      )
    to_stylesheet(opts, reduced_styles)
  }

  case static {
    True -> [
      #("static-stylesheet", static_root(opts)),
      #("dynamic-stylesheet", dynamic_stylesheet),
      ..children
    ]
    False -> [#("dynamic-stylesheet", dynamic_stylesheet), ..children]
  }
}

/// Reduce styles to remove duplicates
fn reduce_styles(
  acc: #(set.Set(String), List(Style)),
  style: Style,
) -> #(set.Set(String), List(Style)) {
  let #(cache, existing) = acc
  let style_name = get_style_name(style)

  case set.contains(cache, style_name) {
    True -> acc
    False -> #(set.insert(cache, style_name), [style, ..existing])
  }
}

/// Render focus style for dynamic stylesheet
fn render_focus_style(focus: FocusStyle) -> List(Style) {
  let focused_within_selector =
    style.dot(classes.focused_within) <> ":focus-within"
  let any_selector = style.dot(classes.any)

  // Build properties list based on focus style config
  let border_prop = case focus.border_color {
    option.Some(color) -> [Property("border-color", format_color(color))]
    option.None -> []
  }

  let bg_prop = case focus.background_color {
    option.Some(color) -> [Property("background-color", format_color(color))]
    option.None -> []
  }

  let shadow_prop = case focus.shadow {
    option.Some(shadow) -> [Property("box-shadow", format_box_shadow(shadow))]
    option.None -> []
  }

  let focus_props =
    list.flatten([
      border_prop,
      bg_prop,
      shadow_prop,
      [Property("outline", "none")],
    ])

  let focusable_selector =
    any_selector
    <> ":focus .focusable, "
    <> any_selector
    <> ".focusable:focus, "
    <> ".ui-slide-bar:focus + "
    <> any_selector
    <> " .focusable-thumb"

  [
    Style(focused_within_selector, focus_props),
    Style(focusable_selector, focus_props),
  ]
}

/// Create stylesheet element with generated CSS
fn to_stylesheet(opts: OptionRecord, styles: List(Style)) -> LustreElement(msg) {
  let css = to_stylesheet_string(opts, styles)

  case opts.mode {
    Layout | NoStaticStyleSheet ->
      // Wrap in div to prevent Dark Reader from breaking the DOM
      element.element("div", [], [
        element.element("style", [], [element.text(css)]),
      ])
    WithVirtualCss ->
      // Virtual CSS mode (not commonly used)
      element.element("style", [], [element.text(css)])
  }
}

/// Convert styles to CSS string
fn to_stylesheet_string(opts: OptionRecord, stylesheet: List(Style)) -> String {
  // Combine all style rules, separating top-level (font) declarations from regular rules
  let result =
    list.fold(stylesheet, #([], []), fn(acc, style_val) {
      let #(top_level, rules) = acc
      let new_rule = render_style_rule(opts, style_val, option.None)
      let new_rules = list.append(rules, [new_rule])

      case top_level_value(style_val) {
        option.None -> #(top_level, new_rules)
        option.Some(font_data) -> #([font_data, ..top_level], new_rules)
      }
    })

  case result {
    #(top_level, rules) ->
      render_top_level_values(top_level) <> string.join(rules, "")
  }
}

/// Extract font family declarations for top-level processing
fn top_level_value(rule: Style) -> Option(#(String, List(Font))) {
  case rule {
    FontFamily(name, typefaces) -> option.Some(#(name, typefaces))
    _ -> option.None
  }
}

/// Type for font adjustment calculations
pub type AdjustmentCalculation {
  AdjustmentCalculation(vertical: Float, height: Float, size: Float)
}

/// Convert font Adjustment metrics to CSS rules
fn convert_adjustment(
  adjustment: Adjustment,
) -> #(AdjustmentCalculation, AdjustmentCalculation) {
  let lines = [
    adjustment.capital,
    adjustment.baseline,
    adjustment.descender,
    adjustment.lowercase,
  ]

  // Find ascender (maximum) and descender (minimum)
  let ascender =
    list.fold(lines, adjustment.capital, fn(acc, x) {
      case x >. acc {
        True -> x
        False -> acc
      }
    })

  let descender =
    list.fold(lines, adjustment.descender, fn(acc, x) {
      case x <. acc {
        True -> x
        False -> acc
      }
    })

  // Find new baseline (minimum excluding descender)
  let new_baseline =
    lines
    |> list.filter(fn(x) { float.absolute_value(x -. descender) >. 0.0001 })
    |> list.fold(adjustment.baseline, fn(acc, x) {
      case x <. acc {
        True -> x
        False -> acc
      }
    })

  let capital_size = 1.0 /. { ascender -. new_baseline }
  let capital_vertical = 1.0 -. ascender

  let full_size = 1.0 /. { ascender -. descender }
  let full_vertical = 1.0 -. ascender

  let full =
    AdjustmentCalculation(
      vertical: full_vertical,
      height: { ascender -. descender } /. full_size,
      size: full_size,
    )

  let capital =
    AdjustmentCalculation(
      vertical: capital_vertical,
      height: { ascender -. new_baseline } /. capital_size,
      size: capital_size,
    )

  #(full, capital)
}

/// Get font adjustment rules (parent and text styles)
fn font_adjustment_rules(
  calc: AdjustmentCalculation,
) -> #(List(#(String, String)), List(#(String, String))) {
  let parent_rules = [#("display", "block")]

  let text_rules = [
    #("display", "inline-block"),
    #("line-height", float.to_string(calc.height)),
    #("vertical-align", float.to_string(calc.vertical) <> "em"),
    #("font-size", float.to_string(calc.size) <> "em"),
  ]

  #(parent_rules, text_rules)
}

/// Check if any typeface has an adjustment
fn typeface_adjustment(
  typefaces: List(Font),
) -> Option(#(AdjustmentCalculation, AdjustmentCalculation)) {
  list.fold_until(typefaces, option.None, fn(_acc, face) {
    case face {
      FontWith(adjustment: option.Some(adj), ..) -> {
        let #(full, capital) = convert_adjustment(adj)
        list.Stop(option.Some(#(full, capital)))
      }
      _ -> list.Continue(option.None)
    }
  })
}

/// Render a CSS bracket rule
fn bracket(selector: String, rules: List(#(String, String))) -> String {
  let rendered_pairs =
    list.map(rules, fn(pair) {
      let #(name, val) = pair
      name <> ": " <> val <> ";"
    })
    |> string.join("")

  selector <> " {" <> rendered_pairs <> "}"
}

/// Render font rules for a specific size class
fn font_rule(
  name: String,
  modifier: String,
  parent_and_text: #(List(#(String, String)), List(#(String, String))),
) -> List(String) {
  let #(parent_adj, text_adjustment) = parent_and_text

  [
    bracket(
      "." <> name <> "." <> modifier <> ", " <> "." <> name <> " ." <> modifier,
      parent_adj,
    ),
    bracket(
      "."
        <> name
        <> "."
        <> modifier
        <> "> ."
        <> classes.text
        <> ", ."
        <> name
        <> " ."
        <> modifier
        <> " > ."
        <> classes.text,
      text_adjustment,
    ),
  ]
}

/// Render adjustment rules when font has metrics
fn render_font_adjustment_rule(
  font_to_adjust: String,
  adjustment: #(AdjustmentCalculation, AdjustmentCalculation),
  other_font_name: String,
) -> String {
  let name = case font_to_adjust == other_font_name {
    True -> font_to_adjust
    False -> other_font_name <> " ." <> font_to_adjust
  }

  let #(full, capital) = adjustment

  let full_rules =
    font_rule(name, classes.full_size, font_adjustment_rules(full))
  let capital_rules =
    font_rule(name, classes.size_by_capital, font_adjustment_rules(capital))

  string.join(list.append(capital_rules, full_rules), " ")
}

/// Render null adjustment rules when font has no metrics
fn render_null_adjustment_rule(
  font_to_adjust: String,
  other_font_name: String,
) -> String {
  let name = case font_to_adjust == other_font_name {
    True -> font_to_adjust
    False -> other_font_name <> " ." <> font_to_adjust
  }

  string.join(
    [
      bracket(
        "."
          <> name
          <> "."
          <> classes.size_by_capital
          <> ", "
          <> "."
          <> name
          <> " ."
          <> classes.size_by_capital,
        [#("line-height", "1")],
      ),
      bracket(
        "."
          <> name
          <> "."
          <> classes.size_by_capital
          <> "> ."
          <> classes.text
          <> ", ."
          <> name
          <> " ."
          <> classes.size_by_capital
          <> " > ."
          <> classes.text,
        [#("vertical-align", "0"), #("line-height", "1")],
      ),
    ],
    " ",
  )
}

/// Render top-level font imports and adjustments
fn render_top_level_values(rules: List(#(String, List(Font)))) -> String {
  case rules {
    [] -> ""
    _ -> {
      // Font imports (@import statements)
      let font_imports =
        list.map(rules, fn(pair) {
          let #(_name, typefaces) = pair
          typefaces
          |> list.filter(fn(font) {
            case font {
              ImportFont(_, _) -> True
              _ -> False
            }
          })
          |> list.map(fn(font) {
            case font {
              ImportFont(_, url) -> "@import url('" <> url <> "');"
              _ -> ""
            }
          })
          |> string.join("\n")
        })
        |> string.join("\n")

      // Font adjustments - calculate size adjustments for proper vertical rhythm
      let all_names = list.map(rules, fn(pair) { pair.0 })

      let font_adjustments =
        list.map(rules, fn(pair) {
          let #(name, typefaces) = pair
          case typeface_adjustment(typefaces) {
            option.None ->
              // No adjustment needed - render null adjustment rules
              list.map(all_names, fn(other_name) {
                render_null_adjustment_rule(name, other_name)
              })
              |> string.join("")

            option.Some(adjustment) ->
              // Has adjustment - render font adjustment rules
              list.map(all_names, fn(other_name) {
                render_font_adjustment_rule(name, adjustment, other_name)
              })
              |> string.join("")
          }
        })
        |> string.join("\n")

      font_imports <> "\n" <> font_adjustments
    }
  }
}

/// Get the font name for CSS font-family
fn font_name(font: Font) -> String {
  case font {
    Serif -> "serif"
    SansSerif -> "sans-serif"
    Monospace -> "monospace"
    Typeface(name) -> "\"" <> name <> "\""
    ImportFont(name, _url) -> "\"" <> name <> "\""
    FontWith(name: name, ..) -> "\"" <> name <> "\""
  }
}

/// Render font variants for a typeface
fn render_variants(typeface: Font) -> Option(String) {
  case typeface {
    FontWith(variants: variants, ..) ->
      option.Some(
        variants
        |> list.map(render_variant)
        |> string.join(", "),
      )
    _ -> option.None
  }
}

/// Check if a variant is small caps
fn is_small_caps(variant: Variant) -> Bool {
  case variant {
    VariantActive(name) -> name == "smcp"
    VariantOff(_) -> False
    VariantIndexed(name, index) -> name == "smcp" && index == 1
  }
}

/// Check if a typeface has small caps
fn has_small_caps(typeface: Font) -> Bool {
  case typeface {
    FontWith(variants: variants, ..) -> list.any(variants, is_small_caps)
    _ -> False
  }
}

/// Convert a Length to CSS grid length string, handling Min/Max constraints
fn to_grid_length(
  minimum: Option(Int),
  maximum: Option(Int),
  length: Length,
) -> String {
  case length {
    Px(px) -> int.to_string(px) <> "px"

    Content ->
      case minimum, maximum {
        option.None, option.None -> "max-content"
        option.Some(min_size), option.None ->
          "minmax(" <> int.to_string(min_size) <> "px, max-content)"
        option.None, option.Some(max_size) ->
          "minmax(max-content, " <> int.to_string(max_size) <> "px)"
        option.Some(min_size), option.Some(max_size) ->
          "minmax("
          <> int.to_string(min_size)
          <> "px, "
          <> int.to_string(max_size)
          <> "px)"
      }

    Fill(i) ->
      case minimum, maximum {
        option.None, option.None -> int.to_string(i) <> "fr"
        option.Some(min_size), option.None ->
          "minmax("
          <> int.to_string(min_size)
          <> "px, "
          <> int.to_string(i)
          <> "fr)"
        option.None, option.Some(max_size) ->
          "minmax(max-content, " <> int.to_string(max_size) <> "px)"
        option.Some(min_size), option.Some(max_size) ->
          "minmax("
          <> int.to_string(min_size)
          <> "px, "
          <> int.to_string(max_size)
          <> "px)"
      }

    Min(m, len) -> to_grid_length(option.Some(m), maximum, len)

    Max(m, len) -> to_grid_length(minimum, option.Some(m), len)
  }
}

/// Render a single style rule to CSS
fn render_style_rule(
  opts: OptionRecord,
  rule: Style,
  maybe_pseudo: Option(PseudoClass),
) -> String {
  case rule {
    Style(selector, props) -> render_style(opts, maybe_pseudo, selector, props)

    Shadows(name, prop) ->
      render_style(opts, maybe_pseudo, "." <> name, [
        Property("box-shadow", prop),
      ])

    Transparency(class, transparency) -> {
      let opacity =
        { 1.0 -. transparency }
        |> float.min(1.0)
        |> float.max(0.0)
      render_style(opts, maybe_pseudo, "." <> class, [
        Property("opacity", float.to_string(opacity)),
      ])
    }

    FontSize(size) ->
      render_style(opts, maybe_pseudo, ".font-size-" <> int.to_string(size), [
        Property("font-size", int.to_string(size) <> "px"),
      ])

    Single(class, property, value) ->
      render_style(opts, maybe_pseudo, "." <> class, [Property(property, value)])

    Colored(class, property, color) ->
      render_style(opts, maybe_pseudo, "." <> class, [
        Property(property, format_color(color)),
      ])

    PaddingStyle(class, top, right, bottom, left) ->
      render_style(opts, maybe_pseudo, "." <> class, [
        Property(
          "padding",
          float.to_string(top)
            <> "px "
            <> float.to_string(right)
            <> "px "
            <> float.to_string(bottom)
            <> "px "
            <> float.to_string(left)
            <> "px",
        ),
      ])

    BorderWidth(class, top, right, bottom, left) ->
      render_style(opts, maybe_pseudo, "." <> class, [
        Property(
          "border-width",
          int.to_string(top)
            <> "px "
            <> int.to_string(right)
            <> "px "
            <> int.to_string(bottom)
            <> "px "
            <> int.to_string(left)
            <> "px",
        ),
      ])

    FontFamily(name, typefaces) -> {
      let features =
        typefaces
        |> list.filter(fn(t) {
          case render_variants(t) {
            option.Some(_) -> True
            option.None -> False
          }
        })
        |> list.map(fn(t) {
          case render_variants(t) {
            option.Some(v) -> v
            option.None -> ""
          }
        })
        |> string.join(", ")

      let families = [
        Property(
          "font-family",
          typefaces
            |> list.map(font_name)
            |> string.join(", "),
        ),
        Property("font-feature-settings", features),
        Property("font-variant", case list.any(typefaces, has_small_caps) {
          True -> "small-caps"
          False -> "normal"
        }),
      ]

      render_style(opts, maybe_pseudo, "." <> name, families)
    }

    SpacingStyle(classess, x, y) -> {
      let class = "." <> classess
      let half_x = float.to_string(int.to_float(x) /. 2.0) <> "px"
      let half_y = float.to_string(int.to_float(y) /. 2.0) <> "px"
      let x_px = int.to_string(x) <> "px"
      let y_px = int.to_string(y) <> "px"

      let row = "." <> classes.row
      let wrapped_row = "." <> classes.wrapped <> row
      let column = "." <> classes.column
      let page = "." <> classes.page
      let paragraph = "." <> classes.paragraph
      let left = "." <> classes.align_left
      let right = "." <> classes.align_right
      let any = "." <> classes.any

      [
        render_style(
          opts,
          maybe_pseudo,
          class <> row <> " > " <> any <> " + " <> any,
          [Property("margin-left", x_px)],
        ),
        render_style(opts, maybe_pseudo, class <> wrapped_row <> " > " <> any, [
          Property("margin", half_y <> " " <> half_x),
        ]),
        render_style(
          opts,
          maybe_pseudo,
          class <> column <> " > " <> any <> " + " <> any,
          [Property("margin-top", y_px)],
        ),
        render_style(
          opts,
          maybe_pseudo,
          class <> page <> " > " <> any <> " + " <> any,
          [Property("margin-top", y_px)],
        ),
        render_style(opts, maybe_pseudo, class <> page <> " > " <> left, [
          Property("margin-right", x_px),
        ]),
        render_style(opts, maybe_pseudo, class <> page <> " > " <> right, [
          Property("margin-left", x_px),
        ]),
        render_style(opts, maybe_pseudo, class <> paragraph, [
          Property("line-height", "calc(1em + " <> int.to_string(y) <> "px)"),
        ]),
        render_style(opts, maybe_pseudo, "textarea" <> any <> class, [
          Property("line-height", "calc(1em + " <> int.to_string(y) <> "px)"),
          Property("height", "calc(100% + " <> int.to_string(y) <> "px)"),
        ]),
        render_style(opts, maybe_pseudo, class <> paragraph <> " > " <> left, [
          Property("margin-right", x_px),
        ]),
        render_style(opts, maybe_pseudo, class <> paragraph <> " > " <> right, [
          Property("margin-left", x_px),
        ]),
        render_style(opts, maybe_pseudo, class <> paragraph <> "::after", [
          Property("content", "''"),
          Property("display", "block"),
          Property("height", "0"),
          Property("width", "0"),
          Property("margin-top", int.to_string(-1 * { y / 2 }) <> "px"),
        ]),
        render_style(opts, maybe_pseudo, class <> paragraph <> "::before", [
          Property("content", "''"),
          Property("display", "block"),
          Property("height", "0"),
          Property("width", "0"),
          Property("margin-bottom", int.to_string(-1 * { y / 2 }) <> "px"),
        ]),
      ]
      |> string.join("")
    }

    GridTemplateStyle(rows: rows, columns: columns, spacing: spacing) -> {
      let class =
        ".grid-rows-"
        <> string.join(list.map(rows, length_class_name), "-")
        <> "-cols-"
        <> string.join(list.map(columns, length_class_name), "-")
        <> "-space-x-"
        <> length_class_name(spacing.0)
        <> "-space-y-"
        <> length_class_name(spacing.1)

      let y_spacing = to_grid_length(option.None, option.None, spacing.1)

      let ms_columns =
        "-ms-grid-columns: "
        <> string.join(
          list.map(columns, fn(len) {
            to_grid_length(option.None, option.None, len)
          }),
          y_spacing,
        )
        <> ";"

      let ms_rows =
        "-ms-grid-rows: "
        <> string.join(
          list.map(rows, fn(len) {
            to_grid_length(option.None, option.None, len)
          }),
          y_spacing,
        )
        <> ";"

      let base = class <> "{" <> ms_columns <> ms_rows <> "}"

      let modern_columns =
        "grid-template-columns: "
        <> string.join(
          list.map(columns, fn(len) {
            to_grid_length(option.None, option.None, len)
          }),
          " ",
        )
        <> ";"

      let modern_rows =
        "grid-template-rows: "
        <> string.join(
          list.map(rows, fn(len) {
            to_grid_length(option.None, option.None, len)
          }),
          " ",
        )
        <> ";"

      let gap_x =
        "grid-column-gap:"
        <> to_grid_length(option.None, option.None, spacing.0)
        <> ";"

      let gap_y =
        "grid-row-gap:"
        <> to_grid_length(option.None, option.None, spacing.1)
        <> ";"

      let modern_grid =
        class <> "{" <> modern_columns <> modern_rows <> gap_x <> gap_y <> "}"

      let supports = "@supports (display:grid) {" <> modern_grid <> "}"

      base <> "\n" <> supports <> "\n"
    }

    GridPosition(row: row, col: col, width: width, height: height) -> {
      let class =
        ".grid-pos-"
        <> int.to_string(row)
        <> "-"
        <> int.to_string(col)
        <> "-"
        <> int.to_string(width)
        <> "-"
        <> int.to_string(height)

      let ms_position =
        string.join(
          [
            "-ms-grid-row: " <> int.to_string(row) <> ";",
            "-ms-grid-row-span: " <> int.to_string(height) <> ";",
            "-ms-grid-column: " <> int.to_string(col) <> ";",
            "-ms-grid-column-span: " <> int.to_string(width) <> ";",
          ],
          " ",
        )

      let base = class <> "{" <> ms_position <> "}"

      let modern_position =
        string.join(
          [
            "grid-row: "
              <> int.to_string(row)
              <> " / "
              <> int.to_string(row + height)
              <> ";",
            "grid-column: "
              <> int.to_string(col)
              <> " / "
              <> int.to_string(col + width)
              <> ";",
          ],
          " ",
        )

      let modern_grid = class <> "{" <> modern_position <> "}"

      let supports = "@supports (display:grid) {" <> modern_grid <> "}"

      base <> "\n" <> supports <> "\n"
    }

    Transform(transformation) ->
      case transform_class(transformation), transform_value(transformation) {
        option.Some(class), option.Some(value) ->
          render_style(opts, maybe_pseudo, "." <> class, [
            Property("transform", value),
          ])
        _, _ -> ""
      }

    PseudoSelector(pseudo_class, styles) -> {
      // Render each nested style with the pseudo class
      list.fold(styles, "", fn(acc, nested_style) {
        acc <> render_style_rule(opts, nested_style, option.Some(pseudo_class))
      })
    }
  }
}

/// Render a style rule with selector and properties
fn render_style(
  opts: OptionRecord,
  maybe_pseudo: Option(PseudoClass),
  selector: String,
  props: List(Property),
) -> String {
  let rendered_props =
    list.fold(props, "", fn(acc, prop) {
      let Property(key, val) = prop
      acc <> "\n  " <> key <> ": " <> val <> ";"
    })

  case maybe_pseudo {
    option.None -> selector <> " {" <> rendered_props <> "\n}\n"

    option.Some(pseudo) ->
      case pseudo {
        Hover ->
          case opts.hover {
            NoHover -> ""
            ForceHover -> selector <> "-hv {" <> rendered_props <> "\n}\n"
            AllowHover -> selector <> "-hv:hover {" <> rendered_props <> "\n}\n"
          }

        Focus -> {
          selector
          <> "-fs:focus {"
          <> rendered_props
          <> "\n}\n"
          <> "."
          <> classes.any
          <> ":focus "
          <> selector
          <> "-fs {"
          <> rendered_props
          <> "\n}\n"
          <> selector
          <> "-fs:focus-within {"
          <> rendered_props
          <> "\n}\n"
          <> ".ui-slide-bar:focus + "
          <> style.dot(classes.any)
          <> " .focusable-thumb"
          <> selector
          <> "-fs {"
          <> rendered_props
          <> "\n}\n"
        }

        Active -> selector <> "-act:active {" <> rendered_props <> "\n}\n"
      }
  }
}

/// Create static root stylesheet element
fn static_root(opts: OptionRecord) -> LustreElement(msg) {
  case opts.mode {
    Layout ->
      // Wrap in div to prevent Dark Reader from breaking the DOM
      element.element("div", [], [
        element.element("style", [], [element.text(style.rules())]),
      ])
    NoStaticStyleSheet -> element.text("")
    WithVirtualCss ->
      // Virtual CSS mode (not commonly used)
      element.element("elm-ui-static-rules", [], [
        element.text(style.rules()),
      ])
  }
}

// ============================================================================
// PUBLIC HELPER FUNCTIONS - Layout Context
// ============================================================================

/// AsRow layout context
pub fn as_row() -> LayoutContext {
  AsRow
}

/// AsColumn layout context
pub fn as_column() -> LayoutContext {
  AsColumn
}

/// AsEl layout context
pub fn as_el() -> LayoutContext {
  AsEl
}

/// AsGrid layout context
pub fn as_grid() -> LayoutContext {
  AsGrid
}

/// AsParagraph layout context
pub fn as_paragraph() -> LayoutContext {
  AsParagraph
}

/// AsTextColumn layout context
pub fn as_text_column() -> LayoutContext {
  AsTextColumn
}

// ============================================================================
// PUBLIC HELPER FUNCTIONS - Class Names
// ============================================================================

/// Get the row class string
pub fn row_class() -> String {
  classes.any <> " " <> classes.row
}

/// Get the column class string
pub fn column_class() -> String {
  classes.any <> " " <> classes.column
}

/// Get the single class string
pub fn single_class() -> String {
  classes.any <> " " <> classes.single
}

/// Get the grid class string
pub fn grid_class() -> String {
  classes.any <> " " <> classes.grid
}

/// Get the paragraph class string
pub fn paragraph_class() -> String {
  classes.any <> " " <> classes.paragraph
}

/// Get the page class string
pub fn page_class() -> String {
  classes.any <> " " <> classes.page
}

/// Get the html class string
pub fn html_class_string() -> String {
  classes.root
}

/// Get context classes based on layout context
pub fn context_classes(context: LayoutContext) -> String {
  case context {
    AsRow -> row_class()
    AsColumn -> column_class()
    AsEl -> single_class()
    AsGrid -> grid_class()
    AsParagraph -> paragraph_class()
    AsTextColumn -> page_class()
  }
}

// ============================================================================
// PUBLIC HELPER FUNCTIONS - Options and Configuration
// ============================================================================

/// Default option record
pub fn default_options() -> OptionRecord {
  OptionRecord(hover: AllowHover, focus: focus_default_style(), mode: Layout)
}

/// Default focus style
pub fn focus_default_style() -> FocusStyle {
  FocusStyle(
    border_color: option.None,
    shadow: option.Some(Shadow(
      color: Rgba(155.0 /. 255.0, 203.0 /. 255.0, 1.0, 1.0),
      offset: #(0, 0),
      blur: 0,
      size: 3,
    )),
    background_color: option.None,
  )
}

/// Convert list of options to option record
pub fn options_to_record(options: List(LayoutOption)) -> OptionRecord {
  let initial = #(option.None, option.None, option.None)

  let #(hover_opt, focus_opt, mode_opt) =
    list.fold(options, initial, fn(acc, opt) {
      let #(h, f, m) = acc
      case opt {
        HoverOption(hoverable) ->
          case h {
            option.None -> #(option.Some(hoverable), f, m)
            option.Some(_) -> acc
          }
        FocusStyleOption(focus_style) ->
          case f {
            option.None -> #(h, option.Some(focus_style), m)
            option.Some(_) -> acc
          }
        RenderModeOption(render_mode) ->
          case m {
            option.None -> #(h, f, option.Some(render_mode))
            option.Some(_) -> acc
          }
      }
    })

  OptionRecord(
    hover: option.unwrap(hover_opt, AllowHover),
    focus: option.unwrap(focus_opt, focus_default_style()),
    mode: option.unwrap(mode_opt, Layout),
  )
}

/// No stylesheet embed mode
pub fn no_style_sheet() -> EmbedStyle {
  NoStyleSheet
}

/// Get generic div node name
pub fn div() -> NodeName {
  Generic
}

/// Create an unstyled element
pub fn unstyled(html: LustreElement(msg)) -> Element(msg) {
  Unstyled(fn(_) { html })
}

// ============================================================================
// PUBLIC HELPER FUNCTIONS - Element Creation and Mapping
// ============================================================================

/// Create an element with given context, node, attributes, and children
pub fn element(
  context: LayoutContext,
  node: NodeName,
  attributes: List(Attribute(aligned, msg)),
  children: Children(Element(msg)),
) -> Element(msg) {
  let reversed_attrs = list.reverse(attributes)
  let gathered =
    gather_attr_recursive(
      context_classes(context),
      node,
      flag.none,
      Untransformed,
      [],
      [],
      NoNearbyChildren,
      reversed_attrs,
    )
  create_element(context, children, gathered)
}

/// Map a function over element messages
pub fn map(map_fn: fn(msg) -> msg1, el: Element(msg)) -> Element(msg1) {
  case el {
    Styled(styles:, html:) ->
      Styled(styles: styles, html: fn(add, context) {
        element.map(html(add, context), map_fn)
      })
    Unstyled(html) ->
      Unstyled(fn(context) { element.map(html(context), map_fn) })
    Text(str) -> Text(str)
    Empty -> Empty
  }
}

/// Map a function over attribute messages  
/// Note: This has limitations with Attr() case due to Lustre's attribute system
pub fn map_attr(
  map_fn: fn(msg) -> msg1,
  attr: Attribute(aligned, msg),
) -> Attribute(aligned, msg1) {
  case attr {
    NoAttribute -> NoAttribute
    Describe(description) -> Describe(description)
    AlignX(x) -> AlignX(x)
    AlignY(y) -> AlignY(y)
    Width(x) -> Width(x)
    Height(x) -> Height(x)
    Class(flag:, class:) -> Class(flag:, class:)
    StyleClass(flag:, style:) -> StyleClass(flag:, style:)
    Nearby(location:, element: elem) ->
      Nearby(location:, element: map(map_fn, elem))
    Attr(_html_attr) -> {
      // Lustre attributes are opaque and don't support mapping
      // This case should be rare as most interactive attributes go through Nearby
      NoAttribute
    }
    TransformComponent(flag:, component:) ->
      TransformComponent(flag:, component:)
  }
}

// ============================================================================
// PUBLIC HELPER FUNCTIONS - Root Rendering
// ============================================================================

/// Default root styles for the layout
pub fn root_style() -> List(Attribute(aligned, msg)) {
  let families = [
    Typeface("Open Sans"),
    Typeface("Helvetica"),
    Typeface("Verdana"),
    SansSerif,
  ]

  [
    StyleClass(
      flag.bg_color,
      Colored(
        "bg-" <> format_color_class(Rgba(1.0, 1.0, 1.0, 0.0)),
        "background-color",
        Rgba(1.0, 1.0, 1.0, 0.0),
      ),
    ),
    StyleClass(
      flag.font_color,
      Colored(
        "fc-" <> format_color_class(Rgba(0.0, 0.0, 0.0, 1.0)),
        "color",
        Rgba(0.0, 0.0, 0.0, 1.0),
      ),
    ),
    StyleClass(flag.font_size, FontSize(20)),
    StyleClass(
      flag.font_family,
      FontFamily(render_font_class_name(families), families),
    ),
  ]
}

/// Render the root element with options and attributes
///
/// This is the main function to convert an Element to HTML, typically called by layout()
pub fn render_root(
  option_list: List(LayoutOption),
  attributes: List(Attribute(aligned, msg)),
  child: Element(msg),
) -> LustreElement(msg) {
  let options = options_to_record(option_list)

  let embed_style = case options.mode {
    NoStaticStyleSheet -> OnlyDynamic(options, [])
    _ -> StaticRootAndDynamic(options, [])
  }

  let root_element = element(AsEl, Generic, attributes, Unkeyed([child]))

  to_html(embed_style, root_element)
}

/// Convert an Element to HTML with the given embed style
fn to_html(embed_style: EmbedStyle, elem: Element(msg)) -> LustreElement(msg) {
  case elem {
    Styled(styles:, html:) -> {
      // Merge the embed_style's styles with the element's styles
      let final_embed = case embed_style {
        NoStyleSheet -> NoStyleSheet
        OnlyDynamic(opts, _) -> OnlyDynamic(opts, styles)
        StaticRootAndDynamic(opts, _) -> StaticRootAndDynamic(opts, styles)
      }
      html(final_embed, AsEl)
    }
    Unstyled(html) -> html(AsEl)
    Text(text) -> element.text(text)
    Empty -> element.none()
  }
}

// ============================================================================
// PUBLIC HELPER FUNCTIONS - Utilities
// ============================================================================

/// Add an attribute conditionally
pub fn add_when(
  condition: Bool,
  attr: Attribute(aligned, msg),
  to: List(Attribute(aligned, msg)),
) -> List(Attribute(aligned, msg)) {
  case condition {
    True -> [attr, ..to]
    False -> to
  }
}

/// Check if a length is Content
pub fn is_content(len: Length) -> Bool {
  case len {
    Content -> True
    Max(_, l) -> is_content(l)
    Min(_, l) -> is_content(l)
    _ -> False
  }
}

/// Filter attributes to remove duplicates
pub fn filter(
  attrs: List(Attribute(aligned, msg)),
) -> List(Attribute(aligned, msg)) {
  let #(found, _has) =
    list.fold_right(attrs, #([], set.new()), fn(acc, x) {
      let #(found, has) = acc
      case x {
        NoAttribute -> #(found, has)
        Class(..) -> #([x, ..found], has)
        Attr(_) -> #([x, ..found], has)
        StyleClass(..) -> #([x, ..found], has)
        Width(_) ->
          case set.contains(has, "width") {
            True -> #(found, has)
            False -> #([x, ..found], set.insert(has, "width"))
          }
        Height(_) ->
          case set.contains(has, "height") {
            True -> #(found, has)
            False -> #([x, ..found], set.insert(has, "height"))
          }
        Describe(_) ->
          case set.contains(has, "described") {
            True -> #(found, has)
            False -> #([x, ..found], set.insert(has, "described"))
          }
        Nearby(..) -> #([x, ..found], has)
        AlignX(_) ->
          case set.contains(has, "align-x") {
            True -> #(found, has)
            False -> #([x, ..found], set.insert(has, "align-x"))
          }
        AlignY(_) ->
          case set.contains(has, "align-y") {
            True -> #(found, has)
            False -> #([x, ..found], set.insert(has, "align-y"))
          }
        TransformComponent(..) ->
          case set.contains(has, "transform") {
            True -> #(found, has)
            False -> #([x, ..found], set.insert(has, "transform"))
          }
      }
    })
  found
}

/// Get attributes matching a predicate
pub fn get(
  attrs: List(Attribute(aligned, msg)),
  is_attr: fn(Attribute(aligned, msg)) -> Bool,
) -> List(Attribute(aligned, msg)) {
  attrs
  |> filter
  |> list.fold_right([], fn(found, x) {
    case is_attr(x) {
      True -> [x, ..found]
      False -> found
    }
  })
}

/// Extract spacing from attributes
pub fn get_spacing(
  attrs: List(Attribute(aligned, msg)),
  default: #(Int, Int),
) -> #(Int, Int) {
  attrs
  |> list.fold_right(option.None, fn(acc, attr) {
    case acc {
      option.Some(x) -> option.Some(x)
      option.None ->
        case attr {
          StyleClass(_, SpacingStyle(_, x, y)) -> option.Some(#(x, y))
          _ -> option.None
        }
    }
  })
  |> option.unwrap(default)
}

/// Extract width from attributes
pub fn get_width(attrs: List(Attribute(aligned, msg))) -> Option(Length) {
  attrs
  |> list.fold_right(option.None, fn(acc, attr) {
    case acc {
      option.Some(x) -> option.Some(x)
      option.None ->
        case attr {
          Width(len) -> option.Some(len)
          _ -> option.None
        }
    }
  })
}

/// Extract height from attributes
pub fn get_height(attrs: List(Attribute(aligned, msg))) -> Option(Length) {
  attrs
  |> list.fold_right(option.None, fn(acc, attr) {
    case acc {
      option.Some(x) -> option.Some(x)
      option.None ->
        case attr {
          Height(len) -> option.Some(len)
          _ -> option.None
        }
    }
  })
}

/// Extract spacing and padding from attributes
pub fn extract_spacing_and_padding(
  attrs: List(Attribute(aligned, msg)),
) -> #(Option(Padding), Option(Spacing)) {
  list.fold_right(attrs, #(option.None, option.None), fn(acc, attr) {
    let #(pad, spacing) = acc
    #(
      case pad {
        option.Some(_) -> pad
        option.None ->
          case attr {
            StyleClass(_, PaddingStyle(name, t, r, b, l)) ->
              option.Some(Padding(name, t, r, b, l))
            _ -> option.None
          }
      },
      case spacing {
        option.Some(_) -> spacing
        option.None ->
          case attr {
            StyleClass(_, SpacingStyle(name, x, y)) ->
              option.Some(Spaced(name, x, y))
            _ -> option.None
          }
      },
    )
  })
}

/// Only extract styles from attributes
pub fn only_styles(attrs: List(Attribute(aligned, msg))) -> List(Style) {
  list.fold_right(attrs, [], fn(acc, attr) {
    case attr {
      StyleClass(_, style) -> [style, ..acc]
      _ -> acc
    }
  })
}

/// Reduce styles recursively (removes duplicates while preserving order)
pub fn reduce_styles_recursive(
  cache: set.Set(String),
  found: List(Style),
  styles: List(Style),
) -> List(Style) {
  case styles {
    [] -> found
    [head, ..remaining] -> {
      let style_name = get_style_name(head)
      case set.contains(cache, style_name) {
        True -> reduce_styles_recursive(cache, found, remaining)
        False ->
          reduce_styles_recursive(
            set.insert(cache, style_name),
            [head, ..found],
            remaining,
          )
      }
    }
  }
}

/// Render font class name
pub fn render_font_class_name(families: List(Font)) -> String {
  families
  |> list.map(fn(font) {
    case font {
      Serif -> "serif"
      SansSerif -> "sans-serif"
      Monospace -> "monospace"
      Typeface(name) ->
        name
        |> string.lowercase
        |> string.split(" ")
        |> string.join("-")
      ImportFont(name, _) ->
        name
        |> string.lowercase
        |> string.split(" ")
        |> string.join("-")
      FontWith(name:, adjustment: _, variants: _) ->
        name
        |> string.lowercase
        |> string.split(" ")
        |> string.join("-")
    }
  })
  |> string.join("-")
}

/// Render variant to string
pub fn render_variant(variant: Variant) -> String {
  case variant {
    VariantActive(name) -> "\"" <> name <> "\""
    VariantOff(name) -> "\"" <> name <> "\" 0"
    VariantIndexed(name, index) -> "\"" <> name <> "\" " <> int.to_string(index)
  }
}

/// Get variant name for class generation
pub fn variant_name(variant: Variant) -> String {
  case variant {
    VariantActive(name) -> name
    VariantOff(name) -> name <> "-0"
    VariantIndexed(name, index) -> name <> "-" <> int.to_string(index)
  }
}

/// Format box shadow for CSS
pub fn format_box_shadow(shadow: Shadow) -> String {
  let Shadow(color, offset, blur, size) = shadow
  let #(x, y) = offset
  int.to_string(x)
  <> "px "
  <> int.to_string(y)
  <> "px "
  <> int.to_string(blur)
  <> "px "
  <> int.to_string(size)
  <> "px "
  <> format_color(color)
}

/// Get box shadow class name
pub fn box_shadow_class(shadow: Shadow) -> String {
  let Shadow(color, offset, blur, size) = shadow
  let #(x, y) = offset
  "box-shadow-"
  <> int.to_string(x)
  <> "-"
  <> int.to_string(y)
  <> "-"
  <> int.to_string(blur)
  <> "-"
  <> int.to_string(size)
  <> "-"
  <> format_color_class(color)
}

/// Get text shadow class name
pub fn text_shadow_class(shadow: Shadow) -> String {
  let Shadow(color, offset, blur, size) = shadow
  let #(x, y) = offset
  "text-shadow-"
  <> int.to_string(x)
  <> "-"
  <> int.to_string(y)
  <> "-"
  <> int.to_string(blur)
  <> "-"
  <> int.to_string(size)
  <> "-"
  <> format_color_class(color)
}

/// Padding class name for integer values
pub fn padding_name(top: Int, right: Int, bottom: Int, left: Int) -> String {
  "pad-"
  <> int.to_string(top)
  <> "-"
  <> int.to_string(right)
  <> "-"
  <> int.to_string(bottom)
  <> "-"
  <> int.to_string(left)
}

/// Get the untransformed transformation
pub fn untransformed() -> Transformation {
  Untransformed
}

/// Create an HTML class attribute
pub fn html_class_attr(classes: String) -> Attribute(aligned, msg) {
  Attr(attribute.class(classes))
}

/// Reduce recursive helper (for backwards compat)
pub fn reduce_recursive(
  found: List(Style),
  styles: List(#(String, Style)),
) -> List(Style) {
  case styles {
    [] -> found
    [#(_, head)] -> [head, ..found]
    [#(head_name, head), #(other_name, other), ..remaining] ->
      case head_name == other_name {
        False ->
          reduce_recursive([head, ..found], [#(other_name, other), ..remaining])
        True -> reduce_recursive(found, [#(other_name, other), ..remaining])
      }
  }
}

/// Tag helper - creates a node name
pub fn tag(name: String) -> NodeName {
  NodeName(name)
}
