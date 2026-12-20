local h = require("tests.harness")

require("tests.compat_test")(h)
require("tests.values_test")(h)
require("tests.generated_test")(h)
require("tests.runtime_test")(h)
require("tests.app_test")(h)
require("tests.widget_test")(h)
require("tests.window_test")(h)
require("tests.text_controls_test")(h)
require("tests.value_controls_test")(h)
require("tests.lifecycle_test")(h)

h.finish()
