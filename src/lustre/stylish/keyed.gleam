//// Keyed layout elements for efficient list rendering.
////
//// When rendering dynamic lists that can be reordered, added to, or removed from,
//// using keyed elements helps the rendering engine efficiently update only what changed.
////
//// Each child is associated with a unique string key. When the list changes, elements
//// with matching keys are preserved and reused, avoiding unnecessary re-renders.
////
//// ## When to Use Keys
////
//// - User can delete items from a list
//// - User can create new items in a list  
//// - Lists can be sorted or reordered
//// - List updates are frequent
////
//// ## When NOT to Use Keys
////
//// - Static lists that never change
//// - Lists that only append new items
//// - Small lists (< 10 items) that fully re-render quickly
////
//// ## Example
////
//// ```gleam
//// import lustre/stylish as el
//// import lustre/stylish/keyed
//// import gleam/list
//// 
//// pub fn todo_list(todos: List(Todo)) {
////   let keyed_todos = list.map(todos, fn(todo) {
////     #(todo.id, el.row([], [
////       el.text(todo.title),
////       delete_button(todo.id),
////     ]))
////   })
////   
////   keyed.column([], keyed_todos)
//// }
//// ```

import gleam/list
import lustre/stylish.{type Attribute, type Element}
import lustre/stylish/internal/classes
import lustre/stylish/internal/flag
import lustre/stylish/internal/model

// ---- KEYED LAYOUTS ----

/// A keyed element that wraps a single child.
///
/// ```gleam
/// keyed.el([], #("item-1", child_element))
/// ```
pub fn el(
  attrs: List(Attribute(msg)),
  child: #(String, Element(msg)),
) -> Element(msg) {
  model.element(
    model.AsEl,
    model.div(),
    list.flatten([
      [
        model.Width(model.Content),
        model.Height(model.Content),
        model.Class(flag.none, classes.single),
      ],
      attrs,
    ]),
    model.Keyed([child]),
  )
}

/// A keyed row that lays out children horizontally.
///
/// ```gleam
/// let items = [
///   #("a", el.text("First")),
///   #("b", el.text("Second")),
///   #("c", el.text("Third")),
/// ]
/// keyed.row([el.spacing(10)], items)
/// ```
pub fn row(
  attrs: List(Attribute(msg)),
  children: List(#(String, Element(msg))),
) -> Element(msg) {
  model.element(
    model.AsRow,
    model.div(),
    list.flatten([
      [
        model.Width(model.Content),
        model.Height(model.Content),
        model.Class(
          flag.none,
          classes.content_left <> " " <> classes.content_center_y,
        ),
      ],
      attrs,
    ]),
    model.Keyed(children),
  )
}

/// A keyed column that lays out children vertically.
///
/// ```gleam
/// let items = list.index_map(todos, fn(todo, idx) {
///   #(int.to_string(idx), todo_view(todo))
/// })
/// keyed.column([el.spacing(5)], items)
/// ```
pub fn column(
  attrs: List(Attribute(msg)),
  children: List(#(String, Element(msg))),
) -> Element(msg) {
  model.element(
    model.AsColumn,
    model.div(),
    list.flatten([
      [
        model.Width(model.Content),
        model.Height(model.Content),
        model.Class(
          flag.none,
          classes.content_top <> " " <> classes.content_left,
        ),
      ],
      attrs,
    ]),
    model.Keyed(children),
  )
}
