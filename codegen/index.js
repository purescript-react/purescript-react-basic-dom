import fs from "node:fs";
import path from "node:path";
import { fileURLToPath } from "node:url";
import {
  htmlProps,
  svgProps,
  voids,
  types,
  typesByElement,
  reserved
} from "./consts.js";

const __dirname = path.dirname(fileURLToPath(import.meta.url));
const htmlGenFile = path.resolve(
  __dirname,
  "../src/React/Basic/DOM/Generated.purs"
);
const htmlSimplifiedGenFile = path.resolve(
  __dirname,
  "../src/React/Basic/DOM/Simplified/Generated.purs"
);
const svgEventsGenFile = path.resolve(
  __dirname,
  "../src/React/Basic/DOM/SVGEvents.purs"
);
const svgGenFile = path.resolve(__dirname, "../src/React/Basic/DOM/SVG.purs");

const warningHeader = `-- | ------------------------------------------------------------
-- | THIS FILE IS GENERATED -- DO NOT EDIT IT
-- | Instead edit files under 'codegen/' dir and regenerate with:
-- |     pnpm run codegen
-- | ------------------------------------------------------------
`;

const htmlHeader = `${warningHeader}
module React.Basic.DOM.Generated where

import Data.Nullable (Nullable)
import Effect.Unsafe (unsafePerformEffect)
import Foreign.Object (Object)
import Prim.Row (class Union)
import React.Basic (JSX, ReactComponent, Ref, element)
import React.Basic.DOM.Form (FormAction)
import React.Basic.DOM.Internal (CSS, unsafeCreateDOMComponent)
import React.Basic.Events (EventHandler)
import Unsafe.Coerce (unsafeCoerce)
import Web.DOM (Node)

`;

const simplifiedHtmlHeader = `${warningHeader}
module React.Basic.DOM.Simplified.Generated where

import Data.Nullable (Nullable)
import Effect.Unsafe (unsafePerformEffect)
import Foreign.Object (Object)
import Prim.Row (class Nub, class Union)
import React.Basic (JSX, ReactComponent, Ref, element)
import React.Basic.DOM.Form (FormAction)
import React.Basic.DOM.Internal (CSS, unsafeCreateDOMComponent)
import React.Basic.DOM.Simplified.ToJSX (class ToJSX, toJSX)
import React.Basic.Events (EventHandler)
import Record as Record
import Unsafe.Coerce (unsafeCoerce)
import Web.DOM (Node)

`;

const svgHeader = `${warningHeader}
module React.Basic.DOM.SVG where

import Data.Nullable (Nullable)
import Effect.Unsafe (unsafePerformEffect)
import Foreign.Object (Object)
import Prim.Row (class Union)
import React.Basic (JSX, ReactComponent, Ref, element)
import React.Basic.DOM.Internal (SharedSVGProps, unsafeCreateDOMComponent)
import Unsafe.Coerce (unsafeCoerce)
import Web.DOM (Node)

`;

const isEventProp = (p) => /^on[A-Z]/.test(p);

const propType = (e, p) => {
  const elPropTypes = typesByElement[p];
  if (elPropTypes) {
    if (types[p]) {
      throw new TypeError(`${p} appears in both types and typesByElement`);
    }
    return elPropTypes[e] || elPropTypes["*"] || "String";
  }
  if (types[p]) {
    return types[p];
  }
  if (isEventProp(p)) {
    return "EventHandler";
  }
  return "String";
};

// Convert kebab-case and colon-separated SVG attributes (e.g. stroke-width, xlink:href) to React camelCase.
const toCamelCase = (str) =>
  str
    .replace(/[-:]+([a-zA-Z0-9])/g, (_, ch) => ch.toUpperCase())
    .replace(/^[A-Z]/, (ch) => ch.toLowerCase());

// Events that do not bubble or do not have React *Capture equivalents
const nonCaptureEvents = new Set([
  "onMouseEnter",
  "onMouseLeave",
  "onPointerEnter",
  "onPointerLeave"
]);

