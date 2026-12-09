(* Generated from the C headers by tools/bindgen (Raven 0.3): do not edit. *)
[@@@warning "-33"]

(** Creates a font from the content of a .ttf / .otf file.
    The buffer is copied. Glyphs are rasterized on demand, at the exact
    pixel size needed by each window scale, into a shared atlas.
    Returns: R_INVALID_ID on failure.
*)
val font_create : string -> (Types.resource, Error.t) result

val font_create_from_file : string -> (Types.resource, Error.t) result

val font_destroy : Types.resource -> unit

val font_is_valid : Types.resource -> bool

(** Returns: The font embedded in the library (Roboto, Latin and Latin Extended-A). *)
val font_get_default : unit -> Types.resource

(** Returns: The fixed-width font embedded in the library (Roboto Mono, same
    characters), used by default by the text editors. In XML: Font="monospace".
*)
val font_get_monospace : unit -> Types.resource

(** Font used for the characters missing from `font` (symbols, icons,
    other scripts). Fallbacks can be chained.
*)
val font_set_fallback : font:Types.resource -> fallback:Types.resource -> unit

(** Gives a font the font to use for one of its styles: the bold
    file of the same family, its italic file. Formatted text (Markdown
    labels, the Markdown of the text editor) uses them.

    A font that was given none still has the three styles: Raven draws
    its glyphs thicker for bold and slanted for italic, keeping their
    advances, so that text does not move when its style changes.
    variant R_INVALID_ID goes back to the style Raven derives.
*)
val font_set_variant : Types.resource -> Types.Font_style.t -> Types.resource option -> unit

(** Returns: The font drawn for a style of `font`: the one given with
    Rfont_set_variant, else the one Raven derives from it (made on first
    use; it lives as long as `font` and cannot be deleted by itself).
    Usable wherever a font is: Rlabel_set_font, Rdraw_text...
*)
val font_get_variant : Types.resource -> Types.Font_style.t -> Types.resource option

(** Measures a UTF-8 string, in logical units, at scale 1.
    font R_INVALID_ID uses the theme font.
    size Font size; 0 uses R_METRIC_FONT_SIZE.
*)
val font_measure_text : Types.resource option -> float -> string -> float * float

(** Creates a texture from the content of an image file (PNG, JPEG,
    BMP, TGA, GIF, PSD, SVG). Decoding happens on the calling thread. An
    animated GIF or APNG keeps its frames: an Image showing it plays them.
    Returns: R_INVALID_ID on failure.
*)
val texture_create : string -> (Types.resource, Error.t) result

(** Same as Rtexture_create, decoded on a worker thread. The handle
    is usable at once; widgets showing it draw nothing until it is ready.
    The buffer is copied.
*)
val texture_create_async : string -> (Types.resource, Error.t) result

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
*)
val texture_create_from_svg : string -> float -> (Types.resource, Error.t) result

(** R_TRUE when the texture is an SVG painted only in currentColor:
    white where it is painted, tinted with the color of the text by the
    widgets that show it (see Rtexture_create_from_svg).
*)
val texture_uses_current_color : Types.resource -> bool

(** Pixels of the texture per logical unit: the scale of an SVG, 1 otherwise. *)
val texture_get_density : Types.resource -> float

val texture_create_from_file : string -> (Types.resource, Error.t) result

(** Reads and decodes the file on a worker thread. *)
val texture_create_from_file_async : string -> (Types.resource, Error.t) result

(** Downloads an http:// or https:// image and decodes it on a worker
    thread, as an Image whose Source is a URL does. The handle is usable at
    once: widgets showing it draw nothing until it is ready (Rtexture_is_ready;
    a texture that could not be downloaded is ready with a size of 0, and the
    failure is reported as a warning). Desktops download with WinHTTP or
    `curl`; iOS and Android through their platform. Android needs the INTERNET
    permission in the manifest; iOS refuses http:// unless Info.plist allows
    it (App Transport Security). Up to 32 MiB.
*)
val texture_create_from_url_async : string -> (Types.resource, Error.t) result

(** Reads what an image file in memory holds without keeping its
    pixels: its size, its frames (1 for a still image, more for an animated
    GIF or APNG) and how many times it plays (0: forever). Thread-safe.
    Each pointer may be NULL.
    Returns: R_FALSE when the data is not an image Raven can read.
*)
val image_decode_info : string -> bool * int * int * int * int

(** Returns: R_TRUE once an asynchronous texture is decoded (or failed). *)
val texture_is_ready : Types.resource -> bool

(** Blocks until an asynchronous texture is ready. *)
val texture_wait : Types.resource -> unit

val texture_destroy : Types.resource -> unit

val texture_is_valid : Types.resource -> bool

val texture_get_size : Types.resource -> int * int

(** How the texture is smoothed when it is scaled. The textures made
    from image files start with R_FILTER_MIPMAP, the others with
    R_FILTER_LINEAR.
*)
val texture_set_filter : Types.resource -> Types.Filter_type.t -> unit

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
val icon_get : string -> (Types.resource, Error.t) result

(** Returns: The number of icons shipped with Raven. *)
val icon_get_count : unit -> int

(** Returns: The name of an icon, from 0 to Ricon_get_count() - 1, in alphabetical order; NULL out of range. *)
val icon_get_name : int -> string option
