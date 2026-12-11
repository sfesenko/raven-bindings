# Raven custom widget (OCaml)

A custom widget with its own measure and paint callbacks, plus a typed button
event and a `Widget_ref` lookup.

```sh
./build.sh --test             # dynamic headless test
./build.sh                    # dynamic, open the window
./build.sh --static --test    # static, including the binding tests
```

The layout is the `ui` string in `custom_widget_app.ml`. The custom widget asks for
`160 x 80`, paints a rounded rectangle, a circle and a text label, and the
button changes the color.

`Custom.on_measure` and `Custom.on_paint` return `Subscription.t`; dispose them
with `Subscription.dispose`. `Widget_ref` re-finds its widget when a live
reload replaces it.
