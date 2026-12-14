(* Generated from the C headers by tools/bindgen (Raven 0.3): do not edit. *)
[@@@warning "-33"]

open Ctypes
open Raven_common.Types

(** Creates a font from the content of a .ttf / .otf file.
    The buffer is copied. Glyphs are rasterized on demand, at the exact
    pixel size needed by each window scale, into a shared atlas.
    Returns: R_INVALID_ID on failure.

    The length of [data] is used.
*)
val rfont_create : string -> rid

val rfont_create_from_file : string -> rid

val rfont_destroy : rid -> unit

val rfont_is_valid : rid -> bool

(** Returns: The font embedded in the library (Roboto, Latin and Latin Extended-A). *)
val rfont_get_default : unit -> rid

(** Returns: The fixed-width font embedded in the library (Roboto Mono, same
    characters), used by default by the text editors. In XML: Font="monospace".
*)
val rfont_get_monospace : unit -> rid

(** Font used for the characters missing from `font` (symbols, icons,
    other scripts). Fallbacks can be chained.

    Pass [R_INVALID_ID] to clear the fallback font.
*)
val rfont_set_fallback : font:rid -> fallback:rid -> unit

(** Gives a font the font to use for one of its styles: the bold
    file of the same family, its italic file. Formatted text (Markdown
    labels, the Markdown of the text editor) uses them.

    A font that was given none still has the three styles: Raven draws
    its glyphs thicker for bold and slanted for italic, keeping their
    advances, so that text does not move when its style changes.
    variant R_INVALID_ID goes back to the style Raven derives.
*)
val rfont_set_variant : rid -> int -> rid -> unit

(** Returns: The font drawn for a style of `font`: the one given with
    Rfont_set_variant, else the one Raven derives from it (made on first
    use; it lives as long as `font` and cannot be deleted by itself).
    Usable wherever a font is: Rlabel_set_font, Rdraw_text...
*)
val rfont_get_variant : rid -> int -> rid

(** Measures a UTF-8 string, in logical units, at scale 1.
    font R_INVALID_ID uses the theme font.
    size Font size; 0 uses R_METRIC_FONT_SIZE.

    Returns (width, height).
*)
val rfont_measure_text : rid -> float -> string -> float * float

(** Creates a texture from the content of an image file (PNG, JPEG,
    BMP, TGA, GIF, PSD, SVG). Decoding happens on the calling thread. An
    animated GIF or APNG keeps its frames: an Image showing it plays them.
    Returns: R_INVALID_ID on failure.

    The length of [data] is used.
*)
val rtexture_create : string -> rid

(** Same as Rtexture_create, decoded on a worker thread. The handle
    is usable at once; widgets showing it draw nothing until it is ready.
    The buffer is copied.

    The length of [data] is used.
*)
val rtexture_create_async : string -> rid

(** Draws an SVG image (an icon) into a texture, at `scale` pixels per
    unit of the SVG. The widgets show it at the size the SVG gives, whatever
    the scale (Rtexture_get_density).

    0 or less: at the size it is shown. It is first drawn at a scale of 2;
    once painted, it is drawn again (on a worker thread) with as many pixels
    as the screen shows it with: the scale of the monitor of the window, an
    Image that stretches it, a zoom. It follows when the window moves to a
    screen of another density or the image grows, and comes down when it is
    shown much smaller (sides of at most 4096 pixels). Its width and height
    in pixels (Rtexture_get_size) change then; its size in logical units
    does not. Rtexture_create, Rtexture_create_from_file and the asynchronous
    ones read SVG files this way. Paths, fills, strokes and gradients are
    drawn; text, filters and masks are not.

    currentColor: an SVG painted only in currentColor (fill="currentColor",
    stroke="currentColor") is drawn in white, keeping its shape and its
    opacity, and the widgets that show it (Image, the icons of menu items,
    tabs, tree items, dock panels, tiles, nodes) tint it with the color of
    their text at draw time: it follows the theme, hover, pressed and
    disabled without being drawn again. Rdraw_image draws it in its tint
    color. In an SVG that also uses other colors, currentColor is black.
    See Rtexture_uses_current_color.

    The length of [svg] is used.
*)
val rtexture_create_from_svg : string -> float -> rid

(** R_TRUE when the texture is an SVG painted only in currentColor:
    white where it is painted, tinted with the color of the text by the
    widgets that show it (see Rtexture_create_from_svg).
*)
val rtexture_uses_current_color : rid -> bool

(** Pixels of the texture per logical unit: the scale of an SVG, 1 otherwise. *)
val rtexture_get_density : rid -> float

val rtexture_create_from_file : string -> rid

(** Reads and decodes the file on a worker thread. *)
val rtexture_create_from_file_async : string -> rid

