# Changelog

## v8.0.0

### Breaking Changes

- **React 19.2 or later required (`react` / `react-dom` `^19.2.0`).**
- Removed legacy React 18/pre-18 APIs deleted in React 19 from `React.Basic.DOM`:
  - `render`, `render'`, `hydrate`, `hydrate'`, and `unmount` (use `React.Basic.DOM.Client` instead).
- Restricted `formAction` to `<button>` and `<input>`. Changed `action` (on `<form>`) and `formAction` (on `<button>` / `<input>`) from `String` to `FormAction` (use `formActionUrl` for URL strings, `formAction` for `Effect` actions, or `formActionAff` for async `Aff` actions).
- Changed `unselectable` prop type from `Boolean` to `String` (`"on" | "off"`) to match React's DOM expectations.
- Moved `menuitem` into void elements (removed `menuitem_` and `children` from `Props_menuitem`, matching React 19).
- Changed `React.Basic.DOM.Events` event control helpers out of pure `EventFn` (which allowed optimizing backends such as `purs-backend-es` to dead-code-eliminate `preventDefault` / `stopPropagation` whenever the callback ignored its argument):
  - `preventDefault` and `stopPropagation` are now `EventHandler` builders (`EventFn SyntheticEvent a -> (a -> Effect Unit) -> EventHandler`), matching `capture`, with `preventDefault_` and `stopPropagation_` (`Effect Unit -> EventHandler`) matching `capture_`.
    - Replace `handler preventDefault \_ -> eff` with `preventDefault_ eff` (and `handler (preventDefault >>> fn) cb` with `preventDefault fn cb`).
    - Replace `handler stopPropagation \_ -> eff` with `stopPropagation_ eff` (and `handler (stopPropagation >>> fn) cb` with `stopPropagation fn cb`).
    - Replace `handler (preventDefault >>> stopPropagation) \_ -> eff` with `capture_ eff`.
  - `isDefaultPrevented` and `isPropagationStopped` are now `SyntheticEvent -> Effect Boolean` (alongside `preventDefaultEffect` and `stopPropagationEffect :: SyntheticEvent -> Effect Unit` for conditional use inside `Effect`).
- Migrated build tooling from Bower / Pulp / Spago 0.20 (`.dhall`) to Spago 1.x (`spago.yaml` + PureScript Registry) and `pnpm`.

### Added

- **`React.Basic.DOM.Form`** (re-exported from `React.Basic.DOM`):
  - `FormAction`, `formActionUrl`, `formAction`, `formActionAff`
  - `FormState`, `FormStatus`, `unsafeUseFormStatus`
  - `requestFormReset`
- **`React.Basic.DOM.Preload`** (re-exported from `React.Basic.DOM`):
  - `prefetchDNS`, `preconnect`, `preconnectWithOptions`, `preload`, `preloadModule`, `preloadModuleWithOptions`, `preinit`, `preinitModule`, `preinitModuleWithOptions`
- **`React.Basic.DOM.Client`**:
  - `createRootWithOptions`, `hydrateRootWithOptions`, `ErrorInfo`, opaque `FormState`
  - Support for `identifierPrefix`, `formState`, `onUncaughtError`, `onCaughtError`, and `onRecoverableError`
- **`React.Basic.DOM.Server`**:
  - `renderToStringWithOptions`, `renderToStaticMarkupWithOptions`
  - Streaming SSR with optional `formState`: `renderToReadableStream`, `renderToReadableStreamWithOptions`, `renderToPipeableStream`, `renderToPipeableStreamWithOptions`, `pipe`, `abort`, `AbortSignal`
  - React 19.2+ Partial Pre-rendering / Resumable SSR: `PostponedState`, `resume`, `resumeWithOptions`, `resumeToPipeableStream`, `resumeToPipeableStreamWithOptions`
- **`React.Basic.DOM.Static`**:
  - `prerender`, `prerenderWithOptions`, `prerenderToNodeStream`, `prerenderToNodeStreamWithOptions`
  - React 19.2+ Partial Pre-rendering: `postponed` result field, `resumeAndPrerender`, `resumeAndPrerenderWithOptions`, `resumeAndPrerenderToNodeStream`, `resumeAndPrerenderToNodeStreamWithOptions`
- **`React.Basic.DOM` / `React.Basic.DOM.Internal`**:
  - `createPortalWithKey`
  - `callbackRef` and `callbackRefWithCleanup` (React 19 ref cleanup functions)
- **`React.Basic.DOM.Events`**:
  - `Effect`-based `preventDefault_`, `stopPropagation_`, `preventDefaultEffect`, and `stopPropagationEffect`
  - `targetValueAsNumber`, `pageX`, `pageY`, `movementX`, `movementY`
  - `PointerEvent` accessors (`pointerId`, `pointerType`, `pressure`, `tangentialPressure`, `tiltX`, `tiltY`, `twist`, `width`, `height`, `isPrimary`)
  - `WheelEvent` accessors (`deltaX`, `deltaY`, `deltaZ`, `deltaMode`)
  - `InputEvent` / `ToggleEvent` accessors (`inputType`, `oldState`, `newState`)
- **Generated HTML & Simplified DOM:**
  - Added void elements (`input`, `img`, `br`, `hr`, etc.) to `React.Basic.DOM.Simplified.Generated`.
  - Added `<search>`, `suppressHydrationWarning`, `inert`, `popover`, `popoverTarget`, `popoverTargetAction`, `enterKeyHint`, `precedence`, `fetchPriority`, `decoding`, `blocking`, `closedby`, `name` on `<details>`, `disabled` on `<menuitem>`, missing `form*` props on `button`/`input`, and `*Capture` event handlers for HTML and SVG.

### Changed & Fixed

- Replaced `React.forwardRef` in `unsafeCreateDOMComponent_` with React 19 native ref-as-prop function components and a fast path when `_data`/`_aria` are absent.
- Modernized `React.Basic.DOM.Components.Ref` and `React.Basic.DOM.Components.GlobalEvents` from ES5 class components to React 19 function components.
- Fixed `Client.unmountRoot` calling `root.unmount(root)` instead of `root.unmount()`.
- Fixed `Simplified.Generated` using reserved symbol names (`data'`) instead of element tag names (`data`).
- Rewrote `Events.capture` and `Events.capture_` to run `preventDefault` and `stopPropagation` directly in `Effect` (removing all `unsafePerformEffect` from `React.Basic.DOM.Events`) so optimizing backends (`purs-backend-es`) cannot dead-code-eliminate them.
- Deduplicated generated HTML & SVG element prop rows and updated `svg-element-attributes` to `2.2.0`.
