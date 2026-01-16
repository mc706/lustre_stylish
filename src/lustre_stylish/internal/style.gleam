//// CSS class names and static stylesheet generation for lustre_stylish.
////
//// This module generates the complete static CSS stylesheet that defines
//// all the common utility classes used throughout the library.
//// This is a direct translation of elm-ui's Internal.Style module.

import gleam/int
import gleam/list
import gleam/string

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
  let cls = classes()
  case desc {
    Self(Top) -> dot(cls.align_top)
    Self(Bottom) -> dot(cls.align_bottom)
    Self(Right) -> dot(cls.align_right)
    Self(Left) -> dot(cls.align_left)
    Self(CenterX) -> dot(cls.align_center_x)
    Self(CenterY) -> dot(cls.align_center_y)
  }
}

/// Get the CSS class name for a content alignment descriptor
pub fn content_name(desc: ContentDescriptor) -> String {
  let cls = classes()
  case desc {
    Content(Top) -> dot(cls.content_top)
    Content(Bottom) -> dot(cls.content_bottom)
    Content(Right) -> dot(cls.content_right)
    Content(Left) -> dot(cls.content_left)
    Content(CenterX) -> dot(cls.content_center_x)
    Content(CenterY) -> dot(cls.content_center_y)
  }
}

/// Create an empty intermediate representation
pub fn empty_intermediate(selector: String, closing: String) -> Intermediate {
  Intermediate(selector: selector, props: [], closing: closing, others: [])
}

// ============================================================================
// CSS CLASS NAMES
// ============================================================================

/// All CSS class names used by lustre_stylish.
/// These are short, minified names for performance.
pub type Classes {
  Classes(
    root: String,
    any: String,
    single: String,
    row: String,
    column: String,
    page: String,
    paragraph: String,
    text: String,
    grid: String,
    image_container: String,
    wrapped: String,
    // widths/heights
    width_fill: String,
    width_content: String,
    width_exact: String,
    width_fill_portion: String,
    height_fill: String,
    height_content: String,
    height_exact: String,
    height_fill_portion: String,
    se_button: String,
    // nearby elements
    nearby: String,
    above: String,
    below: String,
    on_right: String,
    on_left: String,
    in_front: String,
    behind: String,
    has_behind: String,
    // alignments
    align_top: String,
    align_bottom: String,
    align_right: String,
    align_left: String,
    align_center_x: String,
    align_center_y: String,
    aligned_horizontally: String,
    aligned_vertically: String,
    // space evenly
    space_evenly: String,
    container: String,
    align_container_right: String,
    align_container_bottom: String,
    align_container_center_x: String,
    align_container_center_y: String,
    // content alignments
    content_top: String,
    content_bottom: String,
    content_right: String,
    content_left: String,
    content_center_x: String,
    content_center_y: String,
    // selection
    no_text_selection: String,
    cursor_pointer: String,
    cursor_text: String,
    // pointer events
    pass_pointer_events: String,
    capture_pointer_events: String,
    transparent: String,
    opaque_class: String,
    overflow_hidden: String,
    // special state classes
    hover: String,
    focus: String,
    focused_within: String,
    active: String,
    // scrollbars
    scrollbars: String,
    scrollbars_x: String,
    scrollbars_y: String,
    clip: String,
    clip_x: String,
    clip_y: String,
    // borders
    border_none: String,
    border_dashed: String,
    border_dotted: String,
    border_solid: String,
    // text weight
    size_by_capital: String,
    full_size: String,
    text_thin: String,
    text_extra_light: String,
    text_light: String,
    text_normal_weight: String,
    text_medium: String,
    text_semi_bold: String,
    bold: String,
    text_extra_bold: String,
    text_heavy: String,
    italic: String,
    strike: String,
    underline: String,
    text_unitalicized: String,
    // text alignment
    text_justify: String,
    text_justify_all: String,
    text_center: String,
    text_right: String,
    text_left: String,
    transition: String,
    // input text
    input_text: String,
    input_multiline: String,
    input_multiline_parent: String,
    input_multiline_filler: String,
    input_multiline_wrapper: String,
    input_label: String,
    // link
    link: String,
  )
}

