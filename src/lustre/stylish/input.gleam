//// Form input elements for lustre_stylish
////
//// This module provides form input elements matching elm-ui's Element.Input API.
////
//// All input elements have required labels for accessibility.

import gleam/float
import gleam/list
import gleam/option.{type Option, None, Some}
import lustre/attribute
import lustre/event
import lustre/stylish.{
  type Attribute, type Element, center_x, center_y, el, fill, height, none,
  padding_xy, pointer, px, rgb, rgba, row, shrink, spacing, width,
}
import lustre/stylish/background
import lustre/stylish/border
import lustre/stylish/font
import lustre/stylish/internal/classes
import lustre/stylish/internal/flag
import lustre/stylish/internal/model
import lustre/stylish/region

// ============================================================================
// LABELS
// ============================================================================

/// A label for an input. Labels are required for accessibility.
pub opaque type Label(msg) {
  Label(
    location: LabelLocation,
    attributes: List(Attribute(msg)),
    content: Element(msg),
  )
  HiddenLabel(text: String)
}

type LabelLocation {
  OnRight
  OnLeft
  Above
  Below
}

/// Create a label positioned above the input
pub fn label_above(
  attributes: List(Attribute(msg)),
  content: Element(msg),
) -> Label(msg) {
  Label(Above, attributes, content)
}

/// Create a label positioned below the input
pub fn label_below(
  attributes: List(Attribute(msg)),
  content: Element(msg),
) -> Label(msg) {
  Label(Below, attributes, content)
}

/// Create a label positioned to the left of the input
pub fn label_left(
  attributes: List(Attribute(msg)),
  content: Element(msg),
) -> Label(msg) {
  Label(OnLeft, attributes, content)
}

/// Create a label positioned to the right of the input
pub fn label_right(
  attributes: List(Attribute(msg)),
  content: Element(msg),
) -> Label(msg) {
  Label(OnRight, attributes, content)
}

/// Create a hidden label (for accessibility only).
pub fn label_hidden(text: String) -> Label(msg) {
  HiddenLabel(text)
}

fn is_hidden_label(label: Label(msg)) -> Bool {
  case label {
    HiddenLabel(_) -> True
    _ -> False
  }
}

// ============================================================================
// PLACEHOLDERS
// ============================================================================

/// Placeholder text for an input
pub opaque type Placeholder(msg) {
  Placeholder(attributes: List(Attribute(msg)), content: Element(msg))
}

/// Create placeholder text for an input
pub fn placeholder(
  attributes: List(Attribute(msg)),
  content: Element(msg),
) -> Placeholder(msg) {
  Placeholder(attributes, content)
}

// ============================================================================
// FOCUS STYLING
// ============================================================================

/// Mark an input to be focused when the page loads
pub fn focused_on_load() -> Attribute(msg) {
  model.Attr(attribute.attribute("autofocus", "true"))
}

// ============================================================================
// BUTTON
// ============================================================================

/// A button with optional onClick behavior.
/// 
/// The button will trigger on click. (TODO: Add Enter and Space key support)
pub fn button(
  attributes: List(Attribute(msg)),
  config: ButtonConfig(msg),
) -> Element(msg) {
  let base_attrs = [
    width(shrink),
    height(shrink),
    model.html_class_attr(
      classes.content_center_x
      <> " "
      <> classes.content_center_y
      <> " "
      <> classes.se_button
      <> " "
      <> classes.no_text_selection,
    ),
    pointer,
    focus_default(attributes),
    model.Describe(model.Button),
    model.Attr(attribute.attribute("tabindex", "0")),
  ]

  let interactive_attrs = case config.on_press {
    None -> [model.Attr(attribute.attribute("disabled", "true"))]
    Some(msg) -> [model.Attr(event.on_click(msg))]
  }

  model.element(
    model.AsEl,
    model.NodeName("div"),
    list.flatten([base_attrs, interactive_attrs, attributes]),
    model.Unkeyed([config.label]),
  )
}

