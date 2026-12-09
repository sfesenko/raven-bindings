(local Calc {})
(set Calc.__index Calc)

(set Calc.xml (.. "<Window Title=\"Zalc v1.2.5\" Width=\"290\" Height=\"180\" Resizable=\"false\">"
  "<VBox Spacing=\"6\" Slot.Padding=\"16\">"
  "<TextInput Name=\"display\" Text=\"0\" ReadOnly=\"true\" Height=\"30\"/>"
  "<Grid Columns=\"1,1,1,1,1\" Rows=\"1,1,1,1\" Spacing=\"3\" Slot.Fill=\"1\">"
  "<Button Name=\"7\" Text=\"7\" OnClicked=\"key\" Slot.Row=\"0\" Slot.Column=\"0\"/>"
  "<Button Name=\"8\" Text=\"8\" OnClicked=\"key\" Slot.Row=\"0\" Slot.Column=\"1\"/>"
  "<Button Name=\"9\" Text=\"9\" OnClicked=\"key\" Slot.Row=\"0\" Slot.Column=\"2\"/>"
  "<Button Name=\"/\" Text=\"/\" OnClicked=\"key\" Slot.Row=\"0\" Slot.Column=\"3\"/>"
  "<Button Name=\"AC\" Text=\"AC\" OnClicked=\"key\" Slot.Row=\"0\" Slot.Column=\"4\" Slot.RowSpan=\"2\"/>"
  "<Button Name=\"4\" Text=\"4\" OnClicked=\"key\" Slot.Row=\"1\" Slot.Column=\"0\"/>"
  "<Button Name=\"5\" Text=\"5\" OnClicked=\"key\" Slot.Row=\"1\" Slot.Column=\"1\"/>"
  "<Button Name=\"6\" Text=\"6\" OnClicked=\"key\" Slot.Row=\"1\" Slot.Column=\"2\"/>"
  "<Button Name=\"*\" Text=\"*\" OnClicked=\"key\" Slot.Row=\"1\" Slot.Column=\"3\"/>"
  "<Button Name=\"1\" Text=\"1\" OnClicked=\"key\" Slot.Row=\"2\" Slot.Column=\"0\"/>"
  "<Button Name=\"2\" Text=\"2\" OnClicked=\"key\" Slot.Row=\"2\" Slot.Column=\"1\"/>"
  "<Button Name=\"3\" Text=\"3\" OnClicked=\"key\" Slot.Row=\"2\" Slot.Column=\"2\"/>"
  "<Button Name=\"-\" Text=\"-\" OnClicked=\"key\" Slot.Row=\"2\" Slot.Column=\"3\"/>"
  "<Button Name=\"=\" Text=\"=\" Style=\"Primary\" OnClicked=\"key\" Slot.Row=\"2\" Slot.Column=\"4\" Slot.RowSpan=\"2\"/>"
  "<Button Name=\"0\" Text=\"0\" OnClicked=\"key\" Slot.Row=\"3\" Slot.Column=\"0\"/>"
  "<Button Name=\".\" Text=\".\" OnClicked=\"key\" Slot.Row=\"3\" Slot.Column=\"1\"/>"
  "<Button Name=\"+\" Text=\"+\" OnClicked=\"key\" Slot.Row=\"3\" Slot.Column=\"3\"/>"
  "</Grid></VBox></Window>"))

(local ops {"+" (fn [a b] (+ a b)) "-" (fn [a b] (- a b)) "*" (fn [a b] (* a b))
               "/" (fn [a b] (if (= b 0) (if (= a 0) "nan" "inf") (/ a b)))})

(fn fmt [n]
  (let [s (string.format "%.12f" n)
        (t) (s:gsub "0+$" "")
        (u) (t:gsub "%.$" "")]
    u))

(fn Calc.new []
  (setmetatable {:display "0" :fresh true :dot false} Calc))

(fn Calc.digit [self d]
  (set self.display (if (or self.fresh (= self.display "0")) d (.. self.display d)))
  (set self.fresh false))

(fn Calc.point [self]
  (set self.display (if self.fresh "0." (if self.dot self.display (.. self.display "."))))
  (set self.dot true)
  (set self.fresh false))

(fn Calc.operate [self o]
  (when (and self.acc self.op (not self.fresh))
    (self:equals))
  (set self.acc (tonumber self.display))
  (set self.op o)
  (set self.fresh true)
  (set self.dot false))

(fn Calc.equals [self]
  (when (and self.acc self.op)
    (let [r ((. ops self.op) self.acc (tonumber self.display))]
      (set self.display (if (= (type r) "string") r (fmt r)))
      (set self.acc nil)
      (set self.op nil)
      (set self.fresh true)
      (set self.dot false))))

(fn Calc.clear [self]
  (set self.display "0")
  (set self.acc nil)
  (set self.op nil)
  (set self.fresh true)
  (set self.dot false))

(fn Calc.press [self key]
  (if (and (= (# key) 1) (>= key "0") (<= key "9")) (self:digit key)
      (= key ".") (self:point)
      (= key "=") (self:equals)
      (= key "AC") (self:clear)
      (self:operate key)))

(fn run []
  (local raven (require :raven))
  (local app (raven.init {:app-name "Zalc"}))
  (local window (app:window Calc.xml))
  (local display (window:find :display))
  (local calc (Calc.new))
  (app:on :key (fn [sender]
                 (calc:press sender.name)
                 (set display.text calc.display)))
  (window:show)
  (app:run))

(when (= (select "#" ...) 0)
  (run))

Calc
