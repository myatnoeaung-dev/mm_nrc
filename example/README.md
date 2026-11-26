# mm_nrc showcase

An adaptive widget catalog for [mm_nrc](https://pub.dev/packages/mm_nrc).

- Live previews of every widget: form field, number input, township and
  type dropdowns, picker, display and card.
- Switch between automatic, Material and Cupertino rendering, or compare
  both side by side.
- Light and dark themes, English and Myanmar, seed color, corner radius,
  filled or outlined fields, density, and error, disabled and read-only
  states.
- Each demo shows its code with a copy button; the panel shows the theme
  setup code for the current settings.

The layout adapts from phones (drawers) to tablets and desktop (sidebar,
preview and controls side by side).

```sh
flutter run -d chrome   # or windows, macos, linux, an emulator or a device
```

## Screenshots

`screenshots/` renders the images in `../doc/screenshots/` used by the
package README and pub.dev:

```sh
flutter test screenshots --update-goldens
```

Latin text uses Roboto from the Flutter SDK. Myanmar text needs a Myanmar
font: set `MM_FONT` to a `.ttf` file, otherwise the Windows "Myanmar Text"
font is used. Code samples use `MONO_FONT` or Windows Consolas.