const withCaptureEvents = (propList) => {
  const out = [];
  for (const p of propList) {
    out.push(p);
    if (isEventProp(p) && !nonCaptureEvents.has(p)) {
      out.push(`${p}Capture`);
    }
  }
  return out;
};

// Use the same event names and capture rules for every SVG element.
// GotPointerCapture and LostPointerCapture are themselves event names.
const svgEvents = withCaptureEvents(htmlProps["*"].filter(isEventProp)).sort();
const svgEventsModule = `${warningHeader}
module React.Basic.DOM.SVGEvents where

import React.Basic.Events (EventHandler)

type SVGEvents specific =
  ( ${svgEvents.map((name) => `${name} :: EventHandler`).join("\n  , ")}
  | specific
  )
`;

const ignoredSvgPropKeys = new Set([
  "*",
  "elements",
  // Deprecated according to MDN / hyphenated SVG elements
  "font",
  "glyph",
  "hkern",
  "missing-glyph",
  "vkern",
  "font-face",
  "font-face-format",
  "font-face-name",
  "font-face-src",
  "font-face-uri",
  "altGlyph",
  "altGlyphDef",
  "altGlyphItem",
  "glyphRef",
  "tref",
  "color-profile",
  "cursor"
]);

// SharedSVGProps already defines these, so don't duplicate them in individual SVG element rows
const sharedSvgPropsSet = new Set([
  "id",
  "className",
  "style",
  "tabIndex",
  "lang",
  "xlinkActuate",
  "xlinkArcrole",
  "xlinkHref",
  "xlinkRole",
  "xlinkShow",
  "xlinkTitle",
  "xlinkType",
  "xmlBase",
  "xmlLang",
  "xmlSpace",
  "xmlns",
  "xmlnsXlink",
  ...svgEvents
]);

const camelCaseSvgProps = {};
Object.keys(svgProps).forEach((elName) => {
  if (!ignoredSvgPropKeys.has(elName)) {
    const elAttrs = svgProps[elName]
      .map(toCamelCase)
      .filter((attr) => !sharedSvgPropsSet.has(attr) && !attr.includes("-"));
    camelCaseSvgProps[elName] = Array.from(new Set(elAttrs));
  }
});

// The attribute list for <svg> in react-html-attributes is wrong (handled by SVG.purs)
const htmlElements = htmlProps.elements.html.filter((el) => el !== "svg");

const printRecord = (e, elProps) =>
  elProps.length
    ? `
  ( ${elProps.map((p) => `${p} :: ${propType(e, p)}`).join("\n  , ")}
  )`
    : "()";

const reactProps = ["ref", "key", "_data", "_aria"];

const collectElementProps = (e, props, noChildren, includeCapture) => {
  const base = noChildren ? reactProps : reactProps.concat("children");
  const combined = base.concat(props[e] || [], props["*"] || []);
  const expanded = includeCapture ? withCaptureEvents(combined) : combined;
  return Array.from(new Set(expanded)).sort();
};

const generatePropTypes = (elements, props, sharedPropType, includeCapture) =>
  elements
    .map((e) => {
      const noChildren = voids.includes(e);
      const symbol = reserved.includes(e) ? `${e}'` : e;
      const rowType = sharedPropType
        ? `(${sharedPropType} Props_${e})`
        : `Props_${e}`;

      return `
    type Props_${e} =${printRecord(
      e,
      collectElementProps(e, props, noChildren, includeCapture)
    )}

    ${symbol}
      :: forall attrs attrs_
       . Union attrs attrs_ ${rowType}
      => Record attrs
      -> JSX
    ${symbol} = element ${symbol}'${
      noChildren
        ? ""
        : `

    ${e}_ :: Array JSX -> JSX
    ${e}_ children = ${symbol} { children }`
    }

    ${symbol}'
      :: forall attrs attrs_
       . Union attrs attrs_ ${rowType}
      => ReactComponent (Record attrs)
    ${symbol}' = unsafeCoerce _${e}'

    _${e}'
      :: ReactComponent (Record ${rowType})
    _${e}' = unsafePerformEffect (unsafeCreateDOMComponent "${e}")
`;
    })
    .map((x) => x.replace(/^\n {4}/, "").replace(/\n {4}/g, "\n"))
    .join("\n");