(** Downloads an http:// or https:// image and decodes it on a worker
    thread, as an Image whose Source is a URL does. The handle is usable at
    once: widgets showing it draw nothing until it is ready (Rtexture_is_ready;
    a texture that could not be downloaded is ready with a size of 0, and the
    failure is reported as a warning). Desktops download with WinHTTP or
    `curl`; iOS and Android through their platform. Android needs the INTERNET
    permission in the manifest; iOS refuses http:// unless Info.plist allows
    it (App Transport Security). Up to 32 MiB.
*)
val rtexture_create_from_url_async : string -> rid

(** Creates a texture from tightly packed RGBA8 pixels (straight alpha). Its filter is R_FILTER_LINEAR. *)
val rtexture_create_from_pixels : Unsigned.uint8 ptr -> width:int -> height:int -> rid

(** Replaces the pixels of a texture. The size may change. Use it to
    show frames produced on the CPU or read back from another renderer.
*)
val rtexture_update : rid -> Unsigned.uint8 ptr -> width:int -> height:int -> unit

(** Decodes an image file held in memory (PNG, JPEG, BMP, TGA) into
    tightly packed RGBA8 pixels, without making a texture: for pictures
    that arrive one after the other and go to Rtexture_update. Thread-safe,
    so that the decoding can be done away from the UI thread.
    Returns: The pixels, to release with Rpixels_free; NULL when the data
    is not an image Raven can read.

    Returns (result, width, height).
    The length of [data] is used.
*)
val rimage_decode : string -> Unsigned.uint8 ptr * int * int

(** Reads what an image file in memory holds without keeping its
    pixels: its size, its frames (1 for a still image, more for an animated
    GIF or APNG) and how many times it plays (0: forever). Thread-safe.
    Each pointer may be NULL.
    Returns: R_FALSE when the data is not an image Raven can read.

    Returns (result, width, height, frame_count, loop_count).
    The length of [data] is used.
*)
val rimage_decode_info : string -> bool * int * int * int * int

(** Decodes one frame of an animated GIF or APNG into tightly packed
    RGBA8 pixels, composed as it is shown (the frames before it drawn and
    disposed of). Frame 0 of a still image is the image. Thread-safe.
    delay Receives the seconds the frame is shown (0 for a still image); may be NULL.
    Returns: The pixels, to release with Rpixels_free; NULL when the frame does not exist.

    Returns (result, width, height, delay).
    The length of [data] is used.
*)
val rimage_decode_frame : string -> int -> Unsigned.uint8 ptr * int * int * float

(** Releases pixels returned by Raven (Rimage_decode, Rwindow_capture). Thread-safe. *)
val rpixels_free : Unsigned.uint8 ptr -> unit

(** Encodes tightly packed RGBA8 pixels (what Rwindow_capture
    returns) as a PNG file in memory. Thread-safe.
    size Receives the number of bytes.
    Returns: The bytes of the file, to release with Rpixels_free; NULL when
    there are no pixels.

    Returns (result, size).
*)
val rimage_encode_png : Unsigned.uint8 ptr -> width:int -> height:int -> Unsigned.uint8 ptr * Unsigned.size_t

(** Writes tightly packed RGBA8 pixels to a PNG file: a screenshot
    of Rwindow_capture, a picture made by the application. Thread-safe.
    Returns: R_FALSE when the file cannot be written.
*)
val rimage_save_png : string -> Unsigned.uint8 ptr -> width:int -> height:int -> bool

(** Returns: R_TRUE once an asynchronous texture is decoded (or failed). *)
val rtexture_is_ready : rid -> bool

(** Blocks until an asynchronous texture is ready. *)
val rtexture_wait : rid -> unit

val rtexture_destroy : rid -> unit

val rtexture_is_valid : rid -> bool

(** Returns (width, height). *)
val rtexture_get_size : rid -> int * int

(** How the texture is smoothed when it is scaled. The textures made
    from image files start with R_FILTER_MIPMAP, the others with
    R_FILTER_LINEAR.
*)
val rtexture_set_filter : rid -> int -> unit

(** An icon shipped with Raven, by its name: "search", "settings",
    "close"... (Ricon_get_name lists them; "raven:search" works too, as in
    XML: Source="raven:search"). The icons are the ones of Lucide (ISC
    License), 24 x 24 logical units, drawn with lines in currentColor: the
    widgets that show them tint them with the color of their text, so they
    follow the theme and the states (Rtexture_create_from_svg). Drawn at
    the density they are shown with, sharp on every screen.
    Returns: A texture owned by Raven, made on first use and then shared
    (do not destroy it; if it was, the next call makes it again);
    R_INVALID_ID, with an error, when there is no icon of that name.
*)
val ricon_get : string -> rid

(** Returns: The number of icons shipped with Raven. *)
val ricon_get_count : unit -> int

(** Returns: The name of an icon, from 0 to Ricon_get_count() - 1, in alphabetical order; NULL out of range. *)
val ricon_get_name : int -> string option
