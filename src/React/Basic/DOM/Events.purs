-- | This module defines safe DOM event function and property accessors.
module React.Basic.DOM.Events
  ( capture
  , capture_
  , preventDefault
  , preventDefault_
  , stopPropagation
  , stopPropagation_
  , preventDefaultEffect
  , stopPropagationEffect
  , isDefaultPrevented
  , isPropagationStopped
  , bubbles
  , cancelable
  , compositionData
  , eventPhase
  , eventPhaseNone
  , eventPhaseCapturing
  , eventPhaseAtTarget
  , eventPhaseBubbling
  , isTrusted
  , nativeEvent
  , target
  , currentTarget
  , relatedTarget
  , targetChecked
  , targetValue
  , targetValueAsNumber
  , targetFiles
  , timeStamp
  , type_
  , key
  , code
  , char
  , location
  , repeat
  , locale
  , ctrlKey
  , shiftKey
  , altKey
  , metaKey
  , detail
  , screenX
  , screenY
  , clientX
  , clientY
  , pageX
  , pageY
  , movementX
  , movementY
  , button
  , buttons
  , pointerId
  , pointerType
  , pressure
  , tangentialPressure
  , tiltX
  , tiltY
  , twist
  , width
  , height
  , isPrimary
  , deltaX
  , deltaY
  , deltaZ
  , deltaMode
  , inputType
  , oldState
  , newState
  , dataTransfer
  , clipboardData
  ) where

import Prelude
import Data.Maybe (Maybe(..))
import Data.Nullable (toMaybe)
import Effect (Effect)
import Effect.Uncurried (EffectFn1, mkEffectFn1, runEffectFn1)
import React.Basic.Events (EventFn, EventHandler, SyntheticEvent, handler, unsafeEventFn)
import Unsafe.Coerce (unsafeCoerce)
import Web.Event.Internal.Types (Event, EventTarget)
import Web.File.FileList (FileList)
import Web.HTML.Event.DataTransfer (DataTransfer)

-- | Create an `EventHandler` that calls `preventDefault` and `stopPropagation`
-- | in `Effect` before running the given `EventFn` and callback.
-- |
-- | Because the side effects run in `Effect` rather than inside a pure `EventFn`,
-- | they cannot be dead-code-eliminated by optimizing backends such as
-- | `purs-backend-es` even if the callback ignores its argument.
-- |
-- | __*See also:* `capture_`, `preventDefault`, `stopPropagation`, `React.Basic.Events`__
capture :: forall a. EventFn SyntheticEvent a -> (a -> Effect Unit) -> EventHandler
capture eventFn cb =
  let
    cb' = handler eventFn cb
  in
    mkEffectFn1 \e -> do
      runEffectFn1 preventDefaultImpl e
      runEffectFn1 stopPropagationImpl e
      runEffectFn1 cb' e

-- | Like `capture`, for actions which don't need to extract information from the Event.
-- |
-- | __*See also:* `capture`, `preventDefault_`, `stopPropagation_`__
capture_ :: Effect Unit -> EventHandler
capture_ cb = mkEffectFn1 \e -> do
  runEffectFn1 preventDefaultImpl e
  runEffectFn1 stopPropagationImpl e
  cb

-- | Create an `EventHandler` that calls `preventDefault` in `Effect` before
-- | running the given `EventFn` and callback.
-- |
-- | Safe under optimizing backends such as `purs-backend-es` even when the
-- | callback ignores its argument.
-- |
-- | __*See also:* `preventDefault_`, `preventDefaultEffect`, `capture`__
preventDefault :: forall a. EventFn SyntheticEvent a -> (a -> Effect Unit) -> EventHandler
preventDefault eventFn cb =
  let
    cb' = handler eventFn cb
  in
    mkEffectFn1 \e -> do
      runEffectFn1 preventDefaultImpl e
      runEffectFn1 cb' e

