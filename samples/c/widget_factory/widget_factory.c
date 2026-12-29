/*
 * Direct C baseline for the Raven widget-factory benchmark.
 *
 * It uses the same ui.xml and the same scenario sequence as the Nim, LuaJIT,
 * OCaml and F# samples, but calls Raven's C API directly: there is no binding
 * layer between this program and the library.
 *
 *   scripts/samples.sh c widget_factory
 *   ./widget_factory --test
 *   ./widget_factory --bench
 */

#define _POSIX_C_SOURCE 200809L

#include <raven/raven_controls.h>
#include <raven/raven_core.h>
#include <raven/raven_dialogs.h>
#include <raven/raven_layout.h>
#include <raven/raven_style.h>
#include <raven/raven_text_editor.h>
#include <raven/raven_widget.h>
#include <raven/raven_window.h>
#include <raven/raven_xml.h>

#include <inttypes.h>
#include <math.h>
#include <stdint.h>
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <time.h>

#if defined(_WIN32)
#include <windows.h>
#endif

#define FRAME_COUNT 500
#define SMALL_FRAME_COUNT 200
#define APPEND_COUNT 10000

static Rid window = R_INVALID_ID;
static Rid page1_status = R_INVALID_ID;
static Rid page1_people = R_INVALID_ID;
static Rid page3_slider_a = R_INVALID_ID;
static Rid progress = R_INVALID_ID;
static Rid progress_status = R_INVALID_ID;
static Rid toast = R_INVALID_ID;

static double progress_value = 0.25;
static size_t bench_action_len = 0;

static double now_ms(void) {
#if defined(_WIN32)
	static LARGE_INTEGER frequency;
	static int initialized = 0;
	LARGE_INTEGER counter;
	if (!initialized) {
		QueryPerformanceFrequency(&frequency);
		initialized = 1;
	}
	QueryPerformanceCounter(&counter);
	return (double)counter.QuadPart * 1000.0 / (double)frequency.QuadPart;
#else
	struct timespec ts;
	clock_gettime(CLOCK_MONOTONIC, &ts);
	return (double)ts.tv_sec * 1000.0 + (double)ts.tv_nsec / 1e6;
#endif
}

static void format_bench(char* out, int value) {
	static const char prefix[] = "bench ";
	unsigned int v = (unsigned int)value;
	char digits[16];
	int count = 0;
	char* p = out;
	memcpy(p, prefix, sizeof(prefix) - 1);
	p += sizeof(prefix) - 1;
	if (v == 0) digits[count++] = '0';
	while (v > 0) {
		digits[count++] = (char)('0' + (v % 10));
		v /= 10;
	}
	while (count > 0) *p++ = digits[--count];
	*p = '\0';
}

static int compare_double(const void* a, const void* b) {
	double x = *(const double*)a;
	double y = *(const double*)b;
	return (x > y) - (x < y);
}

static double percentile(const double* values, size_t count, double p) {
	double sorted[FRAME_COUNT];
	if (count == 0) return 0.0;
	if (count > FRAME_COUNT) count = FRAME_COUNT;
	memcpy(sorted, values, count * sizeof(double));
	qsort(sorted, count, sizeof(double), compare_double);
	long index = (long)ceil(p / 100.0 * (double)count) - 1;
	if (index < 0) index = 0;
	if (index >= (long)count) index = (long)count - 1;
	return sorted[index];
}

static double max_value(const double* values, size_t count) {
	double result = 0.0;
	size_t i;
	for (i = 0; i < count; i++) {
		if (values[i] > result) result = values[i];
	}
	return result;
}

static void bench_action(Rid sender, const char* action, void* user_data) {
	(void)sender;
	(void)user_data;
	if (action != NULL) bench_action_len += strlen(action);
}

static void progress_action(Rid sender, const char* action, void* user_data) {
	char percent[32];
	(void)sender;
	(void)user_data;
	if (action == NULL || strcmp(action, "progress.advance") != 0) return;

	progress_value += 0.1;
	if (progress_value > 1.0) progress_value = 0.0;
	if (progress != R_INVALID_ID) Rprogress_bar_set_value(progress, (float)progress_value);
	snprintf(percent, sizeof(percent), "%.0f%%", progress_value * 100.0);
	if (progress_status != R_INVALID_ID) Rlabel_set_text(progress_status, percent);
	if (toast != R_INVALID_ID) Rtoast_show(toast, percent, 2.0);
}