/// Check if any attribute contains a focus style, if not add "focusable" class
fn focus_default(attrs: List(Attribute(msg))) -> Attribute(msg) {
  case list.any(attrs, has_focus_style) {
    True -> model.NoAttribute
    False -> model.html_class_attr("focusable")
  }
}

/// Check if an attribute is a focus pseudo-selector
fn has_focus_style(attr: Attribute(msg)) -> Bool {
  case attr {
    model.StyleClass(_, model.PseudoSelector(model.Focus, _)) -> True
    _ -> False
  }
}

/// Configuration for a button
pub type ButtonConfig(msg) {
  ButtonConfig(on_press: Option(msg), label: Element(msg))
}

// ============================================================================
// CHECKBOX
// ============================================================================

/// A checkbox input.
pub fn checkbox(
  attributes: List(Attribute(msg)),
  config: CheckboxConfig(msg),
) -> Element(msg) {
  let checkbox_attrs = [
    case is_hidden_label(config.label) {
      True -> model.NoAttribute
      False -> spacing(6)
    },
    model.Attr(event.on_click(config.on_change(!config.checked))),
    region.announce,
    model.Attr(attribute.attribute("tabindex", "0")),
    pointer,
    model.Attr(attribute.attribute("role", "checkbox")),
    model.Attr(
      attribute.attribute("aria-checked", case config.checked {
        True -> "true"
        False -> "false"
      }),
    ),
    width(fill),
  ]

  let icon_el =
    model.element(
      model.AsEl,
      model.Generic,
      [center_y, height(fill), width(shrink)],
      model.Unkeyed([config.icon(config.checked)]),
    )

  apply_label(list.flatten([checkbox_attrs, attributes]), config.label, icon_el)
}

/// Configuration for a checkbox input
pub type CheckboxConfig(msg) {
  CheckboxConfig(
    on_change: fn(Bool) -> msg,
    icon: fn(Bool) -> Element(msg),
    checked: Bool,
    label: Label(msg),
  )
}

