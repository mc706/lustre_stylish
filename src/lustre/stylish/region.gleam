//// Accessibility landmarks for screen readers and assistive technologies.
////
//// This module provides attributes that mark regions of your page with
//// semantic meaning, helping users of assistive technology navigate your app.
////
//// ## Landmarks
////
//// - `main_content` - The main content area
//// - `navigation` - A navigation region
//// - `aside` - Complementary content
//// - `footer` - Footer information
////
//// ## Headings
////
//// - `heading` - Mark an element as a heading (h1-h6)
////
//// ## Live Regions
////
//// - `announce` - Content changes will be announced
//// - `announce_urgently` - Content changes will interrupt other announcements
////
//// ## Example
////
//// ```gleam
//// import lustre_stylish as el
//// import lustre/stylish/region
//// 
//// el.column([region.main_content], [
////   el.el([region.heading(1)], el.text("Welcome")),
////   el.paragraph([], [el.text("Main content here...")]),
//// ])

/// ```
import lustre/attribute
import lustre/stylish.{type Attribute}
import lustre/stylish/internal/model

// ---- LANDMARKS ----

/// Mark this element as the main content of the page.
///
/// ```gleam
/// el.column([region.main_content], main_page_content)
/// ```
pub const main_content = model.Describe(model.Main)

/// Mark this element as a navigation region.
///
/// ```gleam
/// el.row([region.navigation], navigation_links)
/// ```
pub const navigation = model.Describe(model.Navigation)

/// Mark this element as complementary/aside content.
///
/// ```gleam
/// el.column([region.aside], sidebar_content)
/// ```
pub const aside = model.Describe(model.Complementary)

/// Mark this element as footer content.
///
/// ```gleam
/// el.row([region.footer], footer_links)
/// ```
pub const footer = model.Describe(model.ContentInfo)

// ---- HEADINGS ----

/// Mark this element as a heading at the specified level (1-6).
///
/// This will wrap the content in an appropriate heading tag when possible.
///
/// ```gleam
/// el.el([region.heading(1)], el.text("Page Title"))
/// el.el([region.heading(2)], el.text("Section"))
/// ```
pub fn heading(level: Int) -> Attribute(msg) {
  model.Describe(model.Heading(level))
}

// ---- LIVE REGIONS ----

/// Screen readers will announce changes to this element.
///
/// Useful for status messages that update dynamically.
///
/// ```gleam
/// el.el([region.announce], el.text(status_message))
/// ```
pub const announce = model.Describe(model.LivePolite)

/// Screen readers will interrupt and announce changes urgently.
///
/// Use sparingly for critical alerts.
///
/// ```gleam
/// el.el([region.announce_urgently], el.text(error_message))
/// ```
pub const announce_urgently = model.Describe(model.LiveAssertive)

// ---- DESCRIPTIONS ----

/// Add an aria-label description to this element.
///
/// ```gleam
/// import lustre/attribute
/// 
/// el.el([region.description("Close dialog")], close_button)
/// ```
pub fn description(label: String) -> Attribute(msg) {
  model.Attr(attribute.attribute("aria-label", label))
}