-- | Like `preventDefault`, for actions which don't need to extract information
-- | from the Event.
-- |
-- | ```purs
-- | R.form { onSubmit: preventDefault_ submitForm, children: ... }
-- | ```
-- |
-- | __*See also:* `preventDefault`, `preventDefaultEffect`, `capture_`__
preventDefault_ :: Effect Unit -> EventHandler
preventDefault_ cb = mkEffectFn1 \e -> do
  runEffectFn1 preventDefaultImpl e
  cb

-- | Create an `EventHandler` that calls `stopPropagation` in `Effect` before
-- | running the given `EventFn` and callback.
-- |
-- | Safe under optimizing backends such as `purs-backend-es` even when the
-- | callback ignores its argument.
-- |
-- | __*See also:* `stopPropagation_`, `stopPropagationEffect`, `capture`__
stopPropagation :: forall a. EventFn SyntheticEvent a -> (a -> Effect Unit) -> EventHandler
stopPropagation eventFn cb =
  let
    cb' = handler eventFn cb
  in
    mkEffectFn1 \e -> do
      runEffectFn1 stopPropagationImpl e
      runEffectFn1 cb' e

-- | Like `stopPropagation`, for actions which don't need to extract information
-- | from the Event.
-- |
-- | __*See also:* `stopPropagation`, `stopPropagationEffect`, `capture_`__
stopPropagation_ :: Effect Unit -> EventHandler
stopPropagation_ cb = mkEffectFn1 \e -> do
  runEffectFn1 stopPropagationImpl e
  cb

-- | Call `e.preventDefault()` on a `SyntheticEvent` in `Effect`.
-- | Useful for conditional `preventDefault` inside an `EventHandler` callback
-- | (for example, handling specific keys in `onKeyDown`).
preventDefaultEffect :: SyntheticEvent -> Effect Unit
preventDefaultEffect e = runEffectFn1 preventDefaultImpl e

-- | Call `e.stopPropagation()` on a `SyntheticEvent` in `Effect`.
-- | Useful for conditional `stopPropagation` inside an `EventHandler` callback.
stopPropagationEffect :: SyntheticEvent -> Effect Unit
stopPropagationEffect e = runEffectFn1 stopPropagationImpl e

-- | Call `e.isDefaultPrevented()` on a `SyntheticEvent` in `Effect`.
isDefaultPrevented :: SyntheticEvent -> Effect Boolean
isDefaultPrevented e = runEffectFn1 isDefaultPreventedImpl e

-- | Call `e.isPropagationStopped()` on a `SyntheticEvent` in `Effect`.
isPropagationStopped :: SyntheticEvent -> Effect Boolean
isPropagationStopped e = runEffectFn1 isPropagationStoppedImpl e

-- | General event fields

bubbles :: EventFn SyntheticEvent Boolean
bubbles = unsafeEventFn \e -> (unsafeCoerce e).bubbles

cancelable :: EventFn SyntheticEvent Boolean
cancelable = unsafeEventFn \e -> (unsafeCoerce e).cancelable

eventPhase :: EventFn SyntheticEvent Int
eventPhase = unsafeEventFn \e -> (unsafeCoerce e).eventPhase

eventPhaseNone :: Int
eventPhaseNone = 0

eventPhaseCapturing :: Int
eventPhaseCapturing = 1

eventPhaseAtTarget :: Int
eventPhaseAtTarget = 2

eventPhaseBubbling :: Int
eventPhaseBubbling = 3

isTrusted :: EventFn SyntheticEvent Boolean
isTrusted = unsafeEventFn \e -> (unsafeCoerce e).isTrusted

nativeEvent :: EventFn SyntheticEvent Event
nativeEvent = unsafeEventFn \e -> (unsafeCoerce e).nativeEvent

target :: EventFn SyntheticEvent EventTarget
target = unsafeEventFn \e -> (unsafeCoerce e).target

currentTarget :: EventFn SyntheticEvent EventTarget
currentTarget = unsafeEventFn \e -> (unsafeCoerce e).currentTarget

relatedTarget :: EventFn SyntheticEvent (Maybe EventTarget)
relatedTarget = unsafeEventFn \e -> toMaybe (unsafeCoerce e).relatedTarget

targetChecked :: EventFn SyntheticEvent (Maybe Boolean)
targetChecked = unsafeEventFn \e -> toMaybe (unsafeCoerce e).target.checked

