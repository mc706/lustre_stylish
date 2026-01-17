//// Bit flag system for tracking which attributes have been applied to an element.
//// 
//// This module provides an efficient way to track which attributes have been set
//// on an element using bitwise operations. This is critical for performance as
//// it allows O(1) checking of whether an attribute has been set, and prevents
//// duplicate attributes from being applied.
////
//// The flag system uses a single integer to store up to 53 different flags
//// (the safe integer precision in JavaScript). This is more than enough for
//// all attribute types we need to track.

import gleam/int

/// A field holds a single integer representing up to 53 binary flags
pub type Field =
  Int

/// A flag represents a single attribute type
pub type Flag =
  Int

/// Empty field with no flags set
pub const none = 0

/// Get the bit position of a flag (for debugging)
pub fn value(flag: Flag) -> Int {
  log_base_2(flag)
}

/// Check if a flag is present in a field
pub fn present(flag: Flag, field: Field) -> Bool {
  int.bitwise_and(flag, field) == flag
}

/// Add a flag to a field
pub fn add(flag: Flag, field: Field) -> Field {
  int.bitwise_or(flag, field)
}

/// Merge two fields together
pub fn merge(field1: Field, field2: Field) -> Field {
  int.bitwise_or(field1, field2)
}

/// Create a flag from a bit index (0-52)
/// This shifts 1 left by the given number of positions
pub fn flag(i: Int) -> Flag {
  int.bitwise_shift_left(1, i)
}

// Helper function to calculate log base 2 (bit position)
fn log_base_2(n: Int) -> Int {
  case n {
    0 -> 0
    _ -> {
      let shifted = int.bitwise_shift_right(n, 1)
      case shifted {
        0 -> 0
        _ -> 1 + log_base_2(shifted)
      }
    }
  }
}

// ============================================================================
// FLAG DEFINITIONS - Used for style invalidation and attribute tracking
// ============================================================================
// Each flag is a power of 2, representing a single bit position.
// Flag values are pre-calculated as 2^n for efficient lookup.

/// Transparency/opacity has been set (bit 0)
pub const transparency = 1

/// Padding has been set (bit 2)
pub const padding = 4

/// Spacing has been set (bit 3)
pub const spacing = 8

/// Font size has been set (bit 4)
pub const font_size = 16

/// Font family has been set (bit 5)
pub const font_family = 32

/// Width has been set (bit 6)
pub const width = 64

/// Height has been set (bit 7)
pub const height = 128

/// Background color has been set (bit 8)
pub const bg_color = 256

/// Background image has been set (bit 9)
pub const bg_image = 512

/// Background gradient has been set (bit 10)
pub const bg_gradient = 1024

/// Border style has been set (bit 11)
pub const border_style = 2048

/// Font alignment has been set (bit 12)
pub const font_alignment = 4096

/// Font weight has been set (bit 13)
pub const font_weight = 8192

/// Font color has been set (bit 14)
pub const font_color = 16_384

/// Word spacing has been set (bit 15)
pub const word_spacing = 32_768

/// Letter spacing has been set (bit 16)
pub const letter_spacing = 65_536

/// Border radius has been set (bit 17)
pub const border_round = 131_072

/// Text shadows have been set (bit 18)
pub const txt_shadows = 262_144

/// Box shadows have been set (bit 19)
pub const shadows = 524_288

/// Overflow has been set (bit 20)
pub const overflow = 1_048_576

/// Cursor has been set (bit 21)
pub const cursor = 2_097_152

/// Scale transform has been set (bit 23)
pub const scale = 8_388_608

/// Rotate transform has been set (bit 24)
pub const rotate = 16_777_216

/// Move X transform has been set (bit 25)
pub const move_x = 33_554_432

/// Move Y transform has been set (bit 26)
pub const move_y = 67_108_864

/// Border width has been set (bit 27)
pub const border_width = 134_217_728

/// Border color has been set (bit 28)
pub const border_color = 268_435_456

/// Y-axis alignment has been set (bit 29)
pub const y_align = 536_870_912

/// X-axis alignment has been set (bit 30)
pub const x_align = 1_073_741_824

/// Focus pseudo-class has been set (bit 31)
pub const focus = 2_147_483_648

/// Active pseudo-class has been set (bit 32)
pub const active = 4_294_967_296

/// Hover pseudo-class has been set (bit 33)
pub const hover = 8_589_934_592

/// Grid template has been set (bit 34)
pub const grid_template = 17_179_869_184

/// Grid position has been set (bit 35)
pub const grid_position = 34_359_738_368

// ============================================================================
// NOTES FLAGS - Track element sizing and alignment characteristics
// ============================================================================

/// Height is set to content-sized (bit 36)
pub const height_content = 68_719_476_736

/// Height is set to fill (bit 37)
pub const height_fill = 137_438_953_472

/// Width is set to content-sized (bit 38)
pub const width_content = 274_877_906_944

/// Width is set to fill (bit 39)
pub const width_fill = 549_755_813_888

/// Element is aligned to the right (bit 40)
pub const align_right = 1_099_511_627_776

/// Element is aligned to the bottom (bit 41)
pub const align_bottom = 2_199_023_255_552

/// Element is centered horizontally (bit 42)
pub const center_x = 4_398_046_511_104

/// Element is centered vertically (bit 43)
pub const center_y = 8_796_093_022_208

/// Width has min/max constraints (bit 44)
pub const width_between = 17_592_186_044_416

/// Height has min/max constraints (bit 45)
pub const height_between = 35_184_372_088_832

/// Element has behind content (bit 46)
pub const behind = 70_368_744_177_664

/// Height is set to textarea content (bit 47)
pub const height_text_area_content = 140_737_488_355_328

/// Font variant has been set (bit 48)
pub const font_variant = 281_474_976_710_656
