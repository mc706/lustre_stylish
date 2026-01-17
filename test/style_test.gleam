import gleam/list
import gleam/string
import gleeunit
import gleeunit/should
import lustre/stylish/internal/classes
import lustre/stylish/internal/style

pub fn main() {
  gleeunit.main()
}

pub fn classes_test() {
  // Test that class names are set correctly
  classes.root |> should.equal("ui")
  classes.any |> should.equal("s")
  classes.row |> should.equal("r")
  classes.column |> should.equal("c")
}

pub fn dot_test() {
  style.dot("my-class") |> should.equal(".my-class")
}

pub fn rules_generates_css_test() {
  // Test that rules() generates valid CSS
  let css = style.rules()

  // Should contain viewport rules
  string.contains(css, "html, body")
  |> should.be_true()

  // Should contain base styles
  string.contains(css, "display")
  |> should.be_true()
}

pub fn alignments_test() {
  let aligns = style.alignments()

  // Should have 6 alignments
  list.length(aligns)
  |> should.equal(6)
}

pub fn locations_test() {
  let locs = style.locations()

  // Should have 6 locations
  list.length(locs)
  |> should.equal(6)
}

pub fn css_contains_utilities_test() {
  // Test that the CSS contains utility classes
  let css = style.rules()

  // Should contain border utilities
  string.contains(css, ".border-")
  |> should.be_true()

  // Should contain font-size utilities
  string.contains(css, ".font-size-")
  |> should.be_true()

  // Should contain padding utilities
  string.contains(css, ".p-")
  |> should.be_true()

  // Should contain font variants
  string.contains(css, ".v-")
  |> should.be_true()
}

pub fn css_contains_layout_classes_test() {
  let css = style.rules()

  // Should contain row/column display
  string.contains(css, "flex-direction")
  |> should.be_true()

  // Should contain alignment classes
  string.contains(css, "align-items")
  |> should.be_true()

  // Should contain nearby positioning
  string.contains(css, "position")
  |> should.be_true()
}

pub fn css_contains_image_container_test() {
  let css = style.rules()

  // Should contain image container styles
  string.contains(css, "object-fit")
  |> should.be_true()
}