targetValue :: EventFn SyntheticEvent (Maybe String)
targetValue = unsafeEventFn \e -> toMaybe (unsafeCoerce e).target.value

targetValueAsNumber :: EventFn SyntheticEvent (Maybe Number)
targetValueAsNumber = unsafeEventFn \e -> toValidNumber Nothing Just (unsafeCoerce e).target.valueAsNumber

targetFiles :: EventFn SyntheticEvent (Maybe FileList)
targetFiles = unsafeEventFn \e -> toMaybe (unsafeCoerce e).target.files

timeStamp :: EventFn SyntheticEvent Number
timeStamp = unsafeEventFn \e -> (unsafeCoerce e).timeStamp

type_ :: EventFn SyntheticEvent String
type_ = unsafeEventFn \e -> (unsafeCoerce e)."type"

-- | Keyboard event fields
key :: EventFn SyntheticEvent (Maybe String)
key = unsafeEventFn \e -> toMaybe (unsafeCoerce e).key

code :: EventFn SyntheticEvent (Maybe String)
code = unsafeEventFn \e -> toMaybe (unsafeCoerce e).code

char :: EventFn SyntheticEvent (Maybe String)
char = unsafeEventFn \e -> toMaybe (unsafeCoerce e).char

location :: EventFn SyntheticEvent (Maybe Number)
location = unsafeEventFn \e -> toMaybe (unsafeCoerce e).location

repeat :: EventFn SyntheticEvent (Maybe Boolean)
repeat = unsafeEventFn \e -> toMaybe (unsafeCoerce e).repeat

locale :: EventFn SyntheticEvent (Maybe String)
locale = unsafeEventFn \e -> toMaybe (unsafeCoerce e).locale

-- | Mouse event fields
detail :: EventFn SyntheticEvent (Maybe Int)
detail = unsafeEventFn \e -> toMaybe (unsafeCoerce e).detail

screenX :: EventFn SyntheticEvent (Maybe Number)
screenX = unsafeEventFn \e -> toMaybe (unsafeCoerce e).screenX

screenY :: EventFn SyntheticEvent (Maybe Number)
screenY = unsafeEventFn \e -> toMaybe (unsafeCoerce e).screenY

clientX :: EventFn SyntheticEvent (Maybe Number)
clientX = unsafeEventFn \e -> toMaybe (unsafeCoerce e).clientX

clientY :: EventFn SyntheticEvent (Maybe Number)
clientY = unsafeEventFn \e -> toMaybe (unsafeCoerce e).clientY

pageX :: EventFn SyntheticEvent (Maybe Number)
pageX = unsafeEventFn \e -> toMaybe (unsafeCoerce e).pageX

pageY :: EventFn SyntheticEvent (Maybe Number)
pageY = unsafeEventFn \e -> toMaybe (unsafeCoerce e).pageY

movementX :: EventFn SyntheticEvent (Maybe Number)
movementX = unsafeEventFn \e -> toMaybe (unsafeCoerce e).movementX

movementY :: EventFn SyntheticEvent (Maybe Number)
movementY = unsafeEventFn \e -> toMaybe (unsafeCoerce e).movementY

button :: EventFn SyntheticEvent (Maybe Int)
button = unsafeEventFn \e -> toMaybe (unsafeCoerce e).button

buttons :: EventFn SyntheticEvent (Maybe Int)
buttons = unsafeEventFn \e -> toMaybe (unsafeCoerce e).buttons

-- | Pointer event fields
pointerId :: EventFn SyntheticEvent (Maybe Int)
pointerId = unsafeEventFn \e -> toMaybe (unsafeCoerce e).pointerId

pointerType :: EventFn SyntheticEvent (Maybe String)
pointerType = unsafeEventFn \e -> toMaybe (unsafeCoerce e).pointerType

pressure :: EventFn SyntheticEvent (Maybe Number)
pressure = unsafeEventFn \e -> toMaybe (unsafeCoerce e).pressure