static void quit_action(Rid sender, const char* action, void* user_data) {
	(void)sender;
	(void)action;
	(void)user_data;
	Rquit(0);
}

static void activate_containing_tab(Rid widget) {
	Rid child = widget;
	Rid parent = Rwidget_get_parent(child);
	while (parent != R_INVALID_ID) {
		if (Rwidget_get_type(parent) == R_WIDGET_TAB_VIEW) {
			int count = Rtab_view_get_tab_count(parent);
			int i;
			for (i = 0; i < count; i++) {
				if (Rtab_view_get_tab(parent, i) == child) {
					Rtab_view_set_active(parent, i);
					return;
				}
			}
		}
		child = parent;
		parent = Rwidget_get_parent(child);
	}
}

static int require_widget(const char* name, Rid* out) {
	Rid widget = Rwidget_find(window, name);
	if (widget == R_INVALID_ID) {
		fprintf(stderr, "ui.xml has no widget named %s\n", name);
		return 0;
	}
	*out = widget;
	return 1;
}

static int setup(double* window_created_ms) {
	Rid text_editor = R_INVALID_ID;

	Rtheme_set_dark(1);
	Rtheme_set_metric(R_METRIC_FONT_SIZE, 18.0f);
	Rtheme_set_metric(R_METRIC_ROW_HEIGHT, 30.0f);
	Rtheme_set_metric(R_METRIC_CONTROL_HEIGHT, 34.0f);
	Rtheme_set_metric(R_METRIC_CHECK_SIZE, 18.0f);
	Rtheme_set_metric(R_METRIC_PADDING_X, 12.0f);
	Rtheme_set_metric(R_METRIC_PADDING_Y, 8.0f);

	{
		size_t xml_size = 0;
		char* xml = Rfile_read("ui.xml", &xml_size);
		if (xml == NULL) {
			fprintf(stderr, "cannot read ui.xml\n");
			return 0;
		}
		window = Rwindow_create_from_xml(xml, xml_size);
		Rmemory_free(xml);
	}
	if (window == R_INVALID_ID) {
		fprintf(stderr, "cannot create window from ui.xml\n");
		return 0;
	}
	*window_created_ms = now_ms();

	if (!require_widget("page1.status", &page1_status) ||
	    !require_widget("page1.people", &page1_people) ||
	    !require_widget("page3.slider.a", &page3_slider_a) ||
	    !require_widget("progress", &progress) ||
	    !require_widget("progress.status", &progress_status) ||
	    !require_widget("toast", &toast) ||
	    !require_widget("page2.text", &text_editor)) {
		return 0;
	}

	Rprogress_bar_set_value(progress, (float)progress_value);
	Raction_bind("bench.action", bench_action, NULL);
	Raction_bind("progress.advance", progress_action, NULL);
	Raction_bind("quit", quit_action, NULL);
	return 1;
}

static int run_test(void) {
	Rdraw_frame();
	Raction_fire("progress.advance", R_INVALID_ID);
	{
		const char* status = Rlabel_get_text(progress_status);
		if (progress_status == R_INVALID_ID || status == NULL || strcmp(status, "35%") != 0) {
			fprintf(stderr, "progress action did not run (status: %s)\n",
			        status == NULL ? "(null)" : status);
			return 1;
		}
	}

	bench_action_len = 0;
	Raction_fire("bench.action", R_INVALID_ID);
	if (bench_action_len != strlen("bench.action")) {
		fprintf(stderr, "bench action length %zu, expected %zu\n",
		        bench_action_len, strlen("bench.action"));
		return 1;
	}

	puts("widget factory: ok");
	return 0;
}

