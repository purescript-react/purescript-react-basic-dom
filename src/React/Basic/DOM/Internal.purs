module React.Basic.DOM.Internal where

import Prelude
import Data.Nullable (Nullable)
import Effect (Effect)
import React.Basic (JSX, ReactComponent, Ref, element)
import React.Basic.Events (EventHandler)
import Unsafe.Coerce (unsafeCoerce)
import Web.DOM (Node)

-- | An abstract type representing records of CSS attributes.
foreign import data CSS :: Type

instance semigroupCSS :: Semigroup CSS where
  append a b = mergeStyles [ b, a ]

instance monoidCSS :: Monoid CSS where
  mempty = css {}

-- | Create a value of type `CSS` (which can be provided to the `style` property)
-- | from a plain record of CSS attributes.
-- |
-- | For example:
-- |
-- | ```
-- | div { style: css { padding: "5px" } } [ text "This text is padded." ]
-- | ```
css :: forall css. { | css } -> CSS
css = unsafeCoerce

-- | Merge styles from right to left. Uses `Object.assign`.
-- |
-- | For example:
-- |
-- | ```
-- | style: mergeStyles [ (css { padding: "5px" }), props.style ]
-- | ```
foreign import mergeStyles :: Array CSS -> CSS

-- | Create a callback ref from an `Effect` callback.
-- | Compatible with React 19 `ref` props on DOM elements.
callbackRef :: (Nullable Node -> Effect Unit) -> Ref (Nullable Node)
callbackRef = callbackRef_

foreign import callbackRef_ :: (Nullable Node -> Effect Unit) -> Ref (Nullable Node)

-- | Create a React 19 callback ref that returns a cleanup `Effect` run when
-- | the element unmounts or the ref changes.
callbackRefWithCleanup :: (Nullable Node -> Effect (Effect Unit)) -> Ref (Nullable Node)
callbackRefWithCleanup = callbackRefWithCleanup_

foreign import callbackRefWithCleanup_ :: (Nullable Node -> Effect (Effect Unit)) -> Ref (Nullable Node)

-- Standard props shared by all SVG elements.
-- The string props are from MDN, and the
-- event handlers are the same as in SharedProps
-- (the same events should work for SVG elements)
type SharedSVGProps specific
  = ( id :: String
    , className :: String
    , style :: CSS
    , tabIndex :: String
    , lang :: String
    , xlinkActuate :: String
    , xlinkArcrole :: String
    , xlinkHref :: String
    , xlinkRole :: String
    , xlinkShow :: String
    , xlinkTitle :: String
    , xlinkType :: String
    , xmlBase :: String
    , xmlLang :: String
    , xmlSpace :: String
    , xmlns :: String
    , xmlnsXlink :: String
    , onBlur :: EventHandler
    , onClick :: EventHandler
    , onFocus :: EventHandler
    , onMouseDown :: EventHandler
    , onMouseEnter :: EventHandler
    , onMouseLeave :: EventHandler
    , onMouseMove :: EventHandler
    , onMouseOut :: EventHandler
    , onMouseOver :: EventHandler
    , onMouseUp :: EventHandler
    | specific
    )

unsafeCreateDOMComponent :: forall props. String -> Effect (ReactComponent { | props })
unsafeCreateDOMComponent = unsafeCreateDOMComponent_ element

foreign import unsafeCreateDOMComponent_ ::
  forall props.
  (ReactComponent props -> props -> JSX) ->
  String ->
  Effect (ReactComponent props)
