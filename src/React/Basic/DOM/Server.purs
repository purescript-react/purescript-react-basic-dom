module React.Basic.DOM.Server
  ( ServerOptions
  , renderToString
  , renderToStringWithOptions
  , renderToStaticMarkup
  , renderToStaticMarkupWithOptions
  , AbortSignal
  , PostponedState
  , serializePostponedState
  , parsePostponedState
  , ReadableStream
  , ReadableStreamOptions
  , renderToReadableStream
  , renderToReadableStreamWithOptions
  , ResumeOptions
  , resume
  , resumeWithOptions
  , PipeableStream
  , PipeableStreamOptions
  , renderToPipeableStream
  , renderToPipeableStreamWithOptions
  , ResumePipeableOptions
  , resumeToPipeableStream
  , resumeToPipeableStreamWithOptions
  , pipe
  , abort
  ) where

import Prelude

import Control.Promise (Promise, toAffE)
import Data.Function.Uncurried (Fn2, Fn3, runFn2, runFn3)
import Data.Maybe (Maybe(..))
import Effect (Effect)
import Effect.Aff (Aff)
import Effect.Exception (Error)
import Effect.Uncurried (EffectFn1)
import Prim.Row (class Union)
import React.Basic (JSX)
import React.Basic.DOM.Form (FormState)

type ServerOptions =
  ( identifierPrefix :: String
  )

-- | Render a React element to its initial HTML. React will return an HTML string.
-- | You can use this method to generate HTML on the server and send the markup
-- | down on the initial request for faster page loads and to allow search engines
-- | to crawl your pages for SEO purposes.
-- |
-- | Call `React.Basic.DOM.Client.hydrateRoot` on the client to attach event handlers
-- | to the server-rendered markup.
foreign import renderToString :: JSX -> String

-- | Like `renderToString`, accepting options such as `identifierPrefix`.
renderToStringWithOptions
  :: forall opts opts_
   . Union opts opts_ ServerOptions
  => JSX
  -> Record opts
  -> String
renderToStringWithOptions jsx opts = runFn2 renderToStringWithOptions_ jsx opts

foreign import renderToStringWithOptions_ :: forall opts. Fn2 JSX (Record opts) String

-- | Similar to `renderToString`, except this doesn’t create extra DOM attributes
-- | that React uses internally. Useful for static HTML generation when you do not
-- | plan to hydrate the markup on the client.
foreign import renderToStaticMarkup :: JSX -> String

-- | Like `renderToStaticMarkup`, accepting options such as `identifierPrefix`.
renderToStaticMarkupWithOptions
  :: forall opts opts_
   . Union opts opts_ ServerOptions
  => JSX
  -> Record opts
  -> String
renderToStaticMarkupWithOptions jsx opts = runFn2 renderToStaticMarkupWithOptions_ jsx opts

foreign import renderToStaticMarkupWithOptions_ :: forall opts. Fn2 JSX (Record opts) String

-- | A Web `AbortSignal` used to abort streaming SSR or static prerendering.
foreign import data AbortSignal :: Type

-- | Opaque postponed state returned by `React.Basic.DOM.Static.prerender` when
-- | a prerender is aborted (React 19.2+ Partial Pre-rendering).
foreign import data PostponedState :: Type

-- | Serialize a `PostponedState` to JSON for storage (e.g. CDN/KV/disk) between
-- | build-time prerendering and request-time resuming.
foreign import serializePostponedState :: PostponedState -> String

-- | Parse a `PostponedState` previously serialized by the same version of React.
-- | Checks the outer structure only. Use trusted data from your own prerender.
parsePostponedState :: String -> Maybe PostponedState
parsePostponedState = parsePostponedState_ Nothing Just

foreign import parsePostponedState_
  :: Maybe PostponedState
  -> (PostponedState -> Maybe PostponedState)
  -> String
  -> Maybe PostponedState

-- | A Web `ReadableStream` returned by `renderToReadableStream` / `resume` / `prerender`.
foreign import data ReadableStream :: Type

type ReadableStreamOptions =
  ( identifierPrefix :: String
  , formState :: FormState
  , namespaceURI :: String
  , nonce :: String
  , bootstrapScriptContent :: String
  , bootstrapScripts :: Array String
  , bootstrapModules :: Array String
  , progressiveChunkSize :: Int
  , signal :: AbortSignal
  , onError :: EffectFn1 Error Unit
  )

