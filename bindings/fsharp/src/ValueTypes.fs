namespace Raven.Types

open System

/// An RGBA bitmap: 4 bytes per pixel (red, green, blue, alpha), rows from
/// the top, as Raven returns captures and decodes and as it takes textures.
/// A reference record on purpose: a struct containing byte[] would copy the
/// array reference and make caching and equality surprising.
type Pixels =
    { Data: byte[]
      Width: int
      Height: int }

/// A straight-alpha RGBA color: each component goes from 0 to 1.
[<Struct>]
type Color =
    { R: float32
      G: float32
      B: float32
      A: float32 }

/// A width and a height in logical units.
[<Struct>]
type Size =
    { Width: int
      Height: int }

/// The distances from the top, right, bottom and left edges of a rectangle.
[<Struct>]
type Insets =
    { Top: float32
      Right: float32
      Bottom: float32
      Left: float32 }

/// A rectangle in logical units, relative to the painter or the widget.
[<Struct>]
type Rect =
    { X: float32
      Y: float32
      Width: float32
      Height: float32 }

module Pixels =
    /// Raises ArgumentException when [pixels] has no positive width and
    /// height or its data is not Width * Height RGBA bytes. Call it before
    /// handing pixels to Raven.
    let validate (pixels: Pixels) : unit =
        if pixels.Width <= 0 then
            invalidArg "pixels" "the width of the pixels must be positive"
        elif pixels.Height <= 0 then
            invalidArg "pixels" "the height of the pixels must be positive"
        elif isNull pixels.Data then
            invalidArg "pixels" "the pixels have no data"
        elif int64 pixels.Data.Length <> int64 pixels.Width * int64 pixels.Height * 4L then
            invalidArg "pixels" "the pixels must hold Width * Height RGBA pixels"
