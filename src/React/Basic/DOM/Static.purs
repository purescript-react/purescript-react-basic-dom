-- | React 19 Static APIs (`react-dom/static`) for static HTML generation with Suspense
-- | and React 19.2+ Partial Pre-rendering support.
module React.Basic.DOM.Static
  ( PrerenderOptions
  , PrerenderResult
  , prerender
  , prerenderWithOptions
  , ResumePrerenderOptions
  , resumeAndPrerender
  , resumeAndPrerenderWithOptions
  , NodeReadableStream
  , NodePrerenderResult
  , prerenderToNodeStream
  , prerenderToNodeStreamWithOptions
  , resumeAndPrerenderToNodeStream
  , resumeAndPrerenderToNodeStreamWithOptions
  , module Server
  ) where

import Prelude

import Control.Promise (Promise, toAffE)
import Data.Function.Uncurried (Fn2, Fn3, runFn2, runFn3)
import Data.Maybe (Maybe)
import Data.Nullable (Nullable, toMaybe)
import Effect (Effect)
import Effect.Aff (Aff)
import Effect.Exception (Error)
import Effect.Uncurried (EffectFn1)
import Prim.Row (class Union)
import React.Basic (JSX)
import React.Basic.DOM.Server (AbortSignal, PostponedState, ReadableStream, parsePostponedState, serializePostponedState) as Server

type PrerenderOptions =
  ( identifierPrefix :: String
  , namespaceURI :: String
  , nonce :: String
  , bootstrapScriptContent :: String
  , bootstrapScripts :: Array String
  , bootstrapModules :: Array String
  , progressiveChunkSize :: Int
  , signal :: Server.AbortSignal
  , onError :: EffectFn1 Error Unit
  )

type RawPrerenderResult =
  { prelude :: Server.ReadableStream
  , postponed :: Nullable Server.PostponedState
  }

type PrerenderResult =
  { prelude :: Server.ReadableStream
  , postponed :: Maybe Server.PostponedState
  }

fromRawPrerender :: RawPrerenderResult -> PrerenderResult
fromRawPrerender raw =
  { prelude: raw.prelude
  , postponed: toMaybe raw.postponed
  }

-- | Render a React tree to a static HTML Web `ReadableStream`, waiting for all
-- | Suspense data to finish loading before resolving.
prerender :: JSX -> Aff PrerenderResult
prerender jsx = prerenderWithOptions jsx {}

-- | Like `prerender`, accepting React 19 static prerender options (including `signal`
-- | for Partial Pre-rendering, which populates `postponed` when aborted).
prerenderWithOptions
  :: forall opts opts_
   . Union opts opts_ PrerenderOptions
  => JSX
  -> Record opts
  -> Aff PrerenderResult
prerenderWithOptions jsx opts =
  map fromRawPrerender (toAffE (runFn2 prerender_ jsx opts))

foreign import prerender_
  :: forall opts. Fn2 JSX (Record opts) (Effect (Promise RawPrerenderResult))

type ResumePrerenderOptions =
  ( signal :: Server.AbortSignal
  , onError :: EffectFn1 Error Unit
  )

-- | Resume a postponed prerender into a static HTML Web `ReadableStream` (React 19.2+).
resumeAndPrerender :: JSX -> Server.PostponedState -> Aff PrerenderResult
resumeAndPrerender jsx postponed = resumeAndPrerenderWithOptions jsx postponed {}

-- | Like `resumeAndPrerender`, accepting options (`signal`, `onError`).
resumeAndPrerenderWithOptions
  :: forall opts opts_
   . Union opts opts_ ResumePrerenderOptions
  => JSX
  -> Server.PostponedState
  -> Record opts
  -> Aff PrerenderResult
resumeAndPrerenderWithOptions jsx postponed opts =
  map fromRawPrerender (toAffE (runFn3 resumeAndPrerender_ jsx postponed opts))

foreign import resumeAndPrerender_
  :: forall opts
   . Fn3 JSX Server.PostponedState (Record opts) (Effect (Promise RawPrerenderResult))

-- | A Node.js `Readable` stream returned by `prerenderToNodeStream`.
foreign import data NodeReadableStream :: Type

type RawNodePrerenderResult =
  { prelude :: NodeReadableStream
  , postponed :: Nullable Server.PostponedState
  }

type NodePrerenderResult =
  { prelude :: NodeReadableStream
  , postponed :: Maybe Server.PostponedState
  }

fromRawNodePrerender :: RawNodePrerenderResult -> NodePrerenderResult
fromRawNodePrerender raw =
  { prelude: raw.prelude
  , postponed: toMaybe raw.postponed
  }

-- | Render a React tree to a static HTML Node.js `Readable` stream, waiting for all
-- | Suspense data to finish loading before resolving.
prerenderToNodeStream :: JSX -> Aff NodePrerenderResult
prerenderToNodeStream jsx = prerenderToNodeStreamWithOptions jsx {}

-- | Like `prerenderToNodeStream`, accepting React 19 static prerender options.
prerenderToNodeStreamWithOptions
  :: forall opts opts_
   . Union opts opts_ PrerenderOptions
  => JSX
  -> Record opts
  -> Aff NodePrerenderResult
prerenderToNodeStreamWithOptions jsx opts =
  map fromRawNodePrerender (toAffE (runFn2 prerenderToNodeStream_ jsx opts))

foreign import prerenderToNodeStream_
  :: forall opts. Fn2 JSX (Record opts) (Effect (Promise RawNodePrerenderResult))

-- | Resume a postponed prerender into a static HTML Node.js `Readable` stream (React 19.2+).
resumeAndPrerenderToNodeStream :: JSX -> Server.PostponedState -> Aff NodePrerenderResult
resumeAndPrerenderToNodeStream jsx postponed =
  resumeAndPrerenderToNodeStreamWithOptions jsx postponed {}

-- | Like `resumeAndPrerenderToNodeStream`, accepting options (`signal`, `onError`).
resumeAndPrerenderToNodeStreamWithOptions
  :: forall opts opts_
   . Union opts opts_ ResumePrerenderOptions
  => JSX
  -> Server.PostponedState
  -> Record opts
  -> Aff NodePrerenderResult
resumeAndPrerenderToNodeStreamWithOptions jsx postponed opts =
  map fromRawNodePrerender (toAffE (runFn3 resumeAndPrerenderToNodeStream_ jsx postponed opts))

foreign import resumeAndPrerenderToNodeStream_
  :: forall opts
   . Fn3 JSX Server.PostponedState (Record opts) (Effect (Promise RawNodePrerenderResult))
