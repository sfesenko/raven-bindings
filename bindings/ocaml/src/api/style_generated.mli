(* Generated from the C headers by tools/bindgen (Raven 0.3): do not edit. *)
[@@@warning "-33"]

(** Changes the look of the application. The theme file in use, if
    it names no look of its own, is laid again over the new one; colors
    and metrics changed with Rtheme_set_... are lost; what was given to
    widgets (Rwidget_set_color...) is kept.

      Rlook_set(R_LOOK_NATIVE_LIGHT);   the look of the platform, light

    Theme files that name no look (no Look attribute) follow it too, so a
    part of a window given one (Theme="paper.xml") changes with it.
*)
val look_set : Types.Look.t -> unit

(** The look given to Rlook_set (R_LOOK_RAVEN_DARK at start). *)
val look_get : unit -> Types.Look.t

(** @deprecated Rlook_set: a built-in theme is a look of Raven. *)
val theme_apply : Types.Theme.t -> unit

val theme_set_color : Types.Color_role.t -> r:float -> g:float -> b:float -> a:float -> unit

val theme_get_color : Types.Color_role.t -> float * float * float * float

(** Changes a size of the theme in use. It lasts until the look or
    the theme is chosen again (Rlook_set, Rtheme_use), but not through a
    switch between light and dark made by Rtheme_follow_system.
*)
val theme_set_metric : Types.Metric.t -> float -> unit

val theme_get_metric : Types.Metric.t -> float

(** Material of every widget that was not given one with
    Rwidget_set_material. Rtheme_apply sets it: solid for the flat
    themes, frosted glass for the glass themes.
*)
val theme_set_material : Types.Material.t -> unit

val theme_get_material : unit -> Types.Material.t

(** Font used by widgets that have no font of their own. *)
val theme_set_font : Types.resource -> unit

val theme_get_font : unit -> Types.resource

(** Sets the accent color and everything that follows from it: its
    hovered and pressed shades, the focus outline, the selection, the links.
*)
val theme_set_accent : r:float -> g:float -> b:float -> unit

(** Tells whether the theme is a dark one. It decides the tint of
    the glass, the colors of the code and which wallpaper the glass themes
    use. Rtheme_apply and the theme files set it.
*)
val theme_set_dark : bool -> unit

(** R_TRUE when the system is in dark mode, R_FALSE in light mode, -1 when the platform does not tell (desktop today). *)
val theme_get_system_dark : unit -> int

(** Follows the dark or light mode of the system with the Raven look
    (R_LOOK_RAVEN_DARK / R_LOOK_RAVEN_LIGHT), now and when it changes.
    Off by default. Does nothing where the platform does not tell (desktop today).

    A switch is Rlook_set, except that the sizes given with
    Rtheme_set_metric stay. Colors and styles set with Rtheme_set_... are
    those of one mode and are lost; to keep colors, sizes and styles of
    the application through the switch, put them in a theme that names no
    look (Rtheme_load_from_memory, then Rtheme_use): it is laid over the
    new look.
*)
val theme_follow_system : bool -> unit

val theme_is_dark : unit -> bool

(** Image drawn behind the content of the windows that have no
    background of their own, or R_INVALID_ID for none (the window color).
*)
val theme_set_wallpaper : Types.resource option -> unit

val theme_get_wallpaper : unit -> Types.resource option

(** Gives a color to the widgets of a type and / or of a class,
    instead of the color of the theme.
    widget      Tag of a type of widget ("Button"), or NULL for every type.
    style_class A class (Rwidget_set_class, Class="..."), or NULL
                       for the widgets of the type whatever their classes.

    When several styles give the same value to a widget, the one with a
    type and a class wins over the one with a class, which wins over the
    one with a type; between equals, the last one set wins.
*)
val theme_set_style_color : widget:string option -> style_class:string option -> Types.Color_role.t -> r:float -> g:float -> b:float -> a:float -> unit

val theme_set_style_metric : widget:string -> style_class:string -> Types.Metric.t -> float -> unit

(** R_MATERIAL_DEFAULT removes the material of the style. *)
val theme_set_style_material : widget:string -> style_class:string -> Types.Material.t -> unit

(** Removes every style of the theme. Rtheme_apply and Rtheme_use do it too. *)
val theme_clear_styles : unit -> unit

(** Reads a theme file and keeps the theme under its name (the Name
    attribute, else the name of the file). It does not change the theme in
    use unless a theme of that name is the one in use.

    The file is watched like the interface files (Rxml_set_live_reload):
    saving it updates every widget that uses the theme.
    Returns: The name of the theme, valid until Rshutdown, or NULL after
    reporting an error.
*)
val theme_load : string -> string option

(** Same, from a text. `size` may be 0 for a null-terminated text. *)
val theme_load_from_memory : string -> string option

(** Makes a named theme the theme of the application: a theme
    given by Rtheme_load (laid over the look in use when it names no
    look), or the name of a look ("WindowsLight", "RavenDark"; the old
    "Dark", "Light", "GlassDark"... too), which is then Rlook_set.
    Values changed with Rtheme_set_... are lost.
    Returns: R_FALSE, after reporting an error, when no theme has that name.
*)
val theme_use : string -> bool

(** Name of the theme in use ("Dark" at start). *)
val theme_get_name : unit -> string

(** Number of named themes, the four built-in ones included. *)
val theme_get_count : unit -> int

(** Name of the index-th one, or NULL. *)
val theme_get_name_at : int -> string option

(** Writes the theme in use, with every change made since it was
    applied, as a theme file.
    name Name given to the theme in the file; NULL keeps the current one.
*)
val theme_save : string -> string option -> int
