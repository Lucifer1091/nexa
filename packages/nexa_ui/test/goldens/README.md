# Golden tests

Screenshot tests for the main nexa_ui components. Each scene is rendered
three times, in the light theme, the dark theme and right-to-left (light),
with the default `blue` scheme, the real Geist font and the real icon fonts
(Lucide, Material Icons, Cupertino Icons). The baselines are the PNGs in
`baselines/`, named `<scene>.<light|dark|rtl>.png`.

| File | Scenes |
| --- | --- |
| `forms_golden_test.dart` | buttons, input, checkbox_radio_switch, select_closed, slider, rating_stepper |
| `display_golden_test.dart` | tags_badges_avatars, progress, table, tree, calendar, cell_group, result_empty, skeleton |
| `feedback_navigation_golden_test.dart` | alert_dialog, toast, notice_bar, tabs, steps, pagination |

`golden_helpers.dart` holds the shared setup: `goldenGroup` and
`goldenScene`, the app shell and the tolerant comparator.

## Running

```sh
cd packages/nexa_ui
flutter test --tags golden          # only the goldens
flutter test                        # everything, goldens included
```

## Updating the baselines (macOS only)

After an intended visual change, regenerate the baselines on a Mac and look
at the changed PNGs before committing them:

```sh
cd packages/nexa_ui
flutter test --update-goldens --tags golden
```

Add a scene with `goldenScene` in one of the files above (or a new
`*_golden_test.dart` whose `main` wraps its scenes in `goldenGroup`), then
run the same command to create its baselines.

## Why they skip on Linux and Windows

Text and antialiasing are rasterized differently on each operating system,
so baselines rendered on macOS never match pixel for pixel elsewhere. The
golden groups are skipped (with a reason) when the tests do not run on
macOS, so the Ubuntu CI jobs and Linux or Windows machines still pass
`flutter test`. CI compares them in the `goldens` job of
`.github/workflows/quality.yml`, on `macos-latest`.

Even on macOS a comparison passes when at most 0.5% of the pixels differ, so
small antialiasing changes between macOS versions don't fail it. When one
does fail, the masked and isolated diff images are written to `failures/`
(ignored by git); CI uploads that folder as the `golden-failures` artifact.
