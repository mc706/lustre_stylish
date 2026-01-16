//// Bit flag system for tracking which attributes have been applied to an element.
//// 
//// This module provides an efficient way to track which attributes have been set
//// on an element using bitwise operations. This is critical for performance as
//// it allows O(1) checking of whether an attribute has been set, and prevents
//// duplicate attributes from being applied.
////
//// The flag system uses two 32-bit integers to store up to 64 different flags.

import gleam/int

/// A field holds two integers representing up to 64 binary flags
pub type Field {
  Field(first: Int, second: Int)
}

/// A flag represents a single attribute type
pub type Flag {
  Flag(Int)
  Second(Int)
}

/// Empty field with no flags set
pub fn none() -> Field {
  Field(0, 0)
}

/// Get the numeric value of a flag (for debugging)
pub fn value(flag: Flag) -> Int {
  case flag {
    Flag(first) -> log_base_2(first)
    Second(second) -> log_base_2(second) + 32
  }
}

/// Check if a flag is present in a field
pub fn present(flag: Flag, field: Field) -> Bool {
  case flag, field {
    Flag(first), Field(field_one, _) ->
      int.bitwise_and(first, field_one) == first
    Second(second), Field(_, field_two) ->
      int.bitwise_and(second, field_two) == second
  }
}

/// Add a flag to a field
pub fn add(flag: Flag, field: Field) -> Field {
  case flag, field {
    Flag(first), Field(one, two) -> Field(int.bitwise_or(first, one), two)
    Second(second), Field(one, two) -> Field(one, int.bitwise_or(second, two))
  }
}

/// Merge two fields together
pub fn merge(field1: Field, field2: Field) -> Field {
  case field1, field2 {
    Field(one, two), Field(three, four) ->
      Field(int.bitwise_or(one, three), int.bitwise_or(two, four))
  }
}

/// Create a flag from an index (0-63)
pub fn flag(i: Int) -> Flag {
  case i > 31 {
    True -> Second(int.bitwise_shift_left(1, i - 32))
    False -> Flag(int.bitwise_shift_left(1, i))
  }
}

// Helper function to calculate log base 2
fn log_base_2(n: Int) -> Int {
  case n {
    0 -> 0
    _ -> 1 + log_base_2(int.bitwise_shift_right(n, 1))
  }
}

// ============================================================================
// FLAG DEFINITIONS - Used for style invalidation and attribute tracking
// ============================================================================

/// Transparency/opacity has been set
pub fn transparency() -> Flag {
  flag(0)
}

/// Padding has been set
pub fn padding() -> Flag {
  flag(2)
}

/// Spacing has been set
pub fn spacing() -> Flag {
  flag(3)
}

/// Font size has been set
pub fn font_size() -> Flag {
  flag(4)
}

/// Font family has been set
pub fn font_family() -> Flag {
  flag(5)
}

/// Width has been set
pub fn width() -> Flag {
  flag(6)
}

/// Height has been set
pub fn height() -> Flag {
  flag(7)
}

/// Background color has been set
pub fn bg_color() -> Flag {
  flag(8)
}

/// Background image has been set
pub fn bg_image() -> Flag {
  flag(9)
}

/// Background gradient has been set
pub fn bg_gradient() -> Flag {
  flag(10)
}

/// Border style has been set
pub fn border_style() -> Flag {
  flag(11)
}

/// Font alignment has been set
pub fn font_alignment() -> Flag {
  flag(12)
}

/// Font weight has been set
pub fn font_weight() -> Flag {
  flag(13)
}

/// Font color has been set
pub fn font_color() -> Flag {
  flag(14)
}

/// Word spacing has been set
pub fn word_spacing() -> Flag {
  flag(15)
}

/// Letter spacing has been set
pub fn letter_spacing() -> Flag {
  flag(16)
}

/// Border radius has been set
pub fn border_round() -> Flag {
  flag(17)
}

/// Text shadows have been set
pub fn txt_shadows() -> Flag {
  flag(18)
}

/// Box shadows have been set
pub fn shadows() -> Flag {
  flag(19)
}

/// Overflow has been set
pub fn overflow() -> Flag {
  flag(20)
}

/// Cursor has been set
pub fn cursor() -> Flag {
  flag(21)
}

/// Scale transform has been set
pub fn scale() -> Flag {
  flag(23)
}

/// Rotate transform has been set
pub fn rotate() -> Flag {
  flag(24)
}

/// Move X transform has been set
pub fn move_x() -> Flag {
  flag(25)
}

/// Move Y transform has been set
pub fn move_y() -> Flag {
  flag(26)
}

/// Border width has been set
pub fn border_width() -> Flag {
  flag(27)
}

/// Border color has been set
pub fn border_color() -> Flag {
  flag(28)
}

/// Y-axis alignment has been set
pub fn y_align() -> Flag {
  flag(29)
}

/// X-axis alignment has been set
pub fn x_align() -> Flag {
  flag(30)
}

/// Focus pseudo-class has been set
pub fn focus() -> Flag {
  flag(31)
}

/// Active pseudo-class has been set
pub fn active() -> Flag {
  flag(32)
}

/// Hover pseudo-class has been set
pub fn hover() -> Flag {
  flag(33)
}

/// Grid template has been set
pub fn grid_template() -> Flag {
  flag(34)
}

/// Grid position has been set
pub fn grid_position() -> Flag {
  flag(35)
}

// ============================================================================
// NOTES FLAGS - Track element sizing and alignment characteristics
// ============================================================================

/// Height is set to content-sized
pub fn height_content() -> Flag {
  flag(36)
}

/// Height is set to fill
pub fn height_fill() -> Flag {
  flag(37)
}

/// Width is set to content-sized
pub fn width_content() -> Flag {
  flag(38)
}

/// Width is set to fill
pub fn width_fill() -> Flag {
  flag(39)
}

/// Element is aligned to the right
pub fn align_right() -> Flag {
  flag(40)
}

/// Element is aligned to the bottom
pub fn align_bottom() -> Flag {
  flag(41)
}

/// Element is centered horizontally
pub fn center_x() -> Flag {
  flag(42)
}

/// Element is centered vertically
pub fn center_y() -> Flag {
  flag(43)
}

/// Width has min/max constraints
pub fn width_between() -> Flag {
  flag(44)
}

/// Height has min/max constraints
pub fn height_between() -> Flag {
  flag(45)
}

/// Element has behind content
pub fn behind() -> Flag {
  flag(46)
}

/// Height is set to textarea content
pub fn height_text_area_content() -> Flag {
  flag(47)
}

/// Font variant has been set
pub fn font_variant() -> Flag {
  flag(48)
}
