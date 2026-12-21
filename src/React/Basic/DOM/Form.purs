-- | React 19 Form Actions and `react-dom` form utilities.
module React.Basic.DOM.Form
  ( FormAction
  , formActionUrl
  , formAction
  , formActionAff
  , FormStatus
  , FormState
  , unsafeUseFormStatus
  , requestFormReset
  , module Web.XHR.FormData
  ) where

import Prelude

import Control.Promise (Promise, fromAff)
import Data.Maybe (Maybe)
import Data.Nullable (Nullable, toMaybe)
import Effect (Effect)
import Effect.Aff (Aff)
import Unsafe.Coerce (unsafeCoerce)
import Web.HTML.HTMLFormElement (HTMLFormElement)
import Web.XHR.FormData (FormData)

-- | Represents a valid value for React 19's `<form action={...}>`,
-- | `<button formAction={...}>`, and `<input formAction={...}>` props:
-- | either a URL string or a function receiving `FormData`.
foreign import data FormAction :: Type

-- | Use a standard URL string as a form action.
formActionUrl :: String -> FormAction
formActionUrl = unsafeCoerce

-- | Use a synchronous `Effect` callback as a React 19 form action.
-- | Directly compatible with `useActionState` from `purescript-react-basic-hooks`.
formAction :: (FormData -> Effect Unit) -> FormAction
formAction = formAction_

foreign import formAction_ :: (FormData -> Effect Unit) -> FormAction

-- | Use an asynchronous `Aff` action as a React 19 form action.
-- | React tracks the returned Promise so `useFormStatus().pending` stays `true`
-- | until the `Aff` finishes.
formActionAff :: (FormData -> Aff Unit) -> FormAction
formActionAff fn = formActionPromise_ (fromAff <<< fn)

foreign import formActionPromise_ :: (FormData -> Effect (Promise Unit)) -> FormAction

-- | Opaque state from React's server action decoder. Obtain this value from
-- | your server integration via FFI. Pass the same state to streaming SSR and
-- | hydration so React can match the action state markers in the HTML.
foreign import data FormState :: Type

-- | Status returned by React 19's `ReactDOM.useFormStatus`.
type FormStatus =
  { pending :: Boolean
  , data :: Maybe FormData
  , method :: Maybe String
  , action :: Maybe FormAction
  }

type RawFormStatus =
  { pending :: Boolean
  , data :: Nullable FormData
  , method :: Nullable String
  , action :: Nullable FormAction
  }

-- | Bindings to React 19's `ReactDOM.useFormStatus`.
-- | Must only be called inside a component rendered within a `<form>`.
-- |
-- | When using `purescript-react-basic-hooks`, wrap this with `unsafeHook`:
-- |
-- | ```purs
-- | useFormStatus :: Hook UseFormStatus FormStatus
-- | useFormStatus = unsafeHook unsafeUseFormStatus
-- | ```
unsafeUseFormStatus :: Effect FormStatus
unsafeUseFormStatus = do
  raw <- unsafeUseFormStatus_
  pure
    { pending: raw.pending
    , data: toMaybe raw.data
    , method: toMaybe raw.method
    , action: toMaybe raw.action
    }

foreign import unsafeUseFormStatus_ :: Effect RawFormStatus

-- | Request a reset of the given `<form>` element (React 19 `ReactDOM.requestFormReset`).
foreign import requestFormReset :: HTMLFormElement -> Effect Unit
