import * as React from "react";

export function mergeStyles(styles) {
  return Object.assign.apply(null, [{}].concat(styles));
}

const flattenDataProp = (props, ref) => {
  let data = null;
  if (props._data != null) {
    data = { _data: undefined };
    Object.entries(props._data).forEach(function (entry) {
      data["data-" + entry[0]] = entry[1];
    });
  }
  let aria = null;
  if (props._aria != null) {
    aria = { _aria: undefined };
    Object.entries(props._aria).forEach(function (entry) {
      aria["aria-" + entry[0]] = entry[1];
    });
  }
  return Object.assign({ ref }, props, data, aria);
};

export function unsafeCreateDOMComponent_(createElement, el) {
  const c = React.forwardRef((props, ref) =>
    createElement(el)(flattenDataProp(props, ref))
  );
  c.displayName = el;
  return c;
}