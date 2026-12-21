-- | React 19 resource preloading APIs (`react-dom`).
module React.Basic.DOM.Preload
  ( prefetchDNS
  , PreconnectOptions
  , preconnect
  , preconnectWithOptions
  , PreloadOptions
  , preload
  , PreloadModuleOptions
  , preloadModule
  , preloadModuleWithOptions
  , PreinitOptions
  , preinit
  , PreinitModuleOptions
  , preinitModule
  , preinitModuleWithOptions
  ) where

import Prelude

import Data.Function.Uncurried (Fn2, runFn2)
import Effect (Effect)
import Prim.Row (class Union)

-- | Eagerly look up the IP of a server that you expect to load resources from.
foreign import prefetchDNS :: String -> Effect Unit

type PreconnectOptions =
  ( crossOrigin :: String
  )

-- | Eagerly connect to a server that you expect to load resources from.
preconnect :: String -> Effect Unit
preconnect href = preconnectWithOptions href {}

-- | Like `preconnect`, with additional options (e.g. `crossOrigin`).
preconnectWithOptions
  :: forall opts opts_
   . Union opts opts_ PreconnectOptions
  => String
  -> Record opts
  -> Effect Unit
preconnectWithOptions href opts = runFn2 preconnect_ href opts

foreign import preconnect_ :: forall opts. Fn2 String (Record opts) (Effect Unit)

type PreloadOptions =
  ( crossOrigin :: String
  , integrity :: String
  , nonce :: String
  , type :: String
  , fetchPriority :: String
  , imageSrcSet :: String
  , imageSizes :: String
  , referrerPolicy :: String
  )

-- | Eagerly fetch a resource such as a stylesheet, font, image, or script.
-- | The `as` option is required (e.g. `"style"`, `"font"`, `"image"`, `"script"`).
preload
  :: forall opts opts_
   . Union opts opts_ PreloadOptions
  => String
  -> { as :: String | opts }
  -> Effect Unit
preload href opts = runFn2 preload_ href opts

foreign import preload_ :: forall opts. Fn2 String (Record opts) (Effect Unit)

type PreloadModuleOptions =
  ( as :: String
  , crossOrigin :: String
  , integrity :: String
  , nonce :: String
  )

-- | Eagerly fetch an ESM module that you expect to use.
preloadModule :: String -> Effect Unit
preloadModule href = preloadModuleWithOptions href {}

-- | Like `preloadModule`, with additional options.
preloadModuleWithOptions
  :: forall opts opts_
   . Union opts opts_ PreloadModuleOptions
  => String
  -> Record opts
  -> Effect Unit
preloadModuleWithOptions href opts = runFn2 preloadModule_ href opts

foreign import preloadModule_ :: forall opts. Fn2 String (Record opts) (Effect Unit)

type PreinitOptions =
  ( precedence :: String
  , crossOrigin :: String
  , integrity :: String
  , nonce :: String
  , fetchPriority :: String
  )

-- | Eagerly fetch and evaluate a stylesheet or script.
-- | The `as` option is required (`"style"` or `"script"`).
preinit
  :: forall opts opts_
   . Union opts opts_ PreinitOptions
  => String
  -> { as :: String | opts }
  -> Effect Unit
preinit href opts = runFn2 preinit_ href opts

foreign import preinit_ :: forall opts. Fn2 String (Record opts) (Effect Unit)

type PreinitModuleOptions =
  ( as :: String
  , crossOrigin :: String
  , integrity :: String
  , nonce :: String
  )

-- | Eagerly fetch and evaluate an ESM module.
preinitModule :: String -> Effect Unit
preinitModule href = preinitModuleWithOptions href {}

-- | Like `preinitModule`, with additional options.
preinitModuleWithOptions
  :: forall opts opts_
   . Union opts opts_ PreinitModuleOptions
  => String
  -> Record opts
  -> Effect Unit
preinitModuleWithOptions href opts = runFn2 preinitModule_ href opts

foreign import preinitModule_ :: forall opts. Fn2 String (Record opts) (Effect Unit)
