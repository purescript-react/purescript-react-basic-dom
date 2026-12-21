module React.Basic.DOM.Client
  ( ReactRoot
  , ErrorInfo
  , FormState
  , toFormState
  , CreateRootOptions
  , HydrateRootOptions
  , createRoot
  , createRootWithOptions
  , hydrateRoot
  , hydrateRootWithOptions
  , renderRoot
  , unmountRoot
  ) where

import Prelude

import Data.Function.Uncurried (Fn2, Fn3, runFn2, runFn3)
import Data.Nullable (Nullable)
import Effect (Effect)
import Effect.Exception (Error)
import Effect.Uncurried (EffectFn2)
import Prim.Row (class Union)
import React.Basic (JSX)
import Unsafe.Coerce (unsafeCoerce)
import Web.DOM (Element)

foreign import data ReactRoot :: Type

-- | Error info object passed by React 19 root error callbacks.
type ErrorInfo =
  { componentStack :: Nullable String
  }

-- | Opaque server action form state passed to `hydrateRootWithOptions` for
-- | progressive enhancement with React 19 Server Actions.
foreign import data FormState :: Type

-- | Wrap any JS-serializable server action state value as a `FormState`.
toFormState :: forall a. a -> FormState
toFormState = unsafeCoerce

-- | Options accepted by `ReactDOMClient.createRoot` in React 19.
type CreateRootOptions =
  ( identifierPrefix :: String
  , onUncaughtError :: EffectFn2 Error ErrorInfo Unit
  , onCaughtError :: EffectFn2 Error ErrorInfo Unit
  , onRecoverableError :: EffectFn2 Error ErrorInfo Unit
  , onDefaultTransitionIndicator :: Effect (Effect Unit)
  )

-- | Options accepted by `ReactDOMClient.hydrateRoot` in React 19.
type HydrateRootOptions =
  ( identifierPrefix :: String
  , formState :: FormState
  , onUncaughtError :: EffectFn2 Error ErrorInfo Unit
  , onCaughtError :: EffectFn2 Error ErrorInfo Unit
  , onRecoverableError :: EffectFn2 Error ErrorInfo Unit
  , onDefaultTransitionIndicator :: Effect (Effect Unit)
  )

-- | Create a React root for the supplied container and return the root.
-- | The root can be used to render a React element into the DOM with `renderRoot`.
foreign import createRoot :: Element -> Effect ReactRoot

-- | Like `createRoot`, accepting React 19 root options (`identifierPrefix`,
-- | `onUncaughtError`, `onCaughtError`, `onRecoverableError`,
-- | `onDefaultTransitionIndicator`).
createRootWithOptions
  :: forall opts opts_
   . Union opts opts_ CreateRootOptions
  => Element
  -> Record opts
  -> Effect ReactRoot
createRootWithOptions container opts = runFn2 createRootWithOptions_ container opts

foreign import createRootWithOptions_ :: forall opts. Fn2 Element (Record opts) (Effect ReactRoot)

-- | Same as `createRoot`, but is used to hydrate a container whose HTML contents
-- | were rendered by `React.Basic.DOM.Server`.
-- | React will attempt to attach event listeners to the existing markup.
foreign import hydrateRoot :: Element -> JSX -> Effect ReactRoot

-- | Like `hydrateRoot`, accepting React 19 root options (`identifierPrefix`,
-- | `formState`, `onUncaughtError`, `onCaughtError`, `onRecoverableError`,
-- | `onDefaultTransitionIndicator`).
hydrateRootWithOptions
  :: forall opts opts_
   . Union opts opts_ HydrateRootOptions
  => Element
  -> JSX
  -> Record opts
  -> Effect ReactRoot
hydrateRootWithOptions container initialChildren opts =
  runFn3 hydrateRootWithOptions_ container initialChildren opts

foreign import hydrateRootWithOptions_
  :: forall opts. Fn3 Element JSX (Record opts) (Effect ReactRoot)

-- | Render children in `ReactRoot`.
foreign import renderRoot :: ReactRoot -> JSX -> Effect Unit

-- | Unmount the react root.
foreign import unmountRoot :: ReactRoot -> Effect Unit
