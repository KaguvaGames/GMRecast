// Runs the self-test (scr_rc_demo_checks)
results = rc_run_checks();
passed = 0;
for (var _i = 0; _i < array_length(results); _i++) if (results[_i].pass) passed++;
scroll = 0;