/// The default checkbox icon (blue with checkmark when checked)
pub fn default_checkbox(checked: Bool) -> Element(msg) {
  let check_color = rgb(59.0 /. 255.0, 153.0 /. 255.0, 252.0 /. 255.0)
  let unchecked_color = rgb(211.0 /. 255.0, 211.0 /. 255.0, 211.0 /. 255.0)
  let white = rgb(1.0, 1.0, 1.0)

  el(
    [
      width(px(14)),
      height(px(14)),
      font.color(white),
      center_y,
      font.size(9),
      font.center,
      border.rounded(3),
      border.color(case checked {
        True -> check_color
        False -> unchecked_color
      }),
      border.shadow(
        border.ShadowConfig(
          offset: #(0.0, 0.0),
          blur: case checked {
            True -> 0.0
            False -> 1.0
          },
          size: 1.0,
          color: case checked {
            True -> rgba(238.0 /. 255.0, 238.0 /. 255.0, 238.0 /. 255.0, 0.0)
            False -> rgb(238.0 /. 255.0, 238.0 /. 255.0, 238.0 /. 255.0)
          },
        ),
      ),
      background.color(case checked {
        True -> check_color
        False -> white
      }),
      border.width(case checked {
        True -> 0
        False -> 1
      }),
      model.Nearby(
        model.InFront,
        el(
          [
            border.color(white),
            height(px(6)),
            width(px(9)),
            model.TransformComponent(
              flag.rotate,
              model.Rotate(#(0.0, 0.0, 1.0), -45.0),
            ),
            center_x,
            center_y,
            model.TransformComponent(flag.move_y, model.MoveY(-1.0)),
            model.StyleClass(
              flag.transparency,
              model.Transparency("transparent", case checked {
                True -> 1.0
                False -> 0.0
              }),
            ),
            border.width_each(border.WidthEachConfig(
              top: 0,
              right: 0,
              bottom: 2,
              left: 2,
            )),
          ],
          none,
        ),
      ),
    ],
    none,
  )
}

// ============================================================================
// TEXT INPUTS
// ============================================================================

/// A basic text input.
pub fn text_input(
  attributes: List(Attribute(msg)),
  config: TextConfig(msg),
) -> Element(msg) {
  text_helper(
    TextInputNode("text"),
    False,
    None,
    attributes,
    config.on_change,
    config.text,
    config.label,
  )
}

/// Configuration for a text input
pub type TextConfig(msg) {
  TextConfig(
    on_change: fn(String) -> msg,
    text: String,
    placeholder: Option(Placeholder(msg)),
    label: Label(msg),
  )
}

/// A text input with spell checking enabled.
pub fn spell_checked(
  attributes: List(Attribute(msg)),
  config: TextConfig(msg),
) -> Element(msg) {
  text_helper(
    TextInputNode("text"),
    True,
    None,
    attributes,
    config.on_change,
    config.text,
    config.label,
  )
}

/// A search input (provides browser hints for search).
pub fn search(
  attributes: List(Attribute(msg)),
  config: TextConfig(msg),
) -> Element(msg) {
  text_helper(
    TextInputNode("search"),
    False,
    None,
    attributes,
    config.on_change,
    config.text,
    config.label,
  )
}

/// A username input (helps browser autofill).
pub fn username(
  attributes: List(Attribute(msg)),
  config: TextConfig(msg),
) -> Element(msg) {
  text_helper(
    TextInputNode("text"),
    False,
    Some("username"),
    attributes,
    config.on_change,
    config.text,
    config.label,
  )
}

/// An email input (helps browser autofill and validation).
pub fn email(
  attributes: List(Attribute(msg)),
  config: TextConfig(msg),
) -> Element(msg) {
  text_helper(
    TextInputNode("email"),
    False,
    Some("email"),
    attributes,
    config.on_change,
    config.text,
    config.label,
  )
}

/// A new password input (helps browser autofill).
pub fn new_password(
  attributes: List(Attribute(msg)),
  config: PasswordConfig(msg),
) -> Element(msg) {
  text_helper(
    TextInputNode(case config.show {
      True -> "text"
      False -> "password"
    }),
    False,
    Some("new-password"),
    attributes,
    config.on_change,
    config.text,
    config.label,
  )
}

/// Configuration for a password input
pub type PasswordConfig(msg) {
  PasswordConfig(
    on_change: fn(String) -> msg,
    text: String,
    placeholder: Option(Placeholder(msg)),
    label: Label(msg),
    show: Bool,
  )
}

/// A current password input (helps browser autofill).
pub fn current_password(
  attributes: List(Attribute(msg)),
  config: PasswordConfig(msg),
) -> Element(msg) {
  text_helper(
    TextInputNode(case config.show {
      True -> "text"
      False -> "password"
    }),
    False,
    Some("current-password"),
    attributes,
    config.on_change,
    config.text,
    config.label,
  )
}

/// A multiline text input (textarea).
pub fn multiline(
  attributes: List(Attribute(msg)),
  config: MultilineConfig(msg),
) -> Element(msg) {
  text_helper(
    TextArea,
    config.spellcheck,
    None,
    attributes,
    config.on_change,
    config.text,
    config.label,
  )
}

/// Configuration for a multiline text input
pub type MultilineConfig(msg) {
  MultilineConfig(
    on_change: fn(String) -> msg,
    text: String,
    placeholder: Option(Placeholder(msg)),
    label: Label(msg),
    spellcheck: Bool,
  )
}

type TextInputType {
  TextInputNode(String)
  TextArea
}

fn text_helper(
  input_type: TextInputType,
  spellchecked: Bool,
  autofill: Option(String),
  attributes: List(Attribute(msg)),
  on_change: fn(String) -> msg,
  value: String,
  label: Label(msg),
) -> Element(msg) {
  let node_name = case input_type {
    TextInputNode(_) -> "input"
    TextArea -> "textarea"
  }

  let type_attr = case input_type {
    TextInputNode(t) -> [model.Attr(attribute.attribute("type", t))]
    TextArea -> []
  }

  let autofill_attr = case autofill {
    Some(name) -> [model.Attr(attribute.attribute("autocomplete", name))]
    None -> []
  }

  let spellcheck_attr = case spellchecked {
    True -> [model.Attr(attribute.attribute("spellcheck", "true"))]
    False -> [model.Attr(attribute.attribute("spellcheck", "false"))]
  }

  let input_attrs =
    list.flatten([
      [
        model.Attr(attribute.value(value)),
        model.Attr(event.on_input(on_change)),
        model.Attr(attribute.attribute("tabindex", "0")),
      ],
      type_attr,
      autofill_attr,
      spellcheck_attr,
      default_text_box_style(),
      attributes,
    ])

  let input_el =
    model.element(
      model.AsEl,
      model.NodeName(node_name),
      input_attrs,
      model.Unkeyed([]),
    )

  apply_label([], label, input_el)
}

fn default_text_box_style() -> List(Attribute(msg)) {
  [
    padding_xy(12, 12),
    border.rounded(3),
    border.color(rgb(186.0 /. 255.0, 189.0 /. 255.0, 182.0 /. 255.0)),
    background.color(rgb(1.0, 1.0, 1.0)),
    border.width(1),
    spacing(5),
    width(fill),
    height(shrink),
  ]
}

// ============================================================================
// SLIDER
// ============================================================================

/// A slider for selecting numeric values.
pub fn slider(
  attributes: List(Attribute(msg)),
  config: SliderConfig(msg),
) -> Element(msg) {
  let step_attr = case config.step {
    None -> attribute.attribute("step", "any")
    Some(s) -> attribute.attribute("step", float.to_string(s))
  }

  let slider_attrs =
    list.flatten([
      [
        model.Attr(attribute.attribute("type", "range")),
        model.Attr(step_attr),
        model.Attr(attribute.attribute("min", float.to_string(config.min))),
        model.Attr(attribute.attribute("max", float.to_string(config.max))),
        model.Attr(attribute.attribute("value", float.to_string(config.value))),
        model.Attr(
          event.on_input(fn(val_str) {
            case float.parse(val_str) {
              Ok(val) -> config.on_change(val)
              Error(_) -> config.on_change(0.0)
            }
          }),
        ),
        model.Attr(attribute.attribute("tabindex", "0")),
        width(fill),
      ],
      attributes,
    ])

  let slider_el =
    model.element(
      model.AsEl,
      model.NodeName("input"),
      slider_attrs,
      model.Unkeyed([]),
    )

  apply_label(
    [
      case is_hidden_label(config.label) {
        True -> model.NoAttribute
        False -> spacing(5)
      },
      region.announce,
    ],
    config.label,
    slider_el,
  )
}

/// Configuration for a slider input
pub type SliderConfig(msg) {
  SliderConfig(
    on_change: fn(Float) -> msg,
    label: Label(msg),
    min: Float,
    max: Float,
    value: Float,
    thumb: Thumb(msg),
    step: Option(Float),
  )
}

/// The draggable thumb of a slider
pub opaque type Thumb(msg) {
  Thumb(attributes: List(Attribute(msg)))
}

/// Create a custom slider thumb
pub fn thumb(attributes: List(Attribute(msg))) -> Thumb(msg) {
  Thumb(attributes)
}

/// The default slider thumb (small circle)
pub fn default_thumb() -> Thumb(msg) {
  Thumb([
    width(px(16)),
    height(px(16)),
    border.rounded(8),
    border.width(1),
    border.color(rgb(0.5, 0.5, 0.5)),
    background.color(rgb(1.0, 1.0, 1.0)),
  ])
}

// ============================================================================
// RADIO BUTTONS
// ============================================================================

/// A radio button group (vertical layout).
pub fn radio(
  attributes: List(Attribute(msg)),
  config: RadioConfig(msg, value),
) -> Element(msg) {
  radio_helper(Column, attributes, config)
}

/// A radio button group (horizontal layout).
pub fn radio_row(
  attributes: List(Attribute(msg)),
  config: RadioConfig(msg, value),
) -> Element(msg) {
  radio_helper(Row, attributes, config)
}

/// Configuration for a radio button group
pub type RadioConfig(msg, value) {
  RadioConfig(
    on_change: fn(value) -> msg,
    options: List(RadioOption(value, msg)),
    selected: Option(value),
    label: Label(msg),
  )
}

type LayoutType {
  Row
  Column
}

fn radio_helper(
  layout: LayoutType,
  attributes: List(Attribute(msg)),
  config: RadioConfig(msg, value),
) -> Element(msg) {
  let radio_attrs = [
    case is_hidden_label(config.label) {
      True -> model.NoAttribute
      False -> spacing(5)
    },
    region.announce,
    model.Attr(attribute.attribute("role", "radiogroup")),
  ]

  let options_els =
    list.map(config.options, fn(opt) {
      render_option(config.on_change, config.selected, opt)
    })

  let options_container = case layout {
    Row -> row(attributes, options_els)
    Column ->
      model.element(
        model.AsColumn,
        model.Generic,
        attributes,
        model.Unkeyed(options_els),
      )
  }

  apply_label(radio_attrs, config.label, options_container)
}

fn render_option(
  on_change: fn(value) -> msg,
  selected: Option(value),
  radio_option: RadioOption(value, msg),
) -> Element(msg) {
  let RadioOption(value, state_view) = radio_option
  let is_selected = selected == Some(value)

  let state = case is_selected {
    True -> Selected
    False -> Idle
  }

  el(
    [
      pointer,
      model.Attr(event.on_click(on_change(value))),
      model.Attr(attribute.attribute("tabindex", "0")),
      model.Attr(attribute.attribute("role", "radio")),
      model.Attr(
        attribute.attribute("aria-checked", case is_selected {
          True -> "true"
          False -> "false"
        }),
      ),
    ],
    state_view(state),
  )
}

/// A radio option
pub opaque type RadioOption(value, msg) {
  RadioOption(value: value, view: fn(OptionState) -> Element(msg))
}

/// The state of a radio option
pub type OptionState {
  Idle
  Focused
  Selected
}

/// Create a radio option with default styling
pub fn option(value: value, label: Element(msg)) -> RadioOption(value, msg) {
  RadioOption(value, default_radio_option(label, _))
}

/// Create a radio option with custom state rendering
pub fn option_with(
  value: value,
  view: fn(OptionState) -> Element(msg),
) -> RadioOption(value, msg) {
  RadioOption(value, view)
}

fn default_radio_option(label: Element(msg), state: OptionState) -> Element(msg) {
  let white = rgb(1.0, 1.0, 1.0)
  let selected_color = rgb(59.0 /. 255.0, 153.0 /. 255.0, 252.0 /. 255.0)

  row([spacing(10), width(shrink)], [
    el(
      [
        width(px(14)),
        height(px(14)),
        background.color(white),
        border.rounded(7),
        border.width(case state {
          Selected -> 5
          _ -> 1
        }),
        border.color(case state {
          Selected -> selected_color
          _ -> rgb(0.5, 0.5, 0.5)
        }),
      ],
      none,
    ),
    label,
  ])
}

// ============================================================================
// HELPER FUNCTIONS
// ============================================================================

fn apply_label(
  attrs: List(Attribute(msg)),
  label: Label(msg),
  input: Element(msg),
) -> Element(msg) {
  case label {
    HiddenLabel(text) ->
      model.element(
        model.AsColumn,
        model.NodeName("label"),
        [model.Attr(attribute.attribute("aria-label", text)), ..attrs],
        model.Unkeyed([input]),
      )
    Label(position, label_attrs, label_content) -> {
      let label_el =
        model.element(
          model.AsEl,
          model.Generic,
          label_attrs,
          model.Unkeyed([label_content]),
        )

      case position {
        Above ->
          model.element(
            model.AsColumn,
            model.NodeName("label"),
            attrs,
            model.Unkeyed([label_el, input]),
          )
        Below ->
          model.element(
            model.AsColumn,
            model.NodeName("label"),
            attrs,
            model.Unkeyed([input, label_el]),
          )
        OnRight ->
          model.element(
            model.AsRow,
            model.NodeName("label"),
            attrs,
            model.Unkeyed([input, label_el]),
          )
        OnLeft ->
          model.element(
            model.AsRow,
            model.NodeName("label"),
            attrs,
            model.Unkeyed([label_el, input]),
          )
      }
    }
  }
}
