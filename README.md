# purescript-react-basic-dom

[![CI](https://github.com/purescript-react/purescript-react-basic-dom/actions/workflows/ci.yml/badge.svg)](https://github.com/purescript-react/purescript-react-basic-dom/actions/workflows/ci.yml)
[![React Basic DOM on Pursuit](https://pursuit.purescript.org/packages/purescript-react-basic-dom/badge)](https://pursuit.purescript.org/packages/purescript-react-basic-dom)

DOM modules for [purescript-react-basic](https://github.com/purescript-react/purescript-react-basic). This package requires **React 19.2+** and **Spago 1.x**.

## Highlights

- **React 19 `react-dom` support:**
  - `React.Basic.DOM.Client`: `createRoot`, `createRootWithOptions`, `hydrateRoot`, `hydrateRootWithOptions` (including `formState` and error hooks), `renderRoot`, `unmountRoot`.
  - `React.Basic.DOM.Form`: React 19 `FormAction` (`formActionUrl`, `formAction`, `formActionAff`), `unsafeUseFormStatus`, and `requestFormReset`.
  - `React.Basic.DOM.Preload`: `prefetchDNS`, `preconnect`, `preload`, `preloadModule`, `preinit`, `preinitModule`.
  - `React.Basic.DOM.Server`: `renderToString`, `renderToStaticMarkup`, `renderToReadableStream`, `renderToPipeableStream`, plus React 19.2+ `resume` and `resumeToPipeableStream`.
  - `React.Basic.DOM.Static`: React 19 `prerender`, `prerenderToNodeStream`, plus React 19.2+ `resumeAndPrerender` and `resumeAndPrerenderToNodeStream`.
  - React 19 native ref-as-prop DOM wrappers (no `React.forwardRef`), `callbackRef` / `callbackRefWithCleanup`, and `createPortalWithKey`.
- **Modern HTML5, Events & Simplified DOM:**
  - `<search>`, `inert`, `popover`, `popoverTarget`, `popoverTargetAction`, `suppressHydrationWarning`, `precedence`, `fetchPriority`, `decoding`, `closedby`, HTML and SVG `*Capture` event handlers, and void elements in `React.Basic.DOM.Simplified.Generated`.
  - Pointer, Wheel, Toggle, Input, and `targetValueAsNumber` accessors in `React.Basic.DOM.Events`.
- **Modern PureScript toolchain:**
  - Spago 1.x (`spago.yaml` + PureScript Registry), ESM, and `pnpm` (no Bower, Pulp, or Dhall).

## Example

```purescript
import Prelude

import Data.Maybe (Maybe(..))
import Effect (Effect)
import Effect.Exception (throw)
import React.Basic.DOM (text)
import React.Basic.DOM.Client (createRoot, renderRoot)
import Web.DOM.NonElementParentNode (getElementById)
import Web.HTML (window)
import Web.HTML.HTMLDocument (toNonElementParentNode)
import Web.HTML.Window (document)

main :: Effect Unit
main = do
  doc <- document =<< window
  root <- getElementById "root" $ toNonElementParentNode doc
  case root of
    Nothing -> throw "Could not find container element"
    Just container -> do
      reactRoot <- createRoot container
      renderRoot reactRoot (text "Hello")
```

## Server action hydration

Only pass `formState` to `hydrateRootWithOptions` when the same state was used in
`renderToReadableStreamWithOptions` or `renderToPipeableStreamWithOptions`.
Obtain the opaque `FormState` via your server integration's FFI binding to React's
server action decoder. Omit it for ordinary hydration.

## Development

```bash
pnpm install
pnpm run build
pnpm run test
pnpm run docs
pnpm run codegen
```