/// The default minified class names
pub fn classes() -> Classes {
  Classes(
    root: "ui",
    any: "s",
    single: "e",
    row: "r",
    column: "c",
    page: "pg",
    paragraph: "p",
    text: "t",
    grid: "g",
    image_container: "ic",
    wrapped: "wrp",
    // widths/heights
    width_fill: "wf",
    width_content: "wc",
    width_exact: "we",
    width_fill_portion: "wfp",
    height_fill: "hf",
    height_content: "hc",
    height_exact: "he",
    height_fill_portion: "hfp",
    se_button: "sbt",
    // nearby elements
    nearby: "nb",
    above: "a",
    below: "b",
    on_right: "or",
    on_left: "ol",
    in_front: "fr",
    behind: "bh",
    has_behind: "hbh",
    // alignments
    align_top: "at",
    align_bottom: "ab",
    align_right: "ar",
    align_left: "al",
    align_center_x: "cx",
    align_center_y: "cy",
    aligned_horizontally: "ah",
    aligned_vertically: "av",
    // space evenly
    space_evenly: "sev",
    container: "ctr",
    align_container_right: "acr",
    align_container_bottom: "acb",
    align_container_center_x: "accx",
    align_container_center_y: "accy",
    // content alignments
    content_top: "ct",
    content_bottom: "cb",
    content_right: "cr",
    content_left: "cl",
    content_center_x: "ccx",
    content_center_y: "ccy",
    // selection
    no_text_selection: "notxt",
    cursor_pointer: "cptr",
    cursor_text: "ctxt",
    // pointer events
    pass_pointer_events: "ppe",
    capture_pointer_events: "cpe",
    transparent: "clr",
    opaque_class: "oq",
    overflow_hidden: "oh",
    // special state classes
    hover: "hv",
    focus: "fcs",
    focused_within: "focus-within",
    active: "atv",
    // scrollbars
    scrollbars: "sb",
    scrollbars_x: "sbx",
    scrollbars_y: "sby",
    clip: "cp",
    clip_x: "cpx",
    clip_y: "cpy",
    // borders
    border_none: "bn",
    border_dashed: "bd",
    border_dotted: "bdt",
    border_solid: "bs",
    // text weight
    size_by_capital: "cap",
    full_size: "fs",
    text_thin: "w1",
    text_extra_light: "w2",
    text_light: "w3",
    text_normal_weight: "w4",
    text_medium: "w5",
    text_semi_bold: "w6",
    bold: "w7",
    text_extra_bold: "w8",
    text_heavy: "w9",
    italic: "i",
    strike: "sk",
    underline: "u",
    text_unitalicized: "tun",
    // text alignment
    text_justify: "tj",
    text_justify_all: "tja",
    text_center: "tc",
    text_right: "tr",
    text_left: "tl",
    transition: "ts",
    // input text
    input_text: "it",
    input_multiline: "iml",
    input_multiline_parent: "imlp",
    input_multiline_filler: "imlf",
    input_multiline_wrapper: "implw",
    input_label: "lbl",
    // link
    link: "lnk",
  )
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
  |> list.fold([], fn(existing, class) {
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
  let cls = classes()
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
    Class(dot(cls.any) <> ":focus", [Prop("outline", "none")]),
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
        Child(dot(classes().any), [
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
        Child(dot(classes().any), [
          Descriptor(self_name(Self(alignment)), values(alignment)),
        ]),
      ]
    }),
  )
}

