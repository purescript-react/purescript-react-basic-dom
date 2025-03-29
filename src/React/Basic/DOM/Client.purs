module React.Basic.DOM.Client where

import Prelude
import React.Basic (JSX)
import Web.DOM (Element)
import Effect (Effect)
import Effect.Uncurried (EffectFn1, EffectFn2, runEffectFn1, runEffectFn2)

foreign import data ReactRoot :: Type

-- | Create a React root for the supplied container and return the root.
-- | The root can be used to render a React element into the DOM with `render.`
-- | Replaces `ReactDOM.render` when the `.render` method is called and enables Concurrent Mode.
createRoot :: Element -> Effect ReactRoot
createRoot = runEffectFn1 createRootFn
foreign import createRootFn :: EffectFn1 Element ReactRoot

-- | Same as `createRoot`, but is used to hydrate a container whose HTML contents were rendered by ReactDOMServer.
-- | React will attempt to attach event listeners to the existing markup.
hydrateRoot :: Element -> JSX -> Effect ReactRoot
hydrateRoot = runEffectFn2 hydrateRootFn

foreign import hydrateRootFn :: EffectFn2 Element JSX ReactRoot

-- | Render children in `ReactRoot`
renderRoot :: ReactRoot -> JSX -> Effect Unit
renderRoot = runEffectFn2 renderRootFn

foreign import renderRootFn :: EffectFn2 ReactRoot JSX Unit

-- | Unmount the react root
unmountRoot :: ReactRoot -> Effect Unit
unmountRoot = runEffectFn1 unmountRootFn

foreign import unmountRootFn :: EffectFn1 ReactRoot Unit
