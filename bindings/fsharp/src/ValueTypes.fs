namespace Raven.Types

open System

/// An RGBA bitmap: 4 bytes per pixel (red, green, blue, alpha), rows from
/// the top, as Raven returns captures and decodes and as it takes textures.
/// A reference record on purpose: a struct containing byte[] would copy the
/// array reference and make caching and equality surprising.
[<System.Diagnostics.DebuggerDisplay("{ToString()}")>]
type Pixels =
    { Data: byte[]
      Width: int
      Height: int }
    override this.ToString() =
        Raven.Runtime.formatRecord "Pixels"
            [ "Data",
              (if isNull this.Data then "null"
               else "byte[" + this.Data.Length.ToString() + "]");
              "Width", this.Width.ToString();
              "Height", this.Height.ToString() ]

/// A straight-alpha RGBA color: each component goes from 0 to 1.
[<Struct>]
[<System.Diagnostics.DebuggerDisplay("{ToString()}")>]
type Color =
    { R: float32
      G: float32
      B: float32
      A: float32 }
    override this.ToString() =
        Raven.Runtime.formatRecord "Color"
            [ "R", this.R.ToString();
              "G", this.G.ToString();
              "B", this.B.ToString();
              "A", this.A.ToString() ]

/// A width and a height in logical units.
[<Struct>]
[<System.Diagnostics.DebuggerDisplay("{ToString()}")>]
type Size =
    { Width: int
      Height: int }
    override this.ToString() =
        Raven.Runtime.formatRecord "Size"
            [ "Width", this.Width.ToString();
              "Height", this.Height.ToString() ]

/// The distances from the top, right, bottom and left edges of a rectangle.
[<Struct>]
[<System.Diagnostics.DebuggerDisplay("{ToString()}")>]
type Insets =
    { Top: float32
      Right: float32
      Bottom: float32
      Left: float32 }
    override this.ToString() =
        Raven.Runtime.formatRecord "Insets"
            [ "Top", this.Top.ToString();
              "Right", this.Right.ToString();
              "Bottom", this.Bottom.ToString();
              "Left", this.Left.ToString() ]

/// A rectangle in logical units, relative to the painter or the widget.
[<Struct>]
[<System.Diagnostics.DebuggerDisplay("{ToString()}")>]
type Rect =
    { X: float32
      Y: float32
      Width: float32
      Height: float32 }
    override this.ToString() =
        Raven.Runtime.formatRecord "Rect"
            [ "X", this.X.ToString();
              "Y", this.Y.ToString();
              "Width", this.Width.ToString();
              "Height", this.Height.ToString() ]

/// The settings passed to [Raven.Core.init].
[<System.Diagnostics.DebuggerDisplay("{ToString()}")>]
type InitDesc =
    { AppName: string
      Backend: Backend
      WorkerThreads: int
      DisableRenderThread: bool
      DisableVsync: bool
      EnableValidation: bool
      Headless: bool
      UiScale: float32 }
    override this.ToString() =
        Raven.Runtime.formatRecord "InitDesc"
            [ "AppName", Raven.Runtime.formatText this.AppName;
              "Backend", this.Backend.ToString();
              "WorkerThreads", this.WorkerThreads.ToString();
              "DisableRenderThread", Raven.Runtime.formatBool this.DisableRenderThread;
              "DisableVsync", Raven.Runtime.formatBool this.DisableVsync;
              "EnableValidation", Raven.Runtime.formatBool this.EnableValidation;
              "Headless", Raven.Runtime.formatBool this.Headless;
              "UiScale", this.UiScale.ToString() ]

/// Counters of Raven's heap at [Raven.Core.memoryStats]. Widths match C.
[<System.Diagnostics.DebuggerDisplay("{ToString()}")>]
type MemoryStats =
    { UsedBytes: uint64
      PeakBytes: uint64
      ReservedBytes: uint64
      AllocationCount: uint64
      TotalAllocations: uint64 }
    override this.ToString() =
        Raven.Runtime.formatRecord "MemoryStats"
            [ "UsedBytes", this.UsedBytes.ToString();
              "PeakBytes", this.PeakBytes.ToString();
              "ReservedBytes", this.ReservedBytes.ToString();
              "AllocationCount", this.AllocationCount.ToString();
              "TotalAllocations", this.TotalAllocations.ToString() ]

/// Timings and counts of one frame at [Raven.Window.frameStats].
[<System.Diagnostics.DebuggerDisplay("{ToString()}")>]
type FrameStats =
    { LayoutMs: float
      PaintMs: float
      RenderMs: float
      WidgetCount: int
      InstanceCount: int
      DrawCallCount: int
      BackdropCount: int
      PaintJobCount: int
      FrameIndex: int64 }
    override this.ToString() =
        Raven.Runtime.formatRecord "FrameStats"
            [ "LayoutMs", this.LayoutMs.ToString();
              "PaintMs", this.PaintMs.ToString();
              "RenderMs", this.RenderMs.ToString();
              "WidgetCount", this.WidgetCount.ToString();
              "InstanceCount", this.InstanceCount.ToString();
              "DrawCallCount", this.DrawCallCount.ToString();
              "BackdropCount", this.BackdropCount.ToString();
              "PaintJobCount", this.PaintJobCount.ToString();
              "FrameIndex", this.FrameIndex.ToString() ]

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