static int run_bench(double t0, double t_init, double t_window) {
	const char* variant = getenv("BENCH_VARIANT");
	const char* token = "token ";
	double ready_ms, xml_load_ms;
	double gc_alloc_bytes = 0.0;
	double text_set_ms, text_get_ms, text_roundtrip_ms;
	double text_large_set_ms, text_large_get_ms;
	double slider_ms, find_ms, table_read_ms, table_populate_ms;
	double label_times[SMALL_FRAME_COUNT];
	double editor_times[SMALL_FRAME_COUNT];
	double editor_50k_times[SMALL_FRAME_COUNT];
	double frame_times[FRAME_COUNT];
	double layout_times[FRAME_COUNT];
	double paint_times[FRAME_COUNT];
	double render_times[FRAME_COUNT];
	double frame_ms, widget_lifecycle_ms, callback_action_ms, callback_storm_ms;
	double editor_append_ms = 0.0, editor_append_50k_ms = 0.0;
	double t;
	size_t text_len = 0, large_len = 0, table_len = 0, action_len;
	int find_ok = 0;
	int rows, editor_append_len = 0, editor_frame_len = 0;
	int editor_append_50k_len = 0, editor_frame_50k_len = 0;
	int editor_created = 0;
	int widget_lifecycle_count = 0;
	int i;
	RFrameStats frame_stats;
	RMemoryStats mem_start, mem_end;
	char large_texts[16][4097];
	char buffer[4096 + 64];
	char preload[51201];
	Rid text_editor;

	(void)gc_alloc_bytes; /* C has no managed runtime. */

	if (variant == NULL || variant[0] == '\0') variant = "direct";

	/* The first frame is outside the measured scenarios. */
	Rdraw_frame();
	ready_ms = now_ms() - t0;
	xml_load_ms = t_window - t_init;
	Rwindow_set_continuous_redraw(window, R_TRUE);

	Rmemory_get_stats(&mem_start);
	text_editor = Rwidget_find(window, "page2.text");
	editor_created = text_editor != R_INVALID_ID;

	/* text set only */
	t = now_ms();
	for (i = 0; i < 100000; i++) {
		format_bench(buffer, i);
		Rlabel_set_text(page1_status, buffer);
	}
	text_set_ms = now_ms() - t;

	/* text get only */
	t = now_ms();
	for (i = 0; i < 100000; i++) {
		const char* value = Rlabel_get_text(page1_status);
		if (value != NULL) text_len += strlen(value);
	}
	text_get_ms = now_ms() - t;

	/* text roundtrip */
	t = now_ms();
	for (i = 0; i < 100000; i++) {
		const char* value;
		format_bench(buffer, i);
		Rlabel_set_text(page1_status, buffer);
		value = Rlabel_get_text(page1_status);
		if (value != NULL) text_len += strlen(value);
	}
	text_roundtrip_ms = now_ms() - t;

	/* large text: 16 different 4 KiB payloads */
	for (i = 0; i < 16; i++) {
		memset(large_texts[i], 'a' + i, 4096);
		large_texts[i][4096] = '\0';
	}
	t = now_ms();
	for (i = 0; i < 10000; i++) {
		Rlabel_set_text(page1_status, large_texts[i % 16]);
	}
	text_large_set_ms = now_ms() - t;

	t = now_ms();
	for (i = 0; i < 10000; i++) {
		const char* value = Rlabel_get_text(page1_status);
		if (value != NULL) large_len += strlen(value);
	}
	text_large_get_ms = now_ms() - t;

	/* slider roundtrip */
	t = now_ms();
	for (i = 0; i < 100000; i++) {
		Rslider_set_value(page3_slider_a, (float)(i % 100) / 100.0f);
		(void)Rslider_get_value(page3_slider_a);
	}
	slider_ms = now_ms() - t;

	/* widget lookup by name */
	t = now_ms();
	for (i = 0; i < 100000; i++) {
		if (Rwidget_find(window, "page1.status") != R_INVALID_ID) find_ok++;
	}
	find_ms = now_ms() - t;

	/* table read */
	rows = Rtable_get_row_count(page1_people);
	t = now_ms();
	for (i = 0; i < 10000; i++) {
		if (rows > 0) {
			const char* cell = Rtable_get_cell(page1_people, i % rows, 0);
			if (cell != NULL) table_len += strlen(cell);
		}
	}
	table_read_ms = now_ms() - t;

	/* table populate */
	t = now_ms();
	for (i = 0; i < 5000; i++) {
		sprintf(buffer, "%d|bench|row|%d", i, i);
		(void)Rtable_add_row(page1_people, buffer);
	}
	table_populate_ms = now_ms() - t;

	/* label update to completed frame */
	for (i = 0; i < SMALL_FRAME_COUNT; i++) {
		sprintf(buffer, "frame %d", i);
		t = now_ms();
		Rlabel_set_text(page1_status, buffer);
		Rdraw_frame();
		label_times[i] = now_ms() - t;
	}

	/* frame render, with per-frame wall time and Raven frame stats */
	memset(&frame_stats, 0, sizeof(frame_stats));
	t = now_ms();
	for (i = 0; i < FRAME_COUNT; i++) {
		double start = now_ms();
		Rdraw_frame();
		frame_times[i] = now_ms() - start;
		Rwindow_get_frame_stats(window, &frame_stats);
		layout_times[i] = frame_stats.layout_ms;
		paint_times[i] = frame_stats.paint_ms;
		render_times[i] = frame_stats.render_ms;
	}
	frame_ms = now_ms() - t;

	/* widget lifecycle */
	t = now_ms();
	for (i = 0; i < 10000; i++) {
		Rid widget = Rwidget_create(R_WIDGET_LABEL);
		if (widget != R_INVALID_ID) {
			Rwidget_destroy(widget);
			widget_lifecycle_count++;
		}
	}
	widget_lifecycle_ms = now_ms() - t;

	/* editor append and append-to-frame scenarios */
	if (editor_created) {
		Raction_unbind("page2.text");
		activate_containing_tab(text_editor);
		Rdraw_frame();

		Rtext_editor_set_text(text_editor, "");
		Rdraw_frame();
		t = now_ms();
		for (i = 0; i < APPEND_COUNT; i++) Rtext_editor_insert_text(text_editor, token);
		editor_append_ms = now_ms() - t;
		editor_append_len = Rtext_editor_get_length(text_editor);

		Rtext_editor_set_text(text_editor, "");
		Rdraw_frame();
		for (i = 0; i < SMALL_FRAME_COUNT; i++) {
			t = now_ms();
			Rtext_editor_insert_text(text_editor, token);
			Rdraw_frame();
			editor_times[i] = now_ms() - t;
		}
		editor_frame_len = Rtext_editor_get_length(text_editor);

		memset(preload, 'y', sizeof(preload) - 1);
		preload[sizeof(preload) - 1] = '\0';
		Rtext_editor_set_text(text_editor, preload);
		Rdraw_frame();
		t = now_ms();
		for (i = 0; i < APPEND_COUNT; i++) Rtext_editor_insert_text(text_editor, token);
		editor_append_50k_ms = now_ms() - t;
		editor_append_50k_len = Rtext_editor_get_length(text_editor);

		Rtext_editor_set_text(text_editor, preload);
		Rdraw_frame();
		for (i = 0; i < SMALL_FRAME_COUNT; i++) {
			t = now_ms();
			Rtext_editor_insert_text(text_editor, token);
			Rdraw_frame();
			editor_50k_times[i] = now_ms() - t;
		}
		editor_frame_50k_len = Rtext_editor_get_length(text_editor);
	}

	/* callback action with a realistic consumer */
	bench_action_len = 0;
	t = now_ms();
	for (i = 0; i < 5000; i++) Raction_fire("bench.action", R_INVALID_ID);
	callback_action_ms = now_ms() - t;
	action_len = bench_action_len;

	/* callback storm with the real progress handler */
	t = now_ms();
	for (i = 0; i < 5000; i++) Raction_fire("progress.advance", R_INVALID_ID);
	callback_storm_ms = now_ms() - t;

	Rmemory_get_stats(&mem_end);

	printf("bench: {\"impl\":\"c\",\"variant\":\"%s\",\"startup_ms\":%.3f,\"xml_load_ms\":%.3f,"
	       "\"text_len\":%zu,\"text_set_ms\":%.3f,\"text_get_ms\":%.3f,\"text_roundtrip_ms\":%.3f,"
	       "\"large_len\":%zu,\"text_large_set_ms\":%.3f,\"text_large_get_ms\":%.3f,"
	       "\"slider_roundtrip_ms\":%.3f,\"find_ok\":%d,\"widget_find_ms\":%.3f,"
	       "\"table_len\":%zu,\"table_read_ms\":%.3f,\"table_populate_ms\":%.3f,"
	       "\"frame_render_ms\":%.3f,\"frame_p50_ms\":%.6f,\"frame_p95_ms\":%.6f,"
	       "\"frame_p99_ms\":%.6f,\"frame_max_ms\":%.6f,\"frame_layout_p95_ms\":%.6f,"
	       "\"frame_paint_p95_ms\":%.6f,\"frame_render_p95_ms\":%.6f,"
	       "\"frame_draw_calls\":%u,\"frame_widgets\":%u,"
	       "\"label_frame_p50_ms\":%.6f,\"label_frame_p95_ms\":%.6f,\"label_frame_p99_ms\":%.6f,"
	       "\"editor_append_ms\":%.3f,\"editor_append_len\":%d,"
	       "\"editor_frame_p50_ms\":%.6f,\"editor_frame_p95_ms\":%.6f,\"editor_frame_p99_ms\":%.6f,"
	       "\"editor_frame_len\":%d,\"editor_append_50k_ms\":%.3f,\"editor_append_50k_len\":%d,"
	       "\"editor_frame_50k_p50_ms\":%.6f,\"editor_frame_50k_p95_ms\":%.6f,"
	       "\"editor_frame_50k_p99_ms\":%.6f,\"editor_frame_50k_len\":%d,"
	       "\"widget_lifecycle_ms\":%.3f,\"widget_lifecycle_count\":%d,"
	       "\"callback_action_ms\":%.3f,\"action_len\":%zu,\"callback_storm_ms\":%.3f,"
	       "\"native_used_bytes\":%zu,\"native_peak_bytes\":%zu,"
	       "\"native_total_allocations\":%" PRIu64 ",\"gc_alloc_bytes\":0}\n",
	       variant, ready_ms, xml_load_ms,
	       text_len, text_set_ms, text_get_ms, text_roundtrip_ms,
	       large_len, text_large_set_ms, text_large_get_ms,
	       slider_ms, find_ok, find_ms,
	       table_len, table_read_ms, table_populate_ms,
	       frame_ms, percentile(frame_times, FRAME_COUNT, 50.0),
	       percentile(frame_times, FRAME_COUNT, 95.0),
	       percentile(frame_times, FRAME_COUNT, 99.0),
	       max_value(frame_times, FRAME_COUNT),
	       percentile(layout_times, FRAME_COUNT, 95.0),
	       percentile(paint_times, FRAME_COUNT, 95.0),
	       percentile(render_times, FRAME_COUNT, 95.0),
	       frame_stats.draw_call_count, frame_stats.widget_count,
	       percentile(label_times, SMALL_FRAME_COUNT, 50.0),
	       percentile(label_times, SMALL_FRAME_COUNT, 95.0),
	       percentile(label_times, SMALL_FRAME_COUNT, 99.0),
	       editor_append_ms, editor_append_len,
	       percentile(editor_times, SMALL_FRAME_COUNT, 50.0),
	       percentile(editor_times, SMALL_FRAME_COUNT, 95.0),
	       percentile(editor_times, SMALL_FRAME_COUNT, 99.0),
	       editor_frame_len, editor_append_50k_ms, editor_append_50k_len,
	       percentile(editor_50k_times, SMALL_FRAME_COUNT, 50.0),
	       percentile(editor_50k_times, SMALL_FRAME_COUNT, 95.0),
	       percentile(editor_50k_times, SMALL_FRAME_COUNT, 99.0),
	       editor_frame_50k_len, widget_lifecycle_ms, widget_lifecycle_count,
	       callback_action_ms, action_len, callback_storm_ms,
	       mem_end.used_bytes, mem_end.peak_bytes, mem_end.total_allocations);

	/* Silence "set but not used" on compilers that warn about it. */
	(void)mem_start;
	(void)editor_frame_len;
	(void)editor_frame_50k_len;

	return 0;
}

int main(int argc, char** argv) {
	int test = 0;
	int bench = 0;
	int exit_code = 0;
	RInitDesc desc;
	double t0, t_init, t_window;
	double window_created_ms = 0.0;
	int i;

	for (i = 1; i < argc; i++) {
		if (strcmp(argv[i], "--test") == 0) test = 1;
		if (strcmp(argv[i], "--bench") == 0) bench = 1;
	}

	t0 = now_ms();
	memset(&desc, 0, sizeof(desc));
	if (test || bench) {
		desc.backend = R_BACKEND_NULL;
		desc.headless = R_TRUE;
	} else {
		desc.backend = R_BACKEND_DEFAULT;
	}
	if (!Rinit_ex(&desc)) {
		fprintf(stderr, "cannot start Raven\n");
		return 1;
	}
	t_init = now_ms();

	if (!setup(&window_created_ms)) {
		Rshutdown();
		return 1;
	}

	t_window = window_created_ms;

	if (test) {
		exit_code = run_test();
	} else if (bench) {
		exit_code = run_bench(t0, t_init, t_window);
	} else {
		while (Rwait_frame(-1.0)) {}
	}

	Rshutdown();
	return exit_code;
}
