module Test.Main where

import Prelude

import Effect (Effect)
import React.Basic.DOM as RD
import React.Basic.DOM.Server (renderToString)
import Test.Spec (Spec, describe, it)
import Test.Spec.Assertions (shouldEqual)
import Test.Spec.Reporter.Console (consoleReporter)
import Test.Spec.Runner.Node (runSpecAndExitProcess)

main :: Effect Unit
main = runSpecAndExitProcess [ consoleReporter ] spec

spec :: Spec Unit
spec = do
  describe "react-basic-dom-spec" do
    describe "react-basic-dom-server" do
      it "imports properly" do
        renderToString mempty `shouldEqual` ""
      it "imports properly" do
        renderToString (RD.text "asdf") `shouldEqual` "asdf"
      it "imports properly" do
        renderToString (RD.div_ []) `shouldEqual` "<div></div>"
      it "imports properly" do
        renderToString (RD.div_ [ RD.text "asdf" ]) `shouldEqual` "<div>asdf</div>"
