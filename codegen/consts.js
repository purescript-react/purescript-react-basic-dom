import { createRequire } from "node:module";
import { svgElementAttributes } from "svg-element-attributes";

const require = createRequire(import.meta.url);

// For now, we are using a local copy of react-html-attributes.
export const htmlProps = require("./react-html-attributes.json");
export const svgProps = svgElementAttributes;

export const voids = [
  "area",
  "base",
  "br",
  "col",
  "embed",
  "hr",
  "img",
  "input",
  "link",
  "menuitem",
  "meta",
  "param",
  "source",
  "track",
  "wbr",
];

// The types for certain attributes differ according to their containing element.
// These appear in the typesByElement object, using "*" as a default element
// (required only if the default attribute type is other than `String`).
// For clarity, it is an error for any attribute to be in both `types` and `typesByElement`.
export const typesByElement = {
  cols: {
    textarea: "Int",
  },
  max: {
    meter: "Number",
    progress: "Number",
  },
  min: {
    meter: "Number",
  },
  rows: {
    textarea: "Int",
  },
  size: {
    input: "Int",
    select: "Int",
  },
};

export const types = {
  _aria: "Object String",
  _data: "Object String",
  action: "FormAction",
  allowFullScreen: "Boolean",
  allowTransparency: "Boolean",
  async: "Boolean",
  autoFocus: "Boolean",
  autoPlay: "Boolean",
  capture: "Boolean",
  checked: "Boolean",
  children: "Array JSX",
  colSpan: "Int",
  contentEditable: "Boolean",
  controls: "Boolean",
  credentialless: "Boolean",
  dangerouslySetInnerHTML: "{ __html :: String }",
  default: "Boolean",
  defaultChecked: "Boolean",
  defer: "Boolean",
  disablePictureInPicture: "Boolean",
  disableRemotePlayback: "Boolean",
  disabled: "Boolean",
  draggable: "Boolean",
  formAction: "FormAction",
  formNoValidate: "Boolean",
  hidden: "Boolean",
  inert: "Boolean",
  itemScope: "Boolean",
  loading: "String",
  loop: "Boolean",
  maxLength: "Int",
  minLength: "Int",
  multiple: "Boolean",
  muted: "Boolean",
  noModule: "Boolean",
  noValidate: "Boolean",
  open: "Boolean",
  playsInline: "Boolean",
  readOnly: "Boolean",
  ref: "Ref (Nullable Node)",
  required: "Boolean",
  reversed: "Boolean",
  rowSpan: "Int",
  scoped: "Boolean",
  seamless: "Boolean",
  selected: "Boolean",
  span: "Int",
  spellCheck: "Boolean",
  srcDoc: "JSX",
  start: "Int",
  style: "CSS",
  suppressContentEditableWarning: "Boolean",
  suppressHydrationWarning: "Boolean",
  tabIndex: "Int",
  unselectable: "String",
};

export const reserved = [
  "module",
  "data",
  "type",
  "newtype",
  "class",
  "instance",
  "where",
  "derive",
  "if",
  "then",
  "else",
  "case",
  "of",
];
