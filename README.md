# Shopping Mini App (Vendor A)

A self-contained Flutter package providing product browsing, a client-side
cart, checkout, and order history.

## How the Core App integrates it

This package exports exactly two things:

- `ShoppingHost` - the interface the Core App must implement.
- `ShoppingMiniApp.create({required ShoppingHost host})` - returns the Mini App
  widget.

The Core App implements `ShoppingHost`, provides an authenticated `Dio`, and
places `ShoppingMiniApp.create(...)` on its navigation stack. The Mini App
handles no login or token logic and is integrated without modifying this
package's code.

Delivery to the Core App is by Git tag: the Core App depends on this repo via a
`git:` dependency pinned to a release tag, for example `v1.0.0`.

## Standalone development

`example/` runs the Mini App with a `FakeShoppingHost`:

```bash
docker compose up -d
cd example
flutter run
```

## Tests

```bash
flutter test
```
