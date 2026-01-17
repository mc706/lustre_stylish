//// CSS class names and static stylesheet generation for lustre_stylish.
////
//// This module generates the complete static CSS stylesheet that defines
//// all the common utility classes used throughout the library.
//// This is a direct translation of elm-ui's Internal.Style module.

import gleam/int
import gleam/list
import gleam/string
import lustre/stylish/internal/classes

// ============================================================================
// TYPE DEFINITIONS
// ============================================================================

/// Style classes enumeration (used for pattern matching)
pub type StyleClasses {
  Root
  Any
  Single
  Row
  Column
  Paragraph
  Page
  Text
  Grid
  Spacer
}

/// Alignment options
pub type Alignment {
  Top
  Bottom
  Right
  Left
  CenterX
  CenterY
}

/// Location for nearby elements
pub type Location {
  Above
  Below
  OnRight
  OnLeft
  Within
  Behind
}

/// Self descriptor for self-alignment
pub type SelfDescriptor {
  Self(Alignment)
}

/// Content descriptor for content alignment
pub type ContentDescriptor {
  Content(Alignment)
}

/// Intermediate representation for CSS generation
pub type Intermediate {
  Intermediate(
    selector: String,
    props: List(#(String, String)),
    closing: String,
    others: List(Intermediate),
  )
}

// ============================================================================
// CONSTANTS AND HELPER FUNCTIONS
// ============================================================================

/// All alignment options
pub fn alignments() -> List(Alignment) {
  [Top, Bottom, Right, Left, CenterX, CenterY]
}

/// All location options
pub fn locations() -> List(Location) {
  [Above, Below, OnRight, OnLeft, Within, Behind]
}

/// Get the CSS class name for a self alignment descriptor
pub fn self_name(desc: SelfDescriptor) -> String {
  case desc {
    Self(Top) -> dot(classes.align_top)
    Self(Bottom) -> dot(classes.align_bottom)
    Self(Right) -> dot(classes.align_right)
    Self(Left) -> dot(classes.align_left)
    Self(CenterX) -> dot(classes.align_center_x)
    Self(CenterY) -> dot(classes.align_center_y)
  }
}

/// Get the CSS class name for a content alignment descriptor
pub fn content_name(desc: ContentDescriptor) -> String {
  case desc {
    Content(Top) -> dot(classes.content_top)
    Content(Bottom) -> dot(classes.content_bottom)
    Content(Right) -> dot(classes.content_right)
    Content(Left) -> dot(classes.content_left)
    Content(CenterX) -> dot(classes.content_center_x)
    Content(CenterY) -> dot(classes.content_center_y)
  }
}

/// Create an empty intermediate representation
pub fn empty_intermediate(selector: String, closing: String) -> Intermediate {
  Intermediate(selector: selector, props: [], closing: closing, others: [])
}

/// Helper to create a CSS class selector
pub fn dot(class: String) -> String {
  "." <> class
}

// ============================================================================
// RENDERING FUNCTIONS
// ============================================================================

/// Render rules using intermediate representation
fn render_rules(
  intermediate: Intermediate,
  rules_to_render: List(Rule),
) -> Intermediate {
  let Intermediate(
    selector: parent_selector,
    props: _parent_props,
    closing: _parent_closing,
    others: _parent_others,
  ) = intermediate

  list.fold(rules_to_render, intermediate, fn(rendered, rule) {
    let Intermediate(
      selector: r_selector,
      props: r_props,
      closing: r_closing,
      others: r_others,
    ) = rendered

    case rule {
      Prop(name, val) ->
        Intermediate(
          selector: r_selector,
          props: [#(name, val), ..r_props],
          closing: r_closing,
          others: r_others,
        )

      Supports(#(prop, value), props) -> {
        let support_selector =
          "@supports (" <> prop <> ":" <> value <> ") {" <> parent_selector
        Intermediate(
          selector: r_selector,
          props: r_props,
          closing: r_closing,
          others: [
            Intermediate(
              selector: support_selector,
              props: props,
              closing: "\n}",
              others: [],
            ),
            ..r_others
          ],
        )
      }

      Adjacent(selector, adj_rules) ->
        Intermediate(
          selector: r_selector,
          props: r_props,
          closing: r_closing,
          others: [
            render_rules(
              empty_intermediate(parent_selector <> " + " <> selector, ""),
              adj_rules,
            ),
            ..r_others
          ],
        )

      Child(child, child_rules) ->
        Intermediate(
          selector: r_selector,
          props: r_props,
          closing: r_closing,
          others: [
            render_rules(
              empty_intermediate(parent_selector <> " > " <> child, ""),
              child_rules,
            ),
            ..r_others
          ],
        )

      AllChildren(child, child_rules) ->
        Intermediate(
          selector: r_selector,
          props: r_props,
          closing: r_closing,
          others: [
            render_rules(
              empty_intermediate(parent_selector <> " " <> child, ""),
              child_rules,
            ),
            ..r_others
          ],
        )

      Descriptor(descriptor, descriptor_rules) ->
        Intermediate(
          selector: r_selector,
          props: r_props,
          closing: r_closing,
          others: [
            render_rules(
              empty_intermediate(parent_selector <> descriptor, ""),
              descriptor_rules,
            ),
            ..r_others
          ],
        )

      Batch(batched) ->
        Intermediate(
          selector: r_selector,
          props: r_props,
          closing: r_closing,
          others: [
            render_rules(empty_intermediate(parent_selector, ""), batched),
            ..r_others
          ],
        )
    }
  })
}

// ============================================================================
// STATIC STYLESHEET GENERATION
// ============================================================================
fn render_intermediate_compact(intermediate: Intermediate) -> String {
  let Intermediate(
    selector: selector,
    props: props,
    closing: closing,
    others: others,
  ) = intermediate

  let class_str = render_class_compact_intermediate(selector, props, closing)
  let others_str =
    others
    |> list.map(render_intermediate_compact)
    |> string.join("")

  class_str <> others_str
}

/// Render a single class rule (compact)
fn render_class_compact_intermediate(
  selector: String,
  props: List(#(String, String)),
  closing: String,
) -> String {
  case props {
    [] -> ""
    _ -> {
      let values =
        props
        |> list.map(fn(pair) { pair.0 <> ":" <> pair.1 <> ";" })
        |> string.join("")
      selector <> "{" <> values <> closing <> "}"
    }
  }
}

/// Render list of classes to CSS string (compact format)
fn render_compact(style_classes: List(Class)) -> String {
  style_classes
  |> list.fold_right([], fn(existing, class) {
    let Class(name, style_rules) = class
    [render_rules(empty_intermediate(name, ""), style_rules), ..existing]
  })
  |> list.map(render_intermediate_compact)
  |> string.join("")
}

// ============================================================================
// STATIC STYLESHEET GENERATION
// ============================================================================

/// Viewport rules
pub fn viewport_rules() -> String {
  "html, body {\n    height: 100%;\n    width: 100%;\n} "
}

/// Generate the complete static stylesheet
pub fn rules() -> String {
  overrides() <> render_compact(list.append(base_sheet(), common_values()))
}

// ============================================================================
// STYLESHEET COMPONENTS
// ============================================================================

/// Overrides and resets for input elements
fn overrides() -> String {
  viewport_rules()
  <> input_text_reset()
  <> slider_reset()
  <> track_reset()
  <> thumb_reset()
}

/// Input text reset styles
fn input_text_reset() -> String {
  render_compact([
    Class("input::-moz-selection", [
      Prop("background-color", "Highlight"),
      Prop("color", "HighlightText"),
    ]),
    Class("textarea::-moz-selection", [
      Prop("background-color", "Highlight"),
      Prop("color", "HighlightText"),
    ]),
    Class("input::selection", [
      Prop("background-color", "Highlight"),
      Prop("color", "HighlightText"),
    ]),
    Class("textarea::selection", [
      Prop("background-color", "Highlight"),
      Prop("color", "HighlightText"),
    ]),
    Class(dot(classes.any) <> ":focus", [Prop("outline", "none")]),
  ])
}

/// Slider reset styles
fn slider_reset() -> String {
  render_compact([
    Class("input[type=\"range\"]", [
      Prop("-webkit-appearance", "none"),
      Prop("appearance", "none"),
      Prop("background", "transparent"),
    ]),
  ])
}

/// Track reset styles
fn track_reset() -> String {
  render_compact([
    Class("input[type=\"range\"]::-webkit-slider-track", [
      Prop("-webkit-appearance", "none"),
      Prop("appearance", "none"),
      Prop("cursor", "pointer"),
    ]),
    Class("input[type=\"range\"]::-moz-range-track", [
      Prop("-webkit-appearance", "none"),
      Prop("appearance", "none"),
      Prop("cursor", "pointer"),
    ]),
    Class("input[type=\"range\"]::-ms-track", [
      Prop("-webkit-appearance", "none"),
      Prop("appearance", "none"),
      Prop("cursor", "pointer"),
    ]),
  ])
}

/// Thumb reset styles
fn thumb_reset() -> String {
  render_compact([
    Class("input[type=\"range\"]::-webkit-slider-thumb", [
      Prop("-webkit-appearance", "none"),
      Prop("appearance", "none"),
    ]),
    Class("input[type=\"range\"]::-moz-range-thumb", [
      Prop("-webkit-appearance", "none"),
      Prop("appearance", "none"),
    ]),
    Class("input[type=\"range\"]::-ms-thumb", [
      Prop("-webkit-appearance", "none"),
      Prop("appearance", "none"),
    ]),
  ])
}

/// Common utility classes (alignments, spacing, etc.)
fn common_values() -> List(Class) {
  list.flatten([
    // Border width utilities (0-6px)
    list.range(0, 6)
      |> list.map(fn(x) {
        Class(".border-" <> int.to_string(x), [
          Prop("border-width", int.to_string(x) <> "px"),
        ])
      }),

    // Font size utilities (8-32px)
    list.range(8, 32)
      |> list.map(fn(i) {
        Class(".font-size-" <> int.to_string(i), [
          Prop("font-size", int.to_string(i) <> "px"),
        ])
      }),

    // Padding utilities (0-24px)
    list.range(0, 24)
      |> list.map(fn(i) {
        Class(".p-" <> int.to_string(i), [
          Prop("padding", int.to_string(i) <> "px"),
        ])
      }),

    // Font variants
    [
      Class(".v-smcp", [Prop("font-variant", "small-caps")]),
      Class(".v-smcp-off", [Prop("font-variant", "normal")]),
    ],
    font_variant("zero"),
    font_variant("onum"),
    font_variant("liga"),
    font_variant("dlig"),
    font_variant("ordn"),
    font_variant("tnum"),
    font_variant("afrc"),
    font_variant("frac"),
  ])
}

/// Font variant helper
fn font_variant(var: String) -> List(Class) {
  [
    Class(".v-" <> var, [Prop("font-feature-settings", "\"" <> var <> "\"")]),
    Class(".v-" <> var <> "-off", [
      Prop("font-feature-settings", "\"" <> var <> "\" 0"),
    ]),
  ]
}

/// Generate alignment rules for both content and self alignment
/// This creates Descriptor rules for content alignment classes and Child rules for self alignment
fn describe_alignment(
  values: fn(Alignment) -> #(List(Rule), List(Rule)),
) -> Rule {
  Batch(
    list.flat_map(alignments(), fn(alignment) {
      let #(content, indiv) = values(alignment)
      [
        Descriptor(content_name(Content(alignment)), content),
        Child(dot(classes.any), [
          Descriptor(self_name(Self(alignment)), indiv),
        ]),
      ]
    }),
  )
}

/// Generate grid alignment rules (similar to describe_alignment but simpler)
fn grid_alignments(values: fn(Alignment) -> List(Rule)) -> Rule {
  Batch(
    list.flat_map(alignments(), fn(alignment) {
      [
        Child(dot(classes.any), [
          Descriptor(self_name(Self(alignment)), values(alignment)),
        ]),
      ]
    }),
  )
}

/// Element description rules - used in multiple places
fn el_description() -> List(Rule) {
  [
    Prop("display", "flex"),
    Prop("flex-direction", "column"),
    Prop("white-space", "pre"),
    Descriptor(dot(classes.has_behind), [
      Prop("z-index", "0"),
      Child(dot(classes.behind), [Prop("z-index", "-1")]),
    ]),
    Descriptor(dot(classes.se_button), [
      Child(dot(classes.text), [
        Descriptor(dot(classes.height_fill), [Prop("flex-grow", "0")]),
        Descriptor(dot(classes.width_fill), [
          Prop("align-self", "auto !important"),
        ]),
      ]),
    ]),
    Child(dot(classes.height_content), [Prop("height", "auto")]),
    Child(dot(classes.height_fill), [Prop("flex-grow", "100000")]),
    Child(dot(classes.width_fill), [Prop("width", "100%")]),
    Child(dot(classes.width_fill_portion), [Prop("width", "100%")]),
    Child(dot(classes.width_content), [Prop("align-self", "flex-start")]),
    describe_alignment(fn(alignment) {
      case alignment {
        Top -> #([Prop("justify-content", "flex-start")], [
          Prop("margin-bottom", "auto !important"),
          Prop("margin-top", "0 !important"),
        ])
        Bottom -> #([Prop("justify-content", "flex-end")], [
          Prop("margin-top", "auto !important"),
          Prop("margin-bottom", "0 !important"),
        ])
        Right -> #([Prop("align-items", "flex-end")], [
          Prop("align-self", "flex-end"),
        ])
        Left -> #([Prop("align-items", "flex-start")], [
          Prop("align-self", "flex-start"),
        ])
        CenterX -> #([Prop("align-items", "center")], [
          Prop("align-self", "center"),
        ])
        CenterY -> #(
          [
            Child(dot(classes.any), [
              Prop("margin-top", "auto"),
              Prop("margin-bottom", "auto"),
            ]),
          ],
          [
            Prop("margin-top", "auto !important"),
            Prop("margin-bottom", "auto !important"),
          ],
        )
      }
    }),
  ]
}

