;; A window described in XML, driven from Fennel.
;;
;;   RAVEN_LIBRARY=/path/to/libraven.so fennel example.fnl
;;
;; `fennel example.fnl --test` runs headless, clicks its own button and checks
;; the result. Fennel uses the same module as Lua: hyphens become underscores.
(local test (and arg (= (. arg 1) "--test")))
(local raven (require :raven))

(local xml "<Window Title=\"Raven from Fennel\" Width=\"360\" Height=\"200\"><VBox Spacing=\"10\" Slot.Padding=\"16\"><Label Name=\"title\" Text=\"Hello from Fennel\" TextSize=\"20\"/><TextInput Name=\"name\" Placeholder=\"Your name\"/><Button Name=\"greet\" Text=\"Greet\" Style=\"Primary\" OnClicked=\"greet\"/></VBox></Window>")

(local app (raven.init {:backend (if test :null :vulkan)
                        :headless test
                        :app-name "Raven from Fennel"}))
(local window (app:window xml))
(local title (assert (window:find :title)))
(local name (assert (window:find :name)))
(set title.text-size 20)
(name:select-all)
(var clicks 0)

(app:on :greet
  (fn []
    (set clicks (+ clicks 1))
    (set title.text (.. "Hello, " (if (= name.text "") "you" name.text) "!"))))

(if (not test)
    (app:run)
    (do
      (local raw (require :raven.raw))
      (raw.Rdraw_frame)
      (set name.text "Zoé")
      (local button (assert (window:find :greet)))
      (local rect button.rect)
      (raw.Rwindow_inject_mouse_move window.id (+ rect.x (/ rect.width 2)) (+ rect.y (/ rect.height 2)))
      (raw.Rwindow_inject_mouse_button window.id raw.R_MOUSE_LEFT 1)
      (raw.Rwindow_inject_mouse_button window.id raw.R_MOUSE_LEFT 0)
      (assert (= clicks 1) "the greet action did not run")
      (assert (= title.text "Hello, Zoé!") title.text)
      (app:quit 0)
      (app:shutdown)
      (print "fennel binding: ok")))