tangentialPressure :: EventFn SyntheticEvent (Maybe Number)
tangentialPressure = unsafeEventFn \e -> toMaybe (unsafeCoerce e).tangentialPressure

tiltX :: EventFn SyntheticEvent (Maybe Number)
tiltX = unsafeEventFn \e -> toMaybe (unsafeCoerce e).tiltX

tiltY :: EventFn SyntheticEvent (Maybe Number)
tiltY = unsafeEventFn \e -> toMaybe (unsafeCoerce e).tiltY

twist :: EventFn SyntheticEvent (Maybe Number)
twist = unsafeEventFn \e -> toMaybe (unsafeCoerce e).twist

width :: EventFn SyntheticEvent (Maybe Number)
width = unsafeEventFn \e -> toMaybe (unsafeCoerce e).width

height :: EventFn SyntheticEvent (Maybe Number)
height = unsafeEventFn \e -> toMaybe (unsafeCoerce e).height

isPrimary :: EventFn SyntheticEvent (Maybe Boolean)
isPrimary = unsafeEventFn \e -> toMaybe (unsafeCoerce e).isPrimary

-- | Wheel event fields
deltaX :: EventFn SyntheticEvent (Maybe Number)
deltaX = unsafeEventFn \e -> toMaybe (unsafeCoerce e).deltaX

deltaY :: EventFn SyntheticEvent (Maybe Number)
deltaY = unsafeEventFn \e -> toMaybe (unsafeCoerce e).deltaY

deltaZ :: EventFn SyntheticEvent (Maybe Number)
deltaZ = unsafeEventFn \e -> toMaybe (unsafeCoerce e).deltaZ

deltaMode :: EventFn SyntheticEvent (Maybe Int)
deltaMode = unsafeEventFn \e -> toMaybe (unsafeCoerce e).deltaMode

-- | Input & Toggle event fields
inputType :: EventFn SyntheticEvent (Maybe String)
inputType = nativeEvent >>> unsafeEventFn \e -> toMaybe (unsafeCoerce e).inputType

oldState :: EventFn SyntheticEvent (Maybe String)
oldState = unsafeEventFn \e -> toMaybe (unsafeCoerce e).oldState

newState :: EventFn SyntheticEvent (Maybe String)
newState = unsafeEventFn \e -> toMaybe (unsafeCoerce e).newState

-- | Drag event fields
dataTransfer :: EventFn SyntheticEvent (Maybe DataTransfer)
dataTransfer = unsafeEventFn \e -> toMaybe (unsafeCoerce e).dataTransfer

-- | Shared keyboard + mouse fields
ctrlKey :: EventFn SyntheticEvent (Maybe Boolean)
ctrlKey = unsafeEventFn \e -> toMaybe (unsafeCoerce e).ctrlKey

shiftKey :: EventFn SyntheticEvent (Maybe Boolean)
shiftKey = unsafeEventFn \e -> toMaybe (unsafeCoerce e).shiftKey

altKey :: EventFn SyntheticEvent (Maybe Boolean)
altKey = unsafeEventFn \e -> toMaybe (unsafeCoerce e).altKey

metaKey :: EventFn SyntheticEvent (Maybe Boolean)
metaKey = unsafeEventFn \e -> toMaybe (unsafeCoerce e).metaKey

-- | Clipboard events
clipboardData :: EventFn SyntheticEvent (Maybe DataTransfer)
clipboardData = unsafeEventFn \e -> toMaybe (unsafeCoerce e).clipboardData

-- | Composition events
compositionData :: EventFn SyntheticEvent (Maybe String)
compositionData = unsafeEventFn \e -> toMaybe (unsafeCoerce e).data

foreign import preventDefaultImpl :: EffectFn1 SyntheticEvent Unit
foreign import stopPropagationImpl :: EffectFn1 SyntheticEvent Unit
foreign import isDefaultPreventedImpl :: EffectFn1 SyntheticEvent Boolean
foreign import isPropagationStoppedImpl :: EffectFn1 SyntheticEvent Boolean
foreign import toValidNumber :: forall a. Maybe Number -> (Number -> Maybe Number) -> a -> Maybe Number