/// Base stylesheet classes
fn base_sheet() -> List(Class) {
  [
    // html, body defaults
    Class("html,body", [
      Prop("height", "100%"),
      Prop("padding", "0"),
      Prop("margin", "0"),
    ]),

    // Image container
    Class(
      dot(classes.any) <> dot(classes.single) <> dot(classes.image_container),
      [
        Prop("display", "block"),
        Descriptor(dot(classes.height_fill), [
          Child("img", [
            Prop("max-height", "100%"),
            Prop("object-fit", "cover"),
          ]),
        ]),
        Descriptor(dot(classes.width_fill), [
          Child("img", [
            Prop("max-width", "100%"),
            Prop("object-fit", "cover"),
          ]),
        ]),
      ],
    ),

    // Focus outline removal
    Class(dot(classes.any) <> ":focus", [
      Prop("outline", "none"),
    ]),

    // Root element
    Class(dot(classes.root), [
      Prop("width", "100%"),
      Prop("height", "auto"),
      Prop("min-height", "100%"),
      Prop("z-index", "0"),
      Descriptor(dot(classes.any) <> dot(classes.height_fill), [
        Prop("height", "100%"),
        Child(dot(classes.height_fill), [
          Prop("height", "100%"),
        ]),
      ]),
      Child(dot(classes.in_front), [
        Descriptor(dot(classes.nearby), [
          Prop("position", "fixed"),
          Prop("z-index", "20"),
        ]),
      ]),
    ]),

    // Nearby positioning
    Class(dot(classes.nearby), [
      Prop("position", "relative"),
      Prop("border", "none"),
      Prop("display", "flex"),
      Prop("flex-direction", "row"),
      Prop("flex-basis", "auto"),
      Descriptor(dot(classes.single), el_description()),
      // Above
      Descriptor(dot(classes.above), [
        Prop("position", "absolute"),
        Prop("bottom", "100%"),
        Prop("left", "0"),
        Prop("width", "100%"),
        Prop("z-index", "20"),
        Prop("margin", "0 !important"),
        Child(dot(classes.height_fill), [
          Prop("height", "auto"),
        ]),
        Child(dot(classes.width_fill), [
          Prop("width", "100%"),
        ]),
        Prop("pointer-events", "none"),
        Child("*", [
          Prop("pointer-events", "auto"),
        ]),
      ]),
      // Below
      Descriptor(dot(classes.below), [
        Prop("position", "absolute"),
        Prop("bottom", "0"),
        Prop("left", "0"),
        Prop("height", "0"),
        Prop("width", "100%"),
        Prop("z-index", "20"),
        Prop("margin", "0 !important"),
        Prop("pointer-events", "none"),
        Child("*", [
          Prop("pointer-events", "auto"),
        ]),
        Child(dot(classes.height_fill), [
          Prop("height", "auto"),
        ]),
      ]),
      // OnRight
      Descriptor(dot(classes.on_right), [
        Prop("position", "absolute"),
        Prop("left", "100%"),
        Prop("top", "0"),
        Prop("height", "100%"),
        Prop("margin", "0 !important"),
        Prop("z-index", "20"),
        Prop("pointer-events", "none"),
        Child("*", [
          Prop("pointer-events", "auto"),
        ]),
      ]),
      // OnLeft
      Descriptor(dot(classes.on_left), [
        Prop("position", "absolute"),
        Prop("right", "100%"),
        Prop("top", "0"),
        Prop("height", "100%"),
        Prop("margin", "0 !important"),
        Prop("z-index", "20"),
        Prop("pointer-events", "none"),
        Child("*", [
          Prop("pointer-events", "auto"),
        ]),
      ]),
      // InFront (Within)
      Descriptor(dot(classes.in_front), [
        Prop("position", "absolute"),
        Prop("width", "100%"),
        Prop("height", "100%"),
        Prop("left", "0"),
        Prop("top", "0"),
        Prop("margin", "0 !important"),
        Prop("pointer-events", "none"),
        Child("*", [
          Prop("pointer-events", "auto"),
        ]),
      ]),
      // Behind
      Descriptor(dot(classes.behind), [
        Prop("position", "absolute"),
        Prop("width", "100%"),
        Prop("height", "100%"),
        Prop("left", "0"),
        Prop("top", "0"),
        Prop("margin", "0 !important"),
        Prop("z-index", "0"),
        Prop("pointer-events", "none"),
        Child("*", [
          Prop("pointer-events", "auto"),
        ]),
      ]),
    ]),

    // THE BIG ONE: .any with all nested descriptors
    Class(dot(classes.any), [
      Prop("position", "relative"),
      Prop("border", "none"),
      Prop("flex-shrink", "0"),
      Prop("display", "flex"),
      Prop("flex-direction", "row"),
      Prop("flex-basis", "auto"),
      Prop("resize", "none"),
      Prop("font-feature-settings", "inherit"),
      Prop("box-sizing", "border-box"),
      Prop("margin", "0"),
      Prop("padding", "0"),
      Prop("border-width", "0"),
      Prop("border-style", "solid"),
      Prop("font-size", "inherit"),
      Prop("color", "inherit"),
      Prop("font-family", "inherit"),
      Prop("line-height", "1"),
      Prop("font-weight", "inherit"),
      Prop("text-decoration", "none"),
      Prop("font-style", "inherit"),

      // Utility descriptors
      Descriptor(dot(classes.wrapped), [Prop("flex-wrap", "wrap")]),
      Descriptor(dot(classes.no_text_selection), [
        Prop("-moz-user-select", "none"),
        Prop("-webkit-user-select", "none"),
        Prop("-ms-user-select", "none"),
        Prop("user-select", "none"),
      ]),
      Descriptor(dot(classes.cursor_pointer), [Prop("cursor", "pointer")]),
      Descriptor(dot(classes.cursor_text), [Prop("cursor", "text")]),
      Descriptor(dot(classes.pass_pointer_events), [
        Prop("pointer-events", "none !important"),
      ]),
      Descriptor(dot(classes.capture_pointer_events), [
        Prop("pointer-events", "auto !important"),
      ]),
      Descriptor(dot(classes.transparent), [Prop("opacity", "0")]),
      Descriptor(dot(classes.opaque_class), [Prop("opacity", "1")]),
      Descriptor(dot(classes.hover) <> dot(classes.transparent) <> ":hover", [
        Prop("opacity", "0"),
      ]),
      Descriptor(dot(classes.hover) <> dot(classes.opaque_class) <> ":hover", [
        Prop("opacity", "1"),
      ]),
      Descriptor(dot(classes.focus) <> dot(classes.transparent) <> ":focus", [
        Prop("opacity", "0"),
      ]),
      Descriptor(dot(classes.focus) <> dot(classes.opaque_class) <> ":focus", [
        Prop("opacity", "1"),
      ]),
      Descriptor(dot(classes.active) <> dot(classes.transparent) <> ":active", [
        Prop("opacity", "0"),
      ]),
      Descriptor(dot(classes.active) <> dot(classes.opaque_class) <> ":active", [
        Prop("opacity", "1"),
      ]),
      Descriptor(dot(classes.transition), [
        Prop(
          "transition",
          "transform 160ms, opacity 160ms, filter 160ms, background-color 160ms, color 160ms, font-size 160ms",
        ),
      ]),
      Descriptor(dot(classes.scrollbars), [
        Prop("overflow", "auto"),
        Prop("flex-shrink", "1"),
      ]),
      Descriptor(dot(classes.scrollbars_x), [
        Prop("overflow-x", "auto"),
        Descriptor(dot(classes.row), [Prop("flex-shrink", "1")]),
      ]),
      Descriptor(dot(classes.scrollbars_y), [
        Prop("overflow-y", "auto"),
        Descriptor(dot(classes.column), [Prop("flex-shrink", "1")]),
        Descriptor(dot(classes.single), [Prop("flex-shrink", "1")]),
      ]),
      Descriptor(dot(classes.clip), [Prop("overflow", "hidden")]),
      Descriptor(dot(classes.clip_x), [Prop("overflow-x", "hidden")]),
      Descriptor(dot(classes.clip_y), [Prop("overflow-y", "hidden")]),
      Descriptor(dot(classes.width_content), [Prop("width", "auto")]),
      Descriptor(dot(classes.border_none), [Prop("border-width", "0")]),
      Descriptor(dot(classes.border_dashed), [Prop("border-style", "dashed")]),
      Descriptor(dot(classes.border_dotted), [Prop("border-style", "dotted")]),
      Descriptor(dot(classes.border_solid), [Prop("border-style", "solid")]),
      Descriptor(dot(classes.text), [
        Prop("white-space", "pre"),
        Prop("display", "inline-block"),
      ]),
      Descriptor(dot(classes.input_text), [
        Prop("line-height", "1.05"),
        Prop("background", "transparent"),
        Prop("text-align", "inherit"),
      ]),

      // Single element descriptor
      Descriptor(dot(classes.single), el_description()),

      // Row layout descriptor
      Descriptor(dot(classes.row), [
        Prop("display", "flex"),
        Prop("flex-direction", "row"),
        Child(dot(classes.any), [
          Prop("flex-basis", "0%"),
          Descriptor(dot(classes.width_exact), [Prop("flex-basis", "auto")]),
          Descriptor(dot(classes.link), [Prop("flex-basis", "auto")]),
        ]),
        Child(dot(classes.height_fill), [
          Prop("align-self", "stretch !important"),
        ]),
        Child(dot(classes.height_fill_portion), [
          Prop("align-self", "stretch !important"),
        ]),
        Child(dot(classes.width_fill), [
          Prop("flex-grow", "100000"),
        ]),
        Child(dot(classes.container), [
          Prop("flex-grow", "0"),
          Prop("flex-basis", "auto"),
          Prop("align-self", "stretch"),
        ]),
        // Alignment container children for row
        Child("u:first-of-type." <> classes.align_container_right, [
          Prop("flex-grow", "1"),
        ]),
        Child("s:first-of-type." <> classes.align_container_center_x, [
          Prop("flex-grow", "1"),
          Child(dot(classes.align_center_x), [
            Prop("margin-left", "auto !important"),
          ]),
        ]),
        Child("s:last-of-type." <> classes.align_container_center_x, [
          Prop("flex-grow", "1"),
          Child(dot(classes.align_center_x), [
            Prop("margin-right", "auto !important"),
          ]),
        ]),
        Child("s:only-of-type." <> classes.align_container_center_x, [
          Prop("flex-grow", "1"),
          Child(dot(classes.align_center_y), [
            Prop("margin-top", "auto !important"),
            Prop("margin-bottom", "auto !important"),
          ]),
        ]),
        Child("s:last-of-type." <> classes.align_container_center_x <> " ~ u", [
          Prop("flex-grow", "0"),
        ]),
        Child(
          "u:first-of-type."
            <> classes.align_container_right
            <> " ~ s."
            <> classes.align_container_center_x,
          [Prop("flex-grow", "0")],
        ),
        // Row alignment rules
        describe_alignment(fn(alignment) {
          case alignment {
            Top -> #([Prop("align-items", "flex-start")], [
              Prop("align-self", "flex-start"),
            ])
            Bottom -> #([Prop("align-items", "flex-end")], [
              Prop("align-self", "flex-end"),
            ])
            Right -> #([Prop("justify-content", "flex-end")], [])
            Left -> #([Prop("justify-content", "flex-start")], [])
            CenterX -> #([Prop("justify-content", "center")], [])
            CenterY -> #([Prop("align-items", "center")], [
              Prop("align-self", "center"),
            ])
          }
        }),
        Descriptor(dot(classes.space_evenly), [
          Prop("justify-content", "space-between"),
        ]),
        Descriptor(dot(classes.input_label), [Prop("align-items", "baseline")]),
      ]),

      // Column layout descriptor
      Descriptor(dot(classes.column), [
        Prop("display", "flex"),
        Prop("flex-direction", "column"),
        Child(dot(classes.any), [
          Prop("flex-basis", "0px"),
          Prop("min-height", "min-content"),
          Descriptor(dot(classes.height_exact), [Prop("flex-basis", "auto")]),
        ]),
        Child(dot(classes.height_fill), [
          Prop("flex-grow", "100000"),
        ]),
        Child(dot(classes.width_fill), [
          Prop("width", "100%"),
        ]),
        Child(dot(classes.width_fill_portion), [
          Prop("width", "100%"),
        ]),
        Child(dot(classes.width_content), [
          Prop("align-self", "flex-start"),
        ]),
        // Alignment container children for column
        Child("u:first-of-type." <> classes.align_container_bottom, [
          Prop("flex-grow", "1"),
        ]),
        Child("s:first-of-type." <> classes.align_container_center_y, [
          Prop("flex-grow", "1"),
          Child(dot(classes.align_center_y), [
            Prop("margin-top", "auto !important"),
            Prop("margin-bottom", "0 !important"),
          ]),
        ]),
        Child("s:last-of-type." <> classes.align_container_center_y, [
          Prop("flex-grow", "1"),
          Child(dot(classes.align_center_y), [
            Prop("margin-bottom", "auto !important"),
            Prop("margin-top", "0 !important"),
          ]),
        ]),
        Child("s:only-of-type." <> classes.align_container_center_y, [
          Prop("flex-grow", "1"),
          Child(dot(classes.align_center_y), [
            Prop("margin-top", "auto !important"),
            Prop("margin-bottom", "auto !important"),
          ]),
        ]),
        Child("s:last-of-type." <> classes.align_container_center_y <> " ~ u", [
          Prop("flex-grow", "0"),
        ]),
        Child(
          "u:first-of-type."
            <> classes.align_container_bottom
            <> " ~ s."
            <> classes.align_container_center_y,
          [Prop("flex-grow", "0")],
        ),
        // Column alignment rules
        describe_alignment(fn(alignment) {
          case alignment {
            Top -> #([Prop("justify-content", "flex-start")], [
              Prop("margin-bottom", "auto"),
            ])
            Bottom -> #([Prop("justify-content", "flex-end")], [
              Prop("margin-top", "auto"),
            ])
            Right -> #([Prop("align-items", "flex-end")], [
              Prop("align-self", "flex-end"),
            ])
            Left -> #([Prop("align-items", "flex-start")], [
              Prop("align-self", "flex-start"),
            ])
            CenterX -> #([Prop("align-items", "center")], [
              Prop("align-self", "center"),
            ])
            CenterY -> #([Prop("justify-content", "center")], [])
          }
        }),
        Child(dot(classes.container), [
          Prop("flex-grow", "0"),
          Prop("flex-basis", "auto"),
          Prop("width", "100%"),
          Prop("align-self", "stretch !important"),
        ]),
        Descriptor(dot(classes.space_evenly), [
          Prop("justify-content", "space-between"),
        ]),
      ]),

      // Grid layout descriptor
      Descriptor(dot(classes.grid), [
        Prop("display", "-ms-grid"),
        Child(".gp", [
          Child(dot(classes.any), [
            Prop("width", "100%"),
          ]),
        ]),
        Supports(#("display", "grid"), [
          #("display", "grid"),
        ]),
        grid_alignments(fn(alignment) {
          case alignment {
            Top -> [Prop("justify-content", "flex-start")]
            Bottom -> [Prop("justify-content", "flex-end")]
            Right -> [Prop("align-items", "flex-end")]
            Left -> [Prop("align-items", "flex-start")]
            CenterX -> [Prop("align-items", "center")]
            CenterY -> [Prop("justify-content", "center")]
          }
        }),
      ]),

      // Page layout descriptor
      Descriptor(dot(classes.page), [
        Prop("display", "block"),
        Child(dot(classes.any) <> ":first-child", [
          Prop("margin", "0 !important"),
        ]),
        Child(
          dot(classes.any)
            <> self_name(Self(Left))
            <> ":first-child + ."
            <> classes.any,
          [Prop("margin", "0 !important")],
        ),
        Child(
          dot(classes.any)
            <> self_name(Self(Right))
            <> ":first-child + ."
            <> classes.any,
          [Prop("margin", "0 !important")],
        ),
        describe_alignment(fn(alignment) {
          case alignment {
            Top -> #([], [])
            Bottom -> #([], [])
            Right -> #([], [
              Prop("float", "right"),
              Descriptor("::after", [
                Prop("content", "\"\""),
                Prop("display", "table"),
                Prop("clear", "both"),
              ]),
            ])
            Left -> #([], [
              Prop("float", "left"),
              Descriptor("::after", [
                Prop("content", "\"\""),
                Prop("display", "table"),
                Prop("clear", "both"),
              ]),
            ])
            CenterX -> #([], [])
            CenterY -> #([], [])
          }
        }),
      ]),

      // Input multiline descriptors
      Descriptor(dot(classes.input_multiline), [
        Prop("white-space", "pre-wrap !important"),
        Prop("height", "100%"),
        Prop("width", "100%"),
        Prop("background-color", "transparent"),
      ]),
      Descriptor(dot(classes.input_multiline_wrapper), [
        Descriptor(dot(classes.single), [Prop("flex-basis", "auto")]),
      ]),
      Descriptor(dot(classes.input_multiline_parent), [
        Prop("white-space", "pre-wrap !important"),
        Prop("cursor", "text"),
        Child(dot(classes.input_multiline_filler), [
          Prop("white-space", "pre-wrap !important"),
          Prop("color", "transparent"),
        ]),
      ]),

      // Paragraph layout descriptor
      Descriptor(dot(classes.paragraph), [
        Prop("display", "block"),
        Prop("white-space", "normal"),
        Prop("overflow-wrap", "break-word"),
        Descriptor(dot(classes.has_behind), [
          Prop("z-index", "0"),
          Child(dot(classes.behind), [
            Prop("z-index", "-1"),
          ]),
        ]),
        AllChildren(dot(classes.text), [
          Prop("display", "inline"),
          Prop("white-space", "normal"),
        ]),
        AllChildren(dot(classes.paragraph), [
          Prop("display", "inline"),
          Descriptor("::after", [
            Prop("content", "none"),
          ]),
          Descriptor("::before", [
            Prop("content", "none"),
          ]),
        ]),
        AllChildren(dot(classes.single), [
          Prop("display", "inline"),
          Prop("white-space", "normal"),
          Descriptor(dot(classes.width_exact), [
            Prop("display", "inline-block"),
          ]),
          Descriptor(dot(classes.in_front), [Prop("display", "flex")]),
          Descriptor(dot(classes.behind), [Prop("display", "flex")]),
          Descriptor(dot(classes.above), [Prop("display", "flex")]),
          Descriptor(dot(classes.below), [Prop("display", "flex")]),
          Descriptor(dot(classes.on_right), [Prop("display", "flex")]),
          Descriptor(dot(classes.on_left), [Prop("display", "flex")]),
          Child(dot(classes.text), [
            Prop("display", "inline"),
            Prop("white-space", "normal"),
          ]),
        ]),
        Child(dot(classes.row), [
          Prop("display", "inline"),
        ]),
        Child(dot(classes.column), [
          Prop("display", "inline-flex"),
        ]),
        Child(dot(classes.grid), [
          Prop("display", "inline-grid"),
        ]),
        describe_alignment(fn(alignment) {
          case alignment {
            Top -> #([], [])
            Bottom -> #([], [])
            Right -> #([], [Prop("float", "right")])
            Left -> #([], [Prop("float", "left")])
            CenterX -> #([], [])
            CenterY -> #([], [])
          }
        }),
      ]),

      // Hidden class
      Descriptor(".hidden", [
        Prop("display", "none"),
      ]),

      // Font weights
      Descriptor(dot(classes.text_thin), [Prop("font-weight", "100")]),
      Descriptor(dot(classes.text_extra_light), [Prop("font-weight", "200")]),
      Descriptor(dot(classes.text_light), [Prop("font-weight", "300")]),
      Descriptor(dot(classes.text_normal_weight), [Prop("font-weight", "400")]),
      Descriptor(dot(classes.text_medium), [Prop("font-weight", "500")]),
      Descriptor(dot(classes.text_semi_bold), [Prop("font-weight", "600")]),
      Descriptor(dot(classes.bold), [Prop("font-weight", "700")]),
      Descriptor(dot(classes.text_extra_bold), [Prop("font-weight", "800")]),
      Descriptor(dot(classes.text_heavy), [Prop("font-weight", "900")]),

      // Font styles
      Descriptor(dot(classes.italic), [Prop("font-style", "italic")]),
      Descriptor(dot(classes.strike), [Prop("text-decoration", "line-through")]),
      Descriptor(dot(classes.underline), [
        Prop("text-decoration", "underline"),
        Prop("text-decoration-skip-ink", "auto"),
        Prop("text-decoration-skip", "ink"),
      ]),
      Descriptor(dot(classes.underline) <> dot(classes.strike), [
        Prop("text-decoration", "line-through underline"),
        Prop("text-decoration-skip-ink", "auto"),
        Prop("text-decoration-skip", "ink"),
      ]),
      Descriptor(dot(classes.text_unitalicized), [Prop("font-style", "normal")]),

      // Text alignment
      Descriptor(dot(classes.text_justify), [Prop("text-align", "justify")]),
      Descriptor(dot(classes.text_justify_all), [
        Prop("text-align", "justify-all"),
      ]),
      Descriptor(dot(classes.text_center), [Prop("text-align", "center")]),
      Descriptor(dot(classes.text_right), [Prop("text-align", "right")]),
      Descriptor(dot(classes.text_left), [Prop("text-align", "left")]),

      // Modal
      Descriptor(".modal", [
        Prop("position", "fixed"),
        Prop("left", "0"),
        Prop("top", "0"),
        Prop("width", "100%"),
        Prop("height", "100%"),
        Prop("pointer-events", "none"),
      ]),
    ]),
  ]
}

// ============================================================================
// CSS RULE TYPES
// ============================================================================

/// Internal CSS rule representation
type Rule {
  Prop(name: String, value: String)
  Child(selector: String, rules: List(Rule))
  AllChildren(selector: String, rules: List(Rule))
  Supports(condition: #(String, String), properties: List(#(String, String)))
  Descriptor(selector: String, rules: List(Rule))
  Adjacent(selector: String, rules: List(Rule))
  Batch(List(Rule))
}

/// CSS class with rules
type Class {
  Class(selector: String, rules: List(Rule))
}