/// Element description rules - used in multiple places
fn el_description() -> List(Rule) {
  let cls = classes()
  [
    Prop("display", "flex"),
    Prop("flex-direction", "column"),
    Prop("white-space", "pre"),
    Descriptor(dot(cls.has_behind), [
      Prop("z-index", "0"),
      Child(dot(cls.behind), [Prop("z-index", "-1")]),
    ]),
    Descriptor(dot(cls.se_button), [
      Child(dot(cls.text), [
        Descriptor(dot(cls.height_fill), [Prop("flex-grow", "0")]),
        Descriptor(dot(cls.width_fill), [
          Prop("align-self", "auto !important"),
        ]),
      ]),
    ]),
    Child(dot(cls.height_content), [Prop("height", "auto")]),
    Child(dot(cls.height_fill), [Prop("flex-grow", "100000")]),
    Child(dot(cls.width_fill), [Prop("width", "100%")]),
    Child(dot(cls.width_fill_portion), [Prop("width", "100%")]),
    Child(dot(cls.width_content), [Prop("align-self", "flex-start")]),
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
            Child(dot(cls.any), [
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
  let cls = classes()
  [
    // html, body defaults
    Class("html,body", [
      Prop("height", "100%"),
      Prop("padding", "0"),
      Prop("margin", "0"),
    ]),

    // Image container
    Class(dot(cls.any) <> dot(cls.single) <> dot(cls.image_container), [
      Prop("display", "block"),
      Descriptor(dot(cls.height_fill), [
        Child("img", [
          Prop("max-height", "100%"),
          Prop("object-fit", "cover"),
        ]),
      ]),
      Descriptor(dot(cls.width_fill), [
        Child("img", [
          Prop("max-width", "100%"),
          Prop("object-fit", "cover"),
        ]),
      ]),
    ]),

    // Focus outline removal
    Class(dot(cls.any) <> ":focus", [
      Prop("outline", "none"),
    ]),

    // Root element
    Class(dot(cls.root), [
      Prop("width", "100%"),
      Prop("height", "auto"),
      Prop("min-height", "100%"),
      Prop("z-index", "0"),
      Descriptor(dot(cls.any) <> dot(cls.height_fill), [
        Prop("height", "100%"),
        Child(dot(cls.height_fill), [
          Prop("height", "100%"),
        ]),
      ]),
      Child(dot(cls.in_front), [
        Descriptor(dot(cls.nearby), [
          Prop("position", "fixed"),
          Prop("z-index", "20"),
        ]),
      ]),
    ]),

    // Nearby positioning
    Class(dot(cls.nearby), [
      Prop("position", "relative"),
      Prop("border", "none"),
      Prop("display", "flex"),
      Prop("flex-direction", "row"),
      Prop("flex-basis", "auto"),
      Descriptor(dot(cls.single), el_description()),
      // Above
      Descriptor(dot(cls.above), [
        Prop("position", "absolute"),
        Prop("bottom", "100%"),
        Prop("left", "0"),
        Prop("width", "100%"),
        Prop("z-index", "20"),
        Prop("margin", "0 !important"),
        Child(dot(cls.height_fill), [
          Prop("height", "auto"),
        ]),
        Child(dot(cls.width_fill), [
          Prop("width", "100%"),
        ]),
        Prop("pointer-events", "none"),
        Child("*", [
          Prop("pointer-events", "auto"),
        ]),
      ]),
      // Below
      Descriptor(dot(cls.below), [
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
        Child(dot(cls.height_fill), [
          Prop("height", "auto"),
        ]),
      ]),
      // OnRight
      Descriptor(dot(cls.on_right), [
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
      Descriptor(dot(cls.on_left), [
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
      Descriptor(dot(cls.in_front), [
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
      Descriptor(dot(cls.behind), [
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
    Class(dot(cls.any), [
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
      Descriptor(dot(cls.wrapped), [Prop("flex-wrap", "wrap")]),
      Descriptor(dot(cls.no_text_selection), [
        Prop("-moz-user-select", "none"),
        Prop("-webkit-user-select", "none"),
        Prop("-ms-user-select", "none"),
        Prop("user-select", "none"),
      ]),
      Descriptor(dot(cls.cursor_pointer), [Prop("cursor", "pointer")]),
      Descriptor(dot(cls.cursor_text), [Prop("cursor", "text")]),
      Descriptor(dot(cls.pass_pointer_events), [
        Prop("pointer-events", "none !important"),
      ]),
      Descriptor(dot(cls.capture_pointer_events), [
        Prop("pointer-events", "auto !important"),
      ]),
      Descriptor(dot(cls.transparent), [Prop("opacity", "0")]),
      Descriptor(dot(cls.opaque_class), [Prop("opacity", "1")]),
      Descriptor(dot(cls.hover) <> dot(cls.transparent) <> ":hover", [
        Prop("opacity", "0"),
      ]),
      Descriptor(dot(cls.hover) <> dot(cls.opaque_class) <> ":hover", [
        Prop("opacity", "1"),
      ]),
      Descriptor(dot(cls.focus) <> dot(cls.transparent) <> ":focus", [
        Prop("opacity", "0"),
      ]),
      Descriptor(dot(cls.focus) <> dot(cls.opaque_class) <> ":focus", [
        Prop("opacity", "1"),
      ]),
      Descriptor(dot(cls.active) <> dot(cls.transparent) <> ":active", [
        Prop("opacity", "0"),
      ]),
      Descriptor(dot(cls.active) <> dot(cls.opaque_class) <> ":active", [
        Prop("opacity", "1"),
      ]),
      Descriptor(dot(cls.transition), [
        Prop(
          "transition",
          "transform 160ms, opacity 160ms, filter 160ms, background-color 160ms, color 160ms, font-size 160ms",
        ),
      ]),
      Descriptor(dot(cls.scrollbars), [
        Prop("overflow", "auto"),
        Prop("flex-shrink", "1"),
      ]),
      Descriptor(dot(cls.scrollbars_x), [
        Prop("overflow-x", "auto"),
        Descriptor(dot(cls.row), [Prop("flex-shrink", "1")]),
      ]),
      Descriptor(dot(cls.scrollbars_y), [
        Prop("overflow-y", "auto"),
        Descriptor(dot(cls.column), [Prop("flex-shrink", "1")]),
        Descriptor(dot(cls.single), [Prop("flex-shrink", "1")]),
      ]),
      Descriptor(dot(cls.clip), [Prop("overflow", "hidden")]),
      Descriptor(dot(cls.clip_x), [Prop("overflow-x", "hidden")]),
      Descriptor(dot(cls.clip_y), [Prop("overflow-y", "hidden")]),
      Descriptor(dot(cls.width_content), [Prop("width", "auto")]),
      Descriptor(dot(cls.border_none), [Prop("border-width", "0")]),
      Descriptor(dot(cls.border_dashed), [Prop("border-style", "dashed")]),
      Descriptor(dot(cls.border_dotted), [Prop("border-style", "dotted")]),
      Descriptor(dot(cls.border_solid), [Prop("border-style", "solid")]),
      Descriptor(dot(cls.text), [
        Prop("white-space", "pre"),
        Prop("display", "inline-block"),
      ]),
      Descriptor(dot(cls.input_text), [
        Prop("line-height", "1.05"),
        Prop("background", "transparent"),
        Prop("text-align", "inherit"),
      ]),

      // Single element descriptor
      Descriptor(dot(cls.single), el_description()),

      // Row layout descriptor
      Descriptor(dot(cls.row), [
        Prop("display", "flex"),
        Prop("flex-direction", "row"),
        Child(dot(cls.any), [
          Prop("flex-basis", "0%"),
          Descriptor(dot(cls.width_exact), [Prop("flex-basis", "auto")]),
          Descriptor(dot(cls.link), [Prop("flex-basis", "auto")]),
        ]),
        Child(dot(cls.height_fill), [
          Prop("align-self", "stretch !important"),
        ]),
        Child(dot(cls.height_fill_portion), [
          Prop("align-self", "stretch !important"),
        ]),
        Child(dot(cls.width_fill), [
          Prop("flex-grow", "100000"),
        ]),
        Child(dot(cls.container), [
          Prop("flex-grow", "0"),
          Prop("flex-basis", "auto"),
          Prop("align-self", "stretch"),
        ]),
        // Alignment container children for row
        Child("u:first-of-type." <> cls.align_container_right, [
          Prop("flex-grow", "1"),
        ]),
        Child("s:first-of-type." <> cls.align_container_center_x, [
          Prop("flex-grow", "1"),
          Child(dot(cls.align_center_x), [
            Prop("margin-left", "auto !important"),
          ]),
        ]),
        Child("s:last-of-type." <> cls.align_container_center_x, [
          Prop("flex-grow", "1"),
          Child(dot(cls.align_center_x), [
            Prop("margin-right", "auto !important"),
          ]),
        ]),
        Child("s:only-of-type." <> cls.align_container_center_x, [
          Prop("flex-grow", "1"),
          Child(dot(cls.align_center_y), [
            Prop("margin-top", "auto !important"),
            Prop("margin-bottom", "auto !important"),
          ]),
        ]),
        Child("s:last-of-type." <> cls.align_container_center_x <> " ~ u", [
          Prop("flex-grow", "0"),
        ]),
        Child(
          "u:first-of-type."
            <> cls.align_container_right
            <> " ~ s."
            <> cls.align_container_center_x,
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
        Descriptor(dot(cls.space_evenly), [
          Prop("justify-content", "space-between"),
        ]),
        Descriptor(dot(cls.input_label), [Prop("align-items", "baseline")]),
      ]),

      // Column layout descriptor
      Descriptor(dot(cls.column), [
        Prop("display", "flex"),
        Prop("flex-direction", "column"),
        Child(dot(cls.any), [
          Prop("flex-basis", "0px"),
          Prop("min-height", "min-content"),
          Descriptor(dot(cls.height_exact), [Prop("flex-basis", "auto")]),
        ]),
        Child(dot(cls.height_fill), [
          Prop("flex-grow", "100000"),
        ]),
        Child(dot(cls.width_fill), [
          Prop("width", "100%"),
        ]),
        Child(dot(cls.width_fill_portion), [
          Prop("width", "100%"),
        ]),
        Child(dot(cls.width_content), [
          Prop("align-self", "flex-start"),
        ]),
        // Alignment container children for column
        Child("u:first-of-type." <> cls.align_container_bottom, [
          Prop("flex-grow", "1"),
        ]),
        Child("s:first-of-type." <> cls.align_container_center_y, [
          Prop("flex-grow", "1"),
          Child(dot(cls.align_center_y), [
            Prop("margin-top", "auto !important"),
            Prop("margin-bottom", "0 !important"),
          ]),
        ]),
        Child("s:last-of-type." <> cls.align_container_center_y, [
          Prop("flex-grow", "1"),
          Child(dot(cls.align_center_y), [
            Prop("margin-bottom", "auto !important"),
            Prop("margin-top", "0 !important"),
          ]),
        ]),
        Child("s:only-of-type." <> cls.align_container_center_y, [
          Prop("flex-grow", "1"),
          Child(dot(cls.align_center_y), [
            Prop("margin-top", "auto !important"),
            Prop("margin-bottom", "auto !important"),
          ]),
        ]),
        Child("s:last-of-type." <> cls.align_container_center_y <> " ~ u", [
          Prop("flex-grow", "0"),
        ]),
        Child(
          "u:first-of-type."
            <> cls.align_container_bottom
            <> " ~ s."
            <> cls.align_container_center_y,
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
        Child(dot(cls.container), [
          Prop("flex-grow", "0"),
          Prop("flex-basis", "auto"),
          Prop("width", "100%"),
          Prop("align-self", "stretch !important"),
        ]),
        Descriptor(dot(cls.space_evenly), [
          Prop("justify-content", "space-between"),
        ]),
      ]),

      // Grid layout descriptor
      Descriptor(dot(cls.grid), [
        Prop("display", "-ms-grid"),
        Child(".gp", [
          Child(dot(cls.any), [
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
      Descriptor(dot(cls.page), [
        Prop("display", "block"),
        Child(dot(cls.any) <> ":first-child", [
          Prop("margin", "0 !important"),
        ]),
        Child(
          dot(cls.any) <> self_name(Self(Left)) <> ":first-child + ." <> cls.any,
          [Prop("margin", "0 !important")],
        ),
        Child(
          dot(cls.any)
            <> self_name(Self(Right))
            <> ":first-child + ."
            <> cls.any,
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
      Descriptor(dot(cls.input_multiline), [
        Prop("white-space", "pre-wrap !important"),
        Prop("height", "100%"),
        Prop("width", "100%"),
        Prop("background-color", "transparent"),
      ]),
      Descriptor(dot(cls.input_multiline_wrapper), [
        Descriptor(dot(cls.single), [Prop("flex-basis", "auto")]),
      ]),
      Descriptor(dot(cls.input_multiline_parent), [
        Prop("white-space", "pre-wrap !important"),
        Prop("cursor", "text"),
        Child(dot(cls.input_multiline_filler), [
          Prop("white-space", "pre-wrap !important"),
          Prop("color", "transparent"),
        ]),
      ]),

      // Paragraph layout descriptor
      Descriptor(dot(cls.paragraph), [
        Prop("display", "block"),
        Prop("white-space", "normal"),
        Prop("overflow-wrap", "break-word"),
        Descriptor(dot(cls.has_behind), [
          Prop("z-index", "0"),
          Child(dot(cls.behind), [
            Prop("z-index", "-1"),
          ]),
        ]),
        AllChildren(dot(cls.text), [
          Prop("display", "inline"),
          Prop("white-space", "normal"),
        ]),
        AllChildren(dot(cls.paragraph), [
          Prop("display", "inline"),
          Descriptor("::after", [
            Prop("content", "none"),
          ]),
          Descriptor("::before", [
            Prop("content", "none"),
          ]),
        ]),
        AllChildren(dot(cls.single), [
          Prop("display", "inline"),
          Prop("white-space", "normal"),
          Descriptor(dot(cls.width_exact), [
            Prop("display", "inline-block"),
          ]),
          Descriptor(dot(cls.in_front), [Prop("display", "flex")]),
          Descriptor(dot(cls.behind), [Prop("display", "flex")]),
          Descriptor(dot(cls.above), [Prop("display", "flex")]),
          Descriptor(dot(cls.below), [Prop("display", "flex")]),
          Descriptor(dot(cls.on_right), [Prop("display", "flex")]),
          Descriptor(dot(cls.on_left), [Prop("display", "flex")]),
          Child(dot(cls.text), [
            Prop("display", "inline"),
            Prop("white-space", "normal"),
          ]),
        ]),
        Child(dot(cls.row), [
          Prop("display", "inline"),
        ]),
        Child(dot(cls.column), [
          Prop("display", "inline-flex"),
        ]),
        Child(dot(cls.grid), [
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
      Descriptor(dot(cls.text_thin), [Prop("font-weight", "100")]),
      Descriptor(dot(cls.text_extra_light), [Prop("font-weight", "200")]),
      Descriptor(dot(cls.text_light), [Prop("font-weight", "300")]),
      Descriptor(dot(cls.text_normal_weight), [Prop("font-weight", "400")]),
      Descriptor(dot(cls.text_medium), [Prop("font-weight", "500")]),
      Descriptor(dot(cls.text_semi_bold), [Prop("font-weight", "600")]),
      Descriptor(dot(cls.bold), [Prop("font-weight", "700")]),
      Descriptor(dot(cls.text_extra_bold), [Prop("font-weight", "800")]),
      Descriptor(dot(cls.text_heavy), [Prop("font-weight", "900")]),

      // Font styles
      Descriptor(dot(cls.italic), [Prop("font-style", "italic")]),
      Descriptor(dot(cls.strike), [Prop("text-decoration", "line-through")]),
      Descriptor(dot(cls.underline), [
        Prop("text-decoration", "underline"),
        Prop("text-decoration-skip-ink", "auto"),
        Prop("text-decoration-skip", "ink"),
      ]),
      Descriptor(dot(cls.underline) <> dot(cls.strike), [
        Prop("text-decoration", "line-through underline"),
        Prop("text-decoration-skip-ink", "auto"),
        Prop("text-decoration-skip", "ink"),
      ]),
      Descriptor(dot(cls.text_unitalicized), [Prop("font-style", "normal")]),

      // Text alignment
      Descriptor(dot(cls.text_justify), [Prop("text-align", "justify")]),
      Descriptor(dot(cls.text_justify_all), [Prop("text-align", "justify-all")]),
      Descriptor(dot(cls.text_center), [Prop("text-align", "center")]),
      Descriptor(dot(cls.text_right), [Prop("text-align", "right")]),
      Descriptor(dot(cls.text_left), [Prop("text-align", "left")]),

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
