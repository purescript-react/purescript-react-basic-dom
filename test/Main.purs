module Test.Main where

import Prelude

import Control.Promise (Promise, fromAff, toAffE)
import Data.Foldable (all)
import Data.Maybe (Maybe(..), isNothing)
import Data.Nullable (toMaybe)
import Data.String (contains, Pattern(..))
import Data.Time.Duration (Milliseconds(..))
import Effect (Effect)
import Effect.Aff (Aff, delay)
import Effect.Class (liftEffect)
import Effect.Exception (Error)
import Effect.Ref as Ref
import Effect.Uncurried (EffectFn1, mkEffectFn1, mkEffectFn2, runEffectFn1)
import Foreign.Object as Object
import Prim.Row (class Lacks)
import React.Basic (JSX, ReactComponent, element)
import React.Basic.DOM as R
import React.Basic.DOM.Client as Client
import React.Basic.DOM.Components.GlobalEvents (defaultOptions, globalEvent)
import React.Basic.DOM.Components.Ref (QuerySelector(..), ref, selectorRef)
import React.Basic.DOM.Events as Events
import React.Basic.DOM.Form (FormData, FormStatus, formAction, formActionAff, formActionUrl, requestFormReset, unsafeUseFormStatus)
import React.Basic.DOM.Preload as Preload
import React.Basic.DOM.Server as Server
import React.Basic.DOM.Simplified.Generated as S
import React.Basic.DOM.Static as Static
import React.Basic.DOM.SVG as SVG
import React.Basic.Events (EventFn, SyntheticEvent, handler, handler_, syntheticEvent)
import Test.Spec (describe, it)
import Test.Spec.Assertions (fail, shouldEqual, shouldSatisfy)
import Test.Spec.Reporter.Console (consoleReporter)
import Test.Spec.Runner.Node (runSpecAndExitProcess)
import Type.Proxy (Proxy(..))
import Unsafe.Coerce (unsafeCoerce)
import Web.DOM (Element, Node)
import Web.DOM.Element (toEventTarget)
import Web.Event.Event (EventType(..))
import Web.HTML.HTMLFormElement (HTMLFormElement)

type TestDOM =
  { root :: Element
  , portal :: Element
  }

foreign import startTransition :: Effect Unit -> Effect Unit
foreign import withJSDOM_ :: forall a. (TestDOM -> Effect (Promise a)) -> Effect (Promise a)

withJSDOM :: forall a. (TestDOM -> Effect a) -> Aff a
withJSDOM fn = toAffE (withJSDOM_ (\dom -> fromAff (liftEffect (fn dom))))

withJSDOMAff :: forall a. (TestDOM -> Aff a) -> Aff a
withJSDOMAff fn = toAffE (withJSDOM_ (fromAff <<< fn))
foreign import innerHTML :: Element -> Effect String
foreign import setInnerHTML :: Element -> String -> Effect Unit
foreign import readWebStream :: Server.ReadableStream -> Effect (Promise String)
foreign import readNodeStream :: Static.NodeReadableStream -> Effect (Promise String)
foreign import collectPipeableStream
  :: ( { onShellReady :: Effect Unit
       , onShellError :: EffectFn1 Error Unit
       , onError :: EffectFn1 Error Unit
       }
       -> Effect Server.PipeableStream
     )
  -> Effect (Promise String)
foreign import makeComponent :: forall props. (props -> Effect JSX) -> ReactComponent props
foreign import querySelector :: Element -> String -> Effect HTMLFormElement
foreign import getFormInputValue :: HTMLFormElement -> String -> Effect String
foreign import setFormInputValue :: HTMLFormElement -> String -> String -> Effect Unit
foreign import formDataGet :: FormData -> String -> Effect String
foreign import clickSelector :: Element -> String -> Effect Unit
foreign import dispatchCustomEvent :: Element -> String -> Effect Unit
foreign import nodeTagName :: Node -> String
foreign import createSuspendedTree :: Effect { tree :: JSX, resolve :: Effect Unit }
foreign import mkAbortController :: Effect { signal :: Server.AbortSignal, abortAfter :: Int -> Effect Unit }
foreign import mkSyntheticEvent :: forall r. Record r -> SyntheticEvent
foreign import mkStatefulSyntheticEvent :: Effect SyntheticEvent
foreign import dispatchCancelableEvent :: Element -> String -> String -> Effect Boolean
foreign import nanNumber :: Number
foreign import dispatchInput :: Element -> Effect Unit
foreign import dispatchPointerCapture :: Element -> Effect Unit
foreign import layoutParent :: ReactComponent { child :: JSX, target :: Element }
foreign import decodedFormState :: Client.FormState
foreign import actionStateView :: ReactComponent {}