-- | Render a React tree to a Web `ReadableStream` (supports Suspense streaming SSR).
renderToReadableStream :: JSX -> Aff ReadableStream
renderToReadableStream jsx = renderToReadableStreamWithOptions jsx {}

-- | Like `renderToReadableStream`, accepting React streaming SSR options.
renderToReadableStreamWithOptions
  :: forall opts opts_
   . Union opts opts_ ReadableStreamOptions
  => JSX
  -> Record opts
  -> Aff ReadableStream
renderToReadableStreamWithOptions jsx opts =
  toAffE (runFn2 renderToReadableStream_ jsx opts)

foreign import renderToReadableStream_ :: forall opts. Fn2 JSX (Record opts) (Effect (Promise ReadableStream))

type ResumeOptions =
  ( nonce :: String
  , signal :: AbortSignal
  , onError :: EffectFn1 Error Unit
  )

-- | Resume a postponed prerender into a Web `ReadableStream` (React 19.2+ Partial Pre-rendering).
resume :: JSX -> PostponedState -> Aff ReadableStream
resume jsx postponed = resumeWithOptions jsx postponed {}

-- | Like `resume`, accepting options (`nonce`, `signal`, `onError`).
resumeWithOptions
  :: forall opts opts_
   . Union opts opts_ ResumeOptions
  => JSX
  -> PostponedState
  -> Record opts
  -> Aff ReadableStream
resumeWithOptions jsx postponed opts =
  toAffE (runFn3 resume_ jsx postponed opts)

foreign import resume_
  :: forall opts. Fn3 JSX PostponedState (Record opts) (Effect (Promise ReadableStream))

-- | A pipeable Node.js stream handle returned by `renderToPipeableStream` or `resumeToPipeableStream`.
foreign import data PipeableStream :: Type

type PipeableStreamOptions =
  ( identifierPrefix :: String
  , formState :: FormState
  , namespaceURI :: String
  , nonce :: String
  , bootstrapScriptContent :: String
  , bootstrapScripts :: Array String
  , bootstrapModules :: Array String
  , progressiveChunkSize :: Int
  , onShellReady :: Effect Unit
  , onShellError :: EffectFn1 Error Unit
  , onAllReady :: Effect Unit
  , onError :: EffectFn1 Error Unit
  )

-- | Render a React tree to a pipeable Node.js stream (supports Suspense streaming SSR).
renderToPipeableStream :: JSX -> Effect PipeableStream
renderToPipeableStream jsx = renderToPipeableStreamWithOptions jsx {}

-- | Like `renderToPipeableStream`, accepting Node.js streaming SSR callbacks and options.
renderToPipeableStreamWithOptions
  :: forall opts opts_
   . Union opts opts_ PipeableStreamOptions
  => JSX
  -> Record opts
  -> Effect PipeableStream
renderToPipeableStreamWithOptions jsx opts =
  runFn2 renderToPipeableStream_ jsx opts

foreign import renderToPipeableStream_ :: forall opts. Fn2 JSX (Record opts) (Effect PipeableStream)

type ResumePipeableOptions =
  ( nonce :: String
  , onShellReady :: Effect Unit
  , onShellError :: EffectFn1 Error Unit
  , onAllReady :: Effect Unit
  , onError :: EffectFn1 Error Unit
  )

-- | Resume a postponed prerender into a pipeable Node.js stream (React 19.2+ Partial Pre-rendering).
resumeToPipeableStream :: JSX -> PostponedState -> Effect PipeableStream
resumeToPipeableStream jsx postponed = resumeToPipeableStreamWithOptions jsx postponed {}

-- | Like `resumeToPipeableStream`, accepting Node.js streaming callbacks and options.
resumeToPipeableStreamWithOptions
  :: forall opts opts_
   . Union opts opts_ ResumePipeableOptions
  => JSX
  -> PostponedState
  -> Record opts
  -> Effect PipeableStream
resumeToPipeableStreamWithOptions jsx postponed opts =
  runFn3 resumeToPipeableStream_ jsx postponed opts

foreign import resumeToPipeableStream_
  :: forall opts. Fn3 JSX PostponedState (Record opts) (Effect PipeableStream)

-- | Pipe the rendered output into a writable Node.js stream destination.
foreign import pipe :: forall writable. PipeableStream -> writable -> Effect writable

-- | Abort server rendering and let the client render the rest.
foreign import abort :: PipeableStream -> Effect Unit