const generateSimplifiedPropTypes = (elements, props, sharedPropType) =>
  elements
    .map((e) => {
      const noChildren = voids.includes(e);
      const symbol = reserved.includes(e) ? `${e}'` : e;
      const rowType = sharedPropType
        ? `(${sharedPropType} Props_${e})`
        : `Props_${e}`;

      if (noChildren) {
        return `
    type Props_${e} =${printRecord(
      e,
      collectElementProps(e, props, true, true)
    )}

    ${symbol}
      :: forall attrs attrs_
       . Union attrs attrs_ ${rowType}
      => Record attrs
      -> JSX
    ${symbol} = element _internal${symbol}

    ${symbol}' :: JSX
    ${symbol}' = ${symbol} {}

    _internal${symbol}
      :: forall attrs attrs_
       . Union attrs attrs_ ${rowType}
      => ReactComponent (Record attrs)
    _internal${symbol} = unsafeCoerce _internal${symbol}'

    _internal${symbol}'
      :: ReactComponent (Record ${rowType})
    _internal${symbol}' = unsafePerformEffect (unsafeCreateDOMComponent "${e}")

`;
      }

      return `
    type Props_${e} =${printRecord(
      e,
      collectElementProps(e, props, false, true)
    )}

    ${symbol}
      :: forall attrsNoChildren attrsWithDuplicate attrs attrs_ jsx
       . Union attrs attrs_ ${rowType}
      => ToJSX jsx
      => Union (children :: Array JSX) attrsNoChildren attrsWithDuplicate
      => Nub (children :: Array JSX | attrsNoChildren) attrs
      => Record attrsNoChildren
      -> jsx
      -> JSX
    ${symbol} props children = element _internal${symbol} propsWithChildren
      where
      propsWithChildren :: { | attrs }
      propsWithChildren = Record.merge { children: toJSX children } props

    ${symbol}' :: forall jsx. ToJSX jsx => jsx -> JSX
    ${symbol}' = ${symbol} {}

    _internal${symbol}
      :: forall attrs attrs_
       . Union attrs attrs_ ${rowType}
      => ReactComponent (Record attrs)
    _internal${symbol} = unsafeCoerce _internal${symbol}'

    _internal${symbol}'
      :: ReactComponent (Record ${rowType})
    _internal${symbol}' = unsafePerformEffect (unsafeCreateDOMComponent "${e}")

`;
    })
    .map((x) => x.replace(/^\n {4}/, "").replace(/\n {4}/g, "\n"))
    .join("\n");

const htmlTagTypes = generatePropTypes(htmlElements, htmlProps, null, true);
const htmlSimplifiedTagTypes = generateSimplifiedPropTypes(
  htmlElements,
  htmlProps,
  null
);
const svgTagTypes = generatePropTypes(
  Object.keys(camelCaseSvgProps),
  camelCaseSvgProps,
  "SharedSVGProps",
  false
);

console.log(`Writing "${htmlGenFile}" ...`);
fs.writeFileSync(htmlGenFile, htmlHeader + htmlTagTypes);

console.log(`Writing "${htmlSimplifiedGenFile}" ...`);
fs.writeFileSync(
  htmlSimplifiedGenFile,
  simplifiedHtmlHeader + htmlSimplifiedTagTypes
);

console.log(`Writing "${svgEventsGenFile}" ...`);
fs.writeFileSync(svgEventsGenFile, svgEventsModule);

console.log(`Writing "${svgGenFile}" ...`);
fs.writeFileSync(svgGenFile, svgHeader + svgTagTypes);

console.log("Done.");