readReadableStream :: Server.ReadableStream -> Aff String
readReadableStream = toAffE <<< readWebStream

readNodeReadableStream :: Static.NodeReadableStream -> Aff String
readNodeReadableStream = toAffE <<< readNodeStream

main :: Effect Unit
main = runSpecAndExitProcess [ consoleReporter ] do
  describe "React.Basic.DOM.Server" do
    it "renders empty JSX to empty string" do
      Server.renderToString mempty `shouldEqual` ""

    it "renders elements with renderToString and renderToStaticMarkup" do
      let el = R.div { id: "greeting", className: "hello", children: [ R.text "Hi" ] }
      Server.renderToString el `shouldEqual` "<div id=\"greeting\" class=\"hello\">Hi</div>"
      Server.renderToStaticMarkup el `shouldEqual` "<div id=\"greeting\" class=\"hello\">Hi</div>"

    it "supports renderToStringWithOptions and renderToStaticMarkupWithOptions" do
      let el = R.span { children: [ R.text "ok" ] }
      Server.renderToStringWithOptions el { identifierPrefix: "app-" }
        `shouldEqual` "<span>ok</span>"
      Server.renderToStaticMarkupWithOptions el { identifierPrefix: "app-" }
        `shouldEqual` "<span>ok</span>"

    it "renders via renderToReadableStream (Web Streams SSR)" do
      stream <- Server.renderToReadableStream (R.main_ [ R.h1_ [ R.text "Streaming" ] ])
      html <- readReadableStream stream
      html `shouldEqual` "<main><h1>Streaming</h1></main>"

    it "renders via renderToPipeableStream (Node.js Streams SSR)" do
      let jsx = R.section_ [ R.p_ [ R.text "Pipeable" ] ]
      html <- toAffE $ collectPipeableStream (\opts -> Server.renderToPipeableStreamWithOptions jsx opts)
      html `shouldEqual` "<section><p>Pipeable</p></section>"

  describe "React.Basic.DOM.Static (React 19)" do
    it "prerenders to a Web ReadableStream" do
      res <- Static.prerender (R.article_ [ R.text "Static Web" ])
      html <- readReadableStream res.prelude
      html `shouldEqual` "<article>Static Web</article>"
      (case res.postponed of
        Nothing -> true
        Just _ -> false) `shouldEqual` true

    it "prerenders to a Node.js Readable stream" do
      res <- Static.prerenderToNodeStream (R.article_ [ R.text "Static Node" ])
      html <- readNodeReadableStream res.prelude
      html `shouldEqual` "<article>Static Node</article>"

    it "rejects malformed or unrelated postponed state" do
      let invalid = [ "bad json", "null", "[]", "{}", """{"resumableState":{}}""" ]
      invalid `shouldSatisfy` all (isNothing <<< Server.parsePostponedState)

    it "supports Partial Pre-rendering and Server.resume / Static.resumeAndPrerender (React 19.2+)" do
      { tree, resolve } <- liftEffect createSuspendedTree
      { signal, abortAfter } <- liftEffect mkAbortController
      liftEffect $ abortAfter 10
      prerendered <- Static.prerenderWithOptions tree { signal, onError: mkEffectFn1 \_ -> pure unit }
      preludeHtml <- readReadableStream prerendered.prelude
      preludeHtml `shouldSatisfy` contains (Pattern "Loading...")
      case prerendered.postponed of
        Nothing -> fail "Expected postponed state after aborted prerender"
        Just postponed -> do
          let serialized = Server.serializePostponedState postponed
          liftEffect resolve
          resumedStream <- Server.resume tree postponed
          resumedHtml <- readReadableStream resumedStream
          resumedHtml `shouldSatisfy` contains (Pattern "Resumed!")
          case Server.parsePostponedState serialized of
            Nothing -> fail "Expected serialized PostponedState to parse"
            Just restored -> do
              staticResumed <- Static.resumeAndPrerender tree restored
              staticResumedHtml <- readReadableStream staticResumed.prelude
              staticResumedHtml `shouldSatisfy` contains (Pattern "Resumed!")

  describe "React.Basic.DOM.Client & Core DOM (React 19)" do
    it "renders and unmounts with createRoot, flushSync, and unmountRoot" do
      res <- withJSDOM \{ root } -> do
        reactRoot <- Client.createRoot root
        R.flushSync do
          Client.renderRoot reactRoot $ R.div
            { _data: Object.singleton "testid" "box"
            , _aria: Object.singleton "label" "Box"
            , children: [ R.text "Hello React 19" ]
            }
        mounted <- innerHTML root
        R.flushSync $ Client.unmountRoot reactRoot
        unmounted <- innerHTML root
        pure { mounted, unmounted }
      res.mounted `shouldSatisfy` contains (Pattern "data-testid=\"box\"")
      res.mounted `shouldSatisfy` contains (Pattern "aria-label=\"Box\"")
      res.mounted `shouldSatisfy` contains (Pattern "Hello React 19")
      res.unmounted `shouldEqual` ""

    it "supports createRootWithOptions and hydrateRoot" do
      result <- withJSDOM \{ root } -> do
        setInnerHTML root "<div>Hydrated</div>"
        hydrated <- R.flushSync do
          Client.hydrateRoot root (R.div_ [ R.text "Hydrated" ])
        html <- innerHTML root
        R.flushSync $ Client.unmountRoot hydrated
        root2 <- Client.createRootWithOptions root { identifierPrefix: "ps-" }
        R.flushSync $ Client.renderRoot root2 (R.p_ [ R.text "WithOptions" ])
        html2 <- innerHTML root
        R.flushSync $ Client.unmountRoot root2
        setInnerHTML root "<span>HydrateOpts</span>"
        root3 <- R.flushSync $ Client.hydrateRootWithOptions root
          (R.span_ [ R.text "HydrateOpts" ])
          { identifierPrefix: "hy-" }
        html3 <- innerHTML root
        R.flushSync $ Client.unmountRoot root3
        pure { html, html2, html3 }
      result.html `shouldEqual` "<div>Hydrated</div>"
      result.html2 `shouldEqual` "<p>WithOptions</p>"
      result.html3 `shouldEqual` "<span>HydrateOpts</span>"

    it "hydrates useActionState with the same decoded state used by streaming SSR" do
      let tree = element actionStateView {}
      stream <- Server.renderToReadableStreamWithOptions tree { formState: decodedFormState }
      html <- readReadableStream stream
      html `shouldSatisfy` contains (Pattern "<p>submitted</p>")
      result <- withJSDOM \{ root } -> do
        setInnerHTML root html
        recovered <- Ref.new false
        hydrated <- R.flushSync $ Client.hydrateRootWithOptions root tree
          { formState: decodedFormState
          , onRecoverableError: mkEffectFn2 \_ _ -> Ref.write true recovered
          }
        after <- innerHTML root
        Client.unmountRoot hydrated
        failed <- Ref.read recovered
        pure { after, failed }
      result.after `shouldEqual` html
      result.failed `shouldEqual` false

    it "supports createPortal and createPortalWithKey" do
      portalHtml <- withJSDOM \{ root, portal } -> do
        reactRoot <- Client.createRoot root
        R.flushSync do
          Client.renderRoot reactRoot $ R.div_
            [ R.createPortal (R.span_ [ R.text "Portaled" ]) portal
            , R.createPortalWithKey (R.em_ [ R.text "Keyed" ]) portal "k1"
            ]
        html <- innerHTML portal
        R.flushSync $ Client.unmountRoot reactRoot
        pure html
      portalHtml `shouldEqual` "<span>Portaled</span><em>Keyed</em>"

    it "supports React 19 callback refs with cleanup functions (no forwardRef)" do
      counts <- withJSDOM \{ root } -> do
        mountedRef <- Ref.new false
        cleanedUpRef <- Ref.new false
        reactRoot <- Client.createRoot root
        let
          ref = R.callbackRefWithCleanup \mNode -> do
            case toMaybe mNode of
              Just _ -> Ref.write true mountedRef
              Nothing -> pure unit
            pure (Ref.write true cleanedUpRef)
        R.flushSync $ Client.renderRoot reactRoot (R.div { ref, children: [ R.text "RefTest" ] })
        mounted <- Ref.read mountedRef
        cleanedBefore <- Ref.read cleanedUpRef
        R.flushSync $ Client.unmountRoot reactRoot
        cleanedAfter <- Ref.read cleanedUpRef
        pure { mounted, cleanedBefore, cleanedAfter }
      counts.mounted `shouldEqual` true
      counts.cleanedBefore `shouldEqual` false
      counts.cleanedAfter `shouldEqual` true

  describe "React.Basic.DOM.Form (React 19)" do
    it "supports URL form actions via formActionUrl" do
      -- A wildcard formAction entry would make these constraints fail to compile.
      let
        noFormAction :: forall props. Lacks "formAction" props => Proxy props -> Aff Unit
        noFormAction _ = pure unit
      noFormAction (Proxy :: Proxy R.Props_div)
      noFormAction (Proxy :: Proxy S.Props_div)
      let
        html = Server.renderToStaticMarkup $
          R.form
            { action: formActionUrl "/submit"
            , children:
                [ R.button { formAction: formActionUrl "/alt", type: "submit", children: [ R.text "Go" ] }
                , S.input { formAction: formActionUrl "/input", type: "submit" }
                ]
            }
      html `shouldSatisfy` contains (Pattern "action=\"/submit\"")
      html `shouldSatisfy` contains (Pattern "formAction=\"/alt\"")
      html `shouldSatisfy` contains (Pattern "formAction=\"/input\"")

    it "supports unsafeUseFormStatus and requestFormReset" do
      res <- withJSDOMAff \{ root } -> do
        statusRef <- liftEffect $ Ref.new (Nothing :: Maybe FormStatus)
        let
          statusBtn :: ReactComponent {}
          statusBtn = makeComponent \_ -> do
            st <- unsafeUseFormStatus
            Ref.write (Just st) statusRef
            pure $ R.button { type: "submit", disabled: st.pending, children: [ R.text "Submit" ] }
        reactRoot <- liftEffect $ Client.createRoot root
        liftEffect $ R.flushSync do
          Client.renderRoot reactRoot $ R.form
            { action: formAction \_ -> pure unit
            , children:
                [ R.input { name: "username", defaultValue: "alice" }
                , element statusBtn {}
                ]
            }
        formEl <- liftEffect $ querySelector root "form"
        liftEffect $ setFormInputValue formEl "username" "bob"
        beforeReset <- liftEffect $ getFormInputValue formEl "username"
        liftEffect $ startTransition $ requestFormReset formEl
        delay (Milliseconds 20.0)
        afterReset <- liftEffect $ getFormInputValue formEl "username"
        st <- liftEffect $ Ref.read statusRef
        liftEffect $ R.flushSync $ Client.unmountRoot reactRoot
        pure { beforeReset, afterReset, pending: map _.pending st }
      res.beforeReset `shouldEqual` "bob"
      res.afterReset `shouldEqual` "alice"
      res.pending `shouldEqual` Just false

    it "delivers FormData and tracks pending state for async formActionAff" do
      res <- withJSDOMAff \{ root } -> do
        pendingHistoryRef <- liftEffect $ Ref.new ([] :: Array Boolean)
        receivedRef <- liftEffect $ Ref.new ""
        let
          statusBtn :: ReactComponent {}
          statusBtn = makeComponent \_ -> do
            st <- unsafeUseFormStatus
            Ref.modify_ (_ <> [ st.pending ]) pendingHistoryRef
            pure $ R.button { type: "submit", disabled: st.pending, children: [ R.text "Send" ] }
          onSubmitAff :: FormData -> Aff Unit
          onSubmitAff fd = do
            val <- liftEffect $ formDataGet fd "greeting"
            liftEffect $ Ref.write val receivedRef
            delay (Milliseconds 30.0)
        reactRoot <- liftEffect $ Client.createRoot root
        liftEffect $ R.flushSync do
          Client.renderRoot reactRoot $ R.form
            { action: formActionAff onSubmitAff
            , children:
                [ R.input { name: "greeting", defaultValue: "hello-react-19" }
                , element statusBtn {}
                ]
            }
        liftEffect $ clickSelector root "button[type='submit']"
        delay (Milliseconds 80.0)
        received <- liftEffect $ Ref.read receivedRef
        history <- liftEffect $ Ref.read pendingHistoryRef
        liftEffect $ R.flushSync $ Client.unmountRoot reactRoot
        pure { received, history }
      res.received `shouldEqual` "hello-react-19"
      res.history `shouldSatisfy` (\xs -> xs == [ false, true, false ] || xs == [ false, false, true, false ])

  describe "React.Basic.DOM.Components (React 19)" do
    it "resolves DOM nodes via ref and selectorRef" do
      html <- withJSDOMAff \{ root } -> do
        reactRoot <- liftEffect $ Client.createRoot root
        liftEffect $ R.flushSync do
          Client.renderRoot reactRoot $ R.div_
            [ ref \mNode -> case mNode of
                Nothing -> R.span_ [ R.text "loading" ]
                Just n -> R.span { _data: Object.singleton "tag" (nodeTagName n), children: [ R.text (nodeTagName n) ] }
            , selectorRef (QuerySelector "em") \mNode -> case mNode of
                Nothing -> R.em_ [ R.text "target" ]
                Just n -> R.div_ [ R.em_ [ R.text "target" ], R.strong_ [ R.text (nodeTagName n) ] ]
            ]
        rendered <- liftEffect $ innerHTML root
        liftEffect $ R.flushSync $ Client.unmountRoot reactRoot
        pure rendered
      html `shouldSatisfy` contains (Pattern "react-basic-ref")
      html `shouldSatisfy` contains (Pattern "<strong>em</strong>")

    it "attaches and cleans up listeners via globalEvent" do
      res <- withJSDOMAff \{ root } -> do
        countRef <- liftEffect $ Ref.new 0
        reactRoot <- liftEffect $ Client.createRoot root
        liftEffect $ R.flushSync do
          Client.renderRoot reactRoot $
            globalEvent (toEventTarget root)
              { eventType: EventType "ping"
              , options: defaultOptions
              , handler: \_ -> Ref.modify_ (_ + 1) countRef
              }
              (R.div_ [ R.text "Listening" ])
        liftEffect $ dispatchCustomEvent root "ping"
        afterFirst <- liftEffect $ Ref.read countRef
        liftEffect $ R.flushSync $ Client.unmountRoot reactRoot
        liftEffect $ dispatchCustomEvent root "ping"
        afterUnmount <- liftEffect $ Ref.read countRef
        pure { afterFirst, afterUnmount }
      res.afterFirst `shouldEqual` 1
      res.afterUnmount `shouldEqual` 1

    it "updates global listeners before the parent layout effect runs" do
      history <- withJSDOM \{ root } -> do
        reactRoot <- Client.createRoot root
        calls <- Ref.new []
        let
          listener name = globalEvent (toEventTarget root)
            { eventType: EventType "ping"
            , options: defaultOptions
            , handler: \_ -> Ref.modify_ (_ <> [ name ]) calls
            }
            mempty
          commit child = R.flushSync $ Client.renderRoot reactRoot $
            element layoutParent { child, target: root }
        commit (listener "mounted")
        commit (listener "updated")
        commit mempty
        Client.unmountRoot reactRoot
        Ref.read calls
      history `shouldEqual` [ "mounted", "updated" ]

  describe "React.Basic.DOM.Preload (React 19)" do
    it "exposes resource preloading APIs cleanly" do
      withJSDOM \_ -> do
        Preload.prefetchDNS "https://example.com"
        Preload.preconnect "https://example.com"
        Preload.preconnectWithOptions "https://example.com" { crossOrigin: "anonymous" }
        Preload.preload "/app.css" { as: "style" }
        Preload.preloadModule "/app.mjs"
        Preload.preinit "/app.css" { as: "style", precedence: "default" }
        Preload.preinitModule "/app.mjs"

  describe "Modern HTML & React 19 generated props" do
    it "renders <search>, popover, inert, precedence, and capture events" do
      let
        html = Server.renderToStaticMarkup $ R.div
          { suppressHydrationWarning: true
          , inert: true
          , popover: "auto"
          , onClickCapture: Events.capture_ (pure unit)
          , children:
              [ R.search_
                  [ R.input { popoverTarget: "menu", popoverTargetAction: "toggle" }
                  , R.button { popoverTarget: "menu", popoverTargetAction: "hide", children: [ R.text "Close" ] }
                  ]
              , R.details { name: "faq", open: true, onToggle: Events.capture_ (pure unit), children: [ R.summary_ [ R.text "Q" ] ] }
              , R.dialog { open: true, closedby: "any", onClose: Events.capture_ (pure unit), onCancel: Events.capture_ (pure unit), children: [] }
              , R.menuitem { disabled: true }
              ]
          }
      html `shouldSatisfy` contains (Pattern "<search>")
      html `shouldSatisfy` contains (Pattern "popover=\"auto\"")
      html `shouldSatisfy` contains (Pattern "inert=\"\"")
      html `shouldSatisfy` contains (Pattern "popoverTarget=\"menu\"")
      html `shouldSatisfy` contains (Pattern "name=\"faq\"")
      html `shouldSatisfy` contains (Pattern "closedby=\"any\"")

    it "renders lowercase custom HTML attributes" do
      let html = Server.renderToStaticMarkup $ R.div
            { exportparts: "label", virtualkeyboardpolicy: "manual", writingsuggestions: "false" }
      html `shouldSatisfy` contains (Pattern "exportparts=\"label\"")
      html `shouldSatisfy` contains (Pattern "virtualkeyboardpolicy=\"manual\"")
      html `shouldSatisfy` contains (Pattern "writingsuggestions=\"false\"")

    it "captures pointer capture events on HTML, Simplified and SVG elements" do
      history <- withJSDOM \{ root } -> do
        reactRoot <- Client.createRoot root
        calls <- Ref.new []
        let record label = handler_ $ Ref.modify_ (_ <> [ label ]) calls
        R.flushSync $ Client.renderRoot reactRoot $ R.div
          { onGotPointerCaptureCapture: record "html"
          , children:
              [ S.div { onLostPointerCaptureCapture: record "simplified" } $
                  SVG.svg
                    { onGotPointerCaptureCapture: record "svg got"
                    , onLostPointerCaptureCapture: record "svg lost"
                    , children: [ SVG.circle {} ]
                    }
              ]
          }
        dispatchPointerCapture root
        Client.unmountRoot reactRoot
        Ref.read calls
      history `shouldEqual` [ "html", "svg got", "simplified", "svg lost" ]

    it "supports void elements in React.Basic.DOM.Simplified.Generated" do
      let
        html = Server.renderToStaticMarkup $
          S.div'
            [ S.p' "Hello"
            , S.br'
            , S.hr'
            , S.input { type: "number", name: "qty" }
            , S.img { src: "/pic.png", alt: "pic" }
            ]
      html `shouldSatisfy` contains
        (Pattern "<div><p>Hello</p><br/><hr/><input type=\"number\" name=\"qty\"/><img src=\"/pic.png\" alt=\"pic\"/></div>")

  describe "React.Basic.DOM.Events" do
    it "reads inputType from the native input event through React" do
      result <- withJSDOM \{ root } -> do
        reactRoot <- Client.createRoot root
        received <- Ref.new Nothing
        R.flushSync $ Client.renderRoot reactRoot $ R.input
          { onInput: handler Events.inputType (flip Ref.write received) }
        dispatchInput root
        Client.unmountRoot reactRoot
        Ref.read received
      result `shouldEqual` Just "insertText"

    it "extracts targetValueAsNumber, PointerEvent, WheelEvent, and ToggleEvent fields" do
      let
        runFn :: forall a. EventFn SyntheticEvent a -> SyntheticEvent -> a
        runFn fn ev = (unsafeCoerce fn :: SyntheticEvent -> a) ev
        numEv = mkSyntheticEvent { target: { valueAsNumber: 42.5 } }
        nanEv = mkSyntheticEvent { target: { valueAsNumber: nanNumber } }
        ptrEv = mkSyntheticEvent
          { pointerId: 7
          , pointerType: "pen"
          , pressure: 0.75
          , isPrimary: true
          , pageX: 120.0
          , pageY: 240.0
          , deltaY: -10.0
          , deltaMode: 0
          , oldState: "closed"
          , newState: "open"
          }
      runFn Events.targetValueAsNumber numEv `shouldEqual` Just 42.5
      runFn Events.targetValueAsNumber nanEv `shouldEqual` Nothing
      runFn Events.pointerId ptrEv `shouldEqual` Just 7
      runFn Events.pointerType ptrEv `shouldEqual` Just "pen"
      runFn Events.pressure ptrEv `shouldEqual` Just 0.75
      runFn Events.isPrimary ptrEv `shouldEqual` Just true
      runFn Events.pageX ptrEv `shouldEqual` Just 120.0
      runFn Events.deltaY ptrEv `shouldEqual` Just (-10.0)
      runFn Events.deltaMode ptrEv `shouldEqual` Just 0
      runFn Events.oldState ptrEv `shouldEqual` Just "closed"
      runFn Events.newState ptrEv `shouldEqual` Just "open"

    it "prevents default without stopping propagation via preventDefault and preventDefault_" do
      res <- withJSDOM \{ root } -> do
        reactRoot <- Client.createRoot root
        calls <- Ref.new []
        let record label = Ref.modify_ (_ <> [ label ]) calls
        R.flushSync $ Client.renderRoot reactRoot $ R.div
          { onSubmit: handler_ (record "parent")
          , children:
              [ R.form
                  { id: "f1"
                  , onSubmit: Events.preventDefault_ (record "f1")
                  , children: []
                  }
              , R.form
                  { id: "f2"
                  , onSubmit: Events.preventDefault Events.type_ \_ -> record "f2-ignored"
                  , children: []
                  }
              , R.form
                  { id: "f3"
                  , onSubmit: Events.preventDefault Events.type_ \t -> record ("f3:" <> t)
                  , children: []
                  }
              ]
          }
        p1 <- dispatchCancelableEvent root "#f1" "submit"
        p2 <- dispatchCancelableEvent root "#f2" "submit"
        p3 <- dispatchCancelableEvent root "#f3" "submit"
        Client.unmountRoot reactRoot
        history <- Ref.read calls
        pure { p1, p2, p3, history }
      res.p1 `shouldEqual` true
      res.p2 `shouldEqual` true
      res.p3 `shouldEqual` true
      res.history `shouldEqual` [ "f1", "parent", "f2-ignored", "parent", "f3:submit", "parent" ]

    it "stops propagation without preventing default via stopPropagation and stopPropagation_" do
      res <- withJSDOM \{ root } -> do
        reactRoot <- Client.createRoot root
        calls <- Ref.new []
        let record label = Ref.modify_ (_ <> [ label ]) calls
        R.flushSync $ Client.renderRoot reactRoot $ R.div
          { onClick: handler_ (record "parent")
          , children:
              [ R.button
                  { id: "b1"
                  , onClick: Events.stopPropagation_ (record "b1")
                  , children: []
                  }
              , R.button
                  { id: "b2"
                  , onClick: Events.stopPropagation Events.type_ \_ -> record "b2-ignored"
                  , children: []
                  }
              , R.button
                  { id: "b3"
                  , onClick: Events.stopPropagation Events.type_ \t -> record ("b3:" <> t)
                  , children: []
                  }
              ]
          }
        p1 <- dispatchCancelableEvent root "#b1" "click"
        p2 <- dispatchCancelableEvent root "#b2" "click"
        p3 <- dispatchCancelableEvent root "#b3" "click"
        Client.unmountRoot reactRoot
        history <- Ref.read calls
        pure { p1, p2, p3, history }
      res.p1 `shouldEqual` false
      res.p2 `shouldEqual` false
      res.p3 `shouldEqual` false
      res.history `shouldEqual` [ "b1", "b2-ignored", "b3:click" ]

    it "prevents default and stops propagation via capture and capture_ even when ignoring event args" do
      res <- withJSDOM \{ root } -> do
        reactRoot <- Client.createRoot root
        calls <- Ref.new []
        let record label = Ref.modify_ (_ <> [ label ]) calls
        R.flushSync $ Client.renderRoot reactRoot $ R.div
          { onClick: handler_ (record "parent")
          , children:
              [ R.button
                  { id: "c1"
                  , onClick: Events.capture_ (record "c1")
                  , children: []
                  }
              , R.button
                  { id: "c2"
                  , onClick: Events.capture Events.type_ \_ -> record "c2-ignored"
                  , children: []
                  }
              , R.button
                  { id: "c3"
                  , onClick: Events.capture syntheticEvent \e -> do
                      prev <- Events.isDefaultPrevented e
                      stopped <- Events.isPropagationStopped e
                      record ("c3:" <> show prev <> ":" <> show stopped)
                  , children: []
                  }
              ]
          }
        p1 <- dispatchCancelableEvent root "#c1" "click"
        p2 <- dispatchCancelableEvent root "#c2" "click"
        p3 <- dispatchCancelableEvent root "#c3" "click"
        Client.unmountRoot reactRoot
        history <- Ref.read calls
        pure { p1, p2, p3, history }
      res.p1 `shouldEqual` true
      res.p2 `shouldEqual` true
      res.p3 `shouldEqual` true
      res.history `shouldEqual` [ "c1", "c2-ignored", "c3:true:true" ]

    it "supports Effect-based event control primitives on SyntheticEvent" do
      res <- withJSDOM \{ root } -> do
        reactRoot <- Client.createRoot root
        parentFired <- Ref.new false
        snapshot <- Ref.new Nothing
        R.flushSync $ Client.renderRoot reactRoot $ R.div
          { onClick: handler_ (Ref.write true parentFired)
          , children:
              [ R.button
                  { id: "eff"
                  , onClick: handler syntheticEvent \e -> do
                      dpBefore <- Events.isDefaultPrevented e
                      spBefore <- Events.isPropagationStopped e
                      Events.preventDefaultEffect e
                      Events.stopPropagationEffect e
                      dpAfter <- Events.isDefaultPrevented e
                      spAfter <- Events.isPropagationStopped e
                      Ref.write (Just { dpBefore, spBefore, dpAfter, spAfter }) snapshot
                  , children: []
                  }
              ]
          }
        defaultPrevented <- dispatchCancelableEvent root "#eff" "click"
        Client.unmountRoot reactRoot
        parentCalled <- Ref.read parentFired
        states <- Ref.read snapshot
        pure { defaultPrevented, parentCalled, states }
      res.defaultPrevented `shouldEqual` true
      res.parentCalled `shouldEqual` false
      res.states `shouldEqual` Just
        { dpBefore: false
        , spBefore: false
        , dpAfter: true
        , spAfter: true
        }

    it "preserves `this` binding for preventDefaultEffect, stopPropagationEffect, and status predicates" do
      ev <- liftEffect mkStatefulSyntheticEvent
      dpBefore <- liftEffect $ Events.isDefaultPrevented ev
      spBefore <- liftEffect $ Events.isPropagationStopped ev
      liftEffect $ runEffectFn1 (Events.preventDefault_ (pure unit)) ev
      liftEffect $ runEffectFn1 (Events.stopPropagation_ (pure unit)) ev
      dpAfter <- liftEffect $ Events.isDefaultPrevented ev
      spAfter <- liftEffect $ Events.isPropagationStopped ev
      dpBefore `shouldEqual` false
      spBefore `shouldEqual` false
      dpAfter `shouldEqual` true
      spAfter `shouldEqual` true
