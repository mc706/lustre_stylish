//// Event handlers for interactive elements.
////
//// This module provides event handlers matching elm-ui's Element.Events API.
////
//// ## Mouse Events
////
//// - `on_click` - When the element is clicked
//// - `on_double_click` - When the element is double-clicked
//// - `on_mouse_down` - When a mouse button is pressed
//// - `on_mouse_up` - When a mouse button is released
//// - `on_mouse_enter` - When the mouse enters the element
//// - `on_mouse_leave` - When the mouse leaves the element
//// - `on_mouse_move` - When the mouse moves over the element
////
//// ## Focus Events
////
//// - `on_focus` - When the element receives focus
//// - `on_lose_focus` - When the element loses focus

import gleam/dynamic/decode
import lustre/event
import lustre/stylish.{type Attribute}
import lustre/stylish/internal/model

// Helper to create a decoder that always succeeds with a value
fn succeed(value: a) -> decode.Decoder(a) {
  decode.success(value)
}

// ============================================================================
// MOUSE EVENTS
// ============================================================================

/// Fire a message when the element is clicked.
///
/// ```gleam
/// import lustre_stylish as el
/// import lustre/stylish/events
/// 
/// el.el([events.on_click(ButtonClicked)], el.text("Click me"))
/// ```
pub fn on_click(msg: msg) -> Attribute(msg) {
  model.Attr(event.on_click(msg))
}

/// Fire a message when the element is double-clicked.
///
/// ```gleam
/// el.el([events.on_double_click(ItemOpened)], list_item)
/// ```
pub fn on_double_click(msg: msg) -> Attribute(msg) {
  model.Attr(event.on("dblclick", succeed(msg)))
}

/// Fire a message when a mouse button is pressed on the element.
///
/// ```gleam
/// el.el([events.on_mouse_down(DragStarted)], draggable_element)
/// ```
pub fn on_mouse_down(msg: msg) -> Attribute(msg) {
  model.Attr(event.on_mouse_down(msg))
}

/// Fire a message when a mouse button is released on the element.
///
/// ```gleam
/// el.el([events.on_mouse_up(DragEnded)], draggable_element)
/// ```
pub fn on_mouse_up(msg: msg) -> Attribute(msg) {
  model.Attr(event.on_mouse_up(msg))
}

/// Fire a message when the mouse enters the element.
///
/// ```gleam
/// el.el([events.on_mouse_enter(HoverStarted)], hoverable_element)
/// ```
pub fn on_mouse_enter(msg: msg) -> Attribute(msg) {
  model.Attr(event.on("mouseenter", succeed(msg)))
}

/// Fire a message when the mouse leaves the element.
///
/// ```gleam
/// el.el([events.on_mouse_leave(HoverEnded)], hoverable_element)
/// ```
pub fn on_mouse_leave(msg: msg) -> Attribute(msg) {
  model.Attr(event.on("mouseleave", succeed(msg)))
}

/// Fire a message when the mouse moves over the element.
///
/// ```gleam
/// el.el([events.on_mouse_move(MouseMoved)], tracking_element)
/// ```
pub fn on_mouse_move(msg: msg) -> Attribute(msg) {
  model.Attr(event.on("mousemove", succeed(msg)))
}

// ============================================================================
// FOCUS EVENTS
// ============================================================================

/// Fire a message when the element receives focus.
///
/// ```gleam
/// import lustre/stylish/events
/// 
/// el.el([events.on_focus(InputFocused)], input_element)
/// ```
pub fn on_focus(msg: msg) -> Attribute(msg) {
  model.Attr(event.on_focus(msg))
}

/// Fire a message when the element loses focus.
///
/// Note: In elm-ui, this function is called `onLoseFocus`, but we use `on_lose_focus`
/// to match Gleam naming conventions.
///
/// ```gleam
/// el.el([events.on_lose_focus(InputBlurred)], input_element)
/// ```
pub fn on_lose_focus(msg: msg) -> Attribute(msg) {
  model.Attr(event.on_blur(msg))
}
